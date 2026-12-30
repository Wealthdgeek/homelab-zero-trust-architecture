#!/usr/bin/env bash

==============================================================================


Script Name: checktree.sh


Description: Daily sysadmin & security health-check dashboard for Ubuntu server


Checks: Docker containers, systemd mount service, disk usage, RAM, and UFW


==============================================================================

echo "=========================================="
echo " 1. DOCKER CONTAINER STATUS"
echo "=========================================="
docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
echo ""
echo "=========================================="
echo " 2. SYSTEMD REMOTE MOUNT SERVICE"
echo "=========================================="
systemctl is-active rclone-torbox.service
echo ""
echo "=========================================="
echo " 3. DISK & STORAGE CAPACITY"
echo "=========================================="
df -h / /mnt/storage
echo ""
echo "=========================================="
echo " 4. MEMORY (RAM) UTILIZATION"
echo "=========================================="
free -h
echo ""
echo "=========================================="
echo " 5. UFW FIREWALL STATUS"
echo "=========================================="
sudo ufw status
