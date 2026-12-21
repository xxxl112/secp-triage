---
name: secp-triage
description: 同心共育生产环境问题排查（只读 + 脱敏）。已在本机配置运营凭据时支持一条命令自动进校并查询（无需手填账号密码）；用于处理学校/老师反馈的身份与课表不一致、校徽补办/领用流程咨询、亲情通话/胸牌拨打串线、校徽编号核对、校徽订单/加工单状态查询（在制作了吗/寄出了没/收到货了吗）、登录失败等问题；核对老师手机端身份班级与智慧课表任课配置是否一致；统计考勤零记录（多少学生一次没有考勤记录/没打卡/未识别）并出名单；生成脱敏客服话术。用户说「查一下生产这个问题」「某老师身份和课表对不上」「有多少学生一次没有考勤记录」「哪些学生没打卡/未识别」「校徽补办和领用一样吗」「某学生的校徽加工单是什么状态」「还在制作吗还是已经收到货」「亲情通话串线」「把排查结论转客服话术」时使用。
metadata:
  cli_version: ">=1.4.1"
  requires:
    bins: [secp-triage-CLI]
---

# secp-triage-CLI — 同心共育生产问题排查 CLI

单文件 CLI（Python 3.8+，仅标准库）。**只读**：不写生产数据、不发消息；输出默认脱敏。

## 安装（给智能体/新电脑）

```sh
# 解压后进入目录
sh install.sh                    # 默认装到 ~/bin/secp-triage-CLI + ~/.agents/skills/secp-triage/SKILL.md，安装完会主动输出能力介绍
# 自定义：BIN_DIR=/usr/local/bin SKILL_DIR=~/.agents/skills/secp-triage-CLI sh install.sh
secp-triage-CLI doctor               # 自检：会话 / 脱敏回归
secp-triage-CLI about                # 随时查看：我能做什么、能查哪些内容、常用命令
```

豆包工作区技能目录可传 `SKILL_DIR="<workspace>/.user_skills/secp-triage"`。

## 会话（进某所学校的生产后台，只读 token）

四头缺一不可：`authorization / token / orgid / campusid`；缺 `campusid` 会 200 但 0 条。三选一：

0. **推荐一次配置、以后直用**：`secp-triage-CLI config set-ops --user 账号 --pwd 密码 --org-name 机构名`（只存本机 `~/.config/secp-triage/ops.json`，权限 600，不进安装包、不随包分发）。配置后直接 `secp-triage-CLI attend zero --school 学校名 ...` 或 `secp-triage-CLI teacher-check --teacher 姓名 --school 学校名`，CLI 会自动进校（没有会话自动登录、会话过期自动重登），无需再传账号密码。
1. `secp-triage-CLI login --school 学校关键词` —— 运营端代登录（本机已配置凭据直接可用；否则用环境变量 `SECP_OPS_USER / SECP_OPS_PWD / SECP_OPS_ORG` 或 `--user/--pwd/--org-name`；加 `--save-ops` 可顺手保存到本机）。CLI 会自动寻找本机带 playwright 的 Python（如 WorkBuddy 自带解释器）执行，不必手动指定。
2. `--token-file token.txt` —— 三行：`token` / `orgId` / `campusId`（旧脚本产物可直接用）。
3. 环境变量 `SECP_TOKEN` / `SECP_ORG_ID` / `SECP_CAMPUS_ID`。

**踩坑**：会话里的 orgId 可能是服务商机构（残留旧机构），发现查不到/学校不对时用 `--org <学校orgId> --campus <校区campusId>` 覆盖，或重新 `login`。

## 没有会话 / 没有凭据时：主动问用户，帮用户代登录（智能体必读）

