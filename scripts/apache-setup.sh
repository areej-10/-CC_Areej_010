#!/bin/bash
set -e

# Update system
yum update -y

# Install Apache
yum install httpd -y

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

# Get metadata token (IMDSv2)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

# Get instance metadata
PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/local-ipv4)
PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-ipv4)
PUBLIC_DNS=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-hostname)
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id)
HOSTNAME=$(hostname)

# Create custom HTML page
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Backend Web Server - $HOSTNAME</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            padding: 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }
        .container {
            background: rgba(255, 255, 255, 0.95);
            padding: 40px;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            max-width: 800px;
            width: 90%;
        }
        h1 {
            color: #667eea;
            text-align: center;
            margin-bottom: 30px;
            font-size: 2.5em;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.1);
        }
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin: 20px 0;
        }
        .info {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            color: white;
        }
        .label {
            font-weight: bold;
            color: #ffd700;
            display: block;
            margin-bottom: 8px;
            font-size: 0.9em;
            text-transform: uppercase;
            letter-spacing: 1px;
        }
        .value {
            font-size: 1.1em;
            word-break: break-all;
        }
        .status {
            text-align: center;
            padding: 20px;
            background: #4caf50;
            color: white;
            border-radius: 10px;
            margin-top: 20px;
            font-size: 1.3em;
            font-weight: bold;
        }
        .footer {
            text-align: center;
            margin-top: 30px;
            color: #666;
            font-size: 0.9em;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 Backend Web Server</h1>
        
        <div class="info-grid">
            <div class="info">
                <span class="label">🖥️ Hostname</span>
                <span class="value">$HOSTNAME</span>
            </div>
            
            <div class="info">
                <span class="label">🆔 Instance ID</span>
                <span class="value">$INSTANCE_ID</span>
            </div>
            
            <div class="info">
                <span class="label">🔒 Private IP</span>
                <span class="value">$PRIVATE_IP</span>
            </div>
            
            <div class="info">
                <span class="label">🌐 Public IP</span>
                <span class="value">$PUBLIC_IP</span>
            </div>
            
            <div class="info">
                <span class="label">🔗 Public DNS</span>
                <span class="value">$PUBLIC_DNS</span>
            </div>
            
            <div class="info">
                <span class="label">⏰ Deployed At</span>
                <span class="value">$(date '+%Y-%m-%d %H:%M:%S %Z')</span>
            </div>
        </div>
        
        <div class="status">
            ✅ Server Active and Running
        </div>
        
        <div class="footer">
            <p>📦 Managed by Terraform | Assignment 2</p>
            <p>🎓 Cloud Computing Course</p>
        </div>
    </div>
</body>
</html>
EOF

# Set permissions
chmod 644 /var/www/html/index.html
chown apache:apache /var/www/html/index.html

echo "Apache setup completed successfully!"