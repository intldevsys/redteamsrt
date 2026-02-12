#!/bin/bash
# Demo/Test script for the Red Team Recon Tool
# This script demonstrates the tool's capabilities using safe, public targets

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════╗
║      Red Team Recon Tool - Demo & Test Script            ║
║                                                           ║
║  This script demonstrates the tool using safe targets    ║
╚═══════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}\n"

# Check if tool is ready
if [ ! -f "recon.py" ]; then
    echo -e "${RED}[✗] recon.py not found!${NC}"
    echo "Please run this script from the recon directory."
    exit 1
fi

# Check dependencies
echo -e "${YELLOW}[*]${NC} Checking dependencies..."
if ! python3 -c "import dns.resolver, requests" 2>/dev/null; then
    echo -e "${RED}[✗] Dependencies not installed${NC}"
    echo "Run: pip3 install -r requirements.txt"
    exit 1
fi
echo -e "${GREEN}[✓]${NC} Dependencies OK\n"

# Create demo output directory
DEMO_DIR="demo_results_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$DEMO_DIR"

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Test 1: Basic Passive Reconnaissance                    ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}\n"

echo -e "${YELLOW}Target:${NC} example.com (safe public domain)"
echo -e "${YELLOW}Mode:${NC} Passive only (no active scanning)"
echo -e "${YELLOW}Expected:${NC} Should find public subdomains from cert transparency\n"

python3 recon.py -t example.com -o "$DEMO_DIR/test1_passive" -v

echo -e "\n${GREEN}[✓] Test 1 Complete${NC}"
echo -e "Results saved to: $DEMO_DIR/test1_passive/\n"
sleep 2

# ============================================================================

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Test 2: Passive + Active with Small Wordlist            ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}\n"

# Create tiny test wordlist
TEST_WORDLIST="$DEMO_DIR/test_wordlist.txt"
cat > "$TEST_WORDLIST" << EOF
www
mail
ftp
dev
test
admin
api
EOF

echo -e "${YELLOW}Target:${NC} example.com"
echo -e "${YELLOW}Mode:${NC} Passive + Active (brute force with 7-word list)"
echo -e "${YELLOW}Expected:${NC} Quick test of active scanning functionality\n"

python3 recon.py -t example.com -w "$TEST_WORDLIST" -o "$DEMO_DIR/test2_active" -v -th 10

echo -e "\n${GREEN}[✓] Test 2 Complete${NC}"
echo -e "Results saved to: $DEMO_DIR/test2_active/\n"
sleep 2

# ============================================================================

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Test 3: Custom Scope Patterns                           ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}\n"

echo -e "${YELLOW}Target:${NC} example.com"
echo -e "${YELLOW}Mode:${NC} Passive with custom scope"
echo -e "${YELLOW}Scope:${NC} *.example.com, *.example.org"
echo -e "${YELLOW}Expected:${NC} Should categorize by scope patterns\n"

python3 recon.py -t example.com \
    -s "*.example.com" "*.example.org" \
    -o "$DEMO_DIR/test3_scope" \
    -v

echo -e "\n${GREEN}[✓] Test 3 Complete${NC}"
echo -e "Results saved to: $DEMO_DIR/test3_scope/\n"
sleep 2

# ============================================================================

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Test 4: Performance Test (Thread Count)                 ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}\n"

echo -e "${YELLOW}Target:${NC} example.com"
echo -e "${YELLOW}Mode:${NC} Active scan with 100 threads"
echo -e "${YELLOW}Expected:${NC} Faster execution with higher thread count\n"

time python3 recon.py -t example.com \
    -w wordlist.txt \
    -o "$DEMO_DIR/test4_performance" \
    -th 100

echo -e "\n${GREEN}[✓] Test 4 Complete${NC}"
echo -e "Results saved to: $DEMO_DIR/test4_performance/\n"

# ============================================================================

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Demo Results Summary                                    ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}\n"

# Count results from each test
for test_dir in "$DEMO_DIR"/test*; do
    test_name=$(basename "$test_dir")

    echo -e "${CYAN}$test_name:${NC}"

    # Find the latest files
    in_scope=$(ls -t "$test_dir"/*_in_scope.txt 2>/dev/null | head -1)
    all_subs=$(ls -t "$test_dir"/*_all_subdomains.txt 2>/dev/null | head -1)

    if [ -f "$all_subs" ]; then
        total=$(wc -l < "$all_subs")
        echo -e "  Total discovered: ${GREEN}$total${NC}"
    fi

    if [ -f "$in_scope" ]; then
        in_scope_count=$(wc -l < "$in_scope")
        echo -e "  In-scope: ${GREEN}$in_scope_count${NC}"

        # Show first 3 in-scope targets as examples
        if [ $in_scope_count -gt 0 ]; then
            echo -e "  ${YELLOW}Sample targets:${NC}"
            head -3 "$in_scope" | while read line; do
                echo -e "    - $line"
            done
        fi
    fi
    echo
done

# ============================================================================

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Output File Examples                                    ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}\n"

# Show example of different output formats
TEST_DIR="$DEMO_DIR/test1_passive"

echo -e "${YELLOW}Example: In-Scope Targets${NC}"
echo -e "${CYAN}File: $(ls -t "$TEST_DIR"/*_in_scope.txt 2>/dev/null | head -1)${NC}\n"
if ls "$TEST_DIR"/*_in_scope.txt 2>/dev/null | head -1 | xargs head -5 2>/dev/null; then
    echo
fi

echo -e "${YELLOW}Example: JSON Report (excerpt)${NC}"
echo -e "${CYAN}File: $(ls -t "$TEST_DIR"/*_report.json 2>/dev/null | head -1)${NC}\n"
if ls "$TEST_DIR"/*_report.json 2>/dev/null | head -1 | xargs head -20 2>/dev/null; then
    echo "..."
    echo
fi

# ============================================================================

echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  All Tests Complete!                                     ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}\n"

echo -e "Demo results saved to: ${CYAN}$DEMO_DIR/${NC}\n"

echo -e "${YELLOW}Next Steps:${NC}"
echo "  1. Review the output files in $DEMO_DIR/"
echo "  2. Try running against your authorized target"
echo "  3. Read QUICKSTART.md for junior team members"
echo "  4. Check CHEATSHEET.md for command reference"
echo "  5. Review README.md for full documentation"
echo

echo -e "${GREEN}Tool is ready for production use!${NC} 🎉\n"

# Optional: Ask if user wants to clean up demo results
echo -e "${YELLOW}Clean up demo results? [y/N]${NC} "
read -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf "$DEMO_DIR"
    echo -e "${GREEN}Demo results cleaned up${NC}"
else
    echo -e "${BLUE}Demo results kept in $DEMO_DIR/${NC}"
fi
