#!/usr/bin/env bash

# ==============================================================================
# Automated Production App Deployment Script
# Stacks: Node.js / Express / React / Next.js / PM2 / MongoDB
# ==============================================================================

set -euo pipefail
IFS=$'\n\t'

# ------------------------------------------------------------------------------
# Configuration (Adjust variables as needed)
# ------------------------------------------------------------------------------
APP_NAME="my-app"                         # PM2 application name
APP_DIR="/var/www/my-app"                 # Path to project directory
BRANCH="main"                             # Git deployment branch
BUILD_CLIENT=true                        # Set true if project requires frontend build
BACKUP_DB=true                            # Set true to dump MongoDB before deploy
DB_NAME="production_db"                   # Mongo database name (if BACKUP_DB=true)
BACKUP_DIR="/var/backups/mongodb"         # Backup location

# Colors for Terminal Formatting
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

# ------------------------------------------------------------------------------
# Pre-checks
# ------------------------------------------------------------------------------
check_directory() {
    if [[ ! -d "${APP_DIR}" ]]; then
        log_error "Application directory '${APP_DIR}' does not exist!"
        exit 1
    fi
    cd "${APP_DIR}"
}

# ------------------------------------------------------------------------------
# Optional Database Backup
# ------------------------------------------------------------------------------
backup_database() {
    if [[ "${BACKUP_DB}" == "true" ]]; then
        log_info "Creating MongoDB backup..."
        mkdir -p "${BACKUP_DIR}"
        TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
        
        if command -v mongodump &>/dev/null; then
            mongodump --db="${DB_NAME}" --out="${BACKUP_DIR}/dump_${TIMESTAMP}" --quiet
            log_info "Database backed up to: ${BACKUP_DIR}/dump_${TIMESTAMP}"
        else
            log_warn "mongodump command not found. Skipping database backup."
        fi
    fi
}

# ------------------------------------------------------------------------------
# Deployment Pipeline Steps
# ------------------------------------------------------------------------------
fetch_updates() {
    log_info "Fetching latest code from origin/${BRANCH}..."
    git fetch origin "${BRANCH}"
    git reset --hard "origin/${BRANCH}"
}

install_dependencies() {
    log_info "Installing / updating dependencies..."
    if [[ -f "package-lock.json" ]]; then
        npm ci --only=production
    else
        npm install --production
    fi
}

build_application() {
    if [[ "${BUILD_CLIENT}" == "true" ]]; then
        log_info "Building production assets..."
        if npm run | grep -q "build"; then
            npm run build
        else
            log_warn "No build script found in package.json. Skipping build step."
        fi
    fi
}

reload_pm2() {
    log_info "Reloading process with PM2..."
    
    # Check if PM2 app process is currently running
    if pm2 list | grep -q "${APP_NAME}"; then
        # Zero-downtime reload
        pm2 reload "${APP_NAME}" --update-env
        log_info "PM2 application '${APP_NAME}' reloaded."
    else
        # Initial boot with ecosystem file or direct entry
        if [[ -f "ecosystem.config.js" ]]; then
            pm2 start ecosystem.config.js --env production
        else
            pm2 start server.js --name "${APP_NAME}" --env production
        fi
        pm2 save
        log_info "PM2 application '${APP_NAME}' started and state saved."
    fi
}

# ------------------------------------------------------------------------------
# Main Pipeline Execution
# ------------------------------------------------------------------------------
main() {
    log_info "Starting deployment pipeline for '${APP_NAME}'..."

    check_directory
    backup_database
    fetch_updates
    install_dependencies
    build_application
    reload_pm2

    echo -e "\n=================================================================="
    log_info "Deployment executed successfully!"
    echo -e " - Branch:  ${BRANCH}"
    echo -e " - Time:    $(date)"
    echo -e "==================================================================\n"
}

main "$@"




#============================================================================================
#How TO RUN
nano /var/www/deploy.sh
chmod +x /var/www/deploy.sh
/var/www/deploy.sh



