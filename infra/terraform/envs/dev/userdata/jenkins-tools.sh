#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y git docker java-21-amazon-corretto jq curl unzip python3-pip
systemctl enable --now docker
usermod -aG docker ec2-user

curl -fsSL https://rpm.nodesource.com/setup_20.x | bash -
dnf install -y nodejs

curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
rm -f kubectl

curl -fsSL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin

curl -fsSL https://releases.hashicorp.com/terraform/1.9.5/terraform_1.9.5_linux_amd64.zip -o /tmp/terraform.zip
unzip -o /tmp/terraform.zip -d /usr/local/bin
rm -f /tmp/terraform.zip
