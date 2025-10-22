🚀 DevOps Stage 1 - Automated Deployment Script
📋 Overview

This project is part of the HNG DevOps Internship (Stage 1).
It automates the deployment of a Dockerized web application on a remote Linux server using a Bash script.

⚙️ Features

Automated SSH connection and remote setup

Docker installation and service verification

Repository cloning and branch selection

Docker container build and deployment

Port and health validation

Nginx reverse proxy setup for public access

Logging and error handling

🧰 Tools Used

Bash (Shell scripting)

Docker / Docker Compose

Nginx

Linode Cloud Server

Git & GitHub

🚀 Deployment

You can view the deployed static site here:
👉 http://172.236.13.194/

🗂️ File Structure
├── deploy.sh             # Main automation script
├── Dockerfile            # Container definition
├── index.html            # Web page served by Nginx
└── README.md             # Project documentation

💡 Usage

Make sure your Linode instance is running and Docker is installed.
Then execute:

chmod +x deploy.sh
./deploy.sh


The script will:

Ask for your GitHub repo, PAT, and SSH details

Clone your repo

Connect to your remote server

Build and run your container

Configure Nginx reverse proxy

👨‍💻 Author

Omorodion Fortune Frank
Frontend Developer | DevOps Enthusiast
🔗 GitHub
