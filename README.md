# 🚀 라즈베리파이 n8n 자동화 프로젝트

라즈베리파이에서 n8n 워크플로우 자동화 솔루션을 설치하고 활용하는 완전한 가이드입니다.

## 📋 목차

1. [프로젝트 소개](#프로젝트-소개)
2. [n8n이란?](#n8n이란)
3. [시스템 요구사항](#시스템-요구사항)
4. [설치 가이드](#설치-가이드)
5. [튜토리얼](#튜토리얼)
6. [프로젝트 구조](#프로젝트-구조)
7. [문제 해결](#문제-해결)

## 프로젝트 소개

이 프로젝트는 라즈베리파이에서 n8n을 설치하고 다양한 자동화 워크플로우를 구현하는 방법을 제공합니다.
n8n을 통해 IoT 디바이스 제어, 데이터 수집, 알림 자동화 등 다양한 작업을 수행할 수 있습니다.

### 주요 기능

- 🔄 **워크플로우 자동화**: 다양한 서비스와 API를 연결하여 자동화 구현
- 🔌 **400+ 통합**: Slack, Telegram, Google Sheets, MQTT 등 다양한 서비스 지원
- 🏠 **IoT 통합**: 라즈베리파이 GPIO, 센서 데이터 처리
- 📊 **데이터 처리**: 데이터 수집, 변환, 저장 자동화
- 🎯 **로컬 실행**: 인터넷 없이도 동작 가능한 로컬 자동화

## n8n이란?

**n8n**은 공정한(Fair-code) 라이선스 기반의 워크플로우 자동화 도구입니다.

### 핵심 특징

1. **비주얼 워크플로우 에디터**: 드래그 앤 드롭으로 워크플로우 구성
2. **셀프 호스팅**: 데이터를 완전히 제어 가능
3. **확장 가능**: 커스텀 노드 개발 가능
4. **강력한 데이터 처리**: JavaScript 코드로 복잡한 로직 구현

### n8n vs Zapier/Make

| 특징 | n8n | Zapier/Make |
|------|-----|-------------|
| 호스팅 | 셀프 호스팅 가능 | 클라우드만 |
| 가격 | 무료 (오픈소스) | 유료 구독 |
| 데이터 프라이버시 | 완전한 제어 | 제3자 서버 |
| 커스터마이징 | 무제한 | 제한적 |
| 복잡한 워크플로우 | 제한 없음 | 제한적 |

## 시스템 요구사항

### 하드웨어

- **라즈베리파이 모델**:
  - ✅ 권장: Raspberry Pi 4 (4GB RAM 이상)
  - ✅ 가능: Raspberry Pi 3B+ (2GB RAM)
  - ⚠️ 최소: Raspberry Pi 3 (1GB RAM, 성능 제한적)
- **저장공간**: 최소 8GB (16GB 이상 권장)
- **전원**: 5V 3A 공식 어댑터 권장

### 소프트웨어

- **OS**: Raspberry Pi OS (64-bit 권장) 또는 Ubuntu Server
- **Docker**: 20.10 이상
- **Docker Compose**: 1.29 이상
- **Node.js**: 18.x 이상 (네이티브 설치 시)

## 설치 가이드

자세한 설치 방법은 [INSTALLATION.md](./INSTALLATION.md)를 참조하세요.

### 빠른 시작 (Docker 사용)

```bash
# 1. 저장소 클론
git clone <repository-url>
cd rasp_n8n_local

# 2. 환경 설정
cp .env.example .env
nano .env  # 필요한 설정 수정

# 3. Docker로 실행
docker-compose up -d

# 4. 웹 브라우저에서 접속
# http://라즈베리파이IP:5678
```

## 튜토리얼

실용적인 n8n 워크플로우 예제는 [TUTORIAL.md](./TUTORIAL.md)를 참조하세요.

### 튜토리얼 목록

1. **기본 워크플로우**
   - 스케줄러로 정기적인 작업 실행
   - HTTP 요청으로 API 데이터 가져오기

2. **IoT & 하드웨어 제어**
   - GPIO로 LED 제어하기
   - 온습도 센서 데이터 수집
   - MQTT를 통한 스마트홈 제어

3. **알림 & 모니터링**
   - Telegram 봇 만들기
   - 시스템 모니터링 및 알림
   - 웹 크롤링 및 변경 감지

4. **데이터 처리**
   - CSV 파일 자동 처리
   - Google Sheets 연동
   - 데이터베이스 자동 백업

5. **실전 프로젝트**
   - 날씨 기반 자동화
   - RSS 피드 모니터링
   - 파일 동기화 시스템

## 프로젝트 구조

```
rasp_n8n_local/
├── README.md                 # 프로젝트 개요 (이 파일)
├── INSTALLATION.md          # 상세 설치 가이드
├── TUTORIAL.md              # n8n 활용 튜토리얼
├── docker-compose.yml       # Docker Compose 설정
├── .env.example             # 환경 변수 템플릿
├── workflows/               # 워크플로우 예제
│   ├── basic/              # 기본 예제
│   ├── iot/                # IoT 관련 예제
│   ├── notifications/      # 알림 관련 예제
│   └── data-processing/    # 데이터 처리 예제
├── scripts/                 # 유틸리티 스크립트
│   ├── backup.sh           # 백업 스크립트
│   └── update.sh           # 업데이트 스크립트
└── docs/                    # 추가 문서
    ├── troubleshooting.md  # 문제 해결 가이드
    └── advanced.md         # 고급 설정
```

## 문제 해결

### 일반적인 문제

#### 1. n8n이 시작되지 않음

```bash
# 로그 확인
docker-compose logs n8n

# 컨테이너 재시작
docker-compose restart n8n
```

#### 2. 메모리 부족

라즈베리파이 3 이하 모델에서는 메모리가 부족할 수 있습니다:

```bash
# 스왑 메모리 증가
sudo dphys-swapfile swapoff
sudo nano /etc/dphys-swapfile
# CONF_SWAPSIZE=2048 로 변경
sudo dphys-swapfile setup
sudo dphys-swapfile swapon
```

#### 3. 포트 충돌

```bash
# 사용 중인 포트 확인
sudo netstat -tulpn | grep 5678

# .env 파일에서 N8N_PORT 변경
```

### 로그 및 디버깅

```bash
# n8n 로그 실시간 확인
docker-compose logs -f n8n

# 시스템 리소스 모니터링
htop
```

## 보안 고려사항

1. **기본 인증 설정**: n8n 관리자 계정을 반드시 설정하세요
2. **방화벽 설정**: 외부 접근이 필요 없다면 localhost만 허용
3. **HTTPS 사용**: 외부 접근 시 Nginx + Let's Encrypt 사용
4. **정기 업데이트**: 보안 패치를 위해 정기적으로 업데이트

```bash
# n8n 업데이트
docker-compose pull
docker-compose up -d
```

## 성능 최적화

### 라즈베리파이 4 (4GB+)

기본 설정으로 충분합니다.

### 라즈베리파이 3/3B+

`docker-compose.yml`에서 메모리 제한:

```yaml
services:
  n8n:
    deploy:
      resources:
        limits:
          memory: 512M
```

### 불필요한 노드 비활성화

사용하지 않는 통합은 환경 변수로 비활성화:

```env
N8N_NODES_EXCLUDE=[...]
```

## 백업 및 복구

### 워크플로우 백업

```bash
# 백업 생성
./scripts/backup.sh

# 복구
docker cp backup.json n8n:/home/node/.n8n/
```

### 데이터베이스 백업 (SQLite)

```bash
docker exec n8n cp /home/node/.n8n/database.sqlite /backup/
```

## 커뮤니티 및 지원

- **n8n 공식 문서**: https://docs.n8n.io
- **n8n 커뮤니티 포럼**: https://community.n8n.io
- **GitHub**: https://github.com/n8n-io/n8n

## 라이선스

이 프로젝트는 MIT 라이선스를 따릅니다.

n8n은 [Fair-code license](https://docs.n8n.io/reference/license/) 하에 배포됩니다.

## 기여하기

개선 사항이나 버그 리포트는 언제든 환영합니다!

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 변경 이력

### v1.0.0 (2025-11-12)
- 초기 프로젝트 설정
- Docker Compose 설정 추가
- 기본 워크플로우 예제 추가
- 상세 튜토리얼 문서 작성

---

⭐ 이 프로젝트가 도움이 되셨다면 스타를 눌러주세요!
