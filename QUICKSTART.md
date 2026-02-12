# Quick Start Guide for Junior Red Team Members

## 🚀 30-Second Start

```bash
# Install dependencies (one time)
pip3 install -r requirements.txt

# Run your first scan
python3 recon.py -t example.com
```

That's it! The tool will automatically:
1. ✅ Find subdomains from public sources (passive)
2. ✅ Resolve them to IP addresses
3. ✅ Filter in-scope vs out-of-scope
4. ✅ Save results to the `results/` folder

## 📁 Finding Your Results

After running, check the `results/` folder for files like:
```
example.com_20260211_153045_in_scope.txt      ← START HERE! These are your targets
example.com_20260211_153045_all_subdomains.txt
example.com_20260211_153045_resolved.txt
example.com_20260211_153045_report.json
```

## 📈 Level Up: Add Active Scanning

Once comfortable with passive mode, add a wordlist for brute forcing:

```bash
python3 recon.py -t example.com -w wordlist.txt
```

This will find even more subdomains!

## 🎯 Common Commands

### Passive Only (Safest, No Target Interaction)
```bash
python3 recon.py -t targetcompany.com
```

### With Brute Force (More Results)
```bash
python3 recon.py -t targetcompany.com -w wordlist.txt
```

### See What's Happening (Verbose)
```bash
python3 recon.py -t targetcompany.com -w wordlist.txt -v
```

### Faster Scanning (More Threads)
```bash
python3 recon.py -t targetcompany.com -w wordlist.txt -th 100
```

### Custom Scope (Multi-Domain Engagement)
```bash
python3 recon.py -t targetcompany.com -s "*.targetcompany.com" "*.targetcompany.net"
```

## 🔧 Troubleshooting

### "Command not found: python3"
Try `python` instead of `python3`

### "Module not found: dns"
Run: `pip3 install -r requirements.txt`

### "Permission denied on results folder"
Run: `python3 recon.py -t example.com -o /tmp/results`

### Scan is slow
Add more threads: `python3 recon.py -t example.com -th 100`

## 📊 Understanding the Output

### in_scope.txt
**This is your priority target list!** These domains:
- Match the engagement scope
- Have been verified to exist (resolved)
- Are ready for further testing

Example:
```
admin.example.com -> 192.168.1.100
dev.example.com -> 10.0.0.50
api.example.com -> 203.0.113.10
```

### all_subdomains.txt
Every subdomain discovered (before DNS resolution)

### resolved.txt
Subdomains that actually exist with their IP addresses

### report.json
Full details in JSON format (for automation/scripting)

## ⏱️ How Long Will It Take?

- **Passive only**: ~30 seconds
- **With small wordlist (250 words)**: ~2 minutes
- **With medium wordlist (1000 words)**: ~5 minutes
- **With large wordlist (10,000+ words)**: ~30-60 minutes

## 🎓 Training Exercises

### Exercise 1: Basic Passive Recon
```bash
python3 recon.py -t example.com -v
```
**Goal**: Understand what passive recon finds

### Exercise 2: Add Active Scanning
```bash
python3 recon.py -t example.com -w wordlist.txt -v
```
**Goal**: See the difference active scanning makes

### Exercise 3: Scope Filtering
```bash
python3 recon.py -t example.com -s "*.example.com"
```
**Goal**: Learn how scope filtering works

### Exercise 4: Performance Tuning
```bash
# Slow (safe)
python3 recon.py -t example.com -w wordlist.txt -th 10

# Fast (default)
python3 recon.py -t example.com -w wordlist.txt -th 50

# Very fast (may trigger rate limits)
python3 recon.py -t example.com -w wordlist.txt -th 200
```
**Goal**: Understand thread count impact

## ⚠️ Important Reminders

### Before You Scan
1. ✅ **Get Authorization**: Only scan targets you have permission to test
2. ✅ **Verify Scope**: Double-check the engagement scope
3. ✅ **Read the SOW**: Understand what's in-scope and out-of-scope

### During the Scan
1. 🔍 **Monitor Progress**: Use `-v` flag to see what's happening
2. 📊 **Check Results**: Look at output files as they're generated
3. 🛑 **Stop if Needed**: Press Ctrl+C to safely stop the scan

### After the Scan
1. 📁 **Save Results**: Keep all output files for documentation
2. 🎯 **Prioritize**: Start with the `in_scope.txt` file
3. 📝 **Document**: Note any interesting findings

## 🔄 Typical Workflow

```
1. Get engagement scope from lead
   ↓
2. Run passive recon first
   python3 recon.py -t target.com -v
   ↓
3. Review results, verify scope
   ↓
4. Run active recon if authorized
   python3 recon.py -t target.com -w wordlist.txt -v
   ↓
5. Feed in_scope.txt to next tools (nmap, httpx, etc.)
   ↓
6. Document and share findings
```

## 📞 Getting Help

1. **Read the README.md**: Full documentation
2. **Use verbose mode**: `-v` flag shows what's happening
3. **Ask your team lead**: They're there to help!
4. **Check the examples**: README has many example commands

## 🎯 Success Criteria

You'll know you're successful when you can:
- [ ] Run a basic passive scan independently
- [ ] Understand the output files
- [ ] Add active brute forcing with a wordlist
- [ ] Explain the difference between in-scope and out-of-scope
- [ ] Adjust thread count based on network conditions
- [ ] Feed results to the next testing phase

## Next Steps

Once you're comfortable with this tool:
1. Learn to use `nmap` for port scanning
2. Use `httpx` to find live web services
3. Try `nuclei` for vulnerability scanning
4. Integrate into automation workflows

---

**Remember**: This tool is step 1 of reconnaissance. The real work starts after you have your subdomain list!

Good luck! 🎉
