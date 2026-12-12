# 1. Start from an image that already has Python installed
FROM python:3.12-slim

# 2. The folder inside the container where we work
WORKDIR /app

# 3. Install the dependencies FIRST (only requirements.txt for now)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 4. THEN copy the rest of the code
COPY . .

# 5. Document which port the app listens on
EXPOSE 8000

# 6. The command that runs when the container starts
CMD ["python", "app.py"]