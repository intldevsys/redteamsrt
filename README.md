# Red Team Subdomain Reconnaissance Tool

A streamlined, automated reconnaissance utility designed for red team operations with minimal configuration required. Perfect for junior team members to execute comprehensive subdomain enumeration.

## Features

### 🔍 **5-Phase Automated Workflow**

1. **Passive Reconnaissance**
   - Certificate Transparency (crt.sh)
   - HackerTarget API
   - ThreatCrowd API
   - VirusTotal web scraping
   - No direct interaction with target

2. **Active Reconnaissance**
   - Multi-threaded DNS brute forcing
   - Custom wordlist support
   - Configurable thread count and timeouts

3. **Subdomain Permutation**
   - Intelligent subdomain variation generation
   - Common prefix/suffix patterns (dev, staging, api, admin, etc.)
   - Multiple separator combinations (-, _, none)

4. **DNS Resolution**
   - Concurrent resolution of all discovered domains
   - IP address extraction
   - Timeout and error handling

5. **Scope Filtering**
   - Automatic in-scope/out-of-scope categorization
   - Wildcard pattern support
   - Multi-pattern scope definitions

## Installation

```bash
# Clone or download the tool
cd recon

# Install dependencies
pip3 install -r requirements.txt
```

## Quick Start

### Basic Usage (Passive Only)
```bash
python3 recon.py -t example.com
```

### With Active Brute Force
```bash
python3 recon.py -t example.com -w wordlist.txt
```

### Custom Scope Patterns
```bash
python3 recon.py -t example.com -s "*.example.com" "*.staging.example.com"
```

### Full Featured
```bash
python3 recon.py -t example.com \
  -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt \
  -th 100 \
  -v \
  -o ./engagement_results
```

## Command Line Options

```
Required:
  -t, --target          Target domain (e.g., example.com)

Optional:
  -w, --wordlist        Wordlist for subdomain brute forcing
  -s, --scope           Scope patterns (supports wildcards)
  -th, --threads        Number of threads for DNS resolution (default: 50)
  -to, --timeout        DNS timeout in seconds (default: 3)
  -o, --output          Output directory (default: results)
  -v, --verbose         Verbose output
```

## Output Files

The tool generates organized output files with timestamps:

```
results/
├── example.com_20260211_153045_all_subdomains.txt     # All discovered subdomains
├── example.com_20260211_153045_resolved.txt           # Resolved domains with IPs
├── example.com_20260211_153045_in_scope.txt           # In-scope targets ✅
├── example.com_20260211_153045_out_of_scope.txt       # Out-of-scope domains
└── example.com_20260211_153045_report.json            # Complete JSON report
```

## Wordlists

Download popular wordlists:

```bash
# SecLists (recommended)
git clone https://github.com/danielmiessler/SecLists.git
# Use: SecLists/Discovery/DNS/subdomains-top1million-5000.txt

# Assetnote wordlists
wget https://wordlists-cdn.assetnote.io/data/manual/best-dns-wordlist.txt
```

Or create a minimal wordlist:
```bash
cat > wordlist.txt << EOF
www
mail
ftp
admin
dev
staging
test
api
app
portal
secure
vpn
beta
demo
EOF
```

## Usage Examples

### 1. Quick Scan (Junior Team Member)
```bash
# Minimal command - passive recon only
python3 recon.py -t targetcompany.com
```

### 2. Standard Engagement
```bash
# Full recon with small wordlist
python3 recon.py -t targetcompany.com -w wordlist.txt -v
```

### 3. Comprehensive Scan
```bash
# Large wordlist, high thread count
python3 recon.py -t targetcompany.com \
  -w /path/to/large-wordlist.txt \
  -th 200 \
  -v
```

### 4. Multi-Scope Engagement
```bash
# Multiple in-scope patterns
python3 recon.py -t targetcompany.com \
  -w wordlist.txt \
  -s "*.targetcompany.com" "*.targetcompany.net" "*.target-prod.com"
```

### 5. Custom Output Location
```bash
# Save to specific directory
python3 recon.py -t targetcompany.com \
  -w wordlist.txt \
  -o /engagements/client_001/recon
```

## Workflow Details

### Phase 1: Passive Reconnaissance
- Queries public APIs and certificate transparency logs
- No direct interaction with target infrastructure
- Safe for initial reconnaissance
- Typical discovery: 10-500 subdomains

### Phase 2: Active Reconnaissance
- Requires wordlist (-w flag)
- Direct DNS queries to target nameservers
- Detectable by monitoring systems
- Typical discovery: 5-200 additional subdomains

