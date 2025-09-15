# Base image
FROM python:3.11-slim

# Working directory inside container
WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY app.py .
COPY tests/ ./tests/

# Expose port
EXPOSE 8000

# Run the app
CMD ["python", "app.py"]
