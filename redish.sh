
#!/bin/bash

ID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

TIMESTAMP=$(date +%F-%H-%M-%S)
LOGFILE="/tmp/$0-$TIMESTAMP.log"
exec &>$LOGFILE  #without this line, the output will be printed on the terminal and also in the log file. With this line, the output will be printed only in the log file.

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

# Update Ubuntu packages
apt update &>> "$LOGFILE"
VALIDATE $? "Updating package list"

# Install Redis
apt install redis-server -y &>> "$LOGFILE"
VALIDATE $? "Installing Redis"

# Allow Redis to listen on network interfaces
sed -i 's/^bind .*/bind 0.0.0.0/' /etc/redis/redis.conf
VALIDATE $? "Allowing Redis network connections"

# Enable Redis service
systemctl enable redis-server &>> "$LOGFILE"
VALIDATE $? "Enabling Redis"

# Start Redis service
systemctl start redis-server &>> "$LOGFILE"
VALIDATE $? "Starting Redis"

# Restart Redis to apply configuration
systemctl restart redis-server &>> "$LOGFILE"
VALIDATE $? "Restarting Redis"
