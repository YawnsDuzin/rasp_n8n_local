#!/bin/bash

##############################################
# n8n 백업 스크립트
# 라즈베리파이 n8n 데이터를 백업합니다
##############################################

# 설정
BACKUP_DIR="${BACKUP_DIR:-$HOME/n8n-backups}"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="n8n-backup-$DATE"
RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-30}"

# 색상 코드
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

# 백업 디렉토리 생성
log_info "백업 디렉토리 확인: $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"

# n8n 컨테이너 확인
if ! docker ps | grep -q n8n; then
    log_error "n8n 컨테이너가 실행 중이지 않습니다."
    exit 1
fi

log_info "n8n 백업 시작: $BACKUP_NAME"

# n8n 데이터 백업
log_info "n8n 데이터 디렉토리 백업 중..."
if docker exec n8n tar czf /tmp/n8n-data.tar.gz /home/node/.n8n 2>/dev/null; then
    docker cp n8n:/tmp/n8n-data.tar.gz "$BACKUP_DIR/$BACKUP_NAME.tar.gz"
    docker exec n8n rm /tmp/n8n-data.tar.gz
    log_info "데이터 백업 완료: $BACKUP_NAME.tar.gz"
else
    log_error "데이터 백업 실패"
    exit 1
fi

# 워크플로우 JSON 백업 (선택사항)
log_info "워크플로우 JSON 파일 백업 중..."
WORKFLOW_BACKUP_DIR="$BACKUP_DIR/$BACKUP_NAME-workflows"
mkdir -p "$WORKFLOW_BACKUP_DIR"

# n8n CLI로 워크플로우 내보내기
if docker exec n8n n8n export:workflow --all --output=/tmp/workflows 2>/dev/null; then
    docker cp n8n:/tmp/workflows "$WORKFLOW_BACKUP_DIR/"
    log_info "워크플로우 백업 완료"
else
    log_warn "워크플로우 내보내기 실패 (CLI 사용 불가능할 수 있음)"
fi

# 백업 파일 크기 확인
BACKUP_SIZE=$(du -h "$BACKUP_DIR/$BACKUP_NAME.tar.gz" | cut -f1)
log_info "백업 파일 크기: $BACKUP_SIZE"

# 오래된 백업 삭제
log_info "오래된 백업 정리 중 (${RETENTION_DAYS}일 이상)..."
DELETED_COUNT=$(find "$BACKUP_DIR" -name "n8n-backup-*.tar.gz" -mtime +$RETENTION_DAYS -delete -print | wc -l)
if [ "$DELETED_COUNT" -gt 0 ]; then
    log_info "$DELETED_COUNT 개의 오래된 백업 삭제됨"
else
    log_info "삭제할 오래된 백업 없음"
fi

# 백업 목록 표시
log_info "현재 백업 목록:"
ls -lh "$BACKUP_DIR"/n8n-backup-*.tar.gz 2>/dev/null | tail -5

# 완료
log_info "백업 완료!"
log_info "백업 위치: $BACKUP_DIR/$BACKUP_NAME.tar.gz"

# 복원 방법 안내
echo ""
echo "========================================="
echo "백업 복원 방법:"
echo "========================================="
echo "1. n8n 컨테이너 중지:"
echo "   docker-compose stop n8n"
echo ""
echo "2. 기존 데이터 백업 (선택사항):"
echo "   mv ./n8n-data ./n8n-data.old"
echo ""
echo "3. 백업 파일 복원:"
echo "   mkdir -p ./n8n-data"
echo "   tar xzf $BACKUP_DIR/$BACKUP_NAME.tar.gz -C ./n8n-data --strip-components=3"
echo ""
echo "4. n8n 컨테이너 시작:"
echo "   docker-compose start n8n"
echo "========================================="

exit 0
