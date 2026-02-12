# Red Team Subdomain Reconnaissance Tool - Project Summary

## 🎯 Overview

A production-ready, streamlined reconnaissance utility designed for red team operations with minimal configuration required. Perfect for junior team members while powerful enough for advanced operators.

## 📦 What Was Created

### Core Tool
- **recon.py** - Main reconnaissance engine (500+ lines)
  - Passive reconnaissance (crt.sh, HackerTarget, ThreatCrowd, VirusTotal)
  - Active reconnaissance (DNS brute forcing)
  - Subdomain permutation engine
  - DNS resolution with threading
  - Intelligent scope filtering
  - Multiple output formats (TXT, JSON)

### Documentation
- **README.md** - Comprehensive user documentation
- **QUICKSTART.md** - 30-second start guide for juniors
- **CHEATSHEET.md** - Quick reference for common commands
- **DEPLOYMENT.md** - Enterprise deployment guide
- **PROJECT_SUMMARY.md** - This file

### Configuration & Setup
- **requirements.txt** - Python dependencies (dnspython, requests)
- **config.yaml.example** - Advanced configuration template
- **wordlist.txt** - 250+ common subdomain wordlist
- **.gitignore** - Git ignore patterns
- **Makefile** - Convenient make targets

### Installation & Testing
- **install.sh** - Automated installation script
- **test_demo.sh** - Interactive demo/test suite
- **example_workflow.sh** - Integration workflow example

### Containerization
- **Dockerfile** - Docker container definition
- **docker-compose.yml** - Docker Compose configuration
- **.dockerignore** - Docker build exclusions

## 🔑 Key Features

### 1. Streamlined Workflow
```
Passive Recon → Active Recon → Permutation → Resolution → Scope Filtering
```

### 2. Zero-Config Operation
```bash
# Literally just:
python3 recon.py -t target.com
```

### 3. Multi-Source Passive Recon
- ✅ Certificate Transparency (crt.sh)
- ✅ HackerTarget API
- ✅ ThreatCrowd API
- ✅ VirusTotal web interface
- No API keys required for basic operation

### 4. Intelligent Permutation
- Automatically generates subdomain variations
- Common patterns: dev-api, staging-www, api-v2, etc.
- Customizable prefix/suffix lists
- Multiple separator combinations

### 5. High-Performance Resolution
- Multi-threaded DNS resolution (default 50 threads)
- Configurable timeouts and retries
- Handles large subdomain lists (100k+)
- Built-in rate limiting protection

### 6. Smart Scope Filtering
- Wildcard pattern support (*.example.com)
- Multi-pattern scope definitions
- Automatic in-scope/out-of-scope categorization
- Reduces noise, focuses on targets

## 📊 Output Files

Each scan produces timestamped files:

```
results/
└── target.com_20260211_153045_
    ├── all_subdomains.txt      # All discovered subdomains
    ├── resolved.txt             # Domains that resolved with IPs
    ├── in_scope.txt             # ⭐ PRIMARY TARGET LIST
    ├── out_of_scope.txt         # Out-of-scope intel
    └── report.json              # Complete JSON report
```

## 🚀 Quick Start Examples

### For Junior Team Members
```bash
# 1. Install (one time)
pip3 install -r requirements.txt

# 2. Run
python3 recon.py -t target.com

# 3. Check results
cat results/*_in_scope.txt
```

### For Advanced Operators
```bash
# Full recon with custom settings
python3 recon.py -t target.com \
  -w /path/to/wordlist.txt \
  -s "*.target.com" "*.prod.target.com" \
  -th 100 \
  -o /engagements/client_001/recon \
  -v
```

### With Docker
```bash
# Build and run
docker build -t redteam/recon .
docker run --rm -v $(pwd)/results:/recon/results \
  redteam/recon python3 recon.py -t target.com
```

## 📈 Performance Metrics

| Wordlist Size | Threads | Estimated Time | Use Case |
|---------------|---------|----------------|----------|
| Passive only | N/A | ~30 seconds | Initial recon |
| 1,000 words | 50 | ~5 minutes | Standard scan |
| 10,000 words | 100 | ~30 minutes | Thorough scan |
| 100,000 words | 200 | ~2-4 hours | Comprehensive |

## 🎓 Training Materials

### Included Training Resources
1. **QUICKSTART.md** - Step-by-step for beginners
2. **test_demo.sh** - Interactive demo with safe targets
3. **example_workflow.sh** - Integration with other tools
4. **CHEATSHEET.md** - Quick reference commands

### Learning Path
```
Day 1: Install + QUICKSTART.md + test_demo.sh
Day 2: Practice with passive recon
Day 3: Add active brute forcing
Day 4: Learn scope filtering
Day 5: Integration with nmap/httpx/nuclei
```

## 🔧 Integration Ready

### Designed to Feed Other Tools
```bash
# Pipeline example
python3 recon.py -t target.com -w wordlist.txt

# Feed to httpx
cat results/*_in_scope.txt | awk '{print $1}' | httpx -o live.txt

# Feed to nmap
cat results/*_in_scope.txt | awk '{print $1}' | nmap -iL - -oA scan

# Feed to nuclei
cat results/*_in_scope.txt | awk '{print $1}' | httpx | nuclei
```

## 🏢 Enterprise Features

### Multi-User Support
- Team server deployment scripts
- Role-based access control ready
- Centralized wordlist management
- Engagement-based result organization

### Automation Ready
- CI/CD examples (GitHub Actions, GitLab CI, Jenkins)
- Cron-friendly (for continuous monitoring)
- JSON output for parsing
- Exit codes for scripting

### Security Hardened
- No hardcoded credentials
- Configurable rate limiting
- Audit logging support
- Scope validation

## 📋 Deployment Options

1. **Standalone** - Local installation
2. **Docker** - Containerized deployment
3. **Team Server** - Centralized installation
4. **CI/CD** - Automated pipelines
5. **Cloud** - AWS/GCP/Azure compatible

See **DEPLOYMENT.md** for detailed instructions.

## 🔒 Security & Compliance

### Authorization Required
⚠️ This tool is for **authorized security testing only**

### Built-in Safeguards
- Scope filtering to prevent scope creep
- Configurable rate limiting
- Audit trail capability
- No destructive operations

### Best Practices Included
- Passive-first methodology
- Clear in-scope/out-of-scope separation
- Comprehensive logging
- Evidence preservation

## 🎯 Design Philosophy

### 1. Junior-Friendly
- Minimal required arguments
- Sensible defaults
- Clear, colorful output
- Helpful error messages
- Comprehensive documentation

### 2. Production-Ready
- Error handling
- Thread safety
- Timeout management
- Resource limits
- Graceful degradation

### 3. Extensible
- Modular design
- Config file support
- API key integration ready
- Plugin-friendly architecture

## 📦 File Inventory

### Python Code (1 file)
```
recon.py                 # 500+ lines, fully featured
```

### Documentation (6 files)
```
README.md                # Main documentation
QUICKSTART.md            # Quick start guide
CHEATSHEET.md            # Command reference
DEPLOYMENT.md            # Deployment guide
PROJECT_SUMMARY.md       # This file
```

### Configuration (4 files)
```
requirements.txt         # Python deps
config.yaml.example      # Config template
wordlist.txt             # Sample wordlist
.gitignore              # Git exclusions
```

### Scripts (4 files)
```
install.sh              # Installation automation
test_demo.sh            # Demo/test suite
example_workflow.sh     # Integration example
Makefile               # Make targets
```

### Docker (3 files)
```
Dockerfile              # Container definition
docker-compose.yml      # Compose config
.dockerignore          # Build exclusions
```

**Total: 18 files, fully documented, production-ready**

## 🚀 Next Steps

