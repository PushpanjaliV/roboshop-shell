#!/bin/bash

ID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

CART_HOST=<CART-SERVER-IPADDRESS>
MYSQL_HOST=<MYSQL-SERVER-IPADDRESS>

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

# Install Maven (Maven also installs Java)
apt update &>> "$LOGFILE"
VALIDATE $? "Updating package list"

apt install maven -y &>> "$LOGFILE"
VALIDATE $? "Installing Maven"

# Add application user

id roboshop &>> "$LOGFILE"  #if roboshop user already exists, it will give exit code 0, if it doesn't exist, it will give exit code 1.
if [ $? -ne 0 ]
then
    sudo useradd roboshop &>> "$LOGFILE"  #if exit code is not equal to 0, then create roboshop user, if it already exists, it will give exit code 0.
    VALIDATE $? "Created roboshop user"
else
    echo -e "$Y roboshop user already exists. SKIPPING $N"
fi
VALIDATE $? "Created roboshop user"  #VALIDATE $1 $2

# Create app directory
 # -d checks whether a directory exists.
 # ! -d means the directory does not exist.
 # If it doesn't exist, create it.
 # Otherwise, skip creation.
if [ ! -d /app ]
then
    mkdir /app &>> "$LOGFILE"
    VALIDATE $? "Created /app directory"
else
    echo -e "$Y /app directory already exists. SKIPPING $N"
fi
VALIDATE $? "Created /app directory"  #VALIDATE $1 $2

# Download application code
curl -L -o /tmp/shipping.zip https://roboshop-builds.s3.amazonaws.com/shipping.zip
VALIDATE $? "Downloading shipping application"

# Extract application
cd /app
VALIDATE $? "Moving to app directory"

apt install unzip -y &>> "$LOGFILE"
VALIDATE $? "Installing unzip"

unzip -o /tmp/shipping.zip &>> "$LOGFILE"
VALIDATE $? "Extracting shipping application"

# Build application
cd /app
mvn clean package &>> "$LOGFILE"
VALIDATE $? "Building shipping application"

# Rename jar file
mv target/shipping-1.0.jar shipping.jar
VALIDATE $? "Renaming shipping jar file"

# Give application user access
chown -R roboshop:roboshop /app
VALIDATE $? "Changing app directory ownership"

# Copy shipping service file
cp /home/ubuntu/roboshop-shell/shipping.service /etc/systemd/system/shipping.service

VALIDATE $? "Copied shipping service file"

# Load systemd service
systemctl daemon-reload

VALIDATE $? "Reloading systemd"

# Enable shipping service
systemctl enable shipping

VALIDATE $? "Enabling shipping service"

# Start shipping service
systemctl start shipping

VALIDATE $? "Starting shipping service"

# Install MySQL client
apt install default-mysql-client -y &>> "$LOGFILE"
VALIDATE $? "Installing MySQL client"

# Load shipping schema
mysql -h "$MYSQL_HOST" -uroot -p < /app/schema/shipping.sql
VALIDATE $? "Loading shipping schema"

# Restart shipping service
systemctl restart shipping
VALIDATE $? "Restarting shipping service"

