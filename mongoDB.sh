
#!/bin/bash

ID=$(id -u)

R="\e[31m"
G="\e[32m"
N="\e[0m"
Y="\e[33m"

TIMESTAMP=$(date +%F-%H-%M-%S)
LOGFILE="/tmp/$(basename "$0")-$TIMESTAMP.log"

echo "Script started execution at: $TIMESTAMP" &>> "$LOGFILE"

VALIDATE() {
    if [ "$1" -eq 0 ]
    then
        echo -e "$G $2...Successfully $N"
    else
        echo -e "$R $2...Failed $N"
        exit 1
    fi
}

if [ "$ID" -ne 0 ]
then
    echo -e "$R ERROR: Please run this script as root or with sudo $N"
    exit 1
else
    echo -e "$G You are root user $N"
fi

# Install prerequisites
apt-get update &>> "$LOGFILE"
VALIDATE $? "Updated APT packages"

apt-get install -y curl gnupg &>> "$LOGFILE"
VALIDATE $? "Installed prerequisites"

# Add MongoDB signing key
mkdir -p /etc/apt/keyrings

curl -fsSL https://pgp.mongodb.com/server-8.0.asc | gpg --dearmor --yes -o /etc/apt/keyrings/mongodb-server-8.0.gpg

VALIDATE $? "Added MongoDB signing key"

chmod 644 /etc/apt/keyrings/mongodb-server-8.0.gpg

# Add MongoDB repository
echo "deb [ arch=amd64 signed-by=/etc/apt/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/ubuntu noble/mongodb-org/8.0 multiverse" > /etc/apt/sources.list.d/mongodb-org-8.0.list

VALIDATE $? "Added MongoDB repository"

# Update package list
apt-get update &>> "$LOGFILE"
VALIDATE $? "Updated package list"

# Install MongoDB
apt-get install -y mongodb-org &>> "$LOGFILE"
VALIDATE $? "Installed MongoDB"

# Enable MongoDB service
systemctl enable mongod &>> "$LOGFILE"
VALIDATE $? "Enabled MongoDB service"

# Start MongoDB service
systemctl start mongod &>> "$LOGFILE"
VALIDATE $? "Started MongoDB service"

# Check configuration file
if [ ! -f /etc/mongod.conf ]
then
    echo -e "$R MongoDB configuration file not found $N"
    exit 1
fi

# Configure MongoDB
# Keep localhost binding for now.
# We will configure remote access later.

echo -e "$G MongoDB installation completed successfully $N"
