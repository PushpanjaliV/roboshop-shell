
#!/bin/bash

ID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

MONGODB_HOST=mongodb.daws76s.online

TIMESTAMP=$(date +%F-%H-%M-%S)
LOGFILE="/tmp/$0-$TIMESTAMP.log"

echo "script started executing at $TIMESTAMP" &>> "$LOGFILE"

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
    echo -e "$R ERROR:: Please run this script with root access $N"
    exit 1
else
    echo "You are root user"
fi

# Download MySQL repository configuration
curl -o /tmp/mysql-apt-config.deb https://dev.mysql.com/get/mysql-apt-config_0.8.40-1_all.deb

VALIDATE $? "Downloaded MySQL repository"

# Configure MySQL repository
dpkg -i /tmp/mysql-apt-config.deb

VALIDATE $? "Configured MySQL repository"

# Update package list
apt update &>> "$LOGFILE"

VALIDATE $? "Updated package list"

# Install MySQL Server
apt install mysql-server -y &>> "$LOGFILE"

VALIDATE $? "Installing MySQL Server"

# Enable MySQL Server
systemctl enable mysql

VALIDATE $? "Enabling MySQL Server"

# Start MySQL Server
systemctl start mysql

VALIDATE $? "Starting MySQL Server"

# Configure MySQL security
mysql_secure_installation
