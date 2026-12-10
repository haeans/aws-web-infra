#!/bin/bash
PKG=apache2

if [ "$(id -u)" -ne 0 ]; then
    echo "sudo로 실행하세요: sudo ./install-apache.sh"
    exit 1
fi

if dpkg-query -W -f='${Status}' "$PKG" 2>/dev/null | grep -q "install ok installed"; then
    echo "[1/3] $PKG 이미 설치됨, 설치 건너뜀"
else
    echo "[1/3] $PKG 설치 시작"
    if ! apt-get update -q || ! apt-get install -y -q "$PKG"; then
        echo "설치 실패"
        exit 1
    fi
fi

echo "[2/3] 서비스 시작"
systemctl enable --now "$PKG"

CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost)
if [ "$CODE" = "200" ]; then
    echo "[3/3] 응답 확인: $CODE, 완료"
else
    echo "[3/3] 응답 이상: $CODE"
    exit 1
fi
