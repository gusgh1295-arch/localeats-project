#!/bin/bash

# 1. 시스템 패키지 설치 (MariaDB 클라이언트 및 개발 헤더)
# mysql 명령어와 django mysqlclient 빌드를 위해 필수입니다.
dnf install -y mariadb105 mariadb105-devel gcc python3-devel httpd mod_wsgi

# 2. 환경 변수 가공 (포트 번호 제거 로직 추가)
# AWS RDS 엔드포인트에 포함된 :3306을 제거하여 주소만 남깁니다.
DB_HOST_ONLY=$(echo "${db_host}" | cut -d: -f1)
DB_READONLY_HOST_ONLY=$(echo "${db_readonly_host}" | cut -d: -f1)

# 3. 프로젝트 경로 및 설정
PROJECT_ROOT="/home/ec2-user/localeats"
ENV_FILE="$${PROJECT_ROOT}/.env"

# 4. .env 파일 생성
cat <<EOF > $ENV_FILE
SECRET_KEY=${django_secret_key}
DEBUG=${debug}
ALLOWED_HOSTS=${allowed_hosts}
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

# 6. SELinux 설정 (Apache가 네트워크 및 DB에 접근할 수 있도록 허용)
setsebool -P httpd_enable_homedirs 1
setsebool -P httpd_can_network_connect 1
setsebool -P httpd_can_network_connect_db 1
chcon -R -t httpd_sys_content_t $${PROJECT_ROOT}

# 7. Django 마무리 작업 (가상환경 진입)
sudo -u ec2-user -i <<'EOF'
cd /home/ec2-user/localeats
source venv/bin/activate
# 패키지 의존성 재확인 (필요시)
# pip install --upgrade pip
# pip install -r requirements.txt
python manage.py collectstatic --noinput
python manage.py migrate --noinput
EOF

# 8. 서버 재시작
systemctl enable httpd
systemctl restart httpd