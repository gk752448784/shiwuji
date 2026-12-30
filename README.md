# 拾物记（Shiwuji）· HarmonyOS NEXT

一款为纯血鸿蒙（HarmonyOS NEXT）打造的极简个人物品与资产折旧管理应用（`v1.4.0`），使用 ArkTS Stage 模型原生开发，数据完全本地存储，零账号依赖、零广告。

## 核心功能
- **物品与资产管理**：记录购入日期、价格、分类、自定义图标（内置 62+ 图标库）、状态（在用 / 退役 / 卖出等），自动计算持有天数与日均成本/折旧。
- **展示柜 & 拖拽排序**：支持物品展示与拖拽自定义排序，适配手机与平板大屏布局。
- **桌面服务卡片（Widget）**：支持鸿蒙桌面卡片与深度链接直达。
- **本地 ZIP 备份与恢复**：内置纯 TypeScript ZIP 编解码与数据校验（含图片资产），支持导出与导入完整备份包。
- **单元测试**：`tests/` 目录覆盖核心折旧计算与 ZIP 备份校验逻辑。

## 目录结构
- `AppScope/`：应用全局配置（包名、版本、图标）
- `entry/`：主模块源码（ArkTS UI、状态模型、本地存储、ZIP 备份、服务卡片）
- `tests/`：核心逻辑与备份编解码单元测试
- `build.sh` / `build-release.sh`：基于 HarmonyOS Command Line Tools 的命令行构建与签名打包脚本

## 编译与运行
1. **DevEco Studio**：直接打开本项目根目录，配置签名证书后即可在真机或模拟器运行。
2. **命令行构建**：安装 HarmonyOS Command Line Tools（默认路径 `~/.local/share/harmonyos/command-line-tools`，可通过环境变量 `HARMONYOS_CLI_DIR` 覆盖），执行：
   ```bash
   bash build.sh
   ```
   产物输出为 `dist/shiwuji-harmonyos-unsigned.hap`。

## 开源协议
本项目基于 [MIT License](LICENSE) 开源。
