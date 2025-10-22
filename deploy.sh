#!/bin/bash
# ===============================
# Automated Deployment Script
# ===============================

set -e  # Exit on any error
trap 'echo "❌ Deployment failed at line $LINENO"; exit 1;' ERR

# -------------------------------
# Logging
# -------------------------------
LOG_FILE="deploy.log"
echo "🚀 Starting deployment at $(date)" | tee -a $LOG_FILE

# -------------------------------
# User Inputs
# -------------------------------
read -p "Enter your Git repository URL: " REPO_URL
read -p "Enter your Personal Access Token: " TOKEN
read -p "Enter remote server username: " REMOTE_USER
read -p "Enter remote server IP: " REMOTE_IP
read -p "Enter SSH key path (e.g., ~/.ssh/id_rsa): " SSH_KEY
read -p "Enter application port (e.g., 8080): " APP_PORT

# Input validation
if [[ -z "$REPO_URL" || -z "$TOKEN" || -z "$REMOTE_USER" || -z "$REMOTE_IP" || -z "$SSH_KEY" || -z "$APP_PORT" ]]; then
    echo "⚠️  Missing required input. Exiting." | tee -a $LOG_FILE
    exit 1
fi

# -------------------------------
# Clone Repo
# -------------------------------
if [ -d "app" ]; then
    echo "⚠️  Existing repo found. Pulling latest changes..." | tee -a $LOG_FILE
    cd app && git pull || cd ..
else
    echo "📥 Cloning repository..." | tee -a $LOG_FILE
    git clone "$REPO_URL" app
fi

cd app || exit

# -------------------------------
# SSH Connectivity Test
# -------------------------------
echo "🔍 Testing SSH connectivity..." | tee -a ../$LOG_FILE
ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no "$REMOTE_USER@$REMOTE_IP" "echo ✅ SSH connected successfully" || {
    echo "❌ SSH connection failed." | tee -a ../$LOG_FILE
    exit 1
}

# -------------------------------
# Server Preparation
# -------------------------------
echo "🧩 Preparing remote server..." | tee -a ../$LOG_FILE
ssh -i "$SSH_KEY" "$REMOTE_USER@$REMOTE_IP" <<EOF
sudo apt-get update -y
sudo apt-get install -y docker.io nginx
sudo usermod -aG docker $USER
sudo systemctl enable docker
sudo systemctl start docker
EOF

# -------------------------------
# Docker Deployment
# -------------------------------
echo "🐳 Deploying Docker container..." | tee -a ../$LOG_FILE
scp -i "$SSH_KEY" -r . "$REMOTE_USER@$REMOTE_IP:/home/$REMOTE_USER/app"

ssh -i "$SSH_KEY" "$REMOTE_USER@$REMOTE_IP" <<EOF
cd /home/$REMOTE_USER/app
sudo docker build -t my-nginx-app .
sudo docker stop my-nginx-app || true
sudo docker rm my-nginx-app || true
sudo docker run -d -p $APP_PORT:80 --name my-nginx-app my-nginx-app
EOF

# -------------------------------
# Nginx Reverse Proxy Setup
# -------------------------------
echo "🧭 Configuring Nginx reverse proxy..." | tee -a ../$LOG_FILE
ssh -i "$SSH_KEY" "$REMOTE_USER@$REMOTE_IP" <<EOF
sudo bash -c 'cat > /etc/nginx/sites-available/myapp <<NGINXCONF
server {
    listen 80;
    server_name _;
    location / {
        proxy_pass http://localhost:$APP_PORT;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
}
NGINXCONF'

sudo ln -sf /etc/nginx/sites-available/myapp /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
EOF

# -------------------------------
# Validation
# -------------------------------
echo "✅ Validating deployment..." | tee -a ../$LOG_FILE
ssh -i "$SSH_KEY" "$REMOTE_USER@$REMOTE_IP" <<EOF
sudo systemctl status docker --no-pager
sudo docker ps
sudo systemctl status nginx --no-pager
EOF

echo "🎉 Deployment completed successfully!" | tee -a ../$LOG_FILE
