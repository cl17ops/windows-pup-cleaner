---
name: remove-360
description: 【卸载360全家桶】彻底清除 360安全卫士、360杀毒、360浏览器、360软件管家等所有360系软件。包括常规卸载、残留文件清理、注册表清理、服务禁用。适用场景：用户说"删除360""卸载360""清理360残留""360删不掉"等。
agent_created: true
---

# 卸载 360 全家桶

## 操作流程

### Step 1：常规卸载
先正常卸载，按顺序来：

1. **360软件管家** → 用 360 软件管家把自己卸载了
2. **360杀毒** → 控制面板 → 程序和功能 → 卸载
3. **360安全卫士** → 最后卸载这个（它会阻止前面的卸载）

> 卸载时 360 会弹出各种挽留窗口，全部点"狠心卸载""继续卸载""是"，一路拒绝到底。

### Step 2：残留文件目录清理
卸载后去以下目录，整个删除 360 相关文件夹：

```
C:\Program Files (x86)\360\
C:\Program Files\360\
C:\ProgramData\360\
C:\Users\lenovo\AppData\Roaming\360\
C:\Users\lenovo\AppData\Local\360\
C:\Users\lenovo\AppData\Local\360Chrome\
C:\Users\lenovo\AppData\Local\360WD\
```

### Step 3：注册表清理
打开注册表编辑器（Win+R → regedit），搜索并删除包含 `360` 的项：

```
HKEY_LOCAL_MACHINE\SOFTWARE\360Safe
HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\360Safe
HKEY_CURRENT_USER\Software\360Safe
HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\360*
```

> 只删明确含 360 的项，不要乱动其他注册表。

### Step 4：重启
改完重启电脑，360 彻底消失。

## 如果卸载被拦截
360 自我保护会阻止卸载。先：
- 打开 360 安全卫士 → 右上角设置齿轮 → **关闭自我保护**
- 然后再按 Step 1 卸载

## 卸载后推荐替代
- 杀毒：Windows Defender（系统自带，够用）
- 清理：系统自带的磁盘清理，或 Geek Uninstaller
- 浏览器：Edge / Chrome
