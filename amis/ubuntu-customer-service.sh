#!/bin/bash
set -euxo pipefail

# Create system user
useradd --system --user-group --shell /usr/sbin/nologin account-admin

# Create directories
mkdir -p /opt/account
mkdir -p /etc/account
mkdir -p /var/lib/account

# Set permissions
chown -R account-admin:account-admin /opt/account
chown -R account-admin:account-admin /var/lib/account
chown -R root:account-admin /etc/account
chmod 750 /etc/account

# Install dependencies
apt-get update -y
apt-get install -y unzip curl

# Download Fake Service
curl -fL -o /tmp/fake_service_linux_amd64.zip \
https://github.com/nicholasjackson/fake-service/releases/download/v0.26.2/fake_service_linux_amd64.zip

unzip -o /tmp/fake_service_linux_amd64.zip -d /tmp/

mv /tmp/fake-service /opt/account/account-service

chown account-admin:account-admin /opt/account/account-service
chmod 755 /opt/account/account-service

# Create systemd service
cat > /etc/systemd/system/account-service.service <<'SERVICE_UNIT'
[Unit]
Description=Account Service
After=network.target

[Service]
Type=simple
User=account-admin
Group=account-admin
WorkingDirectory=/opt/account
Environment="LISTEN_ADDR=0.0.0.0:9000"
Environment="MESSAGE=Welcome to account-profile-service"
Environment="NAME=account-profile"
Environment="UPSTREAM_URIS=http://statement.swhale.click"
ExecStart=/opt/account/account-service
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE_UNIT

# Enable service
systemctl daemon-reload
systemctl enable --now account-service.service
systemctl status account-service.service
