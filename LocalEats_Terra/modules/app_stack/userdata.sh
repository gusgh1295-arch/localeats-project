#!/bin/bash
# ============================================================
#  LocalEats - EC2 User Data Script (AMI 구성용)
#  AMI     : Amazon Linux 2023 (kernel-6.1)
#  Region  : ap-northeast-2
#  ※ CI/CD(CodeDeploy) 설정은 cicd_deploy.sh 참고
# ============================================================

set -xe
exec > /var/log/userdata.log 2>&1
echo "===== EC2 초기화 시작: $(date) ====="


# ============================================================
# 1. 시스템 업데이트
# ============================================================
echo "[1/8] 시스템 패키지 업데이트"
dnf update -y
dnf install -y gcc git curl wget unzip tar make openssl-devel bzip2-devel libffi-devel


# ============================================================
# 2. Python 3.11 설치
# ============================================================
echo "[2/8] Python 3.11 설치"
dnf install -y python3.11 python3.11-pip python3.11-devel
alternatives --install /usr/bin/python3 python3 /usr/bin/python3.11 1
alternatives --set python3 /usr/bin/python3.11
python3 --version


# ============================================================
# 3. Nginx 1.24 설치
# ============================================================
echo "[3/8] Nginx 설치"
dnf install -y nginx
systemctl enable nginx


# ============================================================
# 4. CloudWatch Agent 설치  (모니터링)
# ============================================================
echo "[4/8] CloudWatch Agent 설치"
dnf install -y amazon-cloudwatch-agent

cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json << 'EOF'
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/nginx/access.log",
            "log_group_name": "/localeats/nginx/access",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/nginx/error.log",
            "log_group_name": "/localeats/nginx/error",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/gunicorn/error.log",
            "log_group_name": "/localeats/gunicorn/error",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/userdata.log",
            "log_group_name": "/localeats/ec2/userdata",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  },
  "metrics": {
    "metrics_collected": {
      "cpu": { "measurement": ["cpu_usage_idle", "cpu_usage_user"], "metrics_collection_interval": 60 },
      "mem": { "measurement": ["mem_used_percent"], "metrics_collection_interval": 60 },
      "disk": { "measurement": ["disk_used_percent"], "metrics_collection_interval": 60 }
    }
  }
}
EOF

systemctl enable amazon-cloudwatch-agent
systemctl start amazon-cloudwatch-agent


# ============================================================
# 5. AWS X-Ray Daemon 설치  (분산 추적)
# ============================================================
echo "[5/8] X-Ray Daemon 설치"
wget https://s3.ap-northeast-2.amazonaws.com/aws-xray-assets.ap-northeast-2/xray-daemon/aws-xray-daemon-3.x.rpm
rpm -ivh aws-xray-daemon-3.x.rpm
systemctl enable xray
systemctl start xray


# ============================================================
# 6. Prometheus Node Exporter 설치  (Prometheus/Grafana 연동)
# ============================================================
echo "[6/8] Prometheus Node Exporter 설치"
useradd --no-create-home --shell /bin/false prometheus || true

NODE_EXPORTER_VER="1.8.0"
wget https://github.com/prometheus/node_exporter/releases/download/v${NODE_EXPORTER_VER}/node_exporter-${NODE_EXPORTER_VER}.linux-amd64.tar.gz
tar xzf node_exporter-${NODE_EXPORTER_VER}.linux-amd64.tar.gz
cp node_exporter-${NODE_EXPORTER_VER}.linux-amd64/node_exporter /usr/local/bin/
chown prometheus:prometheus /usr/local/bin/node_exporter

cat > /etc/systemd/system/node_exporter.service << 'EOF'
[Unit]
Description=Prometheus Node Exporter
After=network.target

[Service]
User=prometheus
ExecStart=/usr/local/bin/node_exporter
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable node_exporter
systemctl start node_exporter


# ============================================================
# 7. EFS 마운트 유틸 설치  (공유 스토리지)
# ============================================================
# echo "[7/8] EFS Utils 설치"
# dnf install -y amazon-efs-utils
# mkdir -p /mnt/efs/media
# mount -t efs -o tls <EFS_ID>:/ /mnt/efs/media  ← 실제 EFS ID 입력 후 주석 해제


# ============================================================
# 8. Gunicorn + Nginx 설정
# ============================================================
echo "[8/8] Gunicorn / Nginx 서비스 설정"

mkdir -p /var/log/gunicorn
chown ec2-user:ec2-user /var/log/gunicorn

cat > /etc/systemd/system/gunicorn.service << 'EOF'
[Unit]
Description=LocalEats Gunicorn Daemon
After=network.target

[Service]
User=ec2-user
Group=ec2-user
WorkingDirectory=/home/ec2-user/localeats
EnvironmentFile=/home/ec2-user/localeats/.env
ExecStart=/usr/local/bin/gunicorn \
    --workers 3 \
    --bind unix:/run/gunicorn.sock \
    --timeout 120 \
    --access-logfile /var/log/gunicorn/access.log \
    --error-logfile /var/log/gunicorn/error.log \
    config.wsgi:application
ExecReload=/bin/kill -s HUP $MAINPID
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/nginx/conf.d/localeats.conf << 'EOF'
server {
    listen 80;
    server_name _;

    location /static/ {
        alias /home/ec2-user/localeats/staticfiles/;
    }

    location /media/ {
        alias /mnt/efs/media/;
    }

    location / {
        proxy_pass http://unix:/run/gunicorn.sock;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

systemctl daemon-reload
systemctl enable gunicorn
systemctl restart nginx

# SSM Agent (Amazon Linux 2023 기본 내장)
systemctl enable amazon-ssm-agent
systemctl start amazon-ssm-agent

echo ""
echo "===== EC2 AMI 구성 완료: $(date) ====="
echo ""
echo "[ 설치된 서비스 ]"
echo "  - Python       : $(python3 --version)"
echo "  - Nginx        : $(nginx -v 2>&1)"
echo "  - CloudWatch   : $(systemctl is-active amazon-cloudwatch-agent)"
echo "  - X-Ray        : $(systemctl is-active xray)"
echo "  - Node Exporter: $(systemctl is-active node_exporter)"
echo "  - SSM Agent    : $(systemctl is-active amazon-ssm-agent)"
echo ""
echo "  ※ CI/CD 설정은 scripts/cicd_deploy.sh 실행"
