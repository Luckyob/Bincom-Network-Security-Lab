
#!/bin/bash

# UFW Firewall Hardening Script
# Bincom Network Security Fundamentals Project

set -e

echo "Starting UFW hardening..."

# Set firewall defaults
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed

# Remove unnecessary HTTP allowance if present
sudo ufw --force delete allow 80/tcp || true

# Rate-limit SSH access
sudo ufw limit 22/tcp

# Enable firewall
sudo ufw --force enable

# Display final firewall status
sudo ufw status verbose

echo "UFW hardening completed successfully."
