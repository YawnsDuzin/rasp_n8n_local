# 🎓 n8n 실전 튜토리얼 - 라즈베리파이 활용

n8n을 사용하여 실용적인 자동화 워크플로우를 만드는 방법을 단계별로 설명합니다.

## 목차

1. [n8n 기본 개념](#n8n-기본-개념)
2. [기초 튜토리얼](#기초-튜토리얼)
3. [IoT & 하드웨어 제어](#iot--하드웨어-제어)
4. [알림 & 모니터링](#알림--모니터링)
5. [데이터 처리 & 자동화](#데이터-처리--자동화)
6. [실전 프로젝트](#실전-프로젝트)
7. [고급 테크닉](#고급-테크닉)

---

## n8n 기본 개념

### 노드(Node)란?

노드는 워크플로우의 개별 단계입니다. 각 노드는 특정 작업을 수행합니다.

#### 노드 유형

1. **트리거 노드** (Trigger Nodes)
   - 워크플로우를 시작하는 노드
   - 예: Schedule, Webhook, Manual Trigger

2. **일반 노드** (Regular Nodes)
   - 데이터를 처리하거나 작업을 수행
   - 예: HTTP Request, Function, Set

3. **조건 노드** (Conditional Nodes)
   - 흐름을 제어
   - 예: IF, Switch, Merge

### 데이터 구조

n8n은 JSON 형식으로 데이터를 전달합니다.

```json
[
  {
    "json": {
      "name": "John",
      "age": 30
    }
  }
]
```

### 표현식(Expressions)

노드 간 데이터를 참조할 때 사용:

```javascript
{{ $json.name }}           // 현재 노드의 name 값
{{ $node["노드이름"].json.age }}  // 특정 노드의 age 값
{{ $now }}                 // 현재 시간
{{ $today }}               // 오늘 날짜
```

---

## 기초 튜토리얼

### 튜토리얼 1: 첫 번째 워크플로우 - "Hello World"

**목표**: 5초마다 "Hello World" 메시지를 로그에 출력

#### 단계별 구성

1. **Schedule Trigger 노드 추가**
   - 좌측 상단 **"+"** 버튼 클릭
   - "Schedule Trigger" 검색 후 선택
   - 설정:
     ```
     Trigger Interval: Seconds
     Seconds Between Triggers: 5
     ```

2. **Function 노드 추가**
   - Schedule Trigger 우측 **"+"** 버튼 클릭
   - "Function" 검색 후 선택
   - JavaScript 코드 입력:
     ```javascript
     const now = new Date();
     return [{
       json: {
         message: "Hello World!",
         timestamp: now.toISOString()
       }
     }];
     ```

3. **실행 및 확인**
   - 상단 "Execute Workflow" 버튼 클릭
   - 하단 실행 결과 확인

4. **활성화**
   - 우측 상단 "Inactive" → "Active" 전환
   - 5초마다 자동 실행됨

#### 완성된 워크플로우

```
[Schedule Trigger] → [Function]
     (5초)            (Hello World 출력)
```

---

### 튜토리얼 2: API 데이터 가져오기

**목표**: 공개 API에서 날씨 데이터 가져오기

#### 단계별 구성

1. **Manual Trigger 노드**
   - 수동 실행 트리거
   - 설정 불필요

2. **HTTP Request 노드 추가**
   - Method: GET
   - URL: `https://api.openweathermap.org/data/2.5/weather`
   - Query Parameters:
     ```
     q: Seoul
     appid: YOUR_API_KEY
     units: metric
     lang: kr
     ```

3. **Set 노드 추가** (데이터 정리)
   - Keep Only Set 활성화
   - Values to Set:
     ```
     city: {{ $json.name }}
     temp: {{ $json.main.temp }}
     description: {{ $json.weather[0].description }}
     ```

4. **실행**
   - "Execute Workflow" 클릭
   - 서울 날씨 데이터 확인

#### 완성된 워크플로우

```
[Manual Trigger] → [HTTP Request] → [Set]
                    (날씨 API)      (데이터 정리)
```

---

### 튜토리얼 3: 조건 분기

**목표**: 온도에 따라 다른 메시지 출력

#### 단계별 구성

1. **Schedule Trigger**
   - 매 시간마다 실행
   - Cron Expression: `0 * * * *`

2. **HTTP Request** (날씨 API)
   - 위의 튜토리얼 2 참조

3. **IF 노드 추가**
   - Conditions:
     ```
     Value 1: {{ $json.main.temp }}
     Operation: Larger
     Value 2: 25
     ```

4. **Function 노드 - True 분기**
   - IF 노드의 "true" 출력에 연결
   ```javascript
   return [{
     json: {
       message: "더워요! 에어컨을 켜세요.",
       temp: $json.main.temp
     }
   }];
   ```

5. **Function 노드 - False 분기**
   - IF 노드의 "false" 출력에 연결
   ```javascript
   return [{
     json: {
       message: "적당한 온도입니다.",
       temp: $json.main.temp
     }
   }];
   ```

#### 완성된 워크플로우

```
[Schedule] → [HTTP Request] → [IF] ┬→ [Function] (더워요!)
             (날씨)             │
                                └→ [Function] (적당해요!)
```

---

## IoT & 하드웨어 제어

### 튜토리얼 4: GPIO로 LED 제어

**목표**: 웹훅으로 LED ON/OFF 제어

#### 사전 준비

```bash
# pigpio 설치
sudo apt install -y pigpio python3-pigpio

# pigpio 데몬 시작
sudo systemctl start pigpiod
sudo systemctl enable pigpiod

# Python GPIO 스크립트 생성
mkdir -p ~/n8n-scripts
nano ~/n8n-scripts/gpio_control.py
```

`gpio_control.py`:

```python
#!/usr/bin/env python3
import sys
import pigpio

PIN = 17  # GPIO 17번 핀

def set_led(state):
    pi = pigpio.pi()
    if not pi.connected:
        print("pigpio 연결 실패")
        sys.exit(1)

    if state == "on":
        pi.write(PIN, 1)
        print("LED ON")
    else:
        pi.write(PIN, 0)
        print("LED OFF")

    pi.stop()

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: gpio_control.py [on|off]")
        sys.exit(1)

    set_led(sys.argv[1])
```

실행 권한:

```bash
chmod +x ~/n8n-scripts/gpio_control.py
```

#### n8n 워크플로우 구성

1. **Webhook 노드**
   - HTTP Method: POST
   - Path: `led-control`
   - Response Mode: When Last Node Finishes

2. **Function 노드** (데이터 검증)
   ```javascript
   const state = $json.body.state;

   if (state !== "on" && state !== "off") {
     throw new Error("Invalid state. Use 'on' or 'off'");
   }

   return [{
     json: {
       state: state,
       command: `/home/pi/n8n-scripts/gpio_control.py ${state}`
     }
   }];
   ```

3. **Execute Command 노드**
   - Command: `{{ $json.command }}`

4. **Respond to Webhook 노드**
   - Response Body:
     ```json
     {
       "status": "success",
       "state": "{{ $json.state }}",
       "message": "LED 제어 완료"
     }
     ```

#### 테스트

```bash
# LED ON
curl -X POST http://라즈베리파이IP:5678/webhook/led-control \
  -H "Content-Type: application/json" \
  -d '{"state": "on"}'

# LED OFF
curl -X POST http://라즈베리파이IP:5678/webhook/led-control \
  -H "Content-Type: application/json" \
  -d '{"state": "off"}'
```

---

### 튜토리얼 5: 온습도 센서 데이터 수집 (DHT22)

**목표**: DHT22 센서에서 온습도 데이터를 읽어 저장

#### 사전 준비

```bash
# Adafruit DHT 라이브러리 설치
sudo apt install -y python3-pip
pip3 install adafruit-circuitpython-dht
sudo apt install -y libgpiod2

# 센서 읽기 스크립트
nano ~/n8n-scripts/read_dht22.py
```

`read_dht22.py`:

```python
#!/usr/bin/env python3
import adafruit_dht
import board
import json
import time

# DHT22 센서 (GPIO 4번 핀)
dht = adafruit_dht.DHT22(board.D4)

try:
    temperature = dht.temperature
    humidity = dht.humidity

    data = {
        "temperature": round(temperature, 1),
        "humidity": round(humidity, 1),
        "timestamp": time.strftime("%Y-%m-%d %H:%M:%S")
    }

    print(json.dumps(data))

except Exception as e:
    error_data = {
        "error": str(e),
        "timestamp": time.strftime("%Y-%m-%d %H:%M:%S")
    }
    print(json.dumps(error_data))

finally:
    dht.exit()
```

```bash
chmod +x ~/n8n-scripts/read_dht22.py
```

#### n8n 워크플로우 구성

1. **Schedule Trigger**
   - 5분마다 실행
   - Cron: `*/5 * * * *`

2. **Execute Command 노드**
   - Command: `/home/pi/n8n-scripts/read_dht22.py`

3. **Function 노드** (JSON 파싱)
   ```javascript
   const output = $json.stdout;
   const data = JSON.parse(output);

   return [{
     json: data
   }];
   ```

4. **IF 노드** (오류 검사)
   - Condition: `{{ $json.error }}` Is Empty

5. **Append to File 노드** (True 분기)
   - File Path: `/home/pi/sensor-data.csv`
   - Data to Append:
     ```
     {{ $json.timestamp }},{{ $json.temperature }},{{ $json.humidity }}
     ```

#### 데이터 확인

```bash
tail -f ~/sensor-data.csv
```

---

### 튜토리얼 6: MQTT 스마트홈 제어

**목표**: MQTT로 스마트 디바이스 제어

#### 사전 준비

```bash
# Mosquitto MQTT 브로커 설치
sudo apt install -y mosquitto mosquitto-clients

# 자동 시작
sudo systemctl enable mosquitto
sudo systemctl start mosquitto

# 테스트
mosquitto_pub -h localhost -t test -m "Hello MQTT"
mosquitto_sub -h localhost -t test
```

#### n8n 워크플로우 구성

1. **MQTT Trigger 노드**
   - Broker URL: `mqtt://localhost:1883`
   - Topics: `home/sensors/#`
   - Client ID: `n8n-listener`

2. **Function 노드** (데이터 파싱)
   ```javascript
   const topic = $json.topic;
   const message = $json.message;

   // 온도 센서 데이터 파싱
   if (topic.includes('temperature')) {
     const temp = parseFloat(message);
     return [{
       json: {
         sensor: 'temperature',
         value: temp,
         timestamp: new Date().toISOString()
       }
     }];
   }

   return [{
     json: {
       topic: topic,
       message: message
     }
   }];
   ```

3. **IF 노드** (온도 임계값 체크)
   - Condition: `{{ $json.value }}` > 28

4. **MQTT 노드** (True 분기 - 에어컨 켜기)
   - Broker URL: `mqtt://localhost:1883`
   - Topic: `home/aircon/control`
   - Message: `ON`

#### 테스트

```bash
# 온도 데이터 발행
mosquitto_pub -h localhost -t home/sensors/temperature -m "30"

# 에어컨 제어 구독
mosquitto_sub -h localhost -t home/aircon/control
```

---

## 알림 & 모니터링

### 튜토리얼 7: Telegram 봇 만들기

**목표**: Telegram으로 알림 받기

#### 사전 준비

1. **Telegram Bot 생성**
   - Telegram에서 @BotFather 검색
   - `/newbot` 명령 실행
   - 봇 이름 입력
   - Bot Token 저장 (예: `123456789:ABCdefGHIjklMNOpqrsTUVwxyz`)

2. **Chat ID 얻기**
   - 생성한 봇과 대화 시작
   - 브라우저에서 접속:
     ```
     https://api.telegram.org/bot<YOUR_BOT_TOKEN>/getUpdates
     ```
   - `"chat":{"id":123456789}` 에서 ID 복사

#### n8n 워크플로우 구성

1. **Schedule Trigger**
   - 매일 오전 8시
   - Cron: `0 8 * * *`

2. **HTTP Request 노드** (날씨 API)
   - 튜토리얼 2 참조

3. **Function 노드** (메시지 포맷)
   ```javascript
   const weather = $json.weather[0].description;
   const temp = $json.main.temp;
   const city = $json.name;

   const message = `
   🌤 오늘의 날씨

   📍 ${city}
   🌡 온도: ${temp}°C
   ☁️ 날씨: ${weather}

   좋은 하루 되세요!
   `;

   return [{
     json: {
       message: message.trim()
     }
   }];
   ```

4. **Telegram 노드**
   - Credentials 설정:
     - Access Token: `YOUR_BOT_TOKEN`
     - Chat ID: `YOUR_CHAT_ID`
   - Text: `{{ $json.message }}`

#### 완성된 워크플로우

```
[Schedule] → [HTTP Request] → [Function] → [Telegram]
  (매일8시)    (날씨API)      (메시지작성)  (전송)
```

---

### 튜토리얼 8: 시스템 모니터링 & 알림

**목표**: CPU, 메모리, 디스크 사용률 모니터링

#### 모니터링 스크립트 생성

```bash
nano ~/n8n-scripts/system_monitor.py
```

`system_monitor.py`:

```python
#!/usr/bin/env python3
import psutil
import json

def get_system_stats():
    cpu_percent = psutil.cpu_percent(interval=1)
    memory = psutil.virtual_memory()
    disk = psutil.disk_usage('/')

    return {
        "cpu": {
            "percent": cpu_percent,
            "count": psutil.cpu_count()
        },
        "memory": {
            "percent": memory.percent,
            "total_gb": round(memory.total / (1024**3), 2),
            "used_gb": round(memory.used / (1024**3), 2),
            "available_gb": round(memory.available / (1024**3), 2)
        },
        "disk": {
            "percent": disk.percent,
            "total_gb": round(disk.total / (1024**3), 2),
            "used_gb": round(disk.used / (1024**3), 2),
            "free_gb": round(disk.free / (1024**3), 2)
        },
        "temperature": get_temperature()
    }

def get_temperature():
    try:
        with open('/sys/class/thermal/thermal_zone0/temp', 'r') as f:
            temp = float(f.read()) / 1000.0
            return round(temp, 1)
    except:
        return None

if __name__ == "__main__":
    stats = get_system_stats()
    print(json.dumps(stats))
```

```bash
chmod +x ~/n8n-scripts/system_monitor.py
pip3 install psutil
```

#### n8n 워크플로우 구성

1. **Schedule Trigger**
   - 10분마다
   - Cron: `*/10 * * * *`

2. **Execute Command 노드**
   - Command: `/home/pi/n8n-scripts/system_monitor.py`

3. **Function 노드** (데이터 파싱)
   ```javascript
   const output = $json.stdout;
   const stats = JSON.parse(output);

   return [{
     json: stats
   }];
   ```

4. **IF 노드** (임계값 체크)
   - Conditions (OR):
     ```
     {{ $json.cpu.percent }} > 80
     {{ $json.memory.percent }} > 85
     {{ $json.disk.percent }} > 90
     {{ $json.temperature }} > 75
     ```

5. **Function 노드** (True 분기 - 경고 메시지)
   ```javascript
   const { cpu, memory, disk, temperature } = $json;

   let warnings = [];

   if (cpu.percent > 80) {
     warnings.push(`⚠️ CPU 사용률 높음: ${cpu.percent}%`);
   }
   if (memory.percent > 85) {
     warnings.push(`⚠️ 메모리 사용률 높음: ${memory.percent}%`);
   }
   if (disk.percent > 90) {
     warnings.push(`⚠️ 디스크 사용률 높음: ${disk.percent}%`);
   }
   if (temperature > 75) {
     warnings.push(`🔥 온도 높음: ${temperature}°C`);
   }

   const message = `
   🚨 라즈베리파이 경고

   ${warnings.join('\n')}

   📊 현재 상태:
   CPU: ${cpu.percent}%
   메모리: ${memory.percent}% (${memory.used_gb}GB / ${memory.total_gb}GB)
   디스크: ${disk.percent}% (${disk.used_gb}GB / ${disk.total_gb}GB)
   온도: ${temperature}°C
   `;

   return [{
     json: {
       message: message.trim()
     }
   }];
   ```

6. **Telegram 노드**
   - Text: `{{ $json.message }}`

---

### 튜토리얼 9: 웹사이트 변경 감지

**목표**: 특정 웹페이지 변경 시 알림

#### n8n 워크플로우 구성

1. **Schedule Trigger**
   - 1시간마다
   - Cron: `0 * * * *`

2. **HTTP Request 노드**
   - Method: GET
   - URL: `https://example.com/page-to-monitor`

3. **HTML Extract 노드**
   - Extraction Mode: HTML Element
   - CSS Selector: `.price` (가격 요소)
   - Extraction Values:
     - Key: `price`
     - CSS Selector: `.price`
     - Return Value: Text

4. **Function 노드** (이전 값과 비교)
   ```javascript
   const currentPrice = $json.price;
   const previousPrice = $getPreviousPrice(); // 커스텀 함수

   // Static Data에 저장된 이전 가격 가져오기
   const static = this.getWorkflowStaticData('global');
   const prevPrice = static.lastPrice || currentPrice;

   // 현재 가격 저장
   static.lastPrice = currentPrice;

   // 가격 변경 확인
   const changed = prevPrice !== currentPrice;

   return [{
     json: {
       currentPrice: currentPrice,
       previousPrice: prevPrice,
       changed: changed,
       difference: currentPrice - prevPrice
     }
   }];
   ```

5. **IF 노드**
   - Condition: `{{ $json.changed }}` equals `true`

6. **Telegram 노드** (True 분기)
   - Text:
     ```
     💰 가격 변동 알림

     이전 가격: {{ $json.previousPrice }}원
     현재 가격: {{ $json.currentPrice }}원
     변동: {{ $json.difference }}원
     ```

---

## 데이터 처리 & 자동화

### 튜토리얼 10: CSV 파일 자동 처리

**목표**: CSV 파일을 읽어서 데이터 가공 후 저장

#### 샘플 CSV 생성

```bash
cat > ~/sample-data.csv << EOF
이름,나이,도시
홍길동,30,서울
김철수,25,부산
이영희,28,대구
EOF
```

#### n8n 워크플로우 구성

1. **Schedule Trigger**
   - 매일 자정
   - Cron: `0 0 * * *`

2. **Read Binary File 노드**
   - File Path: `/home/pi/sample-data.csv`

3. **Spreadsheet File 노드**
   - Operation: Read from File
   - File Format: CSV

4. **Function 노드** (데이터 가공)
   ```javascript
   // 각 행에 대해 처리
   const items = [];

   for (const item of $input.all()) {
     const data = item.json;

     // 나이 카테고리 추가
     let ageGroup;
     if (data.나이 < 20) ageGroup = '10대';
     else if (data.나이 < 30) ageGroup = '20대';
     else if (data.나이 < 40) ageGroup = '30대';
     else ageGroup = '40대 이상';

     items.push({
       json: {
         이름: data.이름,
         나이: data.나이,
         도시: data.도시,
         나이대: ageGroup,
         처리일시: new Date().toISOString()
       }
     });
   }

   return items;
   ```

5. **Spreadsheet File 노드**
   - Operation: Convert to File
   - File Format: CSV
   - File Name: `processed-data-{{ $now.format('YYYY-MM-DD') }}.csv`

6. **Write Binary File 노드**
   - File Path: `/home/pi/processed-{{ $now.format('YYYY-MM-DD') }}.csv`

---

### 튜토리얼 11: Google Sheets 연동

**목표**: 센서 데이터를 Google Sheets에 자동 기록

#### 사전 준비

1. **Google Cloud Console**
   - https://console.cloud.google.com 접속
   - 새 프로젝트 생성
   - Google Sheets API 활성화
   - 서비스 계정 생성
   - JSON 키 다운로드

2. **Google Sheets 생성**
   - 새 스프레드시트 생성
   - 서비스 계정 이메일과 공유

#### n8n 워크플로우 구성

1. **Schedule Trigger**
   - 10분마다

2. **Execute Command 노드**
   - 센서 데이터 읽기 (튜토리얼 5 참조)

3. **Function 노드**
   ```javascript
   const output = JSON.parse($json.stdout);

   return [{
     json: {
       timestamp: output.timestamp,
       temperature: output.temperature,
       humidity: output.humidity
     }
   }];
   ```

4. **Google Sheets 노드**
   - Credentials: (서비스 계정 JSON 키 입력)
   - Operation: Append
   - Document: (스프레드시트 ID)
   - Sheet: Sheet1
   - Columns:
     ```
     A: {{ $json.timestamp }}
     B: {{ $json.temperature }}
     C: {{ $json.humidity }}
     ```

---

### 튜토리얼 12: 데이터베이스 자동 백업

**목표**: PostgreSQL 데이터베이스 정기 백업

#### 백업 스크립트

```bash
nano ~/n8n-scripts/backup_database.sh
```

```bash
#!/bin/bash

DB_NAME="mydb"
DB_USER="dbuser"
BACKUP_DIR="/home/pi/db-backups"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/backup_$DATE.sql"

# 디렉토리 생성
mkdir -p $BACKUP_DIR

# 백업 실행
pg_dump -U $DB_USER -d $DB_NAME -F p -f $BACKUP_FILE

# 압축
gzip $BACKUP_FILE

# 7일 이상 오래된 백업 삭제
find $BACKUP_DIR -name "backup_*.sql.gz" -mtime +7 -delete

echo "Backup completed: $BACKUP_FILE.gz"
```

```bash
chmod +x ~/n8n-scripts/backup_database.sh
```

#### n8n 워크플로우 구성

1. **Schedule Trigger**
   - 매일 새벽 3시
   - Cron: `0 3 * * *`

2. **Execute Command 노드**
   - Command: `/home/pi/n8n-scripts/backup_database.sh`

3. **IF 노드**
   - Condition: Exit Code equals 0

4. **Telegram 노드** (True 분기)
   - Text:
     ```
     ✅ 데이터베이스 백업 완료

     날짜: {{ $now.format('YYYY-MM-DD HH:mm:ss') }}
     ```

5. **Telegram 노드** (False 분기)
   - Text:
     ```
     ❌ 데이터베이스 백업 실패

     오류: {{ $json.stderr }}
     ```

---

## 실전 프로젝트

### 프로젝트 1: 스마트 온실 자동화

**목표**: 온도/습도 기반 자동 환경 제어

#### 시스템 구성

- **센서**: DHT22 (온습도), 토양습도 센서
- **액추에이터**: 릴레이 모듈 (팬, 물펌프, LED 조명)
- **통신**: MQTT

#### 워크플로우 1: 센서 데이터 수집

1. **Schedule Trigger** (5분마다)
2. **Execute Command** (센서 읽기)
3. **Function** (데이터 파싱)
4. **MQTT** (데이터 발행)
5. **Google Sheets** (데이터 기록)

#### 워크플로우 2: 자동 환기

1. **MQTT Trigger** (온도 데이터 구독)
2. **IF** (온도 > 30°C)
3. **MQTT** (팬 ON)
4. **Wait** (10분)
5. **MQTT** (팬 OFF)

#### 워크플로우 3: 자동 급수

1. **MQTT Trigger** (토양습도 구독)
2. **IF** (습도 < 30%)
3. **MQTT** (펌프 ON)
4. **Wait** (30초)
5. **MQTT** (펌프 OFF)

#### 워크플로우 4: 조명 제어

1. **Schedule Trigger** (일출 시간)
2. **MQTT** (LED ON)
3. **Schedule Trigger** (일몰 시간)
4. **MQTT** (LED OFF)

---

### 프로젝트 2: 스마트 보안 시스템

**목표**: PIR 센서로 움직임 감지 및 알림

#### 필요 하드웨어

- PIR 모션 센서
- 카메라 모듈
- 부저

#### 워크플로우 구성

```python
# PIR 센서 스크립트
#!/usr/bin/env python3
import RPi.GPIO as GPIO
import time

PIR_PIN = 23

GPIO.setmode(GPIO.BCM)
GPIO.setup(PIR_PIN, GPIO.IN)

print("PIR 센서 대기중...")
GPIO.wait_for_edge(PIR_PIN, GPIO.RISING)
print("움직임 감지!")
```

#### n8n 워크플로우

1. **Webhook Trigger**
   - PIR 센서 스크립트가 호출

2. **Execute Command** (사진 촬영)
   - Command: `raspistill -o /tmp/capture.jpg`

3. **Read Binary File**
   - File: `/tmp/capture.jpg`

4. **Telegram 노드** (사진 전송)
   - Operation: Send Photo
   - Photo: `{{ $binary.data }}`
   - Caption: `🚨 움직임 감지! {{ $now.format('HH:mm:ss') }}`

5. **Execute Command** (부저 울리기)
   - Command: `python3 ~/n8n-scripts/buzzer.py`

---

### 프로젝트 3: RSS 피드 자동 모니터링

**목표**: RSS 피드를 모니터링하여 새 글 알림

#### n8n 워크플로우

1. **Schedule Trigger**
   - 30분마다
   - Cron: `*/30 * * * *`

2. **RSS Read 노드**
   - URL: `https://example.com/rss`

3. **Function 노드** (중복 제거)
   ```javascript
   const items = $input.all();
   const static = this.getWorkflowStaticData('global');

   // 마지막 확인 시간
   if (!static.lastCheck) {
     static.lastCheck = new Date().toISOString();
     return [];
   }

   const lastCheck = new Date(static.lastCheck);
   const newItems = [];

   for (const item of items) {
     const pubDate = new Date(item.json.pubDate);
     if (pubDate > lastCheck) {
       newItems.push(item);
     }
   }

   // 현재 시간 저장
   static.lastCheck = new Date().toISOString();

   return newItems;
   ```

4. **IF 노드**
   - Condition: Has Items

5. **Function 노드** (메시지 포맷)
   ```javascript
   const items = $input.all();
   let message = '📰 새로운 글\n\n';

   for (const item of items) {
     message += `📌 ${item.json.title}\n`;
     message += `🔗 ${item.json.link}\n\n`;
   }

   return [{
     json: {
       message: message
     }
   }];
   ```

6. **Telegram 노드**
   - Text: `{{ $json.message }}`

---

### 프로젝트 4: 파일 동기화 시스템

**목표**: 특정 폴더의 파일을 클라우드에 자동 백업

#### n8n 워크플로우

1. **File Trigger 노드** (파일 변경 감지)
   - Folder: `/home/pi/documents`
   - Events: create, update

2. **Read Binary File 노드**
   - File Path: `{{ $json.path }}`

3. **Switch 노드** (파일 타입 분류)
   - Rules:
     ```
     {{ $json.path.endsWith('.jpg') }} → 이미지
     {{ $json.path.endsWith('.pdf') }} → 문서
     default → 기타
     ```

4. **Google Drive 노드** (각 분기별)
   - Operation: Upload
   - Folder: (파일 타입별 폴더)
   - File Name: `{{ $json.fileName }}`

5. **Telegram 노드**
   - Text:
     ```
     ☁️ 파일 백업 완료

     📁 {{ $json.fileName }}
     📊 크기: {{ $json.size }}
     ⏰ {{ $now.format('HH:mm:ss') }}
     ```

---

## 고급 테크닉

### 테크닉 1: 에러 핸들링

```javascript
// Function 노드에서 try-catch 사용
try {
  const result = riskyOperation();
  return [{
    json: {
      success: true,
      data: result
    }
  }];
} catch (error) {
  return [{
    json: {
      success: false,
      error: error.message
    }
  }];
}
```

#### Error Trigger 노드 활용

1. 워크플로우에 **Error Trigger** 노드 추가
2. 에러 발생 시 자동 실행
3. 에러 로그 저장 또는 알림

---

### 테크닉 2: 병렬 처리

**Split In Batches 노드** 사용:

1. **HTTP Request** (대량 데이터)
2. **Split In Batches**
   - Batch Size: 10
3. **Function** (각 배치 처리)
4. **Loop** (모든 배치 완료까지)

---

### 테크닉 3: 조건부 실행

**Switch 노드** 활용:

```javascript
// Mode: Expression
// Output: {{ $json.type }}
// Routes:
// - type1 → 경로 1
// - type2 → 경로 2
// - default → 기본 경로
```

---

### 테크닉 4: Webhook 보안

#### Basic Auth 추가

```javascript
// Function 노드에서 인증 확인
const auth = $json.headers.authorization;

if (!auth || auth !== 'Bearer YOUR_SECRET_TOKEN') {
  throw new Error('Unauthorized');
}

// 정상 처리
return $input.all();
```

#### IP 화이트리스트

```javascript
const allowedIPs = ['192.168.1.100', '192.168.1.101'];
const clientIP = $json.headers['x-forwarded-for'] || $json.connection.remoteAddress;

if (!allowedIPs.includes(clientIP)) {
  throw new Error('Forbidden');
}
```

---

### 테크닉 5: 커스텀 노드 개발

n8n 커스텀 노드 생성:

```bash
# n8n-node-dev 설치
npm install -g n8n-node-dev

# 새 노드 생성
n8n-node-dev new

# 개발
cd n8n-nodes-mynode
npm run dev

# 빌드
npm run build

# n8n에 링크
npm link
cd ~/.n8n/nodes
npm link n8n-nodes-mynode
```

---

### 테크닉 6: 성능 최적화

#### 1. 데이터 크기 줄이기

```javascript
// Set 노드로 필요한 필드만 남기기
return [{
  json: {
    id: $json.id,
    name: $json.name
    // 불필요한 필드 제거
  }
}];
```

#### 2. 캐싱 활용

```javascript
// Static Data로 캐시 구현
const static = this.getWorkflowStaticData('global');
const cacheKey = 'weather_data';
const cacheTTL = 60 * 60 * 1000; // 1시간

if (static[cacheKey] && static[cacheKey].timestamp > Date.now() - cacheTTL) {
  return [{
    json: static[cacheKey].data
  }];
}

// API 호출
const data = fetchWeatherData();

// 캐시 저장
static[cacheKey] = {
  data: data,
  timestamp: Date.now()
};

return [{ json: data }];
```

#### 3. 비동기 처리

```javascript
// Promise.all로 병렬 처리
const promises = items.map(async (item) => {
  return await processItem(item);
});

const results = await Promise.all(promises);
```

---

## 다음 단계

### 추천 학습 경로

1. **n8n 공식 문서** 읽기
2. **n8n 커뮤니티** 가입 및 예제 탐색
3. **커스텀 노드** 개발 시도
4. **프로덕션 배포** (HTTPS, 모니터링)

### 추가 프로젝트 아이디어

- 🏠 스마트홈 통합 대시보드
- 📊 데이터 분석 자동화 파이프라인
- 🤖 챗봇 개발
- 📱 모바일 앱 백엔드
- 🔐 비밀번호 없는 인증 시스템

---

## 참고 자료

- [n8n 공식 문서](https://docs.n8n.io)
- [n8n 커뮤니티](https://community.n8n.io)
- [n8n Workflow 템플릿](https://n8n.io/workflows)
- [라즈베리파이 GPIO 가이드](https://pinout.xyz)

---

**즐거운 자동화 되세요! 🚀**
