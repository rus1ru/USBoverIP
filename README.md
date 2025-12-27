# USBoverIP

A lightweight, automated solution to share locally connected USB devices over IP using `usbip`.

This project was designed for Raspberry Pi (Raspberry Pi OS) but should work on other Debian-based Linux systems. It automatically installs dependencies, configures device binding, and sets up a robust systemd service to ensure any plugged-in USB devices are shared over the network.

## Features

- **Automated Setup**: `install.sh` handles dependencies and service configuration.
- **Auto-Binding**: Automatically detects and binds all available USB devices on the host.
- **Persistence**: Runs as a systemd service (`usboverip.service`), starting on boot and automatically restarting if it crashes.
- **Monitoring**: Includes a heartbeat mechanism to log status and ensure the `usbipd` daemon is active.

## Prerequisites

- A device running Debian-based Linux (e.g., Raspberry Pi OS, Ubuntu, Debian).
- Root/Sudo privileges.
- Active network connection.

## Installation

1.  **Clone or Copy files**:
    Transfer the files (`install.sh`, `usb_share.sh`, `usboverip.service`) to a folder on your server device (e.g., `/home/pi/USBoverIP`).

2.  **Make the installer executable**:

    ```bash
    chmod +x install.sh
    ```

3.  **Run the installer**:

    ```bash
    sudo ./install.sh
    ```

    The script will:

    - Update your package list.
    - Install the `usbip` tools.
    - Configure the path in the systemd service file.
    - Install and start the service.

4.  **Verify Installation**:
    The installer should show the service status at the end. You can also check manually:
    ```bash
    systemctl status usboverip
    ```

## Usage

### Server (Host) Side

Once installed, the service runs automatically in the background.

- **Check logs**:

  ```bash
  journalctl -u usboverip -f
  ```

  You should see "Heartbeat: USB Share Service is running." messages.

- **Stop the service**:

  ```bash
  sudo systemctl stop usboverip
  ```

- **Restart the service**:
  ```bash
  sudo systemctl restart usboverip
  ```

### Client Side

To use the shared USB devices on another computer:

#### Linux Client

1.  Install `usbip`:
    ```bash
    sudo apt install usbip
    ```
2.  List exported devices from the server:
    ```bash
    usbip list -r <SERVER_IP_ADDRESS>
    ```
3.  Attach a specific device:
    ```bash
    sudo usbip attach -r <SERVER_IP_ADDRESS> -b <BUS_ID>
    ```
    _(Note: `<BUS_ID>` is found in the output of the list command, e.g., `1-1.1`)_

#### Windows Client

1.  Download and install `usbip-win`.
2.  Use the command line to attach devices similarly to Linux (refer to `usbip-win` documentation).

## How it Works

1.  **`usb_share.sh`**: This is the main engine. It loads necessary kernel modules (`usbip-core`, `usbip-host`), starts the `usbipd` daemon, and iterates through available USB buses to bind them. It then enters a monitoring loop.
2.  **`usboverip.service`**: Ensures the script runs as a background service and respawns it if it fails.

## License

[MIT](LICENSE)
