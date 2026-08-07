# ⚡ Automated VPS Deployment Suite

> **Production-grade Bash suite for rapid, automated VPS initialization, security hardening, and infrastructure setup on Ubuntu/Debian servers.**

---

![Bash](https://img.shields.io/badge/Language-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Ubuntu](https://img.shields.io/badge/OS-Ubuntu_/_Debian-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Docker](https://img.shields.io/badge/Runtime-Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Web_Server-Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)

---

## 📌 Architecture & Deployment Flowchart

```text
                     +-----------------------------------+
                     |   Fresh VPS Instance (Ubuntu/Debian)
                     +-----------------+-----------------+
                                       |
                                       v
                     +-----------------+-----------------+
                     |    1. Root Execution & Check      |
                     |  - Verify EUID 0                  |
                     |  - Set Hostname & Timezone        |
                     +-----------------+-----------------+
                                       |
                                       v
                     +-----------------+-----------------+
                     |   2. System Update & Dependencies |
                     |  - apt-get update & upgrade       |
                     |  - Install base tools (curl, git) |
                     +-----------------+-----------------+
                                       |
                                       v
                     +-----------------+-----------------+
                     |  3. User Provisioning & SSH Auth  |
                     |  - Create non-root deploy user    |
                     |  - Add user to 'sudo' & 'docker'  |
                     |  - Copy public SSH key            |
                     +-----------------+-----------------+
                                       |
                                       v
                     +-----------------+-----------------+
                     |     4. Security Hardening         |
                     |  - Disable Root SSH Login         |
                     |  - Disable Password Auth          |
                     |  - Configure UFW (Ports 22,80,443)|
                     |  - Enable Fail2ban service        |
                     +-----------------+-----------------+
                                       |
                                       v
                     +-----------------+-----------------+
                     |     5. Runtime Installation       |
                     |  - Docker Engine & Compose        |
                     |  - Nginx Reverse Proxy / Certbot  |
                     |  - Automatic log rotations       |
                     +-----------------+-----------------+
                                       |
                                       v
                     +-----------------+-----------------+
                     | 6. Maintenance & Automated Upkeep |
                     |  - Configure unattended-upgrades  |
                     |  - Setup cleanup cron jobs        |
                     +-----------------+-----------------+
                                       |
                                       v
                     +-----------------+-----------------+
                     |     [PRODUCTION READY STATE]      |
                     | - Access via: ssh deployer@vps    |
                     +-----------------------------------+
```

---

$$ 🛡️ Security Hardening:

Enforces SSH Key-only authentication (disables SSH passwords).

Disables direct root login over SSH.

Configures UFW (Uncomplicated Firewall) allowing only essential ports (22, 80, 443).

Sets up Fail2ban to automatically block brute-force attacks.

## 👤 User Management:

Creates a dedicated non-root deployment user with passwordless sudo capability.

Configures authorized SSH keys automatically.

## 🚀 Runtimes & Infrastructure:

Installs the latest Docker Engine & Docker Compose.

Sets up Nginx reverse proxy web server.

Adds deployment user to the docker usergroup.

## 🔄 Automated Maintenance:

Enables unattended-upgrades for essential security patches.

Configures system timezone and log rotation policies.

## 🛠️ Prerequisites
Before executing the suite, ensure you have:

A fresh cloud server instance running Ubuntu 20.04/22.04 LTS or Debian 11+.

Public IP address of your server.

An SSH Public Key on your local machine (cat ~/.ssh/id_ed25519.pub or id_rsa.pub).

## 🚀 Quick Start Guide

Step 1: SSH into your fresh server as root
Bash
ssh root@<YOUR_SERVER_IP>
Step 2: Download or Clone the Repository
Bash
git clone [https://github.com/your-username/vps-deployment-suite.git](https://github.com/your-username/vps-deployment-suite.git)
cd vps-deployment-suite
Step 3: Configure Environment Variables
Open the deployment script and update your configuration options:

Bash
nano deploy.sh
Ensure you paste your SSH key inside the variable:

Bash
NEW_USER="deployer"
SSH_PUBLIC_KEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... user@example.com"
TIMEZONE="UTC"
Step 4: Execute the Suite
Make the script executable and run it:

Bash
chmod +x deploy.sh
./deploy.sh
🧪 Post-Installation Verification
⚠️ CRITICAL: Do NOT close your active root session until you verify access from a new terminal tab!

Open a new terminal tab on your local machine.

Test SSH connection using your newly created user:

Bash
ssh deployer@<YOUR_SERVER_IP>
Test sudo access:

Bash
sudo apt update
Verify Docker permissions without sudo:

Bash
docker ps

---

## 📁 Repository Structure


Plaintext
.
├── deploy.sh             # Main entry point execution script
├── config/
│   ├── nginx.conf        # Standard baseline reverse proxy config
│   └── fail2ban.local    # Custom jail configuration for Fail2ban
├── LICENSE               # MIT License
└── README.md             # Project documentation
## 🔒 Security Best Practices
Keep Private Keys Safe: Never share your private SSH key (id_ed25519 / id_rsa).

Additional Ports: If changing default SSH port 22 to something custom (e.g. 2222), ensure you update UFW rules before restarting SSH services:

Bash
sudo ufw allow 2222/tcp
📄 License
Distributed under the MIT License. See LICENSE for more information.

