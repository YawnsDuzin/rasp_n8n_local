# n8n 워크플로우 예제

이 디렉토리에는 라즈베리파이에서 사용할 수 있는 다양한 n8n 워크플로우 예제가 포함되어 있습니다.

## 📁 디렉토리 구조

```
workflows/
├── basic/              # 기본 워크플로우 예제
├── iot/               # IoT 및 하드웨어 제어
├── notifications/     # 알림 및 모니터링
└── data-processing/   # 데이터 처리 및 자동화
```

## 📥 워크플로우 가져오기

### 방법 1: n8n 웹 인터페이스

1. n8n 웹 인터페이스 접속 (`http://라즈베리파이IP:5678`)
2. 좌측 메뉴에서 **"Workflows"** 클릭
3. 우측 상단 **"..."** → **"Import from File"** 클릭
4. JSON 파일 선택
5. **"Import"** 클릭

### 방법 2: 커맨드 라인

```bash
# n8n 컨테이너에 워크플로우 복사
docker cp workflows/basic/01-hello-world.json n8n:/tmp/

# n8n CLI로 가져오기 (컨테이너 내부에서)
docker exec n8n n8n import:workflow --input=/tmp/01-hello-world.json
```

## 📚 워크플로우 목록

### Basic (기본)

#### 01-hello-world.json
- **설명**: 5초마다 "Hello World" 메시지 출력
- **난이도**: ⭐
- **태그**: basic, tutorial
- **사용 노드**: Schedule Trigger, Function

#### 02-weather-api.json
- **설명**: OpenWeatherMap API로 날씨 정보 가져오기
- **난이도**: ⭐⭐
- **태그**: basic, api, weather
- **사용 노드**: Manual Trigger, HTTP Request, Set
- **필요 설정**: OpenWeatherMap API 키

### IoT (사물인터넷)

#### gpio-led-control.json
- **설명**: Webhook으로 GPIO LED 제어
- **난이도**: ⭐⭐⭐
- **태그**: iot, gpio, led, raspberry-pi
- **사용 노드**: Webhook, Function, Execute Command, Respond to Webhook
- **필요 설정**:
  - GPIO 핀 연결 (기본: GPIO 17)
  - gpio_control.py 스크립트
  - pigpio 라이브러리

**하드웨어 연결**:
```
Raspberry Pi GPIO 17 → LED(+) → 저항(220Ω) → GND
```

**테스트 명령**:
```bash
# LED 켜기
curl -X POST http://라즈베리파이IP:5678/webhook/led-control \
  -H "Content-Type: application/json" \
  -d '{"state": "on"}'

# LED 끄기
curl -X POST http://라즈베리파이IP:5678/webhook/led-control \
  -H "Content-Type: application/json" \
  -d '{"state": "off"}'
```

### Notifications (알림)

#### system-monitor-telegram.json
- **설명**: 시스템 리소스 모니터링 및 Telegram 알림
- **난이도**: ⭐⭐⭐
- **태그**: monitoring, telegram, alert, system
- **사용 노드**: Schedule Trigger, Execute Command, Function, IF, Telegram
- **필요 설정**:
  - Telegram Bot Token
  - Telegram Chat ID
  - system_monitor.py 스크립트
  - psutil 라이브러리

**알림 임계값**:
- CPU 사용률 > 80%
- 메모리 사용률 > 85%
- 디스크 사용률 > 90%
- 온도 > 75°C

### Data Processing (데이터 처리)

준비 중...

## 🔧 워크플로우 설정 가이드

### API 키 설정

워크플로우에서 API를 사용하는 경우, API 키를 설정해야 합니다.

#### OpenWeatherMap
1. https://openweathermap.org/api 에서 무료 API 키 발급
2. 워크플로우의 HTTP Request 노드에서 `appid` 파라미터에 API 키 입력

#### Telegram
1. Telegram에서 @BotFather 검색
2. `/newbot` 명령으로 봇 생성
3. Bot Token 저장
4. n8n Credentials에 Telegram API 추가

### Credentials 설정

1. n8n 웹 인터페이스에서 **"Credentials"** 메뉴 클릭
2. **"Add Credential"** 버튼 클릭
3. 서비스 선택 (예: Telegram, Google Sheets, etc.)
4. 인증 정보 입력
5. **"Save"** 클릭

## 📝 커스텀 워크플로우 만들기

### 기본 구조

```json
{
  "name": "My Custom Workflow",
  "nodes": [
    {
      "parameters": {},
      "name": "Trigger Node",
      "type": "n8n-nodes-base.scheduleTrigger",
      "typeVersion": 1,
      "position": [250, 300]
    }
  ],
  "connections": {},
  "active": false,
  "settings": {},
  "tags": []
}
```

### 워크플로우 내보내기

1. n8n에서 워크플로우 열기
2. 우측 상단 **"..."** → **"Download"** 클릭
3. JSON 파일로 저장

### 공유하기

워크플로우를 공유할 때:
1. API 키, 비밀번호 등 민감한 정보 제거
2. 주석으로 설정 가이드 추가
3. `README.md`에 사용법 문서화

## 🐛 문제 해결

### 워크플로우가 실행되지 않음

1. **활성화 확인**: 워크플로우가 "Active" 상태인지 확인
2. **로그 확인**: Executions 탭에서 오류 메시지 확인
3. **권한 확인**: 스크립트 실행 권한 확인 (`chmod +x`)

### 스크립트 오류

```bash
# 스크립트 직접 테스트
python3 /home/pi/n8n-scripts/system_monitor.py

# 권한 확인
ls -la /home/pi/n8n-scripts/

# 실행 권한 부여
chmod +x /home/pi/n8n-scripts/*.py
```

### Credential 오류

1. Credentials 메뉴에서 인증 정보 재확인
2. API 키 유효성 확인
3. 외부 서비스 접근 권한 확인

## 💡 팁과 트릭

### 1. 워크플로우 복제

기존 워크플로우를 복제하여 수정:
1. 워크플로우 목록에서 **"Duplicate"** 클릭
2. 이름 변경 후 수정

### 2. 디버깅

- **Execute Workflow**: 수동으로 워크플로우 실행하여 테스트
- **Output 확인**: 각 노드의 출력 데이터 확인
- **Pause 사용**: Wait 노드로 실행 속도 조절

### 3. 성능 최적화

- 불필요한 데이터는 Set 노드로 제거
- HTTP Request는 타임아웃 설정
- 대량 데이터는 Split In Batches 사용

### 4. 백업

정기적으로 워크플로우 백업:
```bash
# 모든 워크플로우 내보내기
docker exec n8n n8n export:workflow --all --output=/backup/
```

## 📖 참고 자료

- [n8n 공식 문서](https://docs.n8n.io)
- [n8n 노드 레퍼런스](https://docs.n8n.io/integrations/builtin/)
- [n8n 커뮤니티 워크플로우](https://n8n.io/workflows)
- [메인 튜토리얼](../TUTORIAL.md)

## 🤝 기여하기

새로운 워크플로우 예제를 추가하고 싶으신가요?

1. 워크플로우를 JSON 파일로 내보내기
2. 적절한 디렉토리에 저장
3. 이 README에 설명 추가
4. Pull Request 생성

---

**Happy Automating! 🚀**
