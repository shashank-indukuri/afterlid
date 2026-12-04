#!/usr/bin/env bash
set -euo pipefail

sudo /usr/bin/pmset -a disablesleep 0
sudo rm -f /etc/sudoers.d/afterlid
sudo -k
if sudo -n /usr/bin/pmset -a disablesleep 0 2>/dev/null; then
  echo "sudo still runs pmset without a password; check /etc/sudoers.d." >&2
  exit 1
fi
echo "Removed /etc/sudoers.d/afterlid. Normal sleep restored."
