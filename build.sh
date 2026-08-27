#!/usr/bin/env bash
# 一键构建表盘（macOS / Linux）
# 用法：在项目根目录执行  ./build.sh
# 产物：ClassicAnalog.iq（用 monkeydo 在模拟器里打开，或部署到手表）
set -e
cd "$(dirname "$0")"

# 如果 monkeyc 不在 PATH 里，把下面这行改成你的 SDK 实际路径，例如：
# MONKEYC="$HOME/.Garmin/ConnectIQ/Sdks/connectiq-sdk-lin-9.2.0-*/bin/monkeyc"
MONKEYC="${MONKEYC:-monkeyc}"

# 开发者密钥：SDK 9 起编译必须签名；没有就自动生成一个
if [ ! -f developer_key.der ]; then
    echo "→ 未找到 developer_key.der，正在自动生成..."
    openssl genrsa -out developer_key.pem 4096 2>/dev/null
    openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
fi

"$MONKEYC" -w -f monkey.jungle -o ClassicAnalog.iq -y developer_key.der
echo "✔ 构建完成：ClassicAnalog.iq"
