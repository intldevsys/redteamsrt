#!/usr/bin/env python3
"""
Red Team Subdomain Reconnaissance Tool
Automated workflow: Passive → Active → Permute → Resolve → Scope Filtering
"""

import argparse
import asyncio
import concurrent.futures
import dns.resolver
import json
import re
import requests
import sys
import time
from collections import defaultdict
from pathlib import Path
from typing import Set, Dict, List, Tuple
from urllib.parse import urlparse
import itertools

class Colors:
    HEADER = '\033[95m'
    BLUE = '\033[94m'
    CYAN = '\033[96m'
    GREEN = '\033[92m'
    YELLOW = '\033[93m'
    RED = '\033[91m'
    END = '\033[0m'
    BOLD = '\033[1m'

class ReconEngine:
    def __init__(self, target: str, wordlist: str = None, threads: int = 50,
                 timeout: int = 3, scope_patterns: List[str] = None, verbose: bool = False):
        self.target = self._clean_domain(target)
        self.wordlist = wordlist
        self.threads = threads
        self.timeout = timeout
        self.verbose = verbose
        self.scope_patterns = scope_patterns or [f"*.{self.target}"]

        self.subdomains: Set[str] = set()
        self.resolved: Dict[str, List[str]] = {}
        self.in_scope: Set[str] = set()
        self.out_of_scope: Set[str] = set()

        # DNS resolver setup
        self.resolver = dns.resolver.Resolver()
        self.resolver.timeout = timeout
        self.resolver.lifetime = timeout

    def _clean_domain(self, domain: str) -> str:
        """Remove protocol and path from domain"""
        domain = domain.lower().strip()
        if '://' in domain:
            domain = urlparse(domain).netloc or urlparse(domain).path
        return domain.split('/')[0].split(':')[0]

    def log(self, message: str, level: str = "INFO"):
        """Logging with colors"""
        colors = {
            "INFO": Colors.BLUE,
            "SUCCESS": Colors.GREEN,
            "WARNING": Colors.YELLOW,
            "ERROR": Colors.RED,
            "HEADER": Colors.HEADER
        }
        color = colors.get(level, "")
        timestamp = time.strftime("%H:%M:%S")
        print(f"{color}[{timestamp}] [{level}]{Colors.END} {message}")

    def verbose_log(self, message: str):
        """Log only in verbose mode"""
        if self.verbose:
            self.log(message, "INFO")

    # ============= PASSIVE RECONNAISSANCE =============

    def passive_crtsh(self) -> Set[str]:
        """Query crt.sh certificate transparency logs"""
        self.log("Querying crt.sh (Certificate Transparency)...", "INFO")
        subdomains = set()
        try:
            url = f"https://crt.sh/?q=%.{self.target}&output=json"
            response = requests.get(url, timeout=30)
            if response.status_code == 200:
                data = response.json()
                for entry in data:
                    name = entry.get('name_value', '')
                    for subdomain in name.split('\n'):
                        subdomain = subdomain.strip().lower()
                        if subdomain.endswith(self.target) and '*' not in subdomain:
                            subdomains.add(subdomain)
                self.log(f"Found {len(subdomains)} subdomains from crt.sh", "SUCCESS")
        except Exception as e:
            self.log(f"crt.sh query failed: {e}", "WARNING")
        return subdomains

    def passive_hackertarget(self) -> Set[str]:
        """Query HackerTarget API"""
        self.log("Querying HackerTarget API...", "INFO")
        subdomains = set()
        try:
            url = f"https://api.hackertarget.com/hostsearch/?q={self.target}"
            response = requests.get(url, timeout=15)
            if response.status_code == 200 and "error" not in response.text.lower():
                for line in response.text.split('\n'):
                    if ',' in line:
                        subdomain = line.split(',')[0].strip().lower()
                        if subdomain.endswith(self.target):
                            subdomains.add(subdomain)
                self.log(f"Found {len(subdomains)} subdomains from HackerTarget", "SUCCESS")
        except Exception as e:
            self.log(f"HackerTarget query failed: {e}", "WARNING")
        return subdomains

    def passive_threatcrowd(self) -> Set[str]:
        """Query ThreatCrowd API"""
        self.log("Querying ThreatCrowd API...", "INFO")
        subdomains = set()
        try:
            url = f"https://www.threatcrowd.org/searchApi/v2/domain/report/?domain={self.target}"
            response = requests.get(url, timeout=15)
            if response.status_code == 200:
                data = response.json()
                for subdomain in data.get('subdomains', []):
                    subdomain = subdomain.strip().lower()
                    if subdomain.endswith(self.target):
                        subdomains.add(subdomain)
                self.log(f"Found {len(subdomains)} subdomains from ThreatCrowd", "SUCCESS")
        except Exception as e:
            self.log(f"ThreatCrowd query failed: {e}", "WARNING")
        return subdomains

    def passive_virust_total_web(self) -> Set[str]:
        """Scrape VirusTotal web interface (no API key required)"""
        self.log("Querying VirusTotal web interface...", "INFO")
        subdomains = set()
        try:
            url = f"https://www.virustotal.com/ui/domains/{self.target}/subdomains?limit=40"
            headers = {
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
            }
            response = requests.get(url, headers=headers, timeout=15)
            if response.status_code == 200:
                data = response.json()
                for item in data.get('data', []):
                    subdomain = item.get('id', '').strip().lower()
                    if subdomain.endswith(self.target):
                        subdomains.add(subdomain)
                self.log(f"Found {len(subdomains)} subdomains from VirusTotal", "SUCCESS")
        except Exception as e:
            self.log(f"VirusTotal query failed: {e}", "WARNING")
        return subdomains

    def run_passive_recon(self) -> Set[str]:
        """Execute all passive reconnaissance methods"""
        self.log("=" * 60, "HEADER")
        self.log("PHASE 1: PASSIVE RECONNAISSANCE", "HEADER")
        self.log("=" * 60, "HEADER")

        passive_sources = [
            self.passive_crtsh,
            self.passive_hackertarget,
            self.passive_threatcrowd,
            self.passive_virust_total_web,
        ]

        all_subdomains = set()
        for source in passive_sources:
            try:
                subdomains = source()
                all_subdomains.update(subdomains)
            except Exception as e:
                self.log(f"Error in {source.__name__}: {e}", "ERROR")

        self.subdomains.update(all_subdomains)
        self.log(f"Total unique subdomains from passive recon: {len(all_subdomains)}", "SUCCESS")
        return all_subdomains

    # ============= ACTIVE RECONNAISSANCE =============

    def active_bruteforce(self) -> Set[str]:
        """Brute force subdomains using wordlist"""
        if not self.wordlist:
            self.log("No wordlist provided, skipping brute force", "WARNING")
            return set()

        wordlist_path = Path(self.wordlist)
        if not wordlist_path.exists():
            self.log(f"Wordlist not found: {self.wordlist}", "ERROR")
            return set()

        self.log(f"Loading wordlist: {self.wordlist}", "INFO")
        with open(wordlist_path, 'r') as f:
            words = [line.strip().lower() for line in f if line.strip()]

        self.log(f"Brute forcing {len(words)} potential subdomains with {self.threads} threads...", "INFO")

        candidates = [f"{word}.{self.target}" for word in words]
        discovered = set()

        with concurrent.futures.ThreadPoolExecutor(max_workers=self.threads) as executor:
            future_to_domain = {executor.submit(self._dns_lookup, domain): domain
                              for domain in candidates}

            completed = 0
            for future in concurrent.futures.as_completed(future_to_domain):
                domain = future_to_domain[future]
                completed += 1
                if completed % 100 == 0:
                    self.verbose_log(f"Progress: {completed}/{len(candidates)}")

                try:
                    ips = future.result()
                    if ips:
                        discovered.add(domain)
                        self.verbose_log(f"Discovered: {domain} -> {', '.join(ips)}")
                except Exception:
                    pass

        self.log(f"Discovered {len(discovered)} subdomains via brute force", "SUCCESS")
        return discovered

    def run_active_recon(self) -> Set[str]:
        """Execute all active reconnaissance methods"""
        self.log("=" * 60, "HEADER")
        self.log("PHASE 2: ACTIVE RECONNAISSANCE", "HEADER")
        self.log("=" * 60, "HEADER")

        discovered = self.active_bruteforce()
        self.subdomains.update(discovered)
        return discovered

    # ============= PERMUTATION =============

    def generate_permutations(self) -> Set[str]:
        """Generate subdomain permutations from discovered domains"""
        self.log("=" * 60, "HEADER")
        self.log("PHASE 3: SUBDOMAIN PERMUTATION", "HEADER")
        self.log("=" * 60, "HEADER")

        if not self.subdomains:
            self.log("No subdomains to permute", "WARNING")
            return set()

        # Common permutation patterns
        prefixes = ['dev', 'staging', 'stage', 'test', 'uat', 'prod', 'www',
                   'api', 'admin', 'portal', 'app', 'secure', 'vpn', 'mail',
                   'beta', 'demo', 'new', 'old', 'v1', 'v2']

        suffixes = ['dev', 'staging', 'test', 'prod', 'api', 'new', 'old',
                   '1', '2', 'backup', 'bak']

        separators = ['-', '_', '']

        permutations = set()

        # Extract unique subdomains (first level only)
        base_subdomains = set()
        for subdomain in self.subdomains:
            parts = subdomain.replace(f'.{self.target}', '').split('.')
            if parts:
                base_subdomains.add(parts[0])

        self.log(f"Generating permutations from {len(base_subdomains)} base subdomains...", "INFO")

        for base in base_subdomains:
            # Add prefixes
            for prefix in prefixes:
                for sep in separators:
                    permutations.add(f"{prefix}{sep}{base}.{self.target}")

            # Add suffixes
            for suffix in suffixes:
                for sep in separators:
                    permutations.add(f"{base}{sep}{suffix}.{self.target}")

        # Remove already known subdomains
        new_permutations = permutations - self.subdomains

        self.log(f"Generated {len(new_permutations)} new permutations", "SUCCESS")
        return new_permutations

    # ============= RESOLUTION =============

    def _dns_lookup(self, domain: str) -> List[str]:
        """Resolve a single domain to IP addresses"""
        try:
            answers = self.resolver.resolve(domain, 'A')
            return [str(rdata) for rdata in answers]
        except (dns.resolver.NXDOMAIN, dns.resolver.NoAnswer, dns.resolver.NoNameservers):
            return []
        except dns.exception.Timeout:
            return []
        except Exception:
            return []

    def resolve_all_domains(self, domains: Set[str]) -> Dict[str, List[str]]:
        """Resolve all domains to IP addresses"""
        self.log("=" * 60, "HEADER")
        self.log("PHASE 4: DNS RESOLUTION", "HEADER")
        self.log("=" * 60, "HEADER")

        if not domains:
            self.log("No domains to resolve", "WARNING")
            return {}

        self.log(f"Resolving {len(domains)} domains with {self.threads} threads...", "INFO")

        resolved = {}

        with concurrent.futures.ThreadPoolExecutor(max_workers=self.threads) as executor:
            future_to_domain = {executor.submit(self._dns_lookup, domain): domain
                              for domain in domains}

            completed = 0
            for future in concurrent.futures.as_completed(future_to_domain):
                domain = future_to_domain[future]
                completed += 1

                if completed % 50 == 0:
                    self.verbose_log(f"Resolution progress: {completed}/{len(domains)}")

                try:
                    ips = future.result()
                    if ips:
                        resolved[domain] = ips
                        self.verbose_log(f"Resolved: {domain} -> {', '.join(ips)}")
                except Exception:
                    pass

        self.log(f"Successfully resolved {len(resolved)} domains", "SUCCESS")
        self.resolved = resolved
        return resolved

    # ============= SCOPE FILTERING =============

    def _match_scope_pattern(self, domain: str, pattern: str) -> bool:
        """Check if domain matches a scope pattern (supports wildcards)"""
        # Convert wildcard pattern to regex
        regex_pattern = pattern.replace('.', r'\.').replace('*', '.*')
        regex_pattern = f'^{regex_pattern}$'
        return bool(re.match(regex_pattern, domain))

    def filter_by_scope(self) -> Tuple[Set[str], Set[str]]:
        """Categorize domains as in-scope or out-of-scope"""
        self.log("=" * 60, "HEADER")
        self.log("PHASE 5: SCOPE FILTERING", "HEADER")
        self.log("=" * 60, "HEADER")

        self.log(f"Scope patterns: {', '.join(self.scope_patterns)}", "INFO")

        in_scope = set()
        out_of_scope = set()

        for domain in self.resolved.keys():
            is_in_scope = any(self._match_scope_pattern(domain, pattern)
                            for pattern in self.scope_patterns)

            if is_in_scope:
                in_scope.add(domain)
            else:
                out_of_scope.add(domain)

        self.in_scope = in_scope
        self.out_of_scope = out_of_scope

        self.log(f"In-scope domains: {len(in_scope)}", "SUCCESS")
        self.log(f"Out-of-scope domains: {len(out_of_scope)}", "WARNING")

        return in_scope, out_of_scope

    # ============= OUTPUT =============

    def save_results(self, output_dir: str = "results"):
        """Save results to organized files"""
        output_path = Path(output_dir)
        output_path.mkdir(exist_ok=True)

        timestamp = time.strftime("%Y%m%d_%H%M%S")
        base_name = f"{self.target}_{timestamp}"

        # All discovered subdomains
        all_file = output_path / f"{base_name}_all_subdomains.txt"
        with open(all_file, 'w') as f:
            for domain in sorted(self.subdomains):
                f.write(f"{domain}\n")

        # Resolved domains with IPs
        resolved_file = output_path / f"{base_name}_resolved.txt"
        with open(resolved_file, 'w') as f:
            for domain in sorted(self.resolved.keys()):
                ips = ', '.join(self.resolved[domain])
                f.write(f"{domain} -> {ips}\n")

        # In-scope domains
        in_scope_file = output_path / f"{base_name}_in_scope.txt"
        with open(in_scope_file, 'w') as f:
            for domain in sorted(self.in_scope):
                ips = ', '.join(self.resolved.get(domain, []))
                f.write(f"{domain} -> {ips}\n")

        # Out-of-scope domains
        out_scope_file = output_path / f"{base_name}_out_of_scope.txt"
        with open(out_scope_file, 'w') as f:
            for domain in sorted(self.out_of_scope):
                ips = ', '.join(self.resolved.get(domain, []))
                f.write(f"{domain} -> {ips}\n")

        # JSON report
        json_file = output_path / f"{base_name}_report.json"
        report = {
            'target': self.target,
            'timestamp': timestamp,
            'scope_patterns': self.scope_patterns,
            'statistics': {
                'total_discovered': len(self.subdomains),
                'total_resolved': len(self.resolved),
                'in_scope': len(self.in_scope),
                'out_of_scope': len(self.out_of_scope)
            },
            'in_scope_domains': {domain: self.resolved.get(domain, [])
                                for domain in sorted(self.in_scope)},
            'out_of_scope_domains': {domain: self.resolved.get(domain, [])
                                    for domain in sorted(self.out_of_scope)}
        }

        with open(json_file, 'w') as f:
            json.dump(report, f, indent=2)

        self.log("=" * 60, "HEADER")
        self.log("RESULTS SAVED", "HEADER")
        self.log("=" * 60, "HEADER")
        self.log(f"All subdomains: {all_file}", "SUCCESS")
        self.log(f"Resolved domains: {resolved_file}", "SUCCESS")
        self.log(f"In-scope domains: {in_scope_file}", "SUCCESS")
        self.log(f"Out-of-scope domains: {out_scope_file}", "SUCCESS")
        self.log(f"JSON report: {json_file}", "SUCCESS")

    def display_summary(self):
        """Display summary of results"""
        self.log("=" * 60, "HEADER")
        self.log("RECONNAISSANCE SUMMARY", "HEADER")
        self.log("=" * 60, "HEADER")

        print(f"\n{Colors.BOLD}Target:{Colors.END} {self.target}")
        print(f"{Colors.BOLD}Total Discovered:{Colors.END} {len(self.subdomains)} subdomains")
        print(f"{Colors.BOLD}Total Resolved:{Colors.END} {len(self.resolved)} domains")
        print(f"{Colors.GREEN}{Colors.BOLD}In-Scope:{Colors.END} {len(self.in_scope)} domains")
        print(f"{Colors.YELLOW}{Colors.BOLD}Out-of-Scope:{Colors.END} {len(self.out_of_scope)} domains\n")

        if self.in_scope:
            print(f"{Colors.GREEN}{Colors.BOLD}Top 10 In-Scope Targets:{Colors.END}")
            for i, domain in enumerate(sorted(self.in_scope)[:10], 1):
                ips = ', '.join(self.resolved.get(domain, []))
                print(f"  {i}. {domain} -> {ips}")

    def run_full_recon(self):
        """Execute complete reconnaissance workflow"""
        start_time = time.time()

        print(f"\n{Colors.CYAN}{Colors.BOLD}")
        print("╔═══════════════════════════════════════════════════════════╗")
        print("║         RED TEAM SUBDOMAIN RECONNAISSANCE TOOL            ║")
        print("╚═══════════════════════════════════════════════════════════╝")
        print(f"{Colors.END}\n")

        # Phase 1: Passive Recon
        self.run_passive_recon()

        # Phase 2: Active Recon
        self.run_active_recon()

        # Phase 3: Permutation
        permutations = self.generate_permutations()
        self.subdomains.update(permutations)

        # Phase 4: Resolve all discovered domains
        self.resolve_all_domains(self.subdomains)

        # Phase 5: Scope filtering
        self.filter_by_scope()

        # Save and display results
        self.save_results()
        self.display_summary()

        elapsed = time.time() - start_time
        self.log(f"Total execution time: {elapsed:.2f} seconds", "SUCCESS")


