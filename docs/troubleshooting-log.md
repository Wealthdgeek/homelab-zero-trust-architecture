
Homelab Engineering & Troubleshooting Log

Real infrastructure issues encountered and resolved while building and hardening the tree server and Incus lab environment.

Issue 1: Container Sees Empty Directory on Host systemd FUSE Mount


Symptom

A systemd service (rclone-torbox.service) mounted remote storage at /mnt/storage/media/torbox on the Ubuntu host (tree), and files were visible via ls on the host. However, the containerized media server saw an empty directory inside /data/media.

Root Cause

By default, Docker uses rprivate mount propagation. When a FUSE filesystem is mounted (or remounted after a service restart) on the host after the container starts, mount events do not propagate into the container's mount namespace. Additionally, FUSE restricts non-root container UIDs (PUID=1000) unless explicitly permitted.

Resolution

1. Enabled user_allow_other in /etc/fuse.conf and passed --allow-other in the systemd unit file.
2. Updated the Docker Compose volume mapping to use :rshared mount propagation:
/mnt/storage/media:/data/media:rshared
3. Verified service health and mount status via systemctl is-active and docker exec.

Issue 2: nmap Reports filtered (admin-prohibited) on Incus Nginx Target


Symptom

When scanning rocky-lab (10.247.237.202) from debian-lab (10.247.237.249) over the incusbr0 NAT bridge, HTTP requests failed even though systemctl status nginx confirmed Nginx was active and listening on port 80.

Root Cause

Running nmap -A 10.247.237.202 revealed 80/tcp filtered http (admin-prohibited). Inspecting firewall-cmd --list-all on Rocky Linux showed firewalld was active and only permitting cockpit, dhcpv6-client, and ssh—actively rejecting inbound HTTP traffic with ICMP admin-prohibited packets.

Resolution (Zero-Trust Approach)

Instead of disabling firewalld or opening port 80 to the entire subnet, added a permanent Rich Rule permitting HTTP strictly from the authorized lab node (10.247.237.249):
• sudo firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="10.247.237.249" service name="http" accept'
• sudo firewall-cmd --reload
• Verified port 80 opened exclusively for 10.247.237.249 while remaining blocked to all other hosts.
