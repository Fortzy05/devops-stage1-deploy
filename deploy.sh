#!/bin/bash

# ============================
# DevOps Stage 1 - Deployment Script
# ============================

set -e  # Stop script on first error
LOG_FILE="deploy_$(date +%Y%m%d).log"

echo "Starting automated deployment..." | tee -a $LOG_FILE

# --- Step 1: Collect user input ---
read -p "Enter your GitHub repo URL: " REPO_URL
read -p "Enter your GitHub Personal Access Token: " PAT
read -p "Enter branch name (default: main): " BRANCH
BRANCH=${BRANCH:-main}

read -p "Enter remote server username: " USERNAME
read -p "Enter server IP address: " SERVER_IP
read -p "Enter SSH key path: " SSH_KEY
read -p "Enter application port: " APP_PORT

# --- Step 2: Clone repository ---
echo "Cloning repository..." | tee -a $LOG_FILE
if [ -d "app" ]; then
    echo "Repo already exists. Pulling latest changes..." | tee -a $LOG_FILE
    cd app && git pull origin $BRANCH
else
    git clone -b $BRANCH https://$PAT@${REPO_URL#https://} app
    cd app
fi

echo "Repository setup complete." | tee -a $LOG_FILE
