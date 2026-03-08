#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y curl docker git
systemctl enable --now docker
usermod -aG docker ec2-user

curl -sfL https://get.k3s.io | sh -
systemctl enable --now k3s

mkdir -p /home/ec2-user/.kube
cp /etc/rancher/k3s/k3s.yaml /home/ec2-user/.kube/config
chown -R ec2-user:ec2-user /home/ec2-user/.kube

kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/cloud/deploy.yaml
