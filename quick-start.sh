#!/bin/bash

##############################################
# n8n 빠른 시작 스크립트
# 라즈베리파이에서 n8n을 빠르게 설정하고 실행합니다
##############################################

# 색상 코드
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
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

log_success() {
    echo -e "${CYAN}✔${NC} $1"
}

# 환영 메시지
clear
echo -e "${CYAN}"
cat << "EOF"
╔═══════════════════════════════════════════════╗
║                                               ║
║   라즈베리파이 n8n 자동화 프로젝트          ║
║   빠른 시작 스크립트                         ║
║                                               ║
╚═══════════════════════════════════════════════╝
EOF
echo -e "${NC}"

# 시스템 확인
log_step "시스템 확인 중..."

# Docker 확인
if ! command -v docker &> /dev/null; then
    log_error "Docker가 설치되지 않았습니다."
    echo ""
    echo "Docker를 설치하시겠습니까? (y/N)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        log_info "Docker 설치 중..."
        curl -fsSL https://get.docker.com -o get-docker.sh
        sudo sh get-docker.sh
        sudo usermod -aG docker $USER
        rm get-docker.sh
        log_success "Docker 설치 완료"
        log_warn "변경사항 적용을 위해 로그아웃 후 다시 로그인하세요."
        exit 0
    else
        log_error "Docker가 필요합니다. 스크립트를 종료합니다."
        exit 1
    fi
else
    log_success "Docker 설치됨"
fi

# Docker Compose 확인
if ! command -v docker-compose &> /dev/null; then
    log_error "Docker Compose가 설치되지 않았습니다."
    echo ""
    echo "Docker Compose를 설치하시겠습니까? (y/N)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        log_info "Docker Compose 설치 중..."
        sudo apt install -y docker-compose
        log_success "Docker Compose 설치 완료"
    else
        log_error "Docker Compose가 필요합니다. 스크립트를 종료합니다."
        exit 1
    fi
else
    log_success "Docker Compose 설치됨"
fi

# .env 파일 확인
log_step ".env 파일 설정"

if [ ! -f .env ]; then
    log_warn ".env 파일이 없습니다. 생성합니다..."
    cp .env.example .env

    # 암호화 키 생성
    if command -v openssl &> /dev/null; then
        ENCRYPTION_KEY=$(openssl rand -hex 32)
        sed -i "s/your_encryption_key_here_32_characters_minimum/$ENCRYPTION_KEY/" .env
        log_success "암호화 키 자동 생성됨"
    fi

    # IP 주소 자동 설정
    LOCAL_IP=$(hostname -I | awk '{print $1}')
    if [ -n "$LOCAL_IP" ]; then
        sed -i "s|http://localhost:5678/|http://$LOCAL_IP:5678/|" .env
        log_success "Webhook URL이 $LOCAL_IP로 설정됨"
    fi

    log_warn "중요: .env 파일에서 비밀번호를 변경하세요!"
    echo ""
    echo ".env 파일을 지금 편집하시겠습니까? (y/N)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        nano .env
    fi
else
    log_success ".env 파일 존재"
fi

# 데이터 디렉토리 생성
log_step "데이터 디렉토리 생성"
mkdir -p n8n-data
log_success "데이터 디렉토리 생성 완료"

# Docker 이미지 다운로드
log_step "n8n Docker 이미지 다운로드 중..."
docker-compose pull
if [ $? -eq 0 ]; then
    log_success "이미지 다운로드 완료"
else
    log_error "이미지 다운로드 실패"
    exit 1
fi

# n8n 시작
log_step "n8n 시작 중..."
docker-compose up -d
if [ $? -eq 0 ]; then
    log_success "n8n 시작 완료"
else
    log_error "n8n 시작 실패"
    exit 1
fi

# 시작 대기
log_info "n8n이 완전히 시작될 때까지 대기 중..."
sleep 10

# 상태 확인
if docker ps | grep -q n8n; then
    log_success "n8n이 정상적으로 실행 중입니다!"
else
    log_error "n8n 컨테이너가 실행되지 않았습니다."
    log_info "로그를 확인하세요: docker-compose logs n8n"
    exit 1
fi

# 완료 메시지
echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                                               ║${NC}"
echo -e "${GREEN}║           🎉 설치 완료! 🎉                   ║${NC}"
echo -e "${GREEN}║                                               ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════╝${NC}"
echo ""

# 접속 정보 표시
LOCAL_IP=$(hostname -I | awk '{print $1}')
N8N_PORT=$(grep N8N_PORT .env | cut -d '=' -f2 | tr -d ' ' || echo "5678")

echo -e "${CYAN}📍 접속 정보:${NC}"
echo -e "   로컬: http://localhost:$N8N_PORT"
echo -e "   네트워크: http://$LOCAL_IP:$N8N_PORT"
echo ""

echo -e "${CYAN}📚 다음 단계:${NC}"
echo "   1. 웹 브라우저에서 위의 주소로 접속"
echo "   2. 관리자 계정 생성 (.env의 인증 정보 사용)"
echo "   3. TUTORIAL.md를 참고하여 첫 워크플로우 만들기"
echo ""

echo -e "${CYAN}🔧 유용한 명령어:${NC}"
echo "   • 로그 확인: docker-compose logs -f n8n"
echo "   • 중지: docker-compose stop"
echo "   • 시작: docker-compose start"
echo "   • 재시작: docker-compose restart"
echo "   • 업데이트: ./scripts/update.sh"
echo "   • 백업: ./scripts/backup.sh"
echo ""

echo -e "${CYAN}📖 문서:${NC}"
echo "   • README.md - 프로젝트 개요"
echo "   • INSTALLATION.md - 상세 설치 가이드"
echo "   • TUTORIAL.md - 실전 튜토리얼"
echo "   • docs/troubleshooting.md - 문제 해결"
echo ""

log_info "Happy Automating! 🚀"

exit 0
