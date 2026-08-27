@echo off
rem 一键构建表盘（Windows）
rem 用法：在项目根目录执行  build.bat
rem 产物：ClassicAnalog.iq（用 monkeydo 在模拟器里打开，或部署到手表）

rem 如果 monkeyc 不在 PATH 里，把下面这行改成你的实际路径，例如：
rem set MONKEYC=C:\Users\你的用户名\.Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.2.0-*\bin\monkeyc.bat
if "%MONKEYC%"=="" set MONKEYC=monkeyc

rem 开发者密钥：SDK 9 起编译必须签名
if not exist developer_key.der (
    echo 未找到 developer_key.der，请先运行以下命令生成密钥：
    echo   openssl genrsa -out developer_key.pem 4096
    echo   openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
    exit /b 1
)

%MONKEYC% -w -f monkey.jungle -o ClassicAnalog.iq -y developer_key.der
echo 构建完成：ClassicAnalog.iq
