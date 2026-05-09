# WSL 路径复制右键菜单

## 项目目的

在 Windows 11 Explorer 中通过右键菜单复制可直接用于 WSL 的 Linux 路径。

示例：

- `\\wsl.localhost\Ubuntu-22.04\home\panyufei_01` -> `/home/panyufei_01`
- `C:\Users\YourName` -> `/mnt/c/Users/YourName`
- `E:\workspace\project` -> `/mnt/e/workspace/project`

## 目录结构

- `copy-wsl-path.ps1`：执行路径转换并写入剪贴板。
- `copy-wsl-path-hidden.vbs`：右键菜单实际调用脚本，隐藏执行，负责路径转换和写入剪贴板。
- `install-wsl-path-copy.ps1`：安装 Explorer 右键菜单，并按当前用户目录动态生成注册表文件。
- `uninstall-wsl-path-copy.ps1`：卸载 Explorer 右键菜单。

## 运行环境

- Windows 11
- WSL2 Ubuntu 22.04
- Windows PowerShell 5 或 PowerShell 7

本工具不需要后台常驻进程，也不需要开机启动。注册表菜单安装后会随 Explorer 自动可用。右键菜单默认调用 VBScript，避免出现 PowerShell 窗口。

## 使用方式

在 PowerShell 中进入本目录后运行：

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\install-wsl-path-copy.ps1
```

安装后，在 Windows Explorer 中右键文件或文件夹，进入“显示更多选项”，点击 `Copy WSL Linux path`。

如需只测试转换结果，不写入剪贴板：

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\copy-wsl-path.ps1 "\\wsl.localhost\Ubuntu-22.04\home\panyufei_01" -PassThru
```

## 卸载方式

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\uninstall-wsl-path-copy.ps1
```