### Phase 3: Permutation
- Generates variations from discovered domains
- Patterns: dev-api, staging-www, api-v2, etc.
- Automatically removes duplicates
- Typical generation: 500-2000 candidates

### Phase 4: DNS Resolution
- Resolves all discovered and permuted domains
- Multi-threaded for speed
- Filters out non-existent domains
- Returns IP addresses for valid domains

### Phase 5: Scope Filtering
- Categorizes by scope patterns
- Wildcard support (*.example.com)
- Separates in-scope targets from noise
- Critical for focused testing

## Best Practices

### For Junior Team Members
1. **Start Simple**: Use basic command first: `python3 recon.py -t target.com`
2. **Add Wordlist**: Once comfortable, add: `-w wordlist.txt`
3. **Review Output**: Always check the `in_scope.txt` file for targets
4. **Save Evidence**: Keep all output files for documentation

### For Team Leads
1. **Define Scope**: Always specify `-s` patterns based on engagement scope
2. **Tune Threads**: Adjust `-th` based on network conditions (default 50 is safe)
3. **Verbose Mode**: Use `-v` for troubleshooting and training
4. **Automation**: Integrate into CI/CD pipelines for continuous reconnaissance

### Operational Security
- **Passive First**: Run passive recon before active to minimize footprint
- **Rate Limiting**: Start with low thread counts (-th 10-20) for stealth
- **Scope Verification**: Double-check scope patterns before execution
- **Permission**: Ensure proper authorization before running active recon

## Performance

### Typical Execution Times
- **Passive Only**: 10-30 seconds
- **With 1K Wordlist**: 2-5 minutes (50 threads)
- **With 10K Wordlist**: 10-20 minutes (50 threads)
- **With 100K Wordlist**: 60-90 minutes (100 threads)

### Optimization Tips
- Increase threads (-th) for faster scans on good networks
- Decrease timeout (-to) for faster scans (more false negatives)
- Use smaller, targeted wordlists for specific engagements
- Run passive recon first to seed wordlist

## Troubleshooting

### DNS Resolution Timeouts
```bash
# Increase timeout
python3 recon.py -t target.com -to 5
```

### Rate Limiting
```bash
# Decrease threads
python3 recon.py -t target.com -th 10
```

### No Results
```bash
# Enable verbose mode to see what's happening
python3 recon.py -t target.com -v
```

### Permission Errors
```bash
# Ensure output directory is writable
python3 recon.py -t target.com -o /tmp/results
```

## Integration

### Example: Post-Processing Script
```bash
#!/bin/bash
# Run recon and feed to other tools

python3 recon.py -t $1 -w wordlist.txt

# Feed to nmap
cat results/*_in_scope.txt | awk '{print $1}' | nmap -iL - -oA scan_results

# Feed to httpx
cat results/*_in_scope.txt | awk '{print $1}' | httpx -o live_hosts.txt
```

### Example: Cron Job for Continuous Monitoring
```bash
# Daily recon for monitoring new subdomains
0 2 * * * /usr/bin/python3 /opt/recon/recon.py -t target.com -o /var/recon/daily
```

## Security Considerations

⚠️ **Authorization Required**: Only use this tool against targets you have explicit permission to test

⚠️ **Active Reconnaissance**: Active scanning (-w flag) generates traffic that may be detected

⚠️ **API Rate Limits**: Passive sources may rate-limit aggressive usage

⚠️ **DNS Logs**: DNS queries are logged by target nameservers

## Training Mode

For training junior team members:

```bash
# Step 1: Explain passive recon (safe, no target interaction)
python3 recon.py -t example.com -v

# Step 2: Show active recon (creates logs)
python3 recon.py -t example.com -w small_wordlist.txt -v

# Step 3: Explain scope filtering
python3 recon.py -t example.com -s "*.example.com" "*.dev.example.com" -v

# Step 4: Full workflow
python3 recon.py -t example.com -w full_wordlist.txt -th 100 -v
```

## License

This tool is provided for authorized security testing only. Users are responsible for ensuring they have proper authorization before scanning any targets.

## Credits

- Passive data sources: crt.sh, HackerTarget, ThreatCrowd, VirusTotal
- DNS resolution: dnspython library
- Concept: Industry-standard subdomain enumeration methodology

## Support

For issues, questions, or feature requests, contact your red team lead.

---

**Remember**: With great tools come great responsibility. Always obtain proper authorization before conducting reconnaissance activities.
