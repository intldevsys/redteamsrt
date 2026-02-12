# Deployment Guide

This guide covers deploying the Red Team Recon Tool in various environments.

## Table of Contents
1. [Standalone Deployment](#standalone-deployment)
2. [Docker Deployment](#docker-deployment)
3. [Team Server Deployment](#team-server-deployment)
4. [CI/CD Integration](#cicd-integration)
5. [Security Considerations](#security-considerations)

---

## Standalone Deployment

### Local Machine Setup

#### Linux/macOS
```bash
# Clone or download the tool
cd /opt
git clone <repository-url> recon
cd recon

# Run installation script
./install.sh

# Or manual installation
pip3 install -r requirements.txt
chmod +x recon.py

# Test installation
python3 recon.py --help
```

#### Windows (WSL/Git Bash)
```bash
# Same as Linux, but ensure Python 3.7+ is installed
python --version  # Should be 3.7+

# Install dependencies
pip install -r requirements.txt

# Run tool
python recon.py -t example.com
```

### Quick Verification
```bash
# Run demo to verify everything works
./test_demo.sh

# Or run a quick passive scan
python3 recon.py -t example.com -v
```

---

## Docker Deployment

### Build and Run

#### Build Image
```bash
# Build the Docker image
docker build -t redteam/recon:latest .

# Verify build
docker images | grep recon
```

#### Run Container
```bash
# Basic run
docker run --rm redteam/recon python3 recon.py -t example.com

# With volume mounting for results
docker run --rm \
  -v $(pwd)/results:/recon/results \
  redteam/recon \
  python3 recon.py -t example.com

# With custom wordlist
docker run --rm \
  -v $(pwd)/results:/recon/results \
  -v $(pwd)/custom-wordlist.txt:/recon/custom.txt:ro \
  redteam/recon \
  python3 recon.py -t example.com -w custom.txt

# Interactive mode
docker run -it --rm \
  -v $(pwd)/results:/recon/results \
  redteam/recon \
  /bin/bash
```

#### Docker Compose
```bash
# Run with docker-compose
docker-compose run recon python3 recon.py -t example.com

# Build and run
docker-compose up --build

# With custom command
docker-compose run recon python3 recon.py -t example.com -w wordlist.txt -v
```

### Docker Hub Deployment
```bash
# Tag for registry
docker tag redteam/recon:latest your-registry/recon:latest

# Push to registry
docker push your-registry/recon:latest

# Pull and run from registry
docker pull your-registry/recon:latest
docker run --rm your-registry/recon:latest python3 recon.py -t example.com
```

---

## Team Server Deployment

### Centralized Red Team Server

#### Directory Structure
```
/opt/redteam/
├── recon/
│   ├── recon.py
│   ├── wordlist.txt
│   ├── requirements.txt
│   └── ...
├── wordlists/
│   ├── small.txt
│   ├── medium.txt
│   └── large.txt
└── engagements/
    ├── client1/
    ├── client2/
    └── ...
```

#### Setup Script
```bash
#!/bin/bash
# deploy_server.sh

# Create directory structure
sudo mkdir -p /opt/redteam/{recon,wordlists,engagements}
sudo chown -R redteam:redteam /opt/redteam

# Copy tool
cp -r . /opt/redteam/recon/
cd /opt/redteam/recon

# Install dependencies (system-wide or venv)
python3 -m venv /opt/redteam/venv
source /opt/redteam/venv/bin/activate
pip install -r requirements.txt

# Download wordlists
cd /opt/redteam/wordlists
git clone https://github.com/danielmiessler/SecLists.git

# Create wrapper script
cat > /usr/local/bin/redteam-recon << 'EOF'
#!/bin/bash
source /opt/redteam/venv/bin/activate
python3 /opt/redteam/recon/recon.py "$@"
EOF

chmod +x /usr/local/bin/redteam-recon

echo "Deployment complete! Use: redteam-recon -t example.com"
```

#### Multi-User Setup
```bash
# Create redteam group
sudo groupadd redteam

# Add users to group
sudo usermod -aG redteam alice
sudo usermod -aG redteam bob

# Set permissions
sudo chown -R root:redteam /opt/redteam
sudo chmod -R 775 /opt/redteam/engagements
sudo chmod -R 755 /opt/redteam/recon
```

### Wrapper Script for Team Members
```bash
#!/bin/bash
# /usr/local/bin/easy-recon
# Simplified interface for junior team members

ENGAGEMENT=${1:?Error: Specify engagement name}
TARGET=${2:?Error: Specify target domain}

ENGAGEMENT_DIR="/opt/redteam/engagements/$ENGAGEMENT"
mkdir -p "$ENGAGEMENT_DIR"

echo "Starting recon for $TARGET"
echo "Results will be saved to: $ENGAGEMENT_DIR"

/usr/local/bin/redteam-recon \
    -t "$TARGET" \
    -w /opt/redteam/wordlists/SecLists/Discovery/DNS/subdomains-top1million-5000.txt \
    -o "$ENGAGEMENT_DIR/recon" \
    -v

echo "Recon complete! Results in: $ENGAGEMENT_DIR/recon/"
```

---

## CI/CD Integration

### GitHub Actions

Create `.github/workflows/recon.yml`:
```yaml
name: Daily Subdomain Recon

on:
  schedule:
    - cron: '0 2 * * *'  # Daily at 2 AM
  workflow_dispatch:      # Manual trigger

jobs:
  recon:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout repository
        uses: actions/checkout@v3

      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.11'

      - name: Install dependencies
        run: |
          pip install -r requirements.txt

      - name: Run reconnaissance
        run: |
          python3 recon.py \
            -t ${{ secrets.TARGET_DOMAIN }} \
            -w wordlist.txt \
            -o results

      - name: Upload results
        uses: actions/upload-artifact@v3
        with:
          name: recon-results
          path: results/

      - name: Notify Slack
        if: always()
        uses: slackapi/slack-github-action@v1
        with:
          webhook-url: ${{ secrets.SLACK_WEBHOOK }}
          payload: |
            {
              "text": "Recon completed for ${{ secrets.TARGET_DOMAIN }}"
            }
```

### GitLab CI

Create `.gitlab-ci.yml`:
```yaml
stages:
  - recon

recon_job:
  stage: recon
  image: python:3.11-slim
  before_script:
    - pip install -r requirements.txt
  script:
    - python3 recon.py -t $TARGET_DOMAIN -w wordlist.txt -o results
  artifacts:
    paths:
      - results/
    expire_in: 30 days
  only:
    - schedules
```

### Jenkins Pipeline

Create `Jenkinsfile`:
```groovy
pipeline {
    agent any

    parameters {
        string(name: 'TARGET', defaultValue: 'example.com', description: 'Target domain')
        choice(name: 'WORDLIST', choices: ['small', 'medium', 'large'], description: 'Wordlist size')
    }

    stages {
        stage('Setup') {
            steps {
                sh 'pip3 install -r requirements.txt'
            }
        }

        stage('Reconnaissance') {
            steps {
                sh """
                    python3 recon.py \
                        -t ${params.TARGET} \
                        -w wordlists/${params.WORDLIST}.txt \
                        -o results/${BUILD_NUMBER}
                """
            }
        }

        stage('Archive Results') {
            steps {
                archiveArtifacts artifacts: 'results/**/*', fingerprint: true
            }
        }
    }

    post {
        always {
            cleanWs()
        }
    }
}
```

---

## Security Considerations

### Secure Configuration

#### Restrict Permissions
```bash
# Restrict tool access
chmod 750 recon.py
chown root:redteam recon.py

# Protect results directory
chmod 770 results/
chown root:redteam results/
```

#### Environment Variables
```bash
# Use environment variables for sensitive data
export RECON_API_KEY="your-api-key"
export RECON_SLACK_WEBHOOK="webhook-url"

# Or use .env file (don't commit to git!)
cat > .env << EOF
RECON_API_KEY=your-api-key
RECON_SLACK_WEBHOOK=webhook-url
EOF

chmod 600 .env
```

### Network Security

#### Firewall Rules
```bash
# Allow outbound DNS only to specific resolvers
sudo iptables -A OUTPUT -p udp --dport 53 -d 8.8.8.8 -j ACCEPT
sudo iptables -A OUTPUT -p udp --dport 53 -d 1.1.1.1 -j ACCEPT

# Log all recon activity
sudo iptables -A OUTPUT -p udp --dport 53 -j LOG --log-prefix "RECON-DNS: "
```

#### VPN/Proxy Usage
```bash
# Use with VPN
openvpn --config client.ovpn &
sleep 5
python3 recon.py -t target.com

# Use with SOCKS proxy
export HTTP_PROXY=socks5://127.0.0.1:1080
export HTTPS_PROXY=socks5://127.0.0.1:1080
python3 recon.py -t target.com
```

### Audit and Logging

#### Command Logging
```bash
# Log all recon commands
cat >> ~/.bashrc << 'EOF'
recon() {
    echo "[$(date)] recon $@" >> /var/log/redteam/recon.log
    /opt/redteam/recon/recon.py "$@"
}
EOF
```

#### Automated Reporting
```bash
#!/bin/bash
# audit_recon.sh - Daily audit of recon activities

AUDIT_DIR="/var/log/redteam/audit"
mkdir -p "$AUDIT_DIR"

# Collect today's activities
REPORT="$AUDIT_DIR/recon_audit_$(date +%Y%m%d).txt"

cat > "$REPORT" << EOF
Red Team Recon Audit Report
===========================
Date: $(date)

Scans Performed:
$(grep "recon.py" /var/log/redteam/recon.log | grep $(date +%Y-%m-%d))

Results Generated:
$(find /opt/redteam/engagements -name "*_in_scope.txt" -mtime -1)

Users Active:
$(lastlog | grep redteam)
EOF

# Send report
mail -s "Daily Recon Audit" security@company.com < "$REPORT"
```

### Backup and Recovery

#### Automated Backups
```bash
#!/bin/bash
# backup_results.sh

BACKUP_DIR="/backup/redteam"
DATE=$(date +%Y%m%d)

# Backup results
tar -czf "$BACKUP_DIR/results_$DATE.tar.gz" /opt/redteam/engagements/

# Keep only last 30 days
find "$BACKUP_DIR" -name "results_*.tar.gz" -mtime +30 -delete
```

---

## Production Checklist

- [ ] Tool installed and tested
- [ ] Dependencies verified
- [ ] Wordlists downloaded
- [ ] Directory structure created
- [ ] Permissions configured
- [ ] Wrapper scripts created
- [ ] Team members added to group
- [ ] Logging configured
- [ ] Backup strategy implemented
- [ ] Documentation shared with team
- [ ] Demo completed with team
- [ ] Security review completed

---

## Troubleshooting Deployment

### Common Issues

**Issue**: Python module not found
```bash
# Solution: Use virtual environment
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

**Issue**: Permission denied
```bash
# Solution: Fix permissions
sudo chown -R $USER:$USER /opt/redteam
chmod +x recon.py
```

**Issue**: Docker container can't write results
```bash
# Solution: Fix volume permissions
docker run --rm -v $(pwd)/results:/recon/results \
  --user $(id -u):$(id -g) \
  redteam/recon python3 recon.py -t example.com
```

---

## Support and Maintenance

### Update Procedure
```bash
# Backup current version
cp -r /opt/redteam/recon /opt/redteam/recon.backup

# Pull updates
cd /opt/redteam/recon
git pull

# Update dependencies
pip install -r requirements.txt --upgrade

# Test
python3 recon.py --help
```

### Health Check
```bash
# Create health check script
cat > /opt/redteam/recon/health_check.sh << 'EOF'
#!/bin/bash
python3 recon.py -t example.com -o /tmp/health_check
if [ $? -eq 0 ]; then
    echo "OK"
    rm -rf /tmp/health_check
    exit 0
else
    echo "FAILED"
    exit 1
fi
EOF

chmod +x /opt/redteam/recon/health_check.sh
```

---

For additional deployment scenarios or custom requirements, contact your infrastructure team.
