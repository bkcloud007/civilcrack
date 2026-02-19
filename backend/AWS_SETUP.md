# AWS Sandbox Deployment Guide for CivilAura

Since you are using an AWS Sandbox, follow these specific steps to get your backend running.

## 1. Launch EC2 Instance

1.  **Go to EC2 Dashboard** → **Launch Instances**
2.  **Name**: `CivilAura-Backend`
3.  **AMI (OS Image)**: Choose **Ubuntu Server 22.04 LTS (HVM)**
    *   *Do NOT use Amazon Linux if you want to follow our Debian/Ubuntu guides exactly.*
4.  **Instance Type**:
    *   Recommended: **t3.large** (2 vCPU, 8GB RAM)
    *   Minimum for testing: **t3.medium** (2 vCPU, 4GB RAM) - *Might be slow/crash with 10 containers.*
5.  **Key Pair**: Create new key pair (e.g., `civil-key`), download the `.pem` file.

## 2. Configure Network Settings (Critical!)

AWS blocks all ports by default. You must allow traffic.

1.  Under **Network settings**, click **Edit**.
2.  **Auto-assign Public IP**: Enable.
3.  **Security Group**: Create new security group calling it `civil-sg`.
4.  **Inbound Security Group Rules** (Add these):
    *   **SSH**: Port `22` (Source: My IP)
    *   **HTTP**: Port `80` (Source: Anywhere)
    *   **HTTPS**: Port `443` (Source: Anywhere)
    *   **Kong API**: Custom TCP Port `8000` (Source: Anywhere)
    *   **Grafana**: Custom TCP Port `3001` (Source: Anywhere)

## 3. Connect to Instance

Open PowerShell in the folder where your `.pem` key is:

```powershell
# Fix key permissions (Windows sometimes needs this, or just use ssh directly)
ssh -i "civil-key.pem" ubuntu@<your-ec2-public-ip>
```

## 4. Install Docker (Required on AWS Ubuntu)

Since this isn't the pre-configured OVH image, you typically need to install Docker manually:

```bash
# Update
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com | sh

# Add user to docker group (so you don't need 'sudo' every time)
sudo usermod -aG docker ubuntu

# Install Docker Compose
sudo apt install docker-compose -y

# ACTIVATE CHANGES: Log out and log back in
exit
ssh -i "civil-key.pem" ubuntu@<your-ec2-public-ip>

# Verify
docker --version
```

## 5. Deploy CivilAura

Now follow the standard steps from **Step 4** in `DEPLOYMENT.md`:

```powershell
# From your local PC backend folder
# Upload files (using your key)
scp -i "civil-key.pem" -r * ubuntu@<your-ec2-public-ip>:/home/ubuntu/civilaura/
```

Then on the server:

```bash
cd /home/ubuntu/civilaura

# Create .env file (Copy contents from .env.example and add your secrets)
cp .env.example .env
nano .env

# Start
docker-compose up -d
```

## 6. Local Frontend Setup (How to develop locally)

**Good News:** You DO NOT need Docker on your PC for the Frontend!

1.  Your Flutter App runs natively on Windows/Android Emulator.
2.  It needs to talk to the Backend.
3.  In your Flutter config (later), we will set the API URL to:
    `https://<your-ec2-public-ip>:8000`

Result:
**[Your PC: Flutter App]**  <--- Internet ---> **[AWS: Docker Backend]**

This is a standard professional development setup.
