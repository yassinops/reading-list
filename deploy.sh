#!/usr/bin/env bash
# Deploys ONE image (identified by its digest) on the preprod VM,
# checks it, and rolls back to the previous image if the check fails.
#
# Usage: deploy.sh <image@sha256:...> <expected_version> <host_port>
set -euo pipefail

IMAGE="$1"              # e.g. ghcr.io/yassinops/reading-list@sha256:3c5c...
EXPECTED_VERSION="$2"   # the commit SHA that /version must return
PORT="${3:-80}"         # port of the VM where the app answers
NAME="reading-list"     # name of the container on the VM
HISTORY="$HOME/deployments.log"

log() { echo "$(date -u +%FT%TZ) $*" >> "$HISTORY"; }

# Waits (max 30 s) for /health. If a version is given, /version must contain it.
check() {
  local expected="${1:-}"
  for i in $(seq 1 30); do
    if curl -fsS "http://localhost:$PORT/health" >/dev/null 2>&1; then
      local version
      version=$(curl -fsS "http://localhost:$PORT/version")
      echo "    /health OK after ${i}s, /version = $version"
      if [ -z "$expected" ] || echo "$version" | grep -q "$expected"; then
        return 0
      fi
      echo "    Wrong version: expected $expected"
      return 1
    fi
    sleep 1
  done
  echo "    /health did not answer within 30 s"
  return 1
}

# Replaces the running container with a new one started from image $1.
start() {
  docker rm -f "$NAME" >/dev/null 2>&1 || true
  docker run -d --name "$NAME" --restart unless-stopped -e DEPLOY_ENV=preprod -p "$PORT:8000" "$1" >/dev/null
}

echo "==> Image to deploy:   $IMAGE"
echo "==> Expected version:  $EXPECTED_VERSION"

# 1. Remember the image that works now, to be able to roll back
PREVIOUS_IMAGE=""
if docker container inspect "$NAME" >/dev/null 2>&1; then
  PREVIOUS_IMAGE=$(docker inspect --format '{{.Config.Image}}' "$NAME")
fi
echo "==> Currently running: ${PREVIOUS_IMAGE:-nothing (first deployment)}"

# 2. Download the validated image by its digest (nothing is rebuilt on the VM)
docker pull "$IMAGE"

# 3. Start the new version
start "$IMAGE"

# 4. Check /health and /version
if check "$EXPECTED_VERSION"; then
  log "OK       $IMAGE"
  echo "==> Deployment succeeded"
  exit 0
fi

# 5. Failure: keep the diagnosis, then go back to the previous image
echo "==> Deployment FAILED. Last logs of the new container:"
docker logs --tail 30 "$NAME" 2>&1 || true
log "FAILED   $IMAGE"

if [ -n "$PREVIOUS_IMAGE" ]; then
  echo "==> Rolling back to $PREVIOUS_IMAGE"
  start "$PREVIOUS_IMAGE"
  if check; then
    log "ROLLBACK $PREVIOUS_IMAGE"
    echo "==> Rollback done: the previous version is running again"
  else
    echo "==> Rollback FAILED too"
  fi
fi
exit 1   # the job stays red, even if the rollback restored the service