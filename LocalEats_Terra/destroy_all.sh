#!/bin/bash

# =================================================================
# LocalEats Infra Auto-Destruction Script
# =================================================================

set -e
trap 'echo -e "\n❌ 삭제 중 에러가 발생했습니다. 의존성 관계를 확인하세요."; exit 1' ERR

ROOT_DIR=$(pwd)

# 색상 정의
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${RED}==================================================${NC}"
echo -e "${RED}⚠️  [LocalEats] 인프라 전체 삭제를 시작합니다! (주의)${NC}"
echo -e "${RED}==================================================${NC}"

# 4. 삭제 순서 (★배포 순서의 정반대여야 합니다★)
LAYERS=(
    "stage/Application"
    "stage/Secrets"
    "stage/Monitoring"
    "stage/ALB"
    "stage/EFS"
    "stage/Redis"
    "stage/RDS"
    "stage/SG"
    "stage/VPC"
    "global/s3"
)

for LAYER in "${LAYERS[@]}"
do
    echo -e "\n${YELLOW}📍 [Step] $LAYER 계층 삭제 시작${NC}"
    
    if [ ! -d "$ROOT_DIR/$LAYER" ]; then
        echo -e "${RED}❌ 에러: $LAYER 폴더를 찾을 수 없습니다.${NC}"
        continue
    fi

    cd "$ROOT_DIR/$LAYER"

    echo -e "${RED}  - 삭제 진행 중 (terraform destroy)...${NC}"
    # -auto-approve를 넣어 삭제 확인 과정을 자동 통과시킵니다.
    terraform destroy -auto-approve || {
        echo -e "${RED}  ❌ $LAYER 삭제 중 에러 발생. 다음 계층으로 넘어갑니다...${NC}"
        continue
    }
    cd "$ROOT_DIR"
done

echo -e "\n${BLUE}==================================================${NC}"
echo -e "${BLUE}💀 모든 인프라가 완전히 삭제되었습니다.${NC}"
echo -e "${BLUE}==================================================${NC}"