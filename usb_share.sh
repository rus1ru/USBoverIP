#!/bin/bash

# USB over IP Share Script
# This script loads necessary modules, starts usbipd, and binds available USB devices.
# It also includes a heartbeat loop to ensure the service is alive.

LOG_TAG="usb_share"

log_message() {
    logger -t "$LOG_TAG" "$1"
    echo "$(date): $1"
}

# 1. Load Kernel Modules
log_message "Loading kernel modules..."
modprobe usbip-core
modprobe usbip-host

# 2. Start usbipd daemon
if pgrep "usbipd" > /dev/null; then
    log_message "usbipd is already running."
else
    log_message "Starting usbipd..."
    usbipd -D
    if [ $? -ne 0 ]; then
        log_message "Failed to start usbipd."
        exit 1
    fi
fi

# Wait a moment for daemon to settle
sleep 2

# 3. Bind USB Devices
# List local devices and extract Bus IDs
# Output format of 'usbip list -l':
#  - busid 1-1.1 (046d:c52b)
#    Logitech, Inc. : Unifying Receiver (046d:c52b)
#
# We parse lines starting with " -" to get the busid.

log_message "Scanning and binding USB devices..."

# Get list of busids
BUS_IDS=$(usbip list -l | grep -E '^ - busid' | awk '{print $3}')

if [ -z "$BUS_IDS" ]; then
    log_message "No shareable USB devices found."
else
    for BUS_ID in $BUS_IDS; do
        log_message "Attempting to bind device on Bus ID: $BUS_ID"
        usbip bind -b "$BUS_ID"
        if [ $? -eq 0 ]; then
            log_message "Successfully bound $BUS_ID"
        else
            log_message "Failed to bind $BUS_ID (might already be bound)"
        fi
    done
fi

# 4. Heartbeat Loop
log_message "Entering heartbeat loop..."

while true; do
    # Check if usbipd process is still running
    if ! pgrep "usbipd" > /dev/null; then
        log_message "CRITICAL: usbipd process died! Exiting script to trigger restart."
        exit 1
    fi

    # Log heartbeat
    log_message "Heartbeat: USB Share Service is running."
    
    # Wait for 60 seconds before next check
    sleep 60
done
