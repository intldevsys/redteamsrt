# Recon Tool Cheat Sheet

## 🚀 Quick Commands

### Basic Scans
```bash
# Passive only (safest)
python3 recon.py -t target.com

# With brute force
python3 recon.py -t target.com -w wordlist.txt

# Verbose mode
python3 recon.py -t target.com -v

# Custom output directory
python3 recon.py -t target.com -o /path/to/output
```

### Performance Tuning
```bash
# Slow (stealthy, 10 threads)
python3 recon.py -t target.com -w wordlist.txt -th 10

# Default (50 threads)
python3 recon.py -t target.com -w wordlist.txt -th 50

# Fast (100 threads)
python3 recon.py -t target.com -w wordlist.txt -th 100

# Very fast (200 threads, may trigger rate limits)
python3 recon.py -t target.com -w wordlist.txt -th 200
```

### Scope Management
```bash
# Single scope pattern
python3 recon.py -t target.com -s "*.target.com"

# Multiple scope patterns
python3 recon.py -t target.com -s "*.target.com" "*.dev.target.com" "*.prod.target.com"

# Broad scope
python3 recon.py -t target.com -s "*"
```

### Timeout Adjustments
```bash
# Faster (more false negatives)
python3 recon.py -t target.com -to 1

# Default
python3 recon.py -t target.com -to 3

# Slower (more accurate)
python3 recon.py -t target.com -to 10
```

## 📁 Output Files Quick Reference

| File | Contains | Use For |
|------|----------|---------|
| `*_in_scope.txt` | ✅ In-scope targets with IPs | **Start here!** Your priority list |
| `*_out_of_scope.txt` | ⚠️ Out-of-scope domains | Context/intelligence gathering |
| `*_all_subdomains.txt` | All discovered subdomains | Raw discovery results |
| `*_resolved.txt` | Resolved domains with IPs | All live targets |
| `*_report.json` | Complete JSON report | Automation/parsing |

## 🔧 Common Workflows

### Workflow 1: Quick Assessment
```bash
# Step 1: Passive recon
python3 recon.py -t target.com -v

# Step 2: Review results
cat results/*_in_scope.txt
```

### Workflow 2: Standard Engagement
```bash
# Step 1: Full recon
python3 recon.py -t target.com -w wordlist.txt -v

# Step 2: Extract live hosts
cat results/*_in_scope.txt | awk '{print $1}' > live_targets.txt

# Step 3: Feed to next tool (example: httpx)
cat live_targets.txt | httpx -o live_web.txt
```

### Workflow 3: Multi-Domain Engagement
```bash
# Scan multiple related domains
for domain in target.com target.net target-prod.com; do
    python3 recon.py -t $domain -w wordlist.txt -o results_$domain
done

# Combine all in-scope targets
cat results_*/*_in_scope.txt > all_targets.txt
```

### Workflow 4: Continuous Monitoring
```bash
# Daily scan (add to cron)
python3 recon.py -t target.com -o /var/recon/$(date +%Y%m%d)

# Compare with previous day
diff /var/recon/$(date -d yesterday +%Y%m%d)/*_in_scope.txt \
     /var/recon/$(date +%Y%m%d)/*_in_scope.txt
```

## 🛠️ Integration Examples

### With Nmap
```bash
python3 recon.py -t target.com -w wordlist.txt
cat results/*_in_scope.txt | awk '{print $1}' | nmap -iL - -oA nmap_results
```

### With Httpx
```bash
python3 recon.py -t target.com -w wordlist.txt
cat results/*_in_scope.txt | awk '{print $1}' | httpx -silent > live_http.txt
```

### With Nuclei
```bash
python3 recon.py -t target.com -w wordlist.txt
cat results/*_in_scope.txt | awk '{print $1}' | httpx -silent | nuclei -severity high,critical
```

### With Masscan
```bash
python3 recon.py -t target.com -w wordlist.txt
cat results/*_in_scope.txt | awk '{print $3}' | sort -u | masscan -p1-65535 --rate 1000 -oL masscan.txt
```

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| No results | Try `-v` flag to debug |
| Slow scanning | Increase threads: `-th 100` |
| Timeouts | Increase timeout: `-to 5` |
| Rate limited | Decrease threads: `-th 10` |
| Permission denied | Use different output: `-o /tmp/results` |
| Module not found | Run: `pip3 install -r requirements.txt` |

## 📊 Performance Guide

| Wordlist Size | Threads | Est. Time | Use Case |
|---------------|---------|-----------|----------|
| Passive only | N/A | 30s | Initial recon |
| 100 words | 50 | 1min | Quick test |
| 1,000 words | 50 | 5min | Standard scan |
| 10,000 words | 100 | 30min | Thorough scan |
| 100,000 words | 200 | 2-4hr | Comprehensive |

## 🎯 Scope Patterns

| Pattern | Matches | Example |
|---------|---------|---------|
| `*.target.com` | All subdomains | dev.target.com ✅ |
| `*.dev.target.com` | Dev subdomain only | api.dev.target.com ✅ |
| `target.com` | Exact match only | target.com ✅, www.target.com ❌ |
| `*target*` | Contains "target" | mytarget.com ✅, target-prod.net ✅ |

## 🔐 Stealth Levels

### High Stealth (Slow, Hard to Detect)
```bash
python3 recon.py -t target.com -th 5 -to 10
```

### Medium Stealth (Balanced)
```bash
python3 recon.py -t target.com -th 25 -to 5
```

### Low Stealth (Fast, Easily Detected)
```bash
python3 recon.py -t target.com -th 200 -to 1
```

## 📝 One-Liners

```bash
# Count total discoveries
cat results/*_all_subdomains.txt | wc -l

# Extract all IPs
grep -oE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' results/*_resolved.txt | sort -u

# Find targets with multiple IPs (load balancers)
grep -c ' -> .*,.*' results/*_resolved.txt

# Create target list for other tools
cat results/*_in_scope.txt | awk '{print $1}' > targets.txt

# Find web services (common ports in scope)
cat results/*_in_scope.txt | grep -E ':(80|443|8080|8443)'

# Export to CSV
cat results/*_in_scope.txt | awk '{print $1","$3}' > targets.csv
```

## 🐳 Docker Commands

```bash
# Build image
docker build -t redteam/recon .

# Run scan
docker run --rm -v $(pwd)/results:/recon/results redteam/recon \
    python3 recon.py -t target.com

# Interactive mode
docker run -it --rm -v $(pwd)/results:/recon/results redteam/recon /bin/bash

# Docker Compose
docker-compose run recon python3 recon.py -t target.com -w wordlist.txt
```

## 📚 Wordlist Recommendations

| Size | File | Use Case |
|------|------|----------|
| Small | subdomains-top100.txt | Quick test |
| Medium | subdomains-top1000.txt | Standard engagement |
| Large | subdomains-top10000.txt | Thorough scan |
| XL | dns-Jhaddix.txt | Comprehensive |

Download:
```bash
# SecLists
git clone https://github.com/danielmiessler/SecLists.git
# Location: SecLists/Discovery/DNS/

# Assetnote
wget https://wordlists-cdn.assetnote.io/data/manual/best-dns-wordlist.txt
```

## ⚡ Pro Tips

1. **Always start with passive** recon to avoid detection
2. **Use -v flag** when learning or troubleshooting
3. **Save scope patterns** for recurring targets
4. **Combine with other tools** for best results
5. **Monitor continuously** for new subdomains
6. **Document everything** - save all output files
7. **Respect rate limits** - start slow, increase gradually
8. **Verify scope** before scanning
9. **Use automation** for efficiency
10. **Review out-of-scope** domains for context

## 📞 Quick Help

```bash
# Show all options
python3 recon.py --help

# Version info
python3 recon.py --version  # (if implemented)

# Test installation
python3 recon.py -t example.com -v
```

---

**Remember**: This cheat sheet is for authorized testing only! 🎯
