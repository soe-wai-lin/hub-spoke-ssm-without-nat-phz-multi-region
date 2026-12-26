#!/bin/bash
set -euxo pipefail

# Create system user
useradd --system --user-group --shell /usr/sbin/nologin customer-admin

# Create directories
mkdir -p /opt/customer
mkdir -p /etc/customer
mkdir -p /var/lib/customer

# Set permissions
chown -R customer-admin:customer-admin /opt/customer
chown -R customer-admin:customer-admin /var/lib/customer
chown -R root:customer-admin /etc/customer
chmod 750 /etc/customer

# Install dependencies
dnf update -y
dnf install -y unzip 

# Download Fake Service
curl -fL -o /tmp/fake_service_linux_amd64.zip \
https://github.com/nicholasjackson/fake-service/releases/download/v0.26.2/fake_service_linux_amd64.zip

unzip -o /tmp/fake_service_linux_amd64.zip -d /tmp/

mv /tmp/fake-service /opt/customer/customer-service

chown customer-admin:customer-admin /opt/customer/customer-service
chmod 755 /opt/customer/customer-service

# Create systemd service
cat > /etc/systemd/system/customer-service.service <<'SERVICE_UNIT'
[Unit]
Description=Customer Service
After=network.target

[Service]
Type=simple
User=customer-admin
Group=customer-admin
WorkingDirectory=/opt/customer
Environment="LISTEN_ADDR=0.0.0.0:9000"
Environment="MESSAGE=Welcome to customer-profile-service"
Environment="NAME=customer-profile"
Environment="UPSTREAM_URIS=http://account.swhale.click"
ExecStart=/opt/customer/customer-service
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE_UNIT

# Enable service
systemctl daemon-reload
systemctl enable --now customer-service.service
systemctl status customer-service.service
