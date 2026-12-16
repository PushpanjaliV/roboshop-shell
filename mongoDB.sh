#!/bin/bash

ID=$(id -u)

R="\e[31m"
G="\e[32m"
N="\e[0m"
Y="\e[33m"

TIMESTAMP=$(date +%F-%H-%M-%S)
LOGFILE="/tmp/$0-$TIMESTAMP.log"

echo "Script started execution at: $TIMESTAMP" &>> $LOGFILE

VALIDATE(){
    if([ $1 -eq 0 ])
    then
        echo -e "$G $2...Successfully $N"
    else
        echo -e "$R $2...Failed $N"
        exit 1
    fi
}

if([ $ID -ne 0 ])
then
    echo -e "$R ERROR:Please run this script as root or with sudo $N"
    exit 1 #if we get error exit with error code 1, we need to give the num other than 0
else
    echo -e "$G You are root user $N"
fi

#cp mongo.repo /etc/yum.repos.d/ ---for centos and redhat
cp mongo.repo /etc/apt/sources.list.d/ &>> $LOGFILE #--for ubuntu and debian

VALIDATE $? "Copied mongo.repo file to /etc/apt/sources.list.d/"  #VALIDATE $1 $2

sudo apt update
sudo apt install mongodb-org -y &>> $LOGFILE

VALIDATE $? "Installed MongoDB"  #VALIDATE $1 $2

systemctl enable mongod &>> $LOGFILE

VALIDATE $? "Enabled MongoDB service"  #VALIDATE $1 $2

systemctl start mongod &>> $LOGFILE

VALIDATE $? "Started MongoDB service"  #VALIDATE $1 $2

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf &>> $LOGFILE  #-i is for permanent change in the file, -e is for temporary change in the file.

VALIDATE $? "Updated bindIp in /etc/mongod.conf file(Remote access to MongoDB)"  #VALIDATE $1 $2

systemctl restart mongod &>> $LOGFILE

VALIDATE $? "Restarted MongoDB service"  #VALIDATE $1 $2

#use this command to run this script: sudo bash mongoDB.sh  #bash is used to run the script and mongoDB.sh is the script name