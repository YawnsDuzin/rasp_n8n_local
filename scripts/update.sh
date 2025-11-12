#!/bin/bash

##############################################
# n8n 업데이트 스크립트
# 라즈베리파이에서 n8n을 최신 버전으로 업데이트합니다
##############################################

# 색상 코드
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 로그 함수
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# 현재 버전 확인
log_step "현재 n8n 버전 확인"
if docker ps | grep -q n8n; then
    CURRENT_VERSION=$(docker exec n8n n8n --version 2>/dev/null | head -1)
    log_info "현재 버전: $CURRENT_VERSION"
else
    log_warn "n8n 컨테이너가 실행 중이지 않습니다."
    CURRENT_VERSION="알 수 없음"
fi

# 사용자 확인
echo ""
log_warn "n8n을 업데이트하기 전에 백업을 수행하는 것이 좋습니다."
read -p "계속하시겠습니까? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_info "업데이트 취소됨"
    exit 0
fi

# 백업 수행
log_step "자동 백업 수행"
if [ -f "./scripts/backup.sh" ]; then
    bash ./scripts/backup.sh
    if [ $? -eq 0 ]; then
        log_info "백업 완료"
    else
        log_error "백업 실패"
        read -p "백업 없이 계속하시겠습니까? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
else
    log_warn "백업 스크립트를 찾을 수 없습니다. 백업을 건너뜁니다."
fi

# 최신 이미지 다운로드
log_step "최신 n8n 이미지 다운로드"
docker-compose pull n8n
if [ $? -ne 0 ]; then
    log_error "이미지 다운로드 실패"
    exit 1
fi

# n8n 중지 및 재시작
log_step "n8n 재시작"
docker-compose down
if [ $? -ne 0 ]; then
    log_error "n8n 중지 실패"
    exit 1
fi

docker-compose up -d
if [ $? -ne 0 ]; then
    log_error "n8n 시작 실패"
    exit 1
fi

# 시작 대기
log_info "n8n이 시작될 때까지 대기 중..."
sleep 10

# 상태 확인
log_step "업데이트 확인"
if docker ps | grep -q n8n; then
    NEW_VERSION=$(docker exec n8n n8n --version 2>/dev/null | head -1)
    log_info "업데이트된 버전: $NEW_VERSION"

    # 접속 테스트
    N8N_PORT="${N8N_PORT:-5678}"
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:$N8N_PORT | grep -q "200\|401"; then
        log_info "n8n이 정상적으로 실행 중입니다."
        log_info "접속 주소: http://$(hostname -I | awk '{print $1}'):$N8N_PORT"
    else
        log_warn "n8n 접속 확인 실패. 로그를 확인하세요."
        log_info "로그 확인: docker-compose logs n8n"
    fi
else
    log_error "n8n 컨테이너가 실행되지 않았습니다."
    log_info "로그 확인: docker-compose logs n8n"
    exit 1
fi

# 이전 이미지 정리
log_step "사용하지 않는 Docker 이미지 정리"
read -p "이전 Docker 이미지를 정리하시겠습니까? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    docker image prune -f
    log_info "이미지 정리 완료"
fi

echo ""
log_info "업데이트 완료!"
log_info "이전 버전: $CURRENT_VERSION"
log_info "현재 버전: $NEW_VERSION"

exit 0
