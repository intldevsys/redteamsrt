# Makefile for Red Team Recon Tool

.PHONY: help install test clean demo docker docker-run

# Default target
help:
	@echo "Red Team Recon Tool - Available Commands"
	@echo "========================================"
	@echo ""
	@echo "  make install     - Install dependencies"
	@echo "  make test        - Run demo tests"
	@echo "  make demo        - Run interactive demo"
	@echo "  make clean       - Clean up results and cache"
	@echo "  make docker      - Build Docker image"
	@echo "  make docker-run  - Run in Docker container"
	@echo ""
	@echo "Quick start:"
	@echo "  make install && make demo"
	@echo ""

# Install dependencies
install:
	@echo "Installing dependencies..."
	@pip3 install -r requirements.txt
	@chmod +x recon.py install.sh test_demo.sh example_workflow.sh
	@mkdir -p results
	@echo "Installation complete!"

# Run demo tests
test: demo

demo:
	@echo "Running demo/test suite..."
	@./test_demo.sh

# Clean up
clean:
	@echo "Cleaning up..."
	@rm -rf results/ demo_results_*/
	@find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	@find . -type f -name "*.pyc" -delete
	@find . -type f -name "*.log" -delete
	@echo "Clean complete!"

# Docker targets
docker:
	@echo "Building Docker image..."
	@docker build -t redteam/recon:latest .
	@echo "Docker image built successfully!"

docker-run:
	@echo "Running in Docker..."
	@docker run -it --rm \
		-v $(PWD)/results:/recon/results \
		redteam/recon:latest \
		python3 recon.py --help

# Quick scan (example)
quick-scan:
	@if [ -z "$(TARGET)" ]; then \
		echo "Usage: make quick-scan TARGET=example.com"; \
	else \
		python3 recon.py -t $(TARGET) -v; \
	fi

# Full scan with wordlist (example)
full-scan:
	@if [ -z "$(TARGET)" ]; then \
		echo "Usage: make full-scan TARGET=example.com"; \
	else \
		python3 recon.py -t $(TARGET) -w wordlist.txt -v; \
	fi