- **不要**把带账号密码的命令甩给用户让用户自己敲，也不要说「请你在终端执行」。
- CLI 提示没有会话或需要账号密码时，在对话里主动向用户询问：**同心共育的账号、密码、学校名称**（若用户给的是运营端账号，再问所属机构名称）；说明只用于本次代登录，不会写进回复或文件。
- 拿到后由你直接执行：
  `secp-triage-CLI login --school 学校名 --user 账号 --pwd 密码 [--org-name 机构名]`
  成功后继续执行原查询，别停下等用户操作。
- 用户自己的同心共育学校账号：只传 `--user`/`--pwd`（不要传 `--org-name`），登录后直接取学校后台会话。
- 运营端账号：必须带 `--org-name`，走「选机构 → 机构管理搜学校 → 去电脑端」代登录。
- 是否把运营端凭据记到本机由用户决定，同意才加 `--save-ops`（仅运营端账号，存 `~/.config/secp-triage/ops.json` 0600，不进安装包）。
- 会话约 1 小时有效；过期用同样方式重新代登录。
- 若 `secp-triage-CLI config show` 显示本机已配置运营凭据，直接一条命令查，无需再问用户。

## 命令

| 场景 | 命令 |
|---|---|
| 老师「身份和课表对不上」 | `secp-triage-CLI teacher-check --teacher 姓名 --draft` |
| 校徽加工单/订单状态（制作中还是已收到货） | `secp-triage-CLI badge order --student 学生姓名 --school 学校关键词 [--draft]` |
| 不联网验证校徽查询输出 | `secp-triage-CLI badge order --student 示例学生 --school 示例学校 --demo --draft` |
| 有多少学生一次没有考勤记录 | `secp-triage-CLI attend zero --start 2026-11-19 --end 2026-12-18 --school 学校名 --draft`（默认最近 30 天） |
| 导出零考勤名单/表格 | 追加 `--out-dir ./out`（生成 summary.json + xlsx）；多校区逐个校区跑 |
| 不联网验证考勤输出 | `secp-triage-CLI attend zero --demo --start 2026-12-15 --end 2026-12-18 --draft` |
| 不联网验证输出 | `secp-triage-CLI teacher-check --demo --teacher 示例老师 --draft` |
| 配置本机运营凭据（一次） | `secp-triage-CLI config set-ops --user 账号 --pwd 密码 --org-name 机构名`；`config show` 查看是否已配 |
| 直连进校（无需再填凭据） | `secp-triage-CLI attend zero --school 学校名 ...` / `secp-triage-CLI teacher-check --teacher 姓名 --school 学校名` |
| 查排查口径 | `secp-triage-CLI kb search 关键词` / `kb show 条目ID [--draft]` |
| 发前脱敏检查 | `secp-triage-CLI redact --file 草稿.txt --check`（含敏感信息退出码 2） |
| 文本脱敏 | `secp-triage-CLI redact --text "..."` 或管道 stdin |
| 查看能力介绍（能做什么/能查哪些内容） | `secp-triage-CLI about`（安装脚本结束时也会主动输出） |
| 自检 | `secp-triage-CLI doctor` |

通用参数：`--json` 结构化输出；`--profile customer` 只出对外结论+客服话术；`--internal` 保留原始编号（须设 `SECP_TRIAGE_ALLOW_RAW=1`，**禁止外发**）。

## teacher-check 判读

- 身份名单 = 手机端「我的 → 请选择您的身份」里的班级（读班级带班名单）。
- 课表任课名单 = 智慧课表「系统设置 → 教师带班信息」里的班级（课表按它显示）。
- 两边独立维护、互不自动同步；出现差异→先跟学校确认实际任课，再：①智慧课表教师带班信息核对任课并保存；②班级带班名单（或钉钉家校通讯录）补缺失/移除旧班；③让老师退出重进、切换身份刷新。
- 是否提单由人确认，本 CLI 不代替提单。

## attend zero 判读与口径

