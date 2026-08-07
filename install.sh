#!/usr/bin/env bash

# ==============================================================================
# Production Web Stack Installer (Node.js, PM2, MongoDB, Git, Build Tools)
# Target OS: Ubuntu 20.04 / 22.04 LTS & Debian 11/12
# ==============================================================================

set -euo pipefail
IFS=$'\n\t'

# Configurable Versions
NODE_VERSION="20" # Change to 18, 20, or 22 as needed

# Color Palette
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

# ------------------------------------------------------------------------------
# 1. System Update & Essential Tools
# ------------------------------------------------------------------------------
update_system() {
    log_info "Updating system packages and installing core dependencies..."
    export DEBIAN_FRONTEND=noninteractive
    sudo apt-get update -qq
    sudo apt-get upgrade -y -qq
    sudo apt-get install -y -qq \
        curl wget git build-essential ca-certificates \
        gnupg lsb-release ufw htop unzip net-tools
}

# ------------------------------------------------------------------------------
# 2. Node.js & NPM Installation (via NodeSource Repo)
# ------------------------------------------------------------------------------
install_nodejs() {
    log_info "Installing Node.js v${NODE_VERSION}.x and NPM..."
    
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg --yes
    
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_VERSION}.x nodistro main" | sudo tee /etc/apt/sources.list.d/nodesource.list > /dev/null
    
    sudo apt-get update -qq
    sudo apt-get install -y -qq nodejs

    log_info "Node.js Version: $(node -v)"
    log_info "NPM Version: $(npm -v)"
}

# ------------------------------------------------------------------------------
# 3. PM2 Process Manager & Startup Configuration
# ------------------------------------------------------------------------------
install_pm2() {
    log_info "Installing PM2 globally..."
    sudo npm install -g pm2@latest

    log_info "Configuring PM2 startup hook..."
    # Automate systemd startup hook injection
    ENV_USER=$(whoami)
    sudo env PATH=$PATH:/usr/bin /usr/lib/node_modules/pm2/bin/pm2 startup systemd -u "$ENV_USER" --hp "/home/$ENV_USER" || true
}

# ------------------------------------------------------------------------------
# 4. MongoDB Community Edition Installation
# ------------------------------------------------------------------------------
install_mongodb() {
    log_info "Configuring MongoDB repository..."
    
    # Import MongoDB Public GPG Key
    curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | \
        sudo gpg --o /usr/share/keyrings/mongodb-server-7.0.gpg --dearmor --yes

    # Get OS Codename
    DISTRO_CODENAME=$(lsb_release -cs)

    # Fallback to jammy if running on non-standard/newer Ubuntu derivative
    if [[ "$DISTRO_CODENAME" != "jammy" && "$DISTRO_CODENAME" != "focal" && "$DISTRO_CODENAME" != "bullseye" && "$DISTRO_CODENAME" != "bookworm" ]]; then
        DISTRO_CODENAME="jammy"
    fi

    echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu ${DISTRO_CODENAME}/mongodb-org/7.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list > /dev/null

    sudo apt-get update -qq
    
    log_info "Installing MongoDB Server..."
    sudo apt-get install -y -qq mongodb-org

    log_info "Enabling and starting MongoDB service..."
    sudo systemctl daemon-reload
    sudo systemctl enable mongod
    sudo systemctl start mongod

    if systemctl is-active --quiet mongod; then
        log_info "MongoDB is running successfully."
    else
        log_warn "MongoDB service installed but failed to start automatically. Check 'sudo systemctl status mongod'."
    fi
}

# ------------------------------------------------------------------------------
# 5. Cleanup
# ------------------------------------------------------------------------------
cleanup() {
    log_info "Cleaning up package cache..."
    sudo apt-get autoremove -y -qq
    sudo apt-get clean
}

# ------------------------------------------------------------------------------
# Main Execution Pipeline
# ------------------------------------------------------------------------------
main() {
    log_info "Starting Web Application Environment Installer..."

    update_system
    install_nodejs
    install_pm2
    install_mongodb
    cleanup

    echo -e "\n=================================================================="
    log_info "Installation Complete!"
    echo -e "Summary of Installed Runtimes:"
    echo -e " - Node.js:  $(node -v)"
    echo -e " - NPM:      $(npm -v)"
    echo -e " - PM2:      v$(pm2 -v)"
    echo -e " - MongoDB:  $(mongod --version | grep 'db version' | awk '{print $3}')"
    echo -e "==================================================================\n"
}

main "$@"


#---------------------------INSTALL COMMANDS--------------------------------#
nano install.sh
chmod +x install.sh
./install.sh
# Check service statuses
sudo systemctl status mongod
pm2 status
# Verify versions
node -v
npm -v
pm2 -v
mongod --version


