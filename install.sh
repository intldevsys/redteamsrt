#!/bin/bash
# Installation script for Red Team Recon Tool

set -e

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║   Red Team Recon Tool - Installation Script              ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check Python version
echo -e "${YELLOW}[*]${NC} Checking Python version..."
if command -v python3 &>/dev/null; then
    PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
    echo -e "${GREEN}[✓]${NC} Python 3 found: $PYTHON_VERSION"
else
    echo -e "${RED}[✗]${NC} Python 3 not found. Please install Python 3.7 or higher."
    exit 1
fi

# Check pip
echo -e "${YELLOW}[*]${NC} Checking pip..."
if command -v pip3 &>/dev/null; then
    echo -e "${GREEN}[✓]${NC} pip3 found"
else
    echo -e "${RED}[✗]${NC} pip3 not found. Installing pip..."
    python3 -m ensurepip --default-pip
fi

# Install dependencies
echo -e "${YELLOW}[*]${NC} Installing Python dependencies..."
pip3 install -r requirements.txt

if [ $? -eq 0 ]; then
    echo -e "${GREEN}[✓]${NC} Dependencies installed successfully"
else
    echo -e "${RED}[✗]${NC} Failed to install dependencies"
    exit 1
fi

# Make script executable
echo -e "${YELLOW}[*]${NC} Making recon.py executable..."
chmod +x recon.py

# Create results directory
echo -e "${YELLOW}[*]${NC} Creating results directory..."
mkdir -p results

# Test basic functionality
echo -e "${YELLOW}[*]${NC} Testing installation..."
if python3 recon.py --help &>/dev/null; then
    echo -e "${GREEN}[✓]${NC} Installation successful!"
else
    echo -e "${RED}[✗]${NC} Installation test failed"
    exit 1
fi

echo
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║             Installation Complete!                       ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
echo
echo "Quick start:"
echo "  python3 recon.py -t example.com"
echo
echo "Full documentation:"
echo "  cat README.md"
echo "  cat QUICKSTART.md"
echo
