# Kim-ETLstack

[English](README.md) · **简体中文**

**让 Power BI 里的每个数字都能追溯到源数据。** Kim-ETLstack 为编程智能体提供 10 个技能、7 份工程规范，以及 Azure Data Factory、SQL 和 Power BI 模板。

为什么标记为「已解决」的工单有 **8 张**，报表却只显示 **7 张**？打开[模拟工单示例](examples/demo-helpdesk/)，你会看到 12 条记录对应 11 张工单。每张工单只保留最新记录后，8 张状态为已解决，其中 1 张缺少解决时间。按照这个统计口径，[DAX 度量值](templates/powerbi/measures_example.dax)只计入 7 张。你可以一路追溯到[原始 CSV](examples/demo-helpdesk/source_tickets.csv)。

## 让智能体安装

把下面这句话粘贴给有本地文件和终端权限的 Codex、Google Antigravity 或 Claude Code。

```text
请按照 README 从 https://github.com/KimJin-DDJ/Kim-ETLstack 安装 Kim-ETLstack，并在本地验证全部 10 个技能。
```

### 本地安装步骤

1. 用 Git 将工具包克隆到长期保留的目录。安装后的技能通过绝对路径读取指南和模板，安装后请保留这个目录。
2. 确认智能体的技能目录。下方命令使用 `~/.agents/skills`。Claude Code 用户可以省略目录参数，使用默认的 `~/.claude/skills`。
3. **如果目标目录已存在与 [skills/](skills/) 下任一技能同名的文件夹，请先停下。** 安装脚本会替换同名文件夹，请先备份或另选目录。安装只在本地进行，无需登录 Azure、访问数据库或部署资源。

**Windows · PowerShell**

```powershell
git clone https://github.com/KimJin-DDJ/Kim-ETLstack.git "$HOME/Kim-ETLstack"
& "$HOME/Kim-ETLstack/setup.ps1" -SkillsDir "$HOME/.agents/skills"
```

**macOS / Linux · Bash**

```bash
git clone https://github.com/KimJin-DDJ/Kim-ETLstack.git "$HOME/Kim-ETLstack"
bash "$HOME/Kim-ETLstack/setup.sh" --skills-dir "$HOME/.agents/skills"
```

检查 10 个技能目录，每个目录都应有一份 `SKILL.md`，其中的 `{{KIT_ROOT}}` 应已替换为本地工具包路径。重启智能体，请它列出可用的 ETL 技能。卸载时，在原安装命令末尾加上 `-Uninstall` 或 `--uninstall`。卸载将删除同名目录，包括其中的本地修改。

## 试做第一个项目

打开一个空的项目目录，向智能体发送以下指令。

```text
使用 etl-start 和示例 CSV 规划一个工单看板，说明如何在每个阶段核对工单数量。只在本地工作，做改动前先问我。
```

想亲自核对数字，可以在空的测试数据库里运行 [seed.sql](examples/demo-helpdesk/seed.sql)，再[跟着三张工单](examples/demo-helpdesk/README.md#follow-three-tickets-from-source-to-report)从源数据走到报表。

| 阶段 | 查看代码 | 核对内容 |
| --- | --- | --- |
| Land · 落地 | [暂存表](templates/sql/01_stg_tables.sql) | 保留全部 12 条源记录和装载信息。 |
| Clean · 清洗 | [清洗过程](templates/sql/02_clean_procs.sql) | 每张工单保留最新记录，得到 11 张工单。 |
| Model · 建模 | [核心模型](templates/sql/03_core_model.sql) | 每张工单对应一行事实记录，无法匹配的类别归入 UNKNOWN。 |
| Serve · 报表供数 | [供数视图](templates/sql/04_serve_views.sql) | 从报表中的 7 张已解决工单追溯到解决时间判定规则。 |

## 按问题查找

| 问题 | 阅读（英文） |
| --- | --- |
| 整体架构是什么样？ | [架构说明](ARCHITECTURE.md#the-whole-picture) |
| 怎么读 schema，怎么给每一列写说明？ | [数据字典示例](examples/demo-helpdesk/DATA_DICTIONARY.md#how-to-read-a-schema)和[模板](templates/handover/DATA_DICTIONARY_TEMPLATE.md) |
| 从新数据源到发布完成，有哪些步骤？ | [ADF 管道指南](docs/05_build_pipeline.md#from-a-new-source-to-a-finished-release) |
| 每次发布后要留下什么？ | [快照规则](standards/STUDIO_AND_RELEASE.md#8-snapshot-after-release)和[示例记录](examples/demo-helpdesk/release-record-example.md) |

## 按任务选择技能

| 技能 | 用途 |
| --- | --- |
| [etl-start](skills/etl-start/SKILL.md) | 明确业务问题、数据来源和审批流程。 |
| [etl-connect-source](skills/etl-connect-source/SKILL.md) | 规划数据连接，避免密钥进入聊天和 Git。 |
| [etl-model](skills/etl-model/SKILL.md) | 检查可复用的事实表和维度表。 |
| [etl-pipeline](skills/etl-pipeline/SKILL.md) | 用 [ADF 模板](templates/adf/)搭建数据管道。 |
| [etl-powerbi](skills/etl-powerbi/SKILL.md) | 编写可追溯的 Power BI 查询和度量值。 |
| [etl-query](skills/etl-query/SKILL.md) | 编写带编号的 SQL 或 DAX 查询，记录验证结果。 |
| [etl-review](skills/etl-review/SKILL.md) | 对照[工程规范](standards/)审查改动。 |
| [etl-release](skills/etl-release/SKILL.md) | 发布前核对授权、运行记录和数据结果。 |
| [etl-handover](skills/etl-handover/SKILL.md) | 起草数据字典和上手指南。 |
| [etl-closeout](skills/etl-closeout/SKILL.md) | 更新任务、决策和项目笔记。 |

## 搭建自己的数据管道

先阅读[架构说明](ARCHITECTURE.md)，再按顺序阅读英文指南，或直接进入当前需要的环节。

[准备工作](docs/00_prerequisites.md) · [GitHub](docs/01_github_repo.md) · [ADF 与 Git](docs/02_adf_setup_and_git.md) · [数据源](docs/03_connect_sources.md) · [目标数据库](docs/04_target_database.md) · [数据管道](docs/05_build_pipeline.md) · [Power BI](docs/06_power_bi.md) · [运维与交接](docs/07_operate_and_handover.md)

如需加入[项目指令片段](CLAUDE.md.snippet)，请先核对内容并改成本地工具包路径。工程规范用于指导智能体，实际权限由你的环境控制。查询输出应排除个人信息，写入、发布和刷新前应分别取得明确授权。用于生产前，请在自己的环境中验证模板：SQL 只做过语法检查，还没有在数据库引擎上运行过；ADF 模板也还没有导入过真实的数据工厂。

[MIT 许可证](LICENSE)
