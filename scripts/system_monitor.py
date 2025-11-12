#!/usr/bin/env python3
"""
시스템 모니터링 스크립트
라즈베리파이의 시스템 리소스를 모니터링합니다.

필요 라이브러리:
    pip3 install psutil

사용법:
    python3 system_monitor.py

출력:
    JSON 형식으로 CPU, 메모리, 디스크, 온도 정보 출력
"""

import json
import psutil
import sys


def get_cpu_info():
    """CPU 정보 수집"""
    return {
        "percent": round(psutil.cpu_percent(interval=1), 2),
        "count": psutil.cpu_count(),
        "frequency": {
            "current": round(psutil.cpu_freq().current, 2) if psutil.cpu_freq() else None,
            "min": round(psutil.cpu_freq().min, 2) if psutil.cpu_freq() else None,
            "max": round(psutil.cpu_freq().max, 2) if psutil.cpu_freq() else None
        }
    }


def get_memory_info():
    """메모리 정보 수집"""
    memory = psutil.virtual_memory()
    return {
        "percent": round(memory.percent, 2),
        "total_gb": round(memory.total / (1024**3), 2),
        "available_gb": round(memory.available / (1024**3), 2),
        "used_gb": round(memory.used / (1024**3), 2),
        "free_gb": round(memory.free / (1024**3), 2)
    }


def get_disk_info():
    """디스크 정보 수집"""
    disk = psutil.disk_usage('/')
    return {
        "percent": round(disk.percent, 2),
        "total_gb": round(disk.total / (1024**3), 2),
        "used_gb": round(disk.used / (1024**3), 2),
        "free_gb": round(disk.free / (1024**3), 2)
    }


def get_temperature():
    """라즈베리파이 CPU 온도 수집"""
    try:
        # 방법 1: thermal_zone0
        with open('/sys/class/thermal/thermal_zone0/temp', 'r') as f:
            temp = float(f.read().strip()) / 1000.0
            return round(temp, 1)
    except FileNotFoundError:
        pass

    try:
        # 방법 2: vcgencmd (라즈베리파이 전용)
        import subprocess
        result = subprocess.run(
            ['vcgencmd', 'measure_temp'],
            capture_output=True,
            text=True
        )
        if result.returncode == 0:
            # temp=42.0'C 형식에서 온도 추출
            temp_str = result.stdout.strip()
            temp = float(temp_str.split('=')[1].split("'")[0])
            return round(temp, 1)
    except (FileNotFoundError, subprocess.SubprocessError, IndexError, ValueError):
        pass

    # 온도를 가져올 수 없는 경우
    return None


def get_network_info():
    """네트워크 정보 수집"""
    net_io = psutil.net_io_counters()
    return {
        "bytes_sent_mb": round(net_io.bytes_sent / (1024**2), 2),
        "bytes_recv_mb": round(net_io.bytes_recv / (1024**2), 2),
        "packets_sent": net_io.packets_sent,
        "packets_recv": net_io.packets_recv
    }


def get_uptime():
    """시스템 가동 시간"""
    import time
    uptime_seconds = time.time() - psutil.boot_time()
    days = int(uptime_seconds // (24 * 3600))
    hours = int((uptime_seconds % (24 * 3600)) // 3600)
    minutes = int((uptime_seconds % 3600) // 60)

    return {
        "seconds": int(uptime_seconds),
        "formatted": f"{days}d {hours}h {minutes}m"
    }


def get_system_stats():
    """전체 시스템 통계 수집"""
    return {
        "cpu": get_cpu_info(),
        "memory": get_memory_info(),
        "disk": get_disk_info(),
        "temperature": get_temperature(),
        "network": get_network_info(),
        "uptime": get_uptime(),
        "timestamp": psutil.boot_time()
    }


def main():
    """메인 함수"""
    try:
        stats = get_system_stats()
        print(json.dumps(stats, indent=2))
        return 0
    except Exception as e:
        error_data = {
            "error": str(e),
            "type": type(e).__name__
        }
        print(json.dumps(error_data, indent=2), file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
