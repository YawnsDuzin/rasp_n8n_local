# 🔧 문제 해결 가이드

n8n 사용 중 발생할 수 있는 일반적인 문제와 해결 방법을 안내합니다.

## 목차

1. [설치 및 시작 문제](#설치-및-시작-문제)
2. [워크플로우 실행 문제](#워크플로우-실행-문제)
3. [성능 및 리소스 문제](#성능-및-리소스-문제)
4. [네트워크 및 접속 문제](#네트워크-및-접속-문제)
5. [GPIO 및 하드웨어 문제](#gpio-및-하드웨어-문제)
6. [데이터베이스 문제](#데이터베이스-문제)

---

## 설치 및 시작 문제

### 문제: Docker 설치 실패

**증상**:
```
E: Package 'docker-ce' has no installation candidate
```

**해결방법**:
```bash
# 기존 Docker 패키지 제거
sudo apt remove docker docker-engine docker.io containerd runc

# Docker 공식 GPG 키 추가
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Docker 저장소 추가
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 재시도
sudo apt update
sudo apt install docker-ce docker-ce-cli containerd.io
```

---

### 문제: n8n 컨테이너가 시작되지 않음

**증상**:
```
Error response from daemon: driver failed programming external connectivity
```

**원인**: 포트가 이미 사용 중

**해결방법**:
```bash
# 포트 사용 확인
sudo netstat -tulpn | grep 5678

# 프로세스 종료
sudo kill -9 <PID>

# 또는 .env 파일에서 다른 포트 사용
nano .env
# N8N_PORT=5679 로 변경
```

---

### 문제: "Permission denied" 오류

**증상**:
```
Error: EACCES: permission denied, mkdir '/home/node/.n8n'
```

**해결방법**:
```bash
# 데이터 디렉토리 권한 수정
sudo chown -R 1000:1000 ./n8n-data

# Docker Compose 재시작
docker-compose restart n8n
```

---

### 문제: n8n 웹 인터페이스 로딩 안 됨

**증상**: 브라우저에서 접속 시 "Unable to connect"

**확인사항**:
1. n8n 컨테이너 상태 확인
```bash
docker ps | grep n8n
```

2. 로그 확인
```bash
docker-compose logs n8n
```

3. 포트 확인
```bash
curl http://localhost:5678
```

**해결방법**:
```bash
# 컨테이너 재시작
docker-compose restart n8n

# 완전히 재생성
docker-compose down
docker-compose up -d
```

---

## 워크플로우 실행 문제

### 문제: 워크플로우가 자동 실행되지 않음

**원인**:
- 워크플로우가 비활성화 상태
- 트리거 노드 설정 오류
- 시스템 시간 불일치

**해결방법**:

1. **활성화 상태 확인**
   - 워크플로우 우측 상단 "Active" 토글 확인

2. **트리거 노드 확인**
   - Schedule Trigger의 Cron 표현식 확인
   - Webhook 경로 확인

3. **시스템 시간 확인**
```bash
# 현재 시간 확인
date

# 시간대 설정
sudo timedatectl set-timezone Asia/Seoul

# NTP 동기화
sudo apt install systemd-timesyncd
sudo systemctl enable systemd-timesyncd
sudo systemctl start systemd-timesyncd
```

---

### 문제: "Workflow could not be started"

**증상**: 워크플로우 실행 버튼 클릭 시 오류

**원인**:
- 노드 설정 오류
- Credentials 미설정
- 필수 파라미터 누락

**해결방법**:

1. **노드별 오류 확인**
   - 빨간색 경고 표시가 있는 노드 확인
   - 노드를 열어서 설정 값 확인

2. **Credentials 확인**
   - 좌측 메뉴 "Credentials" 클릭
   - 필요한 인증 정보 추가

3. **로그 확인**
```bash
docker-compose logs -f n8n
```

---

### 문제: Function 노드에서 JavaScript 오류

**증상**:
```
TypeError: Cannot read property 'xxx' of undefined
```

**해결방법**:

1. **데이터 구조 확인**
```javascript
// 이전 노드의 출력 확인
console.log(JSON.stringify($json, null, 2));

// 안전한 접근
const value = $json?.nested?.property || 'default';
```

2. **에러 핸들링 추가**
```javascript
try {
  const result = riskyOperation();
  return [{ json: { success: true, data: result } }];
} catch (error) {
  return [{ json: { success: false, error: error.message } }];
}
```

---

### 문제: HTTP Request 타임아웃

**증상**:
```
Error: Request timed out
```

**해결방법**:

HTTP Request 노드에서 타임아웃 설정:
```
Options → Timeout (ms): 30000
```

또는 네트워크 확인:
```bash
# 외부 연결 확인
curl -I https://api.example.com

# DNS 확인
nslookup api.example.com

# 프록시 확인 (.env)
http_proxy=http://proxy:8080
https_proxy=http://proxy:8080
```

---

## 성능 및 리소스 문제

### 문제: 메모리 부족

**증상**:
- n8n 반응 느림
- 컨테이너 재시작 반복
- "Out of memory" 오류

**확인**:
```bash
# 메모리 사용량 확인
free -h

# Docker 컨테이너 리소스 확인
docker stats n8n
```

**해결방법**:

1. **스왑 메모리 증가** (라즈베리파이 3 이하)
```bash
sudo dphys-swapfile swapoff
sudo nano /etc/dphys-swapfile
# CONF_SWAPSIZE=2048 로 변경
sudo dphys-swapfile setup
sudo dphys-swapfile swapon
```

2. **메모리 제한 설정** (`docker-compose.yml`)
```yaml
services:
  n8n:
    deploy:
      resources:
        limits:
          memory: 512M
```

3. **실행 데이터 정리**
```bash
# n8n 컨테이너 내부에서
docker exec -it n8n sh
cd /home/node/.n8n
rm -rf executions/*
```

---

### 문제: CPU 사용률 높음

**증상**: 라즈베리파이가 뜨거워지고 느려짐

**확인**:
```bash
# CPU 사용률 확인
top

# 온도 확인
vcgencmd measure_temp
```

**해결방법**:

1. **워크플로우 최적화**
   - 불필요한 데이터 제거 (Set 노드 사용)
   - Split In Batches로 대량 데이터 처리
   - 실행 간격 늘리기

2. **냉각 개선**
   - 히트싱크 부착
   - 팬 설치
   - 통풍 개선

---

### 문제: 디스크 공간 부족

**확인**:
```bash
# 디스크 사용량 확인
df -h

# Docker 디스크 사용량
docker system df
```

**해결방법**:

1. **Docker 정리**
```bash
# 사용하지 않는 이미지 삭제
docker image prune -a

# 사용하지 않는 볼륨 삭제
docker volume prune

# 전체 정리
docker system prune -a --volumes
```

2. **n8n 실행 데이터 정리**
```bash
# 오래된 실행 기록 삭제
docker exec -it n8n sh
cd /home/node/.n8n
find executions -mtime +30 -delete
```

3. **로그 로테이션**
```bash
# Docker 로그 크기 제한 (docker-compose.yml)
services:
  n8n:
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

---

## 네트워크 및 접속 문제

### 문제: 외부에서 n8n 접속 안 됨

**확인사항**:

1. **방화벽 확인**
```bash
# UFW 사용 시
sudo ufw status
sudo ufw allow 5678/tcp
```

2. **라우터 포트 포워딩**
   - 라우터 관리 페이지 접속
   - 포트 포워딩 설정 (외부 5678 → 내부 IP:5678)

3. **공인 IP 확인**
```bash
curl ifconfig.me
```

---

### 문제: Webhook이 작동하지 않음

**증상**: Webhook URL 호출 시 응답 없음

**확인**:
```bash
# Webhook 테스트
curl -X POST http://라즈베리파이IP:5678/webhook/test \
  -H "Content-Type: application/json" \
  -d '{"test": "data"}'
```

**해결방법**:

1. **Webhook URL 확인**
   - `.env` 파일의 `WEBHOOK_URL` 설정 확인
   - 올바른 경로 사용 (대소문자 구분)

2. **워크플로우 활성화**
   - Webhook을 사용하는 워크플로우가 활성화되어 있어야 함

3. **Production vs Test Webhook**
   - Production: 워크플로우 활성화 시 사용
   - Test: 테스트 실행 시 사용

---

## GPIO 및 하드웨어 문제

### 문제: GPIO 스크립트 실행 오류

**증상**:
```
pigpio.error: 'can't connect to pigpio daemon'
```

**해결방법**:
```bash
# pigpiod 설치
sudo apt install pigpio python3-pigpio

# pigpiod 시작
sudo systemctl start pigpiod
sudo systemctl enable pigpiod

# 상태 확인
sudo systemctl status pigpiod
```

---

### 문제: GPIO 권한 오류

**증상**:
```
PermissionError: [Errno 13] Permission denied
```

**해결방법**:

1. **사용자를 gpio 그룹에 추가**
```bash
sudo usermod -a -G gpio $USER
sudo reboot
```

2. **sudo로 실행**
```bash
sudo python3 /home/pi/n8n-scripts/gpio_control.py on
```

---

### 문제: 센서 읽기 실패 (DHT22)

**증상**:
```
RuntimeError: DHT sensor not found
```

**해결방법**:

1. **연결 확인**
   - VCC → 3.3V (또는 5V)
   - GND → GND
   - DATA → GPIO 4 (기본)

2. **라이브러리 재설치**
```bash
pip3 uninstall adafruit-circuitpython-dht
pip3 install --upgrade adafruit-circuitpython-dht
sudo apt install libgpiod2
```

3. **다른 GPIO 핀 시도**
   - 스크립트에서 핀 번호 변경
   - GPIO 4, 17, 27 등 시도

---

## 데이터베이스 문제

### 문제: SQLite 데이터베이스 손상

**증상**:
```
Error: database disk image is malformed
```

**해결방법**:

1. **백업에서 복구**
```bash
cd ~/n8n-raspberry
docker-compose down
rm -rf n8n-data/database.sqlite
tar xzf ~/n8n-backups/n8n-backup-YYYYMMDD_HHMMSS.tar.gz -C .
docker-compose up -d
```

2. **데이터베이스 복구 시도**
```bash
docker exec -it n8n sh
cd /home/node/.n8n
sqlite3 database.sqlite "PRAGMA integrity_check;"
sqlite3 database.sqlite ".dump" | sqlite3 database_recovered.sqlite
mv database.sqlite database_old.sqlite
mv database_recovered.sqlite database.sqlite
exit
docker-compose restart n8n
```

---

### 문제: PostgreSQL 연결 실패

**증상**:
```
Error: Connection terminated unexpectedly
```

**해결방법**:

1. **PostgreSQL 상태 확인**
```bash
docker-compose ps postgres
docker-compose logs postgres
```

2. **연결 정보 확인** (`.env`)
```env
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=postgres
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=n8n
DB_POSTGRESDB_PASSWORD=your_password
```

3. **PostgreSQL 재시작**
```bash
docker-compose restart postgres
```

---

## 일반적인 디버깅 팁

### 로그 확인

```bash
# n8n 로그 실시간 확인
docker-compose logs -f n8n

# 최근 100줄만 확인
docker-compose logs --tail=100 n8n

# 특정 시간 이후 로그
docker-compose logs --since 1h n8n
```

### 상세 로그 활성화

`.env` 파일에 추가:
```env
N8N_LOG_LEVEL=debug
```

### 컨테이너 내부 접근

```bash
# Shell 접근
docker exec -it n8n sh

# 파일 시스템 확인
docker exec n8n ls -la /home/node/.n8n

# n8n 버전 확인
docker exec n8n n8n --version
```

### 리소스 모니터링

```bash
# 실시간 리소스 모니터링
docker stats n8n

# 시스템 전체 리소스
htop
```

---

## 추가 도움말

문제가 해결되지 않으면:

1. **n8n 커뮤니티 포럼**: https://community.n8n.io
2. **GitHub Issues**: https://github.com/n8n-io/n8n/issues
3. **공식 문서**: https://docs.n8n.io

---

**도움이 되셨나요? 문제가 해결되지 않으면 상세한 오류 로그와 함께 문의해 주세요!**
