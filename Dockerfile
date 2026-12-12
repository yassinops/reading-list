# 1. Start from an image that already has Python installed
FROM python:3.12-slim
# Link the image to the GitHub repo (shown on the GHCR package page)
LABEL org.opencontainers.image.source=https://github.com/yassinops/reading-list

# 2. The folder inside the container where we work
WORKDIR /app

# 3. Install the dependencies FIRST (only requirements.txt for now)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 4. THEN copy the rest of the code
COPY . .
# Version of the code in this image (given by the pipeline at build time)
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}
# 5. Document which port the app listens on
EXPOSE 8000

# 6. The command that runs when the container starts
CMD ["python", "app.py"]