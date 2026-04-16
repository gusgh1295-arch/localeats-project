#!/bin/bash

# =================================================================
# LocalEats Infra Auto-Deployment Script
# =================================================================

# 1. 에러 발생 시 즉시 중단 및 실패 알림
set -e
trap 'echo -e "\n${RED}❌ 배포 중 에러가 발생하여 중단되었습니다. 로그를 확인하세요.${NC}"; exit 1' ERR

# 2. 프로젝트 루트 절대 경로 확보
ROOT_DIR=$(pwd)

# 3. 색상 정의 (터미널 가독성)
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'  # RED 변수 추가
NC='\033[0m' # No Color

echo -e "${BLUE}==================================================${NC}"
echo -e "${BLUE}🚀 [LocalEats] 인프라 전체 배포를 시작합니다.${NC}"
echo -e "${BLUE}==================================================${NC}"

# 4. 배포 순서 정의 (의존성 순서)
# 이전 디렉토리 구조에 맞춰 'stage/SG'를 'stage/Security'로 수정했습니다.
LAYERS=(
    "global/s3"
    "stage/VPC"
    "stage/SG"
    "stage/RDS"
    "stage/Redis"
    "stage/ALB"
    "stage/Monitoring"
    "stage/Application"
)

# 5. 순차 배포 루프
for LAYER in "${LAYERS[@]}"
do
    echo -e "\n${YELLOW}📍 [Step] $LAYER 계층 작업 시작${NC}"
    
    # 폴더 존재 여부 확인
    if [ ! -d "$ROOT_DIR/$LAYER" ]; then
        echo -e "${RED}❌ 에러: $LAYER 폴더를 찾을 수 없습니다.${NC}"
        exit 1
    fi

    # 해당 디렉토리로 이동
    cd "$ROOT_DIR/$LAYER"

    # 테라폼 작업 수행
    # 변경된 모듈 구조(MySQL 등)를 확실히 가져오도록 -upgrade 옵션 추가
    # 에러 발생 시 로그를 명확히 보기 위해 > /dev/null 제거
    echo -e "${GREEN}  - 초기화 중 (terraform init -upgrade)...${NC}"
    terraform init -upgrade -input=false

    echo -e "${GREEN}  - 변경 사항 적용 중 (terraform apply)...${NC}"
    # -auto-approve를 통해 yes 입력 자동화
    terraform apply -auto-approve

    echo -e "${GREEN}✅ $LAYER 배포 완료!${NC}"
    
    # 다시 루트로 복귀
    cd "$ROOT_DIR"
done

echo -e "\n${BLUE}==================================================${NC}"
echo -e "${BLUE}🎉 모든 인프라 구성이 완료되었습니다!${NC}"
echo -e "${BLUE}==================================================${NC}"

# 6. ALB Unhealthy 디버깅을 위한 팁 출력
echo -e "\n${YELLOW}💡 [Post-Deployment Tip]${NC}"
echo -e "ALB가 Unhealthy라면 다음을 확인하세요:"
echo -e "1. EC2 접속 로그: 'sudo tail -f /var/log/cloud-init-output.log'"
echo -e "2. Django/에이전트 실행 여부: 'systemctl status django-app' 또는 'ps -ef | grep gunicorn'"
echo -e "3. 헬스체크 경로: Target Group 설정의 Health Check Path가 정확한지 확인"