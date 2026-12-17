#!/bin/bash

ID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

TIMESTAMP=$(date +%F-%H-%M-%S)
LOGFILE="/tmp/$0-$TIMESTAMP.log"

echo "Script started executing at: $TIMESTAMP" &>> "$LOGFILE"

VALIDATE(){
    if [ $1 -ne 0 ]
    then
        echo -e "$2 ... $R FAILED $N"
        exit 1
    else
        echo -e "$2 ... $G SUCCESS $N"
    fi
}

if [ $ID -ne 0 ]
then
    echo -e "$R ERROR: Please run this script with root access $N"
    exit 1
else
    echo "You are root user"
fi

# Install Nginx
apt update &>> "$LOGFILE"
VALIDATE $? "Updating package list"

apt install nginx -y &>> "$LOGFILE"
VALIDATE $? "Installing nginx"

# Enable Nginx
systemctl enable nginx &>> "$LOGFILE"
VALIDATE $? "Enable nginx"

# Start Nginx
systemctl start nginx &>> "$LOGFILE"
VALIDATE $? "Start nginx"

# Remove default website
rm -rf /var/www/html/*
VALIDATE $? "Removed default website"

# Download web application
curl -o /tmp/web.zip https://roboshop-builds.s3.amazonaws.com/web.zip
VALIDATE $? "Downloaded web application"

# Install unzip
apt install unzip -y &>> "$LOGFILE"
VALIDATE $? "Installing unzip"

# Extract web application
cd /var/www/html
VALIDATE $? "Moving to nginx html directory"

unzip -o /tmp/web.zip &>> "$LOGFILE"
VALIDATE $? "Unzipping web application"

# Copy RoboShop reverse proxy configuration
cp /home/ubuntu/roboshop-shell/roboshop.conf /etc/nginx/conf.d/roboshop.conf

VALIDATE $? "Copied roboshop reverse proxy configuration"

# Test Nginx configuration
nginx -t &>> "$LOGFILE"
VALIDATE $? "Testing nginx configuration"

# Restart Nginx
systemctl restart nginx &>> "$LOGFILE"
VALIDATE $? "Restarted nginx"