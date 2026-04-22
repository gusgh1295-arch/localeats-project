#!/bin/bash
# ============================================================
#  LocalEats - EC2 Runtime Init Script (Terraform templatefile 용)
#  AMI에 이미 패키지가 설치되어 있으므로
#  이 스크립트는 Secrets Manager에서 민감값을 가져와
#  .env를 작성하고 서비스를 시작하는 역할만 합니다.
#
#  Terraform templatefile() 로 주입되는 비민감 변수:
#    db_host, db_readonly_host
#    db_name, db_user, db_readonly_user
#    debug, allowed_hosts, alb_dns
#    DB_SECRET_ARN, APP_SECRET_ARN
# ============================================================

set -e
exec > /var/log/runtime_init.log 2>&1
echo "===== 런타임 초기화 시작: $(date) ====="

# ── 비민감 인프라 변수 (Terraform 주입) ──────────────────────
DB_HOST_ONLY=$(echo "${db_host}" | cut -d: -f1)
DB_READONLY_HOST_ONLY=$(echo "${db_readonly_host}" | cut -d: -f1)

# IMDSv2로 Private IP 추출
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/local-ipv4)

# ── Secrets Manager에서 민감값 로드 ─────────────────────────
REGION="ap-northeast-2"

get_secret_value() {
  local secret_json="$1"
  local key="$2"
  local default="$3"
  echo "$secret_json" | python3 -c \
    "import sys,json; d=json.load(sys.stdin); print(d.get('$key','$default'))" \
    2>/dev/null || echo "$default"
}

# DB 시크릿 (Aurora 자동 생성)
DB_SECRET_JSON=$(aws secretsmanager get-secret-value \
    --region "$REGION" \
    --secret-id "${DB_SECRET_ARN}" \
    --query SecretString \
    --output text 2>/dev/null || echo "{}")
DB_PASSWORD=$(get_secret_value "$DB_SECRET_JSON" "password" "")

# 앱 시크릿
APP_SECRET_JSON=$(aws secretsmanager get-secret-value \
    --region "$REGION" \
    --secret-id "${APP_SECRET_ARN}" \
    --query SecretString \
    --output text 2>/dev/null || echo "{}")
DJANGO_SECRET_KEY=$(get_secret_value  "$APP_SECRET_JSON" "SECRET_KEY"           "CHANGE_ME")
DB_READONLY_PW=$(get_secret_value     "$APP_SECRET_JSON" "DB_READONLY_PASSWORD" "")
NAVER_CLIENT_ID=$(get_secret_value    "$APP_SECRET_JSON" "NAVER_CLIENT_ID"      "")
NAVER_CLIENT_SECRET=$(get_secret_value "$APP_SECRET_JSON" "NAVER_CLIENT_SECRET" "")
KAKAO_API_KEY=$(get_secret_value      "$APP_SECRET_JSON" "KAKAO_REST_API_KEY"   "")

# ── .env 파일 작성 ───────────────────────────────────────────
PROJECT_ROOT="/home/ec2-user/localeats"
ENV_FILE="$PROJECT_ROOT/.env"

cat > "$ENV_FILE" <<ENVEOF
SECRET_KEY=$DJANGO_SECRET_KEY
DEBUG=${debug}
ALLOWED_HOSTS=${allowed_hosts},$PRIVATE_IP,127.0.0.1,localhost
CSRF_TRUSTED_ORIGINS=https://${alb_dns}
SITE_URL=https://${alb_dns}

DB_ENGINE=django.db.backends.mysql
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD=$DB_PASSWORD
DB_HOST=$DB_HOST_ONLY
DB_PORT=3306

DB_READONLY_HOST=$DB_READONLY_HOST_ONLY
DB_READONLY_USER=${db_readonly_user}
DB_READONLY_PASSWORD=$DB_READONLY_PW
DB_READONLY_PORT=3306

MEDIA_ROOT=$PROJECT_ROOT/media
NAVER_CLIENT_ID=$NAVER_CLIENT_ID
NAVER_CLIENT_SECRET=$NAVER_CLIENT_SECRET
KAKAO_REST_API_KEY=$KAKAO_API_KEY
ENVEOF

chmod 600 "$ENV_FILE"
chown ec2-user:ec2-user "$ENV_FILE"

# ── Django 마무리 작업 ───────────────────────────────────────
sudo -u ec2-user -i <<'EOF'
cd /home/ec2-user/localeats
source venv/bin/activate
python3 manage.py collectstatic --noinput
python3 manage.py migrate --noinput
EOF

# ── 서비스 시작 ──────────────────────────────────────────────
systemctl enable httpd
systemctl restart httpd

echo "===== 런타임 초기화 완료: $(date) ====="
