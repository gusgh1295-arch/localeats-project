#!/bin/bash
# -----------------------------------------------------------
# Golden AMI 기반 User Data (Gunicorn 실행 포함)
# -----------------------------------------------------------

# 1. 시스템 환경 변수에 런타임 인프라 정보 주입
# (Terraform에서 변수 치환이 된다고 가정합니다)
echo "DB_HOST=${DB_HOST}" >> /etc/environment
echo "REDIS_HOST=${REDIS_HOST}" >> /etc/environment
echo "MONITORING_IP=${MONITORING_IP}" >> /etc/environment

# 2. 프로필 적용 (현재 세션 및 이후 프로세스 반영)
source /etc/environment

# 3. 애플리케이션 경로 이동 및 가상환경 활성화
# (실제 경로에 맞춰 /home/ec2-user/localeats 등으로 수정하세요)
PROJECT_ROOT="/home/ec2-user/localeats"
VENV_PATH="/home/ec2-user/venv"

cd $PROJECT_ROOT
source $VENV_PATH/bin/activate

# 4. (선택사항) 기존에 실행 중일 수 있는 Gunicorn 종료
pkill -f gunicorn || true

# 5. Gunicorn 실행 코드 추가
# --bind: 모든 인터페이스(0.0.0.0)의 8000번 포트 점유
# --workers: 보통 CPU 코어 수 * 2 + 1 권장
# --daemon: 백그라운드 실행
# --access-logfile: 접속 로그 경로
# --error-logfile: 에러 로그 경로 (디버깅용 중요!)
nohup $VENV_PATH/bin/gunicorn \
    --workers 3 \
    --bind 0.0.0.0:8000 \
    --access-logfile /var/log/gunicorn-access.log \
    --error-logfile /var/log/gunicorn-error.log \
    config.wsgi:application > /dev/null 2>&1 &

# 6. 나머지 에이전트 서비스 재시작
systemctl restart node_exporter.service

# 로그 권한 설정 (ec2-user가 로그를 볼 수 있게 하려면 필요)
touch /var/log/gunicorn-access.log /var/log/gunicorn-error.log
chown ec2-user:ec2-user /var/log/gunicorn-*.log