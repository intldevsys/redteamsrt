#!/bin/bash
# Example workflow integrating recon tool with other common security tools
# This demonstrates how to chain tools together for a complete engagement

set -e

# Configuration
TARGET="$1"
WORDLIST="${2:-wordlist.txt}"
OUTPUT_DIR="engagement_$(date +%Y%m%d_%H%M%S)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check if target provided
if [ -z "$TARGET" ]; then
    echo "Usage: $0 <target> [wordlist]"
    echo "Example: $0 example.com wordlist.txt"
    exit 1
fi

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        Automated Red Team Reconnaissance Workflow        ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo
echo -e "${GREEN}Target:${NC} $TARGET"
echo -e "${GREEN}Wordlist:${NC} $WORDLIST"
echo -e "${GREEN}Output Directory:${NC} $OUTPUT_DIR"
echo

# Create output directory
mkdir -p "$OUTPUT_DIR"

# ============================================================================
# PHASE 1: Subdomain Enumeration
# ============================================================================
echo -e "\n${YELLOW}[Phase 1/5]${NC} Subdomain Enumeration"
echo -e "${YELLOW}────────────────────────────────────────────────────${NC}"

python3 recon.py -t "$TARGET" -w "$WORDLIST" -o "$OUTPUT_DIR/recon" -v

# Get the latest in-scope file
IN_SCOPE_FILE=$(ls -t "$OUTPUT_DIR/recon/"*_in_scope.txt | head -1)

if [ ! -f "$IN_SCOPE_FILE" ]; then
    echo -e "${RED}[✗] No in-scope targets found!${NC}"
    exit 1
fi

# Extract just the domains (remove IP addresses)
cat "$IN_SCOPE_FILE" | awk '{print $1}' > "$OUTPUT_DIR/targets.txt"
TOTAL_TARGETS=$(wc -l < "$OUTPUT_DIR/targets.txt")

echo -e "${GREEN}[✓] Found $TOTAL_TARGETS in-scope targets${NC}"

# ============================================================================
# PHASE 2: HTTP/HTTPS Service Discovery (if httpx is installed)
# ============================================================================
echo -e "\n${YELLOW}[Phase 2/5]${NC} HTTP/HTTPS Service Discovery"
echo -e "${YELLOW}────────────────────────────────────────────────────${NC}"

if command -v httpx &>/dev/null; then
    cat "$OUTPUT_DIR/targets.txt" | httpx \
        -silent \
        -status-code \
        -tech-detect \
        -title \
        -o "$OUTPUT_DIR/http_services.txt"

    HTTP_COUNT=$(wc -l < "$OUTPUT_DIR/http_services.txt")
    echo -e "${GREEN}[✓] Found $HTTP_COUNT live HTTP/HTTPS services${NC}"
else
    echo -e "${YELLOW}[!] httpx not installed, skipping...${NC}"
    echo -e "${YELLOW}    Install: go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest${NC}"
fi

# ============================================================================
# PHASE 3: Port Scanning (if nmap is installed)
# ============================================================================
echo -e "\n${YELLOW}[Phase 3/5]${NC} Port Scanning (Top 1000 Ports)"
echo -e "${YELLOW}────────────────────────────────────────────────────${NC}"

if command -v nmap &>/dev/null; then
    nmap -iL "$OUTPUT_DIR/targets.txt" \
        -Pn \
        --top-ports 1000 \
        -oA "$OUTPUT_DIR/nmap_scan" \
        --open

    echo -e "${GREEN}[✓] Port scan complete${NC}"
    echo -e "    Results: $OUTPUT_DIR/nmap_scan.{nmap,xml,gnmap}"
else
    echo -e "${YELLOW}[!] nmap not installed, skipping...${NC}"
fi

# ============================================================================
# PHASE 4: Screenshot Capture (if aquatone or eyewitness is installed)
# ============================================================================
echo -e "\n${YELLOW}[Phase 4/5]${NC} Web Service Screenshot Capture"
echo -e "${YELLOW}────────────────────────────────────────────────────${NC}"