def main():
    parser = argparse.ArgumentParser(
        description="Red Team Subdomain Reconnaissance Tool - Automated Passive/Active/Permutation/Resolution/Scope workflow",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Basic usage (passive recon only)
  python3 recon.py -t example.com

  # With active brute force
  python3 recon.py -t example.com -w wordlist.txt

  # Custom scope patterns
  python3 recon.py -t example.com -s "*.example.com" "*.dev.example.com"

  # Verbose output with custom threads
  python3 recon.py -t example.com -w wordlist.txt -th 100 -v

  # Custom output directory
  python3 recon.py -t example.com -o /path/to/output
        """
    )

    parser.add_argument('-t', '--target', required=True,
                       help='Target domain (e.g., example.com)')
    parser.add_argument('-w', '--wordlist',
                       help='Wordlist for subdomain brute forcing')
    parser.add_argument('-s', '--scope', nargs='+',
                       help='Scope patterns (supports wildcards, e.g., *.example.com)')
    parser.add_argument('-th', '--threads', type=int, default=50,
                       help='Number of threads for DNS resolution (default: 50)')
    parser.add_argument('-to', '--timeout', type=int, default=3,
                       help='DNS timeout in seconds (default: 3)')
    parser.add_argument('-o', '--output', default='results',
                       help='Output directory (default: results)')
    parser.add_argument('-v', '--verbose', action='store_true',
                       help='Verbose output')

    args = parser.parse_args()

    # Initialize engine
    scope_patterns = args.scope or [f"*.{args.target}"]

    engine = ReconEngine(
        target=args.target,
        wordlist=args.wordlist,
        threads=args.threads,
        timeout=args.timeout,
        scope_patterns=scope_patterns,
        verbose=args.verbose
    )

    try:
        engine.run_full_recon()
    except KeyboardInterrupt:
        print(f"\n{Colors.YELLOW}[!] Interrupted by user{Colors.END}")
        sys.exit(0)
    except Exception as e:
        print(f"\n{Colors.RED}[!] Fatal error: {e}{Colors.END}")
        sys.exit(1)


if __name__ == "__main__":
    main()
