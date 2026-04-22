#!/bin/bash

# 1. 시스템 패키지 설치 (MariaDB 클라이언트 및 개발 헤더)
dnf install -y mariadb105 mariadb105-devel gcc python3-devel httpd mod_wsgi

# 2. 환경 변수 가공 (포트 번호 제거 및 인스턴스 IP 추출 추가)
DB_HOST_ONLY=$(echo "${db_host}" | cut -d: -f1)
DB_READONLY_HOST_ONLY=$(echo "${db_readonly_host}" | cut -d: -f1)

# [수정] IMDSv2를 이용해 현재 인스턴스의 Private IP 추출
TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
PRIVATE_IP=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" -s http://169.254.169.254/latest/meta-data/local-ipv4)

# 3. 프로젝트 경로 및 설정
PROJECT_ROOT="/home/ec2-user/localeats"
ENV_FILE="$${PROJECT_ROOT}/.env"

# 4. .env 파일 생성
# [수정] ALLOWED_HOSTS에 변수로 받은 호스트와 현재 추출한 PRIVATE_IP를 합침
cat <<EOF > $ENV_FILE
SECRET_KEY=${django_secret_key}
DEBUG=${debug}
ALLOWED_HOSTS=${allowed_hosts},$${PRIVATE_IP},127.0.0.1,localhost
CSRF_TRUSTED_ORIGINS=https://${alb_dns}
SITE_URL=https://${alb_dns}

DB_ENGINE=django.db.backends.mysql
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD=${db_password}
DB_HOST=$${DB_HOST_ONLY}
DB_PORT=3306

DB_READONLY_HOST=$${DB_READONLY_HOST_ONLY}
DB_READONLY_USER=${db_readonly_user}
DB_READONLY_PASSWORD=${db_readonly_password}
DB_READONLY_PORT=3306

MEDIA_ROOT=$${PROJECT_ROOT}/media
NAVER_CLIENT_ID=${naver_client_id}
NAVER_CLIENT_SECRET=${naver_client_secret}
KAKAO_REST_API_KEY=${kakao_api_key}
EOF

# 5. 권한 설정
chown -R ec2-user:ec2-user $${PROJECT_ROOT}
chmod 711 /home/ec2-user
chmod -R 755 $${PROJECT_ROOT}
chmod 644 $ENV_FILE
usermod -a -G ec2-user apache

# 6. SELinux 설정
setsebool -P httpd_enable_homedirs 1
setsebool -P httpd_can_network_connect 1
setsebool -P httpd_can_network_connect_db 1
chcon -R -t httpd_sys_content_t $${PROJECT_ROOT}

# 7. Django 마무리 작업 (가상환경 진입)
sudo -u ec2-user -i <<'EOF'
cd /home/ec2-user/localeats
source venv/bin/activate
python3 manage.py collectstatic --noinput
python3 manage.py migrate --noinput
EOF

# 8. 서버 재시작
systemctl enable httpd
systemctl restart httpd
