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

### 准备工作

1. 在本地安装并认证 GitHub CLI（gh），并在安全位置保存好访问令牌（推荐通过 CI secrets 或环境变量注入）。

2. 赋予脚本执行权限：（首次使用）

```bash
chmod +x add_to_team.sh export_teams_members_csv.sh
```

### 运行脚本

- 运行模式（二选一）
  - 脚本内赋值并运行：编辑脚本顶部的变量并保存后运行。
  - 命令行传参运行：使用 VAR=value 形式运行，无需修改脚本文件。

1. 导出团队成员到 CSV

   - 脚本内赋值并运行
   - 命令行传参运行，脚本会在 `OUT_DIR`（默认当前目录）生成 `teams_members.csv`。

   ```bash
   ORG=your-org OUT_DIR=. ./export_teams_members_csv.sh
   ```

2. 将 CSV 中成员批量添加到团队

   - 脚本内赋值并运行
   - 命令行传参运行

     - 请确认 `ORG` 和 `TEAM_SLUG` 正确且 gh 已认证

       ```bash
       ORG=your-org TEAM_SLUG=your-team CSV=teams_members.csv ./add_to_team.sh
       ```

     - 或传入单独用户名列表：

       ```bash
       ORG=your-org TEAM_SLUG=your-team USERS=alice,bob ./add_to_team.sh
       ```

### 注意事项

- 脚本支持 `--help` 或 `-h` 查看简要用法。
- 若 CSV 包含 header `member_login`，脚本会自动使用该列；否则会读取第一列作为登录名。

## 项目架构

```
github-teamsh/
├── add_to_team.sh              # 将 CSV 中成员添加到 GitHub 团队的脚本
├── export_teams_members_csv.sh # 导出组织/团队成员为 CSV 的脚本
└── teams_members.csv           # 示例/导出结果（可由脚本生成）
```

## 许可证

本项目采用 Apache License 2.0，详见仓库根目录的 `LICENSE` 文件。
