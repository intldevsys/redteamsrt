FROM python:3.11-slim

LABEL maintainer="Red Team"
LABEL description="Red Team Subdomain Reconnaissance Tool"

# Install system dependencies
RUN apt-get update && apt-get install -y \
    dnsutils \
    curl \
    wget \
    git \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /recon

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY recon.py .
COPY wordlist.txt .

# Create results directory
RUN mkdir -p /recon/results

# Make script executable
RUN chmod +x recon.py

# Set environment variables
ENV PYTHONUNBUFFERED=1

# Default command shows help
CMD ["python3", "recon.py", "--help"]