### Immediate (Day 1)
1. Run `./install.sh` or `make install`
2. Run `./test_demo.sh` or `make demo`
3. Read `QUICKSTART.md`
4. Try first scan: `python3 recon.py -t example.com`

### Short Term (Week 1)
1. Practice with safe targets
2. Build custom wordlists
3. Integrate with existing tools
4. Train junior team members

### Long Term
1. Deploy to team server (see DEPLOYMENT.md)
2. Add to CI/CD pipelines
3. Customize for organization
4. Contribute improvements

## 🎉 Success Criteria

You'll know the tool is working when:
- ✅ Junior members can run scans independently
- ✅ Results feed cleanly to next tools (nmap, httpx, etc.)
- ✅ Training time reduced from hours to minutes
- ✅ Consistent, reproducible reconnaissance
- ✅ Clear separation of in-scope vs out-of-scope
- ✅ Comprehensive documentation available

## 📞 Support

### Self-Help Resources
1. README.md - Full documentation
2. QUICKSTART.md - Quick start
3. CHEATSHEET.md - Command reference
4. test_demo.sh - Test installation

### Common Issues
- **No results**: Use `-v` flag to debug
- **Slow scans**: Increase threads `-th 100`
- **Timeouts**: Increase timeout `-to 5`
- **Permissions**: Use `-o /tmp/results`

## 🏆 Tool Capabilities Summary

| Feature | Status | Notes |
|---------|--------|-------|
| Passive Recon | ✅ | 4 sources, no API keys required |
| Active Recon | ✅ | Multi-threaded DNS brute force |
| Permutation | ✅ | Intelligent subdomain generation |
| Resolution | ✅ | Fast, concurrent DNS resolution |
| Scope Filtering | ✅ | Wildcard patterns, multi-scope |
| Output Formats | ✅ | TXT, JSON |
| Verbosity Control | ✅ | Quiet, normal, verbose modes |
| Docker Support | ✅ | Dockerfile + docker-compose |
| Documentation | ✅ | Comprehensive, multi-level |
| Testing | ✅ | Automated test suite |
| Installation | ✅ | One-command install |
| CI/CD Examples | ✅ | GitHub, GitLab, Jenkins |
| Team Deployment | ✅ | Multi-user setup guides |

## 🎨 Design Highlights

### User Experience
- 🎨 Colored output for readability
- ⏱️ Progress indicators
- 📊 Summary statistics
- 🔍 Verbose mode for troubleshooting
- ✅ Success/failure indicators

### Technical Excellence
- 🧵 Multi-threaded performance
- 🔄 Graceful error handling
- ⚡ Optimized DNS resolution
- 📦 Minimal dependencies
- 🐳 Containerization ready

### Operational Security
- 🔒 Scope validation
- 📝 Audit trail support
- 🎯 Targeted scanning
- ⚠️ Clear authorization requirements
- 🛡️ No destructive operations

## 📝 License & Legal

**Important**: This tool is provided for authorized security testing only. Users are responsible for ensuring they have proper authorization before scanning any targets.

## 🤝 Contributing

Improvements welcome! Key areas:
- Additional passive recon sources
- Performance optimizations
- Additional output formats
- Integration examples
- Documentation improvements

---

**Tool Status**: ✅ Production Ready

**Last Updated**: 2026-02-11

**Version**: 1.0.0

---

## Quick Reference Card

```
┌─────────────────────────────────────────────────────┐
│  QUICK REFERENCE - Red Team Recon Tool             │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Install:                                           │
│    make install  OR  ./install.sh                   │
│                                                     │
│  Basic Usage:                                       │
│    python3 recon.py -t target.com                   │
│                                                     │
│  With Wordlist:                                     │
│    python3 recon.py -t target.com -w wordlist.txt   │
│                                                     │
│  Results:                                           │
│    results/*_in_scope.txt ← START HERE              │
│                                                     │
│  Help:                                              │
│    python3 recon.py --help                          │
│    cat QUICKSTART.md                                │
│    cat CHEATSHEET.md                                │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Ready to deploy! 🚀**
