#!/bin/bash

sudo apt update -y
sudo apt upgrade -y

if command -v docker &> /dev/null; then
    echo "Docker is installed: $(docker --version)"
else
    # Add Docker's official GPG key
    sudo apt update -y
    sudo apt install ca-certificates curl -y
    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc

    # Add the repository to Apt sources
    sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

    sudo apt update -y

    # Install Docker + Docker Compose
    sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y

     # Add docker user to docker group 
    sudo usermod -aG docker ubuntu

      # Enable and start Docker
    sudo systemctl enable docker
    sudo systemctl start docker
fi

# Check if docker compose is installed; If it is not, it installs docker compose

if  command -v docker-compose &> /dev/null
then
    echo "Docker Compose already installed"
else
    sudo apt install docker-compose-plugin -y
fi

# Install AWS CLI if it does not exist

if command -v aws &> /dev/null
then 
    echo "AWS CLI already installed"
else
    # First installs unzip and curl to be able to download the aws zip file and unzip it
    sudo apt install unzip curl -y

    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"

    unzip awscliv2.zip
fi


# execute aws installation script
sudo ./aws/install

# MY SQL DATA

# Check if the EBS volume is mounted else, it creates the diretory and mounts the volume

if mountpoint -q /mnt/mysql-data; then
    echo "Volume already mounted at /mnt/mysql-data"
else
    echo "Mounting volume..."

    #Format the EBS volume
    sudo mkfs -t ext4 /dev/nvme1n1
    sudo mkdir -p /mnt/mysql-data
    sudo mount /dev/nvme1n1 /mnt/mysql-data
    echo "Volume mounted successfully"
fi



# set permissions for Docker to write
sudo chown root:root /mnt/mysql-data
sudo chmod 755 /mnt/mysql-data



echo "Provisioning Complete!...."