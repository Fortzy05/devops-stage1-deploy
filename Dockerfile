# Use an official lightweight web server
FROM nginx:alpine

# Copy all files from the current directory to Nginx’s default folder
COPY . /usr/share/nginx/html
