#!/bin/bash

TARGET_USER="${SUDO_USER:-$USER}"

# Install prerequisites and Java 21 for Jenkins
sudo apt-get update
sudo apt-get install -y \
    curl \
    wget \
    ca-certificates \
    gnupg \
    lsb-release \
    fontconfig \
    openjdk-21-jre

# Jenkins repository
sudo install -d -m 0755 /usr/share/keyrings

curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
    | sudo tee /usr/share/keyrings/jenkins-keyring.asc > /dev/null

echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
    | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

sudo apt-get update
sudo apt-get install -y jenkins
sudo systemctl enable --now jenkins

# Docker
sudo apt-get install -y docker.io
sudo systemctl enable --now docker
sudo usermod -aG docker "$TARGET_USER"

# SonarQube
sudo docker rm -f sonar >/dev/null 2>&1 || true

sudo docker run -d \
    --name sonar \
    --restart unless-stopped \
    -p 127.0.0.1:9000:9000 \
    sonarqube:lts-community

# Trivy
sudo install -d -m 0755 /usr/share/keyrings

curl -fsSL https://aquasecurity.github.io/trivy-repo/deb/public.key \
    | gpg --dearmor \
    | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null

echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" \
    | sudo tee /etc/apt/sources.list.d/trivy.list > /dev/null

sudo apt-get update
sudo apt-get install -y trivy
