#!/bin/bash

# 1. 환경 변수 설정
PROJECT_ROOT="/home/ec2-user/localeats"
ENV_FILE="$${PROJECT_ROOT}/.env" # 테라폼 변수가 아니므로 $$ 사용

# 2. .env 파일 생성 (테라폼에서 넘겨준 변수 삽입)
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
DB_HOST=${db_host}
DB_PORT=3306

DB_READONLY_HOST=${db_readonly_host}
DB_READONLY_USER=${db_readonly_user}
DB_READONLY_PASSWORD=${db_readonly_password}
DB_READONLY_PORT=3306

MEDIA_ROOT=$${PROJECT_ROOT}/media
NAVER_CLIENT_ID=${naver_client_id}
NAVER_CLIENT_SECRET=${naver_client_secret}
KAKAO_REST_API_KEY=${kakao_api_key}
EOF

# ... (이하 권한 설정 및 아파치 재시작 로직은 이전과 동일)
chown -R ec2-user:ec2-user $${PROJECT_ROOT}
chmod 711 /home/ec2-user
chmod -R 755 $${PROJECT_ROOT}
chmod 644 $ENV_FILE
usermod -a -G ec2-user apache

setsebool -P httpd_enable_homedirs 1
setsebool -P httpd_can_network_connect 1
setsebool -P httpd_can_network_connect_db 1
chcon -R -t httpd_sys_content_t $${PROJECT_ROOT}

sudo -u ec2-user -i <<'EOF'
cd /home/ec2-user/localeats
source venv/bin/activate
python manage.py collectstatic --noinput
EOF

systemctl restart httpd