#!/usr/bin/env python3
"""
GPIO LED 제어 스크립트
라즈베리파이 GPIO 핀으로 LED를 제어합니다.

필요 라이브러리:
    sudo apt install pigpio python3-pigpio
    sudo systemctl start pigpiod

사용법:
    python3 gpio_control.py on   # LED 켜기
    python3 gpio_control.py off  # LED 끄기

하드웨어 연결:
    GPIO 17 → LED(+) → 저항(220Ω) → GND
"""

import sys
import pigpio


# 사용할 GPIO 핀 번호 (BCM 모드)
LED_PIN = 17


def set_led_state(state):
    """
    LED 상태 설정

    Args:
        state (str): 'on' 또는 'off'

    Returns:
        int: 성공 시 0, 실패 시 1
    """
    # pigpio 연결
    pi = pigpio.pi()

    if not pi.connected:
        print("Error: pigpio 데몬에 연결할 수 없습니다.", file=sys.stderr)
        print("다음 명령으로 pigpiod를 시작하세요:", file=sys.stderr)
        print("  sudo systemctl start pigpiod", file=sys.stderr)
        return 1

    try:
        # GPIO 핀 모드 설정 (출력)
        pi.set_mode(LED_PIN, pigpio.OUTPUT)

        # LED 제어
        if state.lower() == "on":
            pi.write(LED_PIN, 1)  # HIGH
            print(f"LED ON (GPIO {LED_PIN})")
            return 0
        elif state.lower() == "off":
            pi.write(LED_PIN, 0)  # LOW
            print(f"LED OFF (GPIO {LED_PIN})")
            return 0
        else:
            print(f"Error: 잘못된 상태 '{state}'", file=sys.stderr)
            print("사용법: gpio_control.py [on|off]", file=sys.stderr)
            return 1

    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        return 1

    finally:
        # pigpio 연결 종료
        pi.stop()


def main():
    """메인 함수"""
    if len(sys.argv) < 2:
        print("사용법: gpio_control.py [on|off]")
        print()
        print("예제:")
        print("  gpio_control.py on   # LED 켜기")
        print("  gpio_control.py off  # LED 끄기")
        return 1

    state = sys.argv[1]
    return set_led_state(state)


if __name__ == "__main__":
    sys.exit(main())
