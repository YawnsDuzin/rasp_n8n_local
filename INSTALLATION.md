# 📦 n8n 설치 가이드 - 라즈베리파이

라즈베리파이에서 n8n을 설치하는 세 가지 방법을 상세히 설명합니다.

## 목차

1. [설치 전 준비](#설치-전-준비)
2. [방법 1: Docker Compose 설치 (권장)](#방법-1-docker-compose-설치-권장)
3. [방법 2: Docker 직접 설치](#방법-2-docker-직접-설치)
4. [방법 3: npm으로 네이티브 설치](#방법-3-npm으로-네이티브-설치)
5. [초기 설정](#초기-설정)
6. [고급 설정](#고급-설정)

---

## 설치 전 준비

### 1. 라즈베리파이 OS 업데이트

```bash
# 시스템 패키지 업데이트
sudo apt update
sudo apt upgrade -y

# 필수 도구 설치
sudo apt install -y \
    git \
    curl \
    wget \
    ca-certificates \
    gnupg \
    lsb-release
```

### 2. 라즈베리파이 정보 확인

```bash
# 모델 확인
cat /proc/device-tree/model

# 메모리 확인
free -h

# 저장공간 확인
df -h

# OS 버전 확인
cat /etc/os-release
```

### 3. 고정 IP 설정 (선택사항, 권장)

```bash
# 현재 IP 확인
hostname -I

# 라우터 IP 확인
ip route | grep default

# 고정 IP 설정
sudo nano /etc/dhcpcd.conf
```

`/etc/dhcpcd.conf`에 추가:

```conf
interface eth0
static ip_address=192.168.1.100/24
static routers=192.168.1.1
static domain_name_servers=8.8.8.8 8.8.4.4

# WiFi 사용 시
interface wlan0
static ip_address=192.168.1.100/24
static routers=192.168.1.1
static domain_name_servers=8.8.8.8 8.8.4.4
```

재부팅:

```bash
sudo reboot
```

---

## 방법 1: Docker Compose 설치 (권장)

가장 간단하고 관리하기 쉬운 방법입니다.

### Step 1: Docker 설치

```bash
# Docker 공식 설치 스크립트
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 현재 사용자를 docker 그룹에 추가
sudo usermod -aG docker $USER

# 로그아웃 후 재로그인 또는
newgrp docker

# Docker 버전 확인
docker --version

# Docker 서비스 시작 및 자동 실행 설정
sudo systemctl start docker
sudo systemctl enable docker
```

### Step 2: Docker Compose 설치

```bash
# Docker Compose 설치 (최신 버전)
sudo apt install -y docker-compose

# 또는 pip로 설치
sudo apt install -y python3-pip
sudo pip3 install docker-compose

# 버전 확인
docker-compose --version
```

### Step 3: 프로젝트 디렉토리 생성

```bash
# 프로젝트 디렉토리 생성
mkdir -p ~/n8n-raspberry
cd ~/n8n-raspberry

# 데이터 디렉토리 생성
mkdir -p n8n-data
```

### Step 4: docker-compose.yml 파일 생성

```bash
nano docker-compose.yml
```

다음 내용 입력:

```yaml
version: '3.8'

services:
  n8n:
    image: n8nio/n8n:latest
    container_name: n8n
    restart: unless-stopped
    ports:
      - "5678:5678"
    environment:
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=${N8N_USER}
      - N8N_BASIC_AUTH_PASSWORD=${N8N_PASSWORD}
      - N8N_HOST=${N8N_HOST}
      - N8N_PORT=5678
      - N8N_PROTOCOL=http
      - NODE_ENV=production
      - WEBHOOK_URL=${WEBHOOK_URL}
      - GENERIC_TIMEZONE=Asia/Seoul
    volumes:
      - ./n8n-data:/home/node/.n8n
    # 라즈베리파이 3 이하는 메모리 제한 설정
    # deploy:
    #   resources:
    #     limits:
    #       memory: 512M
```

### Step 5: 환경 변수 파일 생성

```bash
nano .env
```

다음 내용 입력:

```env
# n8n 관리자 인증 정보
N8N_USER=admin
N8N_PASSWORD=your_strong_password_here

# 라즈베리파이 IP 주소 (또는 localhost)
N8N_HOST=0.0.0.0

# Webhook URL (외부 접근 시 실제 IP 또는 도메인)
WEBHOOK_URL=http://192.168.1.100:5678/
```

### Step 6: n8n 실행

```bash
# 백그라운드에서 실행
docker-compose up -d

# 로그 확인
docker-compose logs -f n8n

# 상태 확인
docker-compose ps
```

### Step 7: 웹 브라우저에서 접속

```
http://라즈베리파이IP:5678
예: http://192.168.1.100:5678
```

### Docker Compose 관리 명령어

```bash
# 중지
docker-compose stop

# 시작
docker-compose start

# 재시작
docker-compose restart

# 완전 종료 (데이터는 보존)
docker-compose down

# 완전 삭제 (데이터 포함)
docker-compose down -v

# 업데이트
docker-compose pull
docker-compose up -d

# 리소스 사용량 확인
docker stats n8n
```

---

## 방법 2: Docker 직접 설치

Docker Compose 없이 Docker만 사용하는 방법입니다.

### Step 1: Docker 설치

(방법 1의 Step 1 참조)

### Step 2: 데이터 디렉토리 생성

```bash
mkdir -p ~/.n8n
```

### Step 3: Docker 컨테이너 실행

```bash
docker run -d \
  --name n8n \
  --restart unless-stopped \
  -p 5678:5678 \
  -e N8N_BASIC_AUTH_ACTIVE=true \
  -e N8N_BASIC_AUTH_USER=admin \
  -e N8N_BASIC_AUTH_PASSWORD=your_password \
  -e N8N_HOST=0.0.0.0 \
  -e GENERIC_TIMEZONE=Asia/Seoul \
  -e WEBHOOK_URL=http://192.168.1.100:5678/ \
  -v ~/.n8n:/home/node/.n8n \
  n8nio/n8n:latest
```

### Docker 관리 명령어

```bash
# 중지
docker stop n8n

# 시작
docker start n8n

# 재시작
docker restart n8n

# 로그 확인
docker logs -f n8n

# 삭제
docker rm -f n8n

# 업데이트
docker pull n8nio/n8n:latest
docker stop n8n
docker rm n8n
# 위의 docker run 명령 다시 실행
```

---

## 방법 3: npm으로 네이티브 설치

Docker 없이 직접 설치하는 방법입니다. 메모리가 적은 환경에 유리합니다.

### Step 1: Node.js 설치

```bash
# NodeSource 저장소 추가 (Node.js 18.x)
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -

# Node.js 설치
sudo apt install -y nodejs

# 버전 확인
node --version
npm --version
```

### Step 2: n8n 전역 설치

```bash
# n8n 설치
sudo npm install -g n8n

# 설치 확인
n8n --version
```

### Step 3: 환경 변수 설정

```bash
# 환경 변수 파일 생성
nano ~/.bashrc
```

파일 끝에 추가:

```bash
# n8n 설정
export N8N_BASIC_AUTH_ACTIVE=true
export N8N_BASIC_AUTH_USER=admin
export N8N_BASIC_AUTH_PASSWORD=your_password
export N8N_HOST=0.0.0.0
export N8N_PORT=5678
export N8N_PROTOCOL=http
export WEBHOOK_URL=http://192.168.1.100:5678/
export GENERIC_TIMEZONE=Asia/Seoul
```

적용:

```bash
source ~/.bashrc
```

### Step 4: systemd 서비스 생성 (자동 시작)

```bash
sudo nano /etc/systemd/system/n8n.service
```

다음 내용 입력:

```ini
[Unit]
Description=n8n - Workflow Automation Tool
After=network.target

[Service]
Type=simple
User=pi
WorkingDirectory=/home/pi
Environment="N8N_BASIC_AUTH_ACTIVE=true"
Environment="N8N_BASIC_AUTH_USER=admin"
Environment="N8N_BASIC_AUTH_PASSWORD=your_password"
Environment="N8N_HOST=0.0.0.0"
Environment="N8N_PORT=5678"
Environment="WEBHOOK_URL=http://192.168.1.100:5678/"
Environment="GENERIC_TIMEZONE=Asia/Seoul"
ExecStart=/usr/bin/n8n
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

서비스 활성화:

```bash
# 서비스 리로드
sudo systemctl daemon-reload

# 서비스 시작
sudo systemctl start n8n

# 자동 시작 설정
sudo systemctl enable n8n

# 상태 확인
sudo systemctl status n8n
```

### systemd 관리 명령어

```bash
# 중지
sudo systemctl stop n8n

# 시작
sudo systemctl start n8n

# 재시작
sudo systemctl restart n8n

# 로그 확인
sudo journalctl -u n8n -f

# 자동 시작 비활성화
sudo systemctl disable n8n
```

---

## 초기 설정

### 1. 첫 접속

웹 브라우저에서 `http://라즈베리파이IP:5678` 접속

### 2. 계정 생성

- 관리자 이메일 주소 입력
- 관리자 이름 입력
- 강력한 비밀번호 설정

### 3. 첫 워크플로우 만들기

1. **"New Workflow"** 버튼 클릭
2. **"+" 버튼**으로 노드 추가
3. 노드 연결 및 설정
4. **"Execute Workflow"**로 테스트
5. **"Save"**로 저장
6. **"Active"** 토글로 활성화

---

## 고급 설정

### 1. HTTPS 설정 (Nginx + Let's Encrypt)

#### Nginx 설치

```bash
sudo apt install -y nginx certbot python3-certbot-nginx
```

#### Nginx 설정

```bash
sudo nano /etc/nginx/sites-available/n8n
```

다음 내용 입력:

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:5678;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

활성화:

```bash
sudo ln -s /etc/nginx/sites-available/n8n /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

#### SSL 인증서 발급

```bash
sudo certbot --nginx -d your-domain.com
```

### 2. 데이터베이스 변경 (SQLite → PostgreSQL)

#### PostgreSQL 설치

```bash
sudo apt install -y postgresql postgresql-contrib
```

#### 데이터베이스 생성

```bash
sudo -u postgres psql
```

PostgreSQL 쉘에서:

```sql
CREATE DATABASE n8n;
CREATE USER n8n_user WITH ENCRYPTED PASSWORD 'your_db_password';
GRANT ALL PRIVILEGES ON DATABASE n8n TO n8n_user;
\q
```

#### n8n 환경 변수 추가

Docker Compose 사용 시 `docker-compose.yml`에 추가:

```yaml
environment:
  - DB_TYPE=postgresdb
  - DB_POSTGRESDB_HOST=localhost
  - DB_POSTGRESDB_PORT=5432
  - DB_POSTGRESDB_DATABASE=n8n
  - DB_POSTGRESDB_USER=n8n_user
  - DB_POSTGRESDB_PASSWORD=your_db_password
```

### 3. 외부 접근 설정 (포트 포워딩)

라우터 관리 페이지에서:

1. **포트 포워딩** 설정으로 이동
2. 외부 포트: 5678
3. 내부 IP: 라즈베리파이 IP
4. 내부 포트: 5678
5. 프로토콜: TCP

**보안 경고**: 외부 접근 시 반드시 강력한 인증과 HTTPS를 사용하세요!

### 4. 백업 자동화

```bash
# 백업 스크립트 생성
nano ~/backup-n8n.sh
```

다음 내용 입력:

```bash
#!/bin/bash

# 백업 디렉토리
BACKUP_DIR=~/n8n-backups
DATE=$(date +%Y%m%d_%H%M%S)

# 디렉토리 생성
mkdir -p $BACKUP_DIR

# Docker Compose 사용 시
cd ~/n8n-raspberry
docker-compose exec -T n8n tar czf - /home/node/.n8n > $BACKUP_DIR/n8n-backup-$DATE.tar.gz

# 오래된 백업 삭제 (30일 이상)
find $BACKUP_DIR -name "n8n-backup-*.tar.gz" -mtime +30 -delete

echo "Backup completed: n8n-backup-$DATE.tar.gz"
```

실행 권한 부여:

```bash
chmod +x ~/backup-n8n.sh
```

cron 작업 추가 (매일 새벽 2시):

```bash
crontab -e
```

추가:

```
0 2 * * * /home/pi/backup-n8n.sh >> /home/pi/n8n-backup.log 2>&1
```

### 5. 메모리 최적화 (라즈베리파이 3 이하)

#### 스왑 메모리 증가

```bash
sudo dphys-swapfile swapoff
sudo nano /etc/dphys-swapfile
```

변경:

```
CONF_SWAPSIZE=2048
```

적용:

```bash
sudo dphys-swapfile setup
sudo dphys-swapfile swapon
```

#### zram 설정

```bash
sudo apt install -y zram-tools
sudo nano /etc/default/zramswap
```

변경:

```
PERCENTAGE=50
```

재시작:

```bash
sudo systemctl restart zramswap
```

### 6. 모니터링 설정

#### Node Exporter + Prometheus + Grafana

```bash
# Node Exporter 설치
wget https://github.com/prometheus/node_exporter/releases/download/v1.6.1/node_exporter-1.6.1.linux-arm64.tar.gz
tar xvfz node_exporter-*.tar.gz
cd node_exporter-*/
./node_exporter &
```

n8n 워크플로우에서 HTTP 요청으로 메트릭 수집 가능:
```
http://localhost:9100/metrics
```

---

## 설치 검증

### 1. n8n 정상 동작 확인

```bash
# Docker 사용 시
docker ps | grep n8n

# systemd 사용 시
sudo systemctl status n8n
```

### 2. 웹 인터페이스 접근 확인

브라우저에서 접속하여 로그인 확인

### 3. 간단한 워크플로우 테스트

1. "Schedule Trigger" 노드 추가
2. "Execute Command" 노드 추가
3. 연결 후 수동 실행
4. 결과 확인

---

## 문제 해결

### Docker 관련

```bash
# Docker 로그 확인
docker logs n8n

# Docker 재시작
sudo systemctl restart docker
docker restart n8n

# 디스크 공간 정리
docker system prune -a
```

### 네이티브 설치 관련

```bash
# n8n 재설치
sudo npm uninstall -g n8n
sudo npm install -g n8n

# npm 캐시 정리
sudo npm cache clean --force

# 권한 문제
sudo chown -R $USER:$USER ~/.n8n
```

### 성능 문제

```bash
# 메모리 사용량 확인
free -h

# CPU 사용량 확인
top

# 디스크 I/O 확인
iostat -x 1
```

---

## 다음 단계

설치가 완료되었다면 [TUTORIAL.md](./TUTORIAL.md)를 참조하여 실전 워크플로우를 만들어보세요!

---

## 참고 자료

- [n8n 공식 문서](https://docs.n8n.io)
- [n8n Docker 가이드](https://docs.n8n.io/hosting/installation/docker/)
- [라즈베리파이 공식 문서](https://www.raspberrypi.org/documentation/)
