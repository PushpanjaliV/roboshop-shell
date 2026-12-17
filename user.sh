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
    exit 1 #if we get error: exit with error code 1,(we need to give the num other than 0)
else
    echo -e "$G You are root user $N"
fi

sudo apt update &>> $LOGFILE
VALIDATE $? "Updated apt package manager"  #VALIDATE $1 $2

sudo apt install curl -y &>> $LOGFILE
VALIDATE $? "Installed curl"  #VALIDATE $1 $2

curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash - &>> $LOGFILE
VALIDATE $? "Downloaded NodeJS 18.x repo"  #VALIDATE $1 $2

sudo apt install nodejs -y &>> $LOGFILE
VALIDATE $? "Installed NodeJS"  #VALIDATE $1 $2

id roboshop &>> "$LOGFILE"  #if roboshop user already exists, it will give exit code 0, if it doesn't exist, it will give exit code 1.
if [ $? -ne 0 ]
then
    sudo useradd roboshop &>> "$LOGFILE"  #if exit code is not equal to 0, then create roboshop user, if it already exists, it will give exit code 0.
    VALIDATE $? "Created roboshop user"
else
    echo -e "$Y roboshop user already exists. SKIPPING $N"
fi
VALIDATE $? "Created roboshop user"  #VALIDATE $1 $2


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
#I can also use mkdir -p /app command to create /app directory, if it already exists, it will not give any error.
#mkdir -p /app
#mkdir /app –> Creates /app. If it already exists, you'll get an error.
#mkdir -p /app –> Creates /app only if it doesn't exist. If it already exists, no error.

sudo curl -o /tmp/user.zip https://roboshop-builds.s3.amazonaws.com/user.zip &>> $LOGFILE
VALIDATE $? "Downloaded user.zip file"  #VALIDATE $1 $2

cd /app &>> $LOGFILE
VALIDATE $? "Changed directory to /app"  #VALIDATE $1 $2

sudo apt install unzip -y &>> $LOGFILE
VALIDATE $? "Installed unzip"  #VALIDATE $1 $2

sudo unzip -o /tmp/user.zip &>> $LOGFILE  #-o will overwrite if there is already file is present
VALIDATE $? "Unzipped user.zip file"  #VALIDATE $1 $2

sudo npm install &>> $LOGFILE
VALIDATE $? "Installed npm dependencies"  #VALIDATE $1 $2

cp /home/ubuntu/roboshop-shell/user.service /etc/systemd/system/user.service &>> $LOGFILE
VALIDATE $? "Copied user.service file to /etc/systemd/system/"  #VALIDATE $1 $2

sudo systemctl daemon-reload &>> $LOGFILE
VALIDATE $? "Reloaded systemd daemon"  #VALIDATE $1 $2

sudo systemctl enable user &>> $LOGFILE
VALIDATE $? "Enabled user service"  #VALIDATE $1 $2

sudo systemctl start user &>> $LOGFILE
VALIDATE $? "Started user service"  #VALIDATE $1 $2

cp /home/ubuntu/roboshop-shell/mongo.repo /etc/apt/sources.list.d/mongo.repo &>> $LOGFILE
VALIDATE $? "Copied mongo.repo file to /etc/apt/sources.list.d/"

sudo apt install mongodb-mongosh -y &>> $LOGFILE
VALIDATE $? "Installed mongodb-mongosh(MonogDB client)"  #VALIDATE $1 $2 
               
               #need to give the IP address of MongoDB server in place of MONGODB-SERVER-IPADDRESS, because user service is dependent on MongoDB service, so we need to import user  schema to MongoDB database.
mongosh --host MONGODB-SERVER-IPADDRESS --file /app/schema/user.js &>> $LOGFILE
VALIDATE $? "Imported user schema to MongoDB"  #VALIDATE $1 $2

sudo systemctl status user &>> $LOGFILE
VALIDATE $? "Checked status of user service"  #VALIDATE $1 $2
