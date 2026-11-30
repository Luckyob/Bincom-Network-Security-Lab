#!/bin/bash

# UFW Firewall Hardening Script

set -e

echo "Starting UFW hardening..."

# Set firewall defaults
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Preserve SSH access
sudo ufw allow OpenSSH

# Remove unnecessary HTTP allowance if present
sudo ufw --force delete allow 80/tcp || true

# Display final firewall status
sudo ufw status verbose

echo "UFW hardening completed."
