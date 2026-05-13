#!/bin/bash
# =============================================================
# Disk Space Monitor
# Alerts via Slack (warning) and Slack + Email (critical)
# Secrets loaded from environment variables, not hardcoded
# =============================================================

# --- Configuration ---
THRESHOLD_LOW=90
THRESHOLD_HIGH=95
HOSTNAME=$(hostname)
LOG_FILE="/var/log/disk_monitor.log"

# --- Secrets from environment (never hardcode these) ---
SLACK_WEBHOOK_URL="${SLACK_WEBHOOK_URL}"
MAILGUN_API_KEY="${MAILGUN_API_KEY}"
MAILGUN_DOMAIN="${MAILGUN_DOMAIN:-example.com}"
EMAIL_SENDER="${EMAIL_SENDER:-diskspace-bot@example.com}"
EMAIL_RECIPIENT="${EMAIL_RECIPIENT:-support@example.com}"

# --- Logging function ---
log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# --- Slack alert function ---
send_slack() {
  local message="$1"
  curl -s -X POST \
    -H 'Content-type: application/json' \
    --data "{\"text\":\"$message\"}" \
    "$SLACK_WEBHOOK_URL"
}

# --- Email alert function ---
send_email() {
  local subject="$1"
  local body="$2"
  curl -s --user "api:$MAILGUN_API_KEY" \
    "https://api.mailgun.net/v3/$MAILGUN_DOMAIN/messages" \
    -F from="$EMAIL_SENDER" \
    -F to="$EMAIL_RECIPIENT" \
    -F subject="$subject" \
    -F text="$body"
}

# --- Get disk usage ---
DISK_USAGE=$(df / | awk 'NR==2{print $5}' | cut -d'%' -f1)

# Guard against empty value
if [[ -z "$DISK_USAGE" ]]; then
  log "ERROR: Could not read disk usage. Exiting."
  exit 1
fi

log "Disk usage on $HOSTNAME: ${DISK_USAGE}%"

# --- Alert logic ---
if [ "$DISK_USAGE" -gt "$THRESHOLD_HIGH" ]; then
  log "CRITICAL: Disk usage above ${THRESHOLD_HIGH}%. Sending Slack + Email."
  send_slack "<@user> *CRITICAL* - Disk usage on $HOSTNAME is at ${DISK_USAGE}%. Immediate action required."
  send_email \
    "CRITICAL Disk Alert - $HOSTNAME" \
    "Disk usage is above ${THRESHOLD_HIGH}%. Current usage: ${DISK_USAGE}%. Please review immediately."

elif [ "$DISK_USAGE" -gt "$THRESHOLD_LOW" ]; then
  log "WARNING: Disk usage above ${THRESHOLD_LOW}%. Sending Slack warning."
  send_slack "<@user> *WARNING* - Disk usage on $HOSTNAME is at ${DISK_USAGE}%. Please review."

else
  log "OK: Disk usage is normal."
fi