#!/bin/bash

# Install Script for USB over IP
# Run this script with sudo

if [ "$EUID" -ne 0 ]; then
  echo "Please run as root"
  exit 1
fi

echo "Updating package list..."
apt-get update

echo "Installing usbip..."
apt-get install -y usbip

SHARED_SCRIPT_PATH=$(pwd)/usb_share.sh
SERVICE_FILE="usboverip.service"
SYSTEMD_PATH="/etc/systemd/system/$SERVICE_FILE"

echo "Making shared script executable..."
chmod +x "$SHARED_SCRIPT_PATH"

# Configure systemd service
# We create a temporary service file with the correct path to avoid modifying the source file
TEMP_SERVICE_FILE="/tmp/$SERVICE_FILE"
cp "$SERVICE_FILE" "$TEMP_SERVICE_FILE"

echo "Configuring service path to: $SHARED_SCRIPT_PATH"
# Dynamically update the ExecStart path in the temporary file
sed -i "s|ExecStart=.*|ExecStart=$SHARED_SCRIPT_PATH|g" "$TEMP_SERVICE_FILE"

echo "Installing service file to systemd..."
cp "$TEMP_SERVICE_FILE" "$SYSTEMD_PATH"
rm "$TEMP_SERVICE_FILE"

echo "Reloading systemd daemon..."
systemctl daemon-reload

echo "Enabling and starting service..."
systemctl enable usboverip.service
systemctl restart usboverip.service

echo "Installation complete. Checking status..."
systemctl status usboverip.service --no-pager

echo "---------------------------------------------------"
echo "To check logs: journalctl -u usboverip -f"
echo "To attach from client: usbip attach -r <PI_IP> -b <BUS_ID>"