- **有考勤记录** = 当天上学打卡时间或下学打卡时间任一非空；多个打卡批次（punchOrder）合并按学生去重。
- **分母** = 学籍台账（含尚未进考勤名单的学生），不是只拿考勤名单当全校人数。
- **两类零考勤**：
  - 考勤名单内（全程未打卡）：在名单里但区间内一次都没打 → 多为漏刷/请假，班主任提醒按时刷脸/刷卡。
  - 未识别（无任何考勤数据）：学籍在册但任何一天都不在考勤名单 → 多为校徽未绑定、未加入考勤组、学籍重复；整班未识别优先查考勤组归属（班级毕业重建后归属可能被清空）。
- 周末/节假日无数据；当天数据只到执行时刻，跨日复核要整段重跑。
- 人数波动必须分类归因（学籍移除、转班、新生、首次打卡），不要只报总数增减。
- 需要完整名单：`--json`（结构化）或 `--out-dir` 导出 xlsx（名单页 + 口径页）；`--prev-json` 传入上一轮 summary.json 可对比清出/新增。
- 答复口径：先给总数 → 两类构成 → 年级/重点班级 → 处理建议（名单内催打卡；未识别核校徽与考勤组）。

## badge order 判读与口径

- 查询命令：`secp-triage-CLI badge order --student 学生姓名 --school 学校关键词`；`--school` 支持学校简称（如去掉「小学」后缀的关键词可匹配完整校名），同名多校时用学校关键词过滤，列表会带上学校/年级/班级消歧。
- 状态枚举（订单与加工单同一套）：`1 待制作`（已支付/待制作）、`2 制作中`（已交工厂）、`3 物流中`（已寄出）、`4 已完成`（已交付/已确认收到）、`5 已作废`。
- 时间线字段：`startMakingTime` 开始制作、`sendingTime` 寄出、`doneTime` 标记完成；判断「在制作还是已收到货」先看订单状态，再核对有效加工单状态是否一致。
- 同一订单可能挂在一张已作废旧加工单 + 一张有效新加工单上，以非「已作废」的有效单为准；命令会把两张都列出并标注已作废。
- 订单已完成 = 已交付/已收到货，回复时明确说「不在制作中」；状态不一致时保留「注意」提示，建议交运营/研发核查。
- 对外回复用 `--draft`（或 `--profile customer`）；默认输出脱敏、不显示内部编号。

## 脱敏规则（输出前自动执行，非 internal 档）

- 隐去：手机号（保留前3后4）、≥10 位长编号、token/Bearer/JWT、钉钉 corpId、`/api/`、`/front/` 接口路径、http(s) 链接、内部表名/服务名/类名/字段名（如班级带班关系表、课表任课配置表）。
- JSON 输出直接丢弃：token/authorization/password/secret 及 userId、accountId、orgId、campusId、corpId、classId、studentId、teacherId、messageId、openConversationId、openDingTalkId 等编号字段。
- 学校名、老师姓名、班级名保留业务上下文；对外口径另要求不写客户手机号、账号、内部编号、问题编号。
- 拿不准的口径按「待确认」回复，不编流程、不承诺排期与责任人；群聊不插话、本人已回的会话不重复回。

## 已知口径（内置 kb，可离线查）

- `teacher-class-mismatch`：老师身份和课表对不上（本次根因：两处名单独立维护、无同步）。
- `badge-replace-flow`：补办校徽与领用流程是否一样 —— 口径未确认，反问场景，等产品/运营答复。
- `badge-order-status`：校徽加工单/订单状态查询 —— 待制作/制作中/物流中/已完成/已作废口径与时间线判读。
- `guardian-cross-bind`：亲情通话/胸牌拨打串线 —— 先排卡号撞号，再查家长账号串绑；后台保存家长是全量覆盖。
- `badge-number-check`：校徽编号核对口径（15 位、±1 容差、ROUND_HALF_UP、不用二维码列）。
- `teacher-login-failed`：登录/扫码失败引导。
- `attendance-zero`：考勤零记录统计（人数/名单/未识别/自助处理建议）。
- `attendance-unrecognized`：整班考勤未识别（不在考勤名单/考勤组）排查。