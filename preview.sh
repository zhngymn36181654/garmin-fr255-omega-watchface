#!/usr/bin/env bash
# 一键预览表盘：编译(fr255) + 启动模拟器 + 推送
# 用法：在项目目录下运行  ./preview.sh
set -e
cd "$(dirname "$0")"

SDK_DIR="$(cat ~/.Garmin/ConnectIQ/current-sdk.cfg 2>/dev/null | tr -d ' \n')"
[ -n "$SDK_DIR" ] && [ -d "$SDK_DIR/bin" ] || SDK_DIR="$(ls -d ~/.Garmin/ConnectIQ/Sdks/connectiq-sdk-* 2>/dev/null | tail -1)"
[ -d "$SDK_DIR/bin" ] || { echo "❌ 未找到 Connect IQ SDK，请先通过 SDK Manager 安装"; exit 1; }

if [ ! -f developer_key.der ]; then
    echo "→ 生成开发者密钥..."
    openssl genrsa -out developer_key.pem 4096 2>/dev/null
    openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
fi

echo "→ 编译表盘 (fr255)..."
"$SDK_DIR/bin/monkeyc" -d fr255 -w -f monkey.jungle -o ClassicAnalog.prg -y developer_key.der

# 清理旧的推流进程
pkill -f "com.garmin.monkeybrains.monkeydodeux" 2>/dev/null || true

if ! pgrep -f "bin/simulato[r]" >/dev/null; then
    echo "→ 启动模拟器..."
    "$SDK_DIR/bin/simulator" &
    for i in $(seq 1 15); do
        if ss -tlpn 2>/dev/null | grep -q "1234"; then
            break
        fi
        sleep 1
    done
    sleep 2
fi

echo "→ 推送到模拟器..."
"$SDK_DIR/bin/monkeydo" ClassicAnalog.prg fr255
