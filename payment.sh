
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

# Install Python and required packages
apt-get update -y &>> "$LOGFILE"
VALIDATE $? "Updating Ubuntu packages"

apt-get install python3 python3-pip python3-dev python3-venv build-essential unzip curl -y &>> "$LOGFILE"
VALIDATE $? "Installing Python and required packages"

# Add application user
id roboshop &>> "$LOGFILE"
if [ $? -ne 0 ]; then
    useradd roboshop
fi
VALIDATE $? "Adding application user"

# Create application directory
mkdir -p /app
VALIDATE $? "Creating application directory"

# Download application code
curl -L -o /tmp/payment.zip https://roboshop-builds.s3.amazonaws.com/payment.zip &>> "$LOGFILE"
VALIDATE $? "Downloading Payment application"

# Extract application
cd /app
unzip -o /tmp/payment.zip &>> "$LOGFILE"
VALIDATE $? "Extracting Payment application"

# Create Python virtual environment
python3 -m venv /app/venv &>> "$LOGFILE"
VALIDATE $? "Creating Python virtual environment"

# Install application dependencies
/app/venv/bin/pip install -r /app/requirements.txt &>> "$LOGFILE"
VALIDATE $? "Installing application dependencies"

# Copy payment service file
cp /home/ubuntu/roboshop-shell/payment.service /etc/systemd/system/payment.service
VALIDATE $? "Copying Payment service file"

# Set application permissions
chown -R roboshop:roboshop /app
VALIDATE $? "Setting application permissions"

# Load and start service
systemctl daemon-reload
VALIDATE $? "Reloading systemd"

systemctl enable payment
VALIDATE $? "Enabling Payment service"

systemctl start payment
VALIDATE $? "Starting Payment service"

# How to execute this script:
# 1. Make the script executable: `chmod +x payment.sh`
# 2. Run the script with root privileges: `sudo bash payment.sh`
# 3. verify the status of the payment service: `systemctl status payment`
# 4. check the logs for any errors: `journalctl -u payment -f`
