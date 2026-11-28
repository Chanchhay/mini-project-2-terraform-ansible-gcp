
#!/bin/bash

# Stop if any command fails
set -e

echo "================================"
echo " Starting Jenkins Installation"
echo "================================"

# 1. Check operating system
if [ ! -f /etc/os-release ]; then
    echo "Cannot identify Linux distribution."
    exit 1
fi

. /etc/os-release

if [ "$ID" != "debian" ] && [ "$ID" != "ubuntu" ]; then
    echo "This script supports Debian and Ubuntu only."
    exit 1
fi

# 2. Update system packages
echo "Updating system packages..."
sudo apt-get update

# 3. Install required packages and Java 21
echo "Installing Java 21 and dependencies..."
sudo apt-get install -y fontconfig openjdk-21-jre curl

# 4. Check Java installation
echo "Checking Java version..."
java -version

# 5. Add Jenkins signing key
echo "Adding Jenkins repository key..."
sudo mkdir -p /usr/share/keyrings

sudo curl -fsSL \
    https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
    -o /usr/share/keyrings/jenkins-keyring.asc

# 6. Add Jenkins LTS repository
echo "Adding Jenkins LTS repository..."

echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
    | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

# 7. Install Jenkins
echo "Installing Jenkins..."
sudo apt-get update
sudo apt-get install -y jenkins

# 8. Enable and start Jenkins
echo "Starting Jenkins..."
sudo systemctl enable jenkins
sudo systemctl start jenkins

# 9. Check Jenkins status
echo "Checking Jenkins service..."
sudo systemctl status jenkins --no-pager

echo "================================"
echo " Jenkins Installation Complete!"
echo "================================"

echo "Jenkins URL: http://YOUR_VM_EXTERNAL_IP:8080"

echo "To get your initial admin password, run:"
echo "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
