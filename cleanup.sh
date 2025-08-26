#!/bin/bash
echo "[*] Starting cleanup..."

# 1. Remove unused dependencies
echo "[*] Autoremoving unused packages..."
sudo apt autoremove --purge -y

# 2. Clean APT cache (all .deb files)
echo "[*] Cleaning APT cache..."
sudo apt clean
sudo rm -rf /var/cache/apt/archives/*

# 3. Remove old package lists
echo "[*] Cleaning old apt lists..."
sudo rm -rf /var/lib/apt/lists/*
sudo mkdir -p /var/lib/apt/lists/partial

# 4. Purge leftover config files
echo "[*] Purging leftover configs..."
sudo dpkg --purge $(dpkg -l | awk '/^rc/{print $2}')

# 5. If deborphan is installed, remove orphaned libraries
if command -v deborphan >/dev/null 2>&1; then
    echo "[*] Removing orphaned libraries with deborphan..."
    sudo deborphan | xargs sudo apt -y remove --purge
else
    echo "[*] Skipping deborphan (not installed). Install it with: sudo apt install deborphan"
fi

# 6. Vacuum systemd logs (keep only 100MB)
echo "[*] Cleaning journal logs..."
sudo journalctl --vacuum-size=100M

echo "[*] Cleanup finished!"
df -h
