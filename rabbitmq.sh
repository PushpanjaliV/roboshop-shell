
#!/bin/bash

ID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

TIMESTAMP=$(date +%F-%H-%M-%S)
LOGFILE="/tmp/$0-$TIMESTAMP.log"

echo "script started executing at $TIMESTAMP" &>> "$LOGFILE"

VALIDATE() {
    if [ $1 -ne 0 ]; then
        echo -e "$2 ... $R FAILED $N"
        exit 1
    else
        echo -e "$2 ... $G SUCCESS $N"
    fi
}

if [ $ID -ne 0 ]; then
    echo -e "$R ERROR:: Please run this script with root access $N"
    exit 1
else
    echo "You are root user"
fi

# Install required packages

apt-get update -y &>> "$LOGFILE"
VALIDATE $? "Updating apt packages"

apt-get install curl gnupg apt-transport-https -y &>> "$LOGFILE"
VALIDATE $? "Installing required packages"

# Identify Ubuntu version and architecture

CODENAME=$( . /etc/os-release && echo "$VERSION_CODENAME" )
ARCH=$(dpkg --print-architecture)

if [ "$ARCH" != "amd64" ]; then
    echo -e "$R ERROR:: This repository configuration is for amd64 architecture $N"
    exit 1
fi

# Configure RabbitMQ signing key

curl -1sLf "https://keys.openpgp.org/vks/v1/by-fingerprint/0A9AF2115F4687BD29803A206B73A36E6026DFCA" | gpg --dearmor -o /usr/share/keyrings/com.rabbitmq.team.gpg

VALIDATE $? "Configuring RabbitMQ signing key"

# Configure Erlang and RabbitMQ repositories

cat > /etc/apt/sources.list.d/rabbitmq.list <<EOF
deb [arch=amd64 signed-by=/usr/share/keyrings/com.rabbitmq.team.gpg] https://deb1.rabbitmq.com/rabbitmq-erlang/ubuntu/$CODENAME $CODENAME main
deb [arch=amd64 signed-by=/usr/share/keyrings/com.rabbitmq.team.gpg] https://deb2.rabbitmq.com/rabbitmq-erlang/ubuntu/$CODENAME $CODENAME main

deb [arch=amd64 signed-by=/usr/share/keyrings/com.rabbitmq.team.gpg] https://deb1.rabbitmq.com/rabbitmq-server/ubuntu/$CODENAME $CODENAME main
deb [arch=amd64 signed-by=/usr/share/keyrings/com.rabbitmq.team.gpg] https://deb2.rabbitmq.com/rabbitmq-server/ubuntu/$CODENAME $CODENAME main
EOF

VALIDATE $? "Configuring RabbitMQ repositories"

# Update repository information

apt-get update -y &>> "$LOGFILE"
VALIDATE $? "Updating RabbitMQ repositories"

# Install Erlang

apt-get install -y erlang-base \
    erlang-asn1 erlang-crypto erlang-eldap erlang-ftp erlang-inets \
    erlang-mnesia erlang-os-mon erlang-parsetools erlang-public-key \
    erlang-runtime-tools erlang-snmp erlang-ssl \
    erlang-syntax-tools erlang-tftp erlang-tools erlang-xmerl &>> "$LOGFILE"

VALIDATE $? "Installing Erlang"

# Install RabbitMQ

apt-get install rabbitmq-server -y &>> "$LOGFILE"
VALIDATE $? "Installing RabbitMQ server"

# Enable RabbitMQ service

systemctl enable rabbitmq-server &>> "$LOGFILE"
VALIDATE $? "Enabling RabbitMQ service"

# Start RabbitMQ service

systemctl start rabbitmq-server &>> "$LOGFILE"
VALIDATE $? "Starting RabbitMQ service"

# Create application user

rabbitmqctl add_user roboshop roboshop123 &>> "$LOGFILE"
VALIDATE $? "Creating RabbitMQ application user"

# Set permissions

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*" &>> "$LOGFILE"
VALIDATE $? "Setting RabbitMQ user permissions"

echo -e "$G RabbitMQ setup completed successfully $N"

#how to execute this script: sudo bash rabbitmq.sh
# chmod +x rabbitmq.sh
# sudo bash rabbitmq.sh
# check the status of rabbitmq service: systemctl status rabbitmq-server
# check the rabbitmq application user: sudo rabbitmqctl status
# Check the application user: sudo rabbitmqctl list_users