# Garmin Forerunner 255 $\times$ OMEGA 表盘

本项目是一个面向 **Garmin Forerunner 255** 的 Connect IQ 定制表盘。本文档是从零开始安装环境、构建、预览并部署到真实手表的完整操作指南：

---

## 1. 本人的项目环境

| 项目 | 版本 / 型号 |
|---|---|
| 操作系统 | Ubuntu 24.04.3 LTS（x86_64，GNOME 桌面） |
| 手表 | Garmin Forerunner 255（设备 ID：`fr255`） |
| Connect IQ SDK Manager | 9.2.0（Linux 版） |
| Java | OpenJDK 21（SDK 的编译/模拟工具依赖） |
| USB 连接 | 数据线 + 手表 MTP 模式 |

---

## 2. 环境搭建

### 2.1 安装系统依赖

```bash
sudo apt update
sudo apt install -y curl unzip openssl openjdk-21-jre-headless
```

### 2.2 安装 Connect IQ SDK Manager

```bash
curl -fL -o connectiq-sdk-manager-linux.zip \
  "https://developer.garmin.com/downloads/connect-iq/sdk-manager/connectiq-sdk-manager-linux.zip"
unzip -q connectiq-sdk-manager-linux.zip -d connectiq-sdk-manager
cd connectiq-sdk-manager
```

### 2.3 为 Ubuntu 24.04 打补丁（必须）

**背景**：SDK Manager 引用了 Ubuntu 24.04 已移除的旧库 `webkit2gtk-4.0` 与 `libsoup2.4`。修复方法是用 `patchelf` 将可执行文件中的依赖名替换为系统现有版本。


```bash
# 方式一：apt 安装（如果可用）
sudo apt install -y patchelf

# 方式二：官方静态二进制（apt 不可用时）
curl -fL -o /tmp/patchelf.tar.gz \
  "https://github.com/NixOS/patchelf/releases/download/0.18.0/patchelf-0.18.0-x86_64.tar.gz"
tar -xzf /tmp/patchelf.tar.gz -C "$HOME/.local" --strip-components=1
export PATH="$HOME/.local/bin:$PATH"
```

对 SDK Manager 的可执行文件执行三条替换：

```bash
cd connectiq-sdk-manager
patchelf --replace-needed libwebkit2gtk-4.0.so.37    libwebkit2gtk-4.1.so.0    bin/sdkmanager
patchelf --replace-needed libjavascriptcoregtk-4.0.so.18 libjavascriptcoregtk-4.1.so.0 bin/sdkmanager
patchelf --replace-needed libsoup-2.4.so.1           libsoup-3.0.so.0          bin/sdkmanager
```

启动管理器（出现 GUI 窗口即成功）：

```bash
./bin/sdkmanager
```

> 之后每次重新下载新版本的 SDK Manager，都需要对新文件重新执行上述三条补丁命令。

### 2.4 下载 SDK 与设备文件（在管理器界面内操作）

1. 在 SDK Manager 窗口中登录你的 Garmin 账号
2. 下载 **Connect IQ SDK 9.2.0**，安装完成后提示设为 active SDK 时选择 **Yes**
3. 打开 **Devices** 标签，下载 **fr255** 设备文件（模拟器与编译都需要）
4. 关闭管理器

安装位置（后续命令会用到）：

- SDK：`~/.Garmin/ConnectIQ/Sdks/connectiq-sdk-lin-9.2.0-*/`
- 设备：`~/.Garmin/ConnectIQ/Devices/fr255/`

### 2.5 生成开发者密钥

Connect IQ SDK 9 起，所有构建必须签名。在本仓库目录下生成密钥：

```bash
cd <本仓库目录>
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
```

> 仓库内的 `build.sh` / `preview.sh` 已内置该步骤：检测到 `developer_key.der` 缺失时会自动生成，可跳过手动执行。

---

## 3. 构建表盘

```bash
cd <本仓库目录>
./build.sh
```

产物：**`ClassicAnalog.prg`**（已签名的可部署文件）。

手动执行的等价命令（`SDK` 变量为 2.5 节中的 SDK 路径）：

```bash
"$SDK"/bin/monkeyc -d fr255 -w -f monkey.jungle -o ClassicAnalog.prg -y developer_key.der
```

---

## 4. 模拟器预览（无需手表）

### 4.1 给模拟器打补丁（Ubuntu 24.04 必须）

SDK 的模拟器与 SDK Manager 引用相同的旧库，需要执行同样的三条补丁：

```bash
SDK="$HOME/.Garmin/ConnectIQ/Sdks/connectiq-sdk-lin-9.2.0-"*
patchelf --replace-needed libwebkit2gtk-4.0.so.37    libwebkit2gtk-4.1.so.0    "$SDK"/bin/simulator
patchelf --replace-needed libjavascriptcoregtk-4.0.so.18 libjavascriptcoregtk-4.1.so.0 "$SDK"/bin/simulator
patchelf --replace-needed libsoup-2.4.so.1           libsoup-3.0.so.0          "$SDK"/bin/simulator
```

### 4.2 一键预览

```bash
cd <本仓库目录>
./preview.sh
```

`preview.sh` 自动完成：构建（目标 `fr255`）→ 启动模拟器 → 将表盘推送到模拟器（`monkeydo ClassicAnalog.prg fr255`）。

手动执行的等价命令（顺序不可颠倒，模拟器必须先启动）：

```bash
"$SDK"/bin/simulator &
"$SDK"/bin/monkeydo ClassicAnalog.prg fr255
```

> 注意：设备 ID 使用 **`fr255`**（与真机一致的 ID）。不要使用带 `_sim` 后缀的 ID，模拟器不识别。

---

## 5. 部署到真实手表（Forerunner 255）

**关键说明**：FR255 的 USB **"Garmin" 模式是专有接口，不会在系统中显示为存储设备**；部署必须使用 **MTP 模式**。

### 5.1 连接并切换 MTP 模式

1. 用数据线将手表连接电脑
2. 在手表上选择 USB 模式为 **MTP**

### 5.2 确认系统识别

```bash
gio mount -l | grep -i mtp
```

输出形如：

```
Mount(1): mtp -> mtp://091e_4f98_XXXX/
```

记下其中的 `mtp://` URI（每台设备/每次连接末尾的序列号不同）。

### 5.3 复制表盘到手表

将构建产物复制到手表的 Apps 目录。**必须使用 `gio copy`**（MTP 文件系统不支持 `cp` 直接写入）：

```bash
gio copy ClassicAnalog.prg "mtp://091e_4f98_XXXX/Internal Storage/GARMIN/Apps/ClassicAnalog.prg"
```

> 若 5.2 中未找到 mtp 挂载，可在文件管理器（Nautilus）中确认手表已出现，gvfs 挂载路径一般为
> `/run/user/$(id -u)/gvfs/mtp:host=091e_4f98_XXXX/Internal Storage/GARMIN/Apps/`。

### 5.4 弹出并拔线

```bash
gio mount -u "mtp://091e_4f98_XXXX"
```

随后拔掉数据线。手表会自动安装该表盘。

### 5.5 在手表上启用

手表上：**长按主界面 → 表盘 → 选择 "Classic Analog"**。

---

## 6. 日常迭代流程

1. （如需）修改代码
2. `./build.sh` 或 `./preview.sh`
3. 部署：插线 → 手表切 MTP → `gio copy`（同名覆盖即可）→ 弹出拔线 → 手表选择表盘

---

## 7. 常见问题（FAQ）

| 问题 | 处理 |
|---|---|
| SDK Manager / 模拟器启动后立即退出 | 未打补丁。按 2.4 / 4.1 执行三条 `patchelf` 命令 |
| 构建报错 `The private key was not specified` | 缺少 `developer_key.der`；运行 `./build.sh` 会自动生成 |
| 构建报错 `Invalid device id 'fr255'` | 未下载设备文件；在 SDK Manager 的 Devices 标签下载 `fr255` |
| 模拟器窗口没有表盘 | 确认模拟器已启动，且 `monkeydo` 使用设备 ID `fr255`（不带 `_sim`） |
| `gio mount -l` 看不到 MTP 设备 | 确认手表已选择 MTP 模式（而非 Garmin 模式），并重新插拔数据线 |
| `gio copy` 报 `Operation not supported` | 请确认使用 `gio copy`（不要用 `cp`） |
| 手表表盘列表中没有新表盘 | 确认 `.prg` 已复制到 `Internal Storage/GARMIN/Apps/`，文件名建议保持 `ClassicAnalog.prg`；拔线后等待手表完成安装 |

---

## 8. 可选：VS Code + Monkey C 插件（用于编辑代码）

以下内容仅对想要阅读/修改代码的开发者有用；纯部署场景可跳过。

1. **安装 VS Code**（Ubuntu 24.04 便携版需加 `--no-sandbox` 才能启动）：
   ```bash
   curl -fL -o /tmp/vscode.tar.gz "https://code.visualstudio.com/sha/download?build=stable&os=linux-x64"
   tar -xzf /tmp/vscode.tar.gz -C "$HOME/apps"
   "$HOME/apps/VSCode-linux-x64/code" --no-sandbox
   ```
   Ubuntu 24.04 默认禁止非特权用户命名空间，且便携版 `chrome-sandbox` 无 root:4755 权限，因此必须加 `--no-sandbox`。
2. **安装 Monkey C 插件**：扩展市场搜索 `Monkey C`（作者 Garmin）→ 安装。
3. 打开本仓库目录后，可在 VS Code 中编辑 `source/` 下的代码；构建与部署仍按本文档第 3–5 节执行。