if [ -f "$OUTPUT_DIR/http_services.txt" ]; then
    if command -v aquatone &>/dev/null; then
        cat "$OUTPUT_DIR/http_services.txt" | aquatone \
            -out "$OUTPUT_DIR/screenshots"
        echo -e "${GREEN}[✓] Screenshots captured${NC}"
    elif command -v eyewitness &>/dev/null; then
        eyewitness \
            -f "$OUTPUT_DIR/http_services.txt" \
            -d "$OUTPUT_DIR/screenshots" \
            --web
        echo -e "${GREEN}[✓] Screenshots captured${NC}"
    else
        echo -e "${YELLOW}[!] aquatone/eyewitness not installed, skipping...${NC}"
    fi
else
    echo -e "${YELLOW}[!] No HTTP services file, skipping screenshots${NC}"
fi

# ============================================================================
# PHASE 5: Vulnerability Scanning (if nuclei is installed)
# ============================================================================
echo -e "\n${YELLOW}[Phase 5/5]${NC} Vulnerability Scanning"
echo -e "${YELLOW}────────────────────────────────────────────────────${NC}"

if command -v nuclei &>/dev/null; then
    if [ -f "$OUTPUT_DIR/http_services.txt" ]; then
        cat "$OUTPUT_DIR/http_services.txt" | nuclei \
            -silent \
            -severity critical,high,medium \
            -o "$OUTPUT_DIR/vulnerabilities.txt"

        VULN_COUNT=$(wc -l < "$OUTPUT_DIR/vulnerabilities.txt" 2>/dev/null || echo "0")
        if [ "$VULN_COUNT" -gt 0 ]; then
            echo -e "${RED}[!] Found $VULN_COUNT potential vulnerabilities${NC}"
        else
            echo -e "${GREEN}[✓] No critical vulnerabilities found${NC}"
        fi
    fi
else
    echo -e "${YELLOW}[!] nuclei not installed, skipping...${NC}"
    echo -e "${YELLOW}    Install: go install -v github.com/projectdiscovery/nuclei/v2/cmd/nuclei@latest${NC}"
fi

# ============================================================================
# Generate Summary Report
# ============================================================================
echo -e "\n${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                  Reconnaissance Summary                   ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"

SUMMARY_FILE="$OUTPUT_DIR/SUMMARY.txt"

cat > "$SUMMARY_FILE" << EOF
Red Team Reconnaissance Summary
================================
Target: $TARGET
Date: $(date)
Output Directory: $OUTPUT_DIR

Results:
--------
Total Subdomains Discovered: $(wc -l < "$OUTPUT_DIR/targets.txt")
Live HTTP/HTTPS Services: $(wc -l < "$OUTPUT_DIR/http_services.txt" 2>/dev/null || echo "N/A")
Open Ports Found: $(grep -c "open" "$OUTPUT_DIR/nmap_scan.nmap" 2>/dev/null || echo "N/A")
Potential Vulnerabilities: $(wc -l < "$OUTPUT_DIR/vulnerabilities.txt" 2>/dev/null || echo "N/A")

Files Generated:
----------------
$(ls -lh "$OUTPUT_DIR" | tail -n +2)

Next Steps:
-----------
1. Review in-scope targets: $IN_SCOPE_FILE
2. Check live HTTP services: $OUTPUT_DIR/http_services.txt
3. Analyze port scan results: $OUTPUT_DIR/nmap_scan.nmap
4. Review screenshots: $OUTPUT_DIR/screenshots/
5. Investigate vulnerabilities: $OUTPUT_DIR/vulnerabilities.txt

EOF

cat "$SUMMARY_FILE"

echo -e "\n${GREEN}[✓] Reconnaissance workflow complete!${NC}"
echo -e "${GREEN}[✓] All results saved to: $OUTPUT_DIR${NC}"
echo -e "${GREEN}[✓] Summary report: $SUMMARY_FILE${NC}"
echo

# Optional: Open summary in editor
if command -v less &>/dev/null; then
    echo -e "${YELLOW}Press any key to view detailed summary...${NC}"
    read -n 1 -s
    less "$SUMMARY_FILE"
fi
