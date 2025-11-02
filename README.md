# github-teamsh
> 文档分析：Claude Sonnet 4.5
> 生成日期：2025-11-03

这是一个用于管理 GitHub 团队成员与导出团队成员 CSV 的轻量脚本集合（Shell 脚本）。

## 项目简介

本仓库包含若干脚本，用于在命令行下对 GitHub 团队进行批量操作和导出：

项目特性：
- 添加成员到指定团队（`add_to_team.sh`）
- 导出团队成员为 CSV（`export_teams_members_csv.sh`）
- 使用纯 Shell 脚本，无额外依赖（仅需常见命令行工具）

## 快速开始

先决条件：在本地安装并认证 GitHub CLI（gh），并在安全位置保存好访问令牌（推荐通过 CI secrets 或环境变量注入）。

1) 运行模式（二选一）
- 脚本内直接赋值并运行：编辑脚本顶部的变量并保存后运行。
- 命令行临时传参：使用 VAR=value 形式运行，无需修改脚本文件。

2) 权限（首次使用）

```bash
chmod +x add_to_team.sh export_teams_members_csv.sh
```

3) 导出团队成员到 CSV
- 命令行传参方式（推荐，用于 CI 或一次性运行）：

```bash
ORG=your-org OUT_DIR=. ./export_teams_members_csv.sh
```

脚本会在 `OUT_DIR`（默认当前目录）生成 `teams_members.csv`。

4) 将 CSV 中成员批量添加到团队

- 真实执行（请确认 `ORG` 和 `TEAM_SLUG` 正确且 gh 已认证）：

```bash
ORG=your-org TEAM_SLUG=your-team CSV=teams_members.csv ./add_to_team.sh
```

或者传入单独用户名列表：

```bash
ORG=your-org TEAM_SLUG=your-team USERS=alice,bob ./add_to_team.sh
```

5) 示例：在脚本里直接填写并运行
- 编辑 `add_to_team.sh` 顶部：

```bash
ORG="your-org"
TEAM_SLUG="your-team"
users=(alice bob charlie)
```

然后：

```bash
./add_to_team.sh
```

注意事项：
- 脚本支持 `--help` 或 `-h` 查看简要用法。
- 若 CSV 包含 header `member_login`，脚本会自动使用该列；否则会读取第一列作为登录名。

如需把 `add_to_team.sh` 改为其它输入方式（如命令行选项 `-c/--csv`），我可以继续完善。 

## 项目架构

```
github-teamsh/
├── add_to_team.sh              # 将 CSV 中成员添加到 GitHub 团队的脚本
├── export_teams_members_csv.sh # 导出组织/团队成员为 CSV 的脚本
└── teams_members.csv           # 示例/导出结果（可由脚本生成）
```

### 核心功能/目录

- 脚本均为 POSIX/ Bash 可执行脚本，便于在 CI 或本地运行。
- 输出文件 `teams_members.csv` 可用于审计或作为其他脚本的输入。

### 工程化配置

- 无需构建步骤；脚本直接运行即可。

## 开发说明

- 代码风格以可读、注释清晰为主；若需修改脚本，请先在分支上验证后提交 Pull Request。

## 许可证

本项目采用 Apache License 2.0，详见仓库根目录的 `LICENSE` 文件。

## 原有内容

无原有内容（目标文件夹中原无 README）。
