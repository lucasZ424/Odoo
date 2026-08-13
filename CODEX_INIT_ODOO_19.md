# CODEX 初始化任务书：Odoo Community 19.0

> 用途：将本文件放入你为 Odoo POC 准备好的本地项目目录，让 Codex 读取后按本文件执行初始化。  
> 目标：**基于 Odoo Community 19.0 官方 GitHub README 与官方 Source Install 文档，在 Windows 本地建立可重复、可扩展的源码开发环境，并使用项目级 `.venv` 隔离 Python 依赖。**  
> 本阶段只完成“可运行的上游基座”，**不开发实验室业务模块**。

---

## 0. Codex 执行原则

Codex 在执行本文件时必须遵守：

1. 当前文件所在目录视为 `PROJECT_ROOT`。
2. 不修改全局 Python 包，不把 Odoo 安装到系统 Python。
3. Python 依赖全部进入 `PROJECT_ROOT/.venv`。
4. 上游 Odoo 源码保持原样，不在 `upstream/odoo` 内直接开发实验室功能。
5. 未来客制化代码统一放入 `custom-addons/`。
6. 不安装 Odoo Enterprise；本 POC 只使用公开的 Community 仓库。
7. 不因为安装失败而擅自改用随机第三方安装脚本、非官方镜像或非官方依赖版本。
8. 遇到依赖、编译、数据库或权限错误时：
   - 停止当前失败步骤；
   - 保留完整错误输出；
   - 先定位原因；
   - 仅在能够解释变更理由时修改。
9. 初始化成功后，将实际版本与 commit 记录到 `INIT_STATE.md`。
10. 不开始实验室模块开发，除非用户明确发出下一阶段指令。

---

## 1. 上游基线

### 官方仓库

- GitHub: https://github.com/odoo/odoo
- 本次固定分支：`19.0`
- README: https://github.com/odoo/odoo/blob/19.0/README.md
- 官方 Source Install:
  https://www.odoo.com/documentation/19.0/administration/on_premise/source.html

Odoo 19.0 README 的 Getting Started 指向官方 Setup / Source Install 文档，因此初始化时以以上两处作为上游事实来源。

### 本文件采用的技术策略

- OS：Windows 10/11
- Shell：PowerShell
- Python：**3.12 优先**
- Python 隔离：`.venv`
- Database：PostgreSQL
- Odoo：Community 19.0 source checkout
- 自定义模块：`custom-addons/`
- Odoo 数据目录：`data/`
- 配置：`config/odoo.conf`

说明：

- Odoo 19 官方 Source Install 要求 Python 3.10+。
- Odoo 19 官方文档将 PostgreSQL 最低要求提升到 13。
- 官方 Windows source install 说明包含 Visual Studio C++ Build Tools 依赖。
- 官方文档还要求 Node.js，并在 Windows 上安装 `rtlcss`。
- 选择 Python 3.12 是为了降低 Windows 本地编译/轮子兼容风险，同时满足 19.0 的依赖标记。

---

## 2. 目标目录结构

初始化后应形成：

```text
PROJECT_ROOT/
├─ CODEX_INIT_ODOO_19.md
├─ .venv/
├─ upstream/
│  └─ odoo/
├─ custom-addons/
├─ config/
│  └─ odoo.conf
├─ data/
├─ logs/
├─ .gitignore
└─ INIT_STATE.md
```

### 目录职责

- `.venv/`：Odoo Python 运行依赖。
- `upstream/odoo/`：官方 `odoo/odoo` 19.0 源码。
- `custom-addons/`：后续 `lab_management` 等自研 addon。
- `config/`：本地 Odoo 配置。
- `data/`：本地 filestore/session 等运行数据。
- `logs/`：初始化或运行日志。
- `INIT_STATE.md`：初始化完成后的环境快照。

**禁止把实验室业务代码写入 `upstream/odoo/addons`。**

---

## 3. Phase A — 仅检查，不修改

Codex 首先在 PowerShell 执行以下检查，并把结果汇总给用户。

```powershell
$PSVersionTable.PSVersion
git --version
py --version
py -0p
node --version
npm --version
psql --version
```

然后检查：

```powershell
Get-Command git -ErrorAction SilentlyContinue
Get-Command py -ErrorAction SilentlyContinue
Get-Command node -ErrorAction SilentlyContinue
Get-Command npm -ErrorAction SilentlyContinue
Get-Command psql -ErrorAction SilentlyContinue
```

### 通过标准

至少需要：

- Git 可用；
- Python 3.12 可用，或明确存在另一个满足 Odoo 19 的 Python 版本；
- PostgreSQL 已安装并可以启动；
- Node.js / npm 可用；
- Visual Studio Build Tools 的 C++ workload 已安装或可确认已存在。

### 如果 `psql` 找不到

不要立即判定 PostgreSQL 未安装。

先检查常见位置：

```powershell
Get-ChildItem "C:\Program Files\PostgreSQL" -ErrorAction SilentlyContinue
Get-Service *postgres* -ErrorAction SilentlyContinue
```

如果 PostgreSQL 服务存在但 `psql` 不在 PATH，可以使用 PostgreSQL 安装目录下的 `bin\psql.exe`。

### 如果 Python 3.12 不存在

停止自动初始化并向用户说明。

不要自动卸载或替换用户现有 Python。

---

## 4. Phase B — 建立目录

在 `PROJECT_ROOT` 执行：

```powershell
New-Item -ItemType Directory -Force upstream | Out-Null
New-Item -ItemType Directory -Force custom-addons | Out-Null
New-Item -ItemType Directory -Force config | Out-Null
New-Item -ItemType Directory -Force data | Out-Null
New-Item -ItemType Directory -Force logs | Out-Null
```

---

## 5. Phase C — 创建 `.venv`

优先使用 Python 3.12：

```powershell
py -3.12 -m venv .venv
```

激活：

```powershell
.\.venv\Scripts\Activate.ps1
```

验证：

```powershell
python --version
python -c "import sys; print(sys.executable)"
```

`sys.executable` 必须指向：

```text
PROJECT_ROOT\.venv\Scripts\python.exe
```

升级基础工具：

```powershell
python -m pip install --upgrade pip setuptools wheel
```

再次验证：

```powershell
python -m pip --version
```

如果 pip 路径不是 `.venv`，立即停止。

---

## 6. Phase D — 拉取 Odoo Community 19.0

如果 `upstream/odoo` 不存在：

```powershell
git clone --branch 19.0 --single-branch https://github.com/odoo/odoo.git upstream/odoo
```

如果已经存在，禁止覆盖；先检查：

```powershell
git -C upstream/odoo remote -v
git -C upstream/odoo status
git -C upstream/odoo branch --show-current
```

必须确认：

```text
branch = 19.0
origin = https://github.com/odoo/odoo.git
```

记录 commit：

```powershell
git -C upstream/odoo rev-parse HEAD
```

---

## 7. Phase E — 安装 Python 依赖

确保 `.venv` 已激活，然后：

```powershell
python -m pip install -r .\upstream\odoo\requirements.txt
```

完成后：

```powershell
python -m pip check
```

### 失败处理原则

若出现：

- C/C++ build error；
- `psycopg2` build error；
- `lxml` build error；
- Visual C++ compiler not found；
- wheel 不兼容；

不要随意替换 requirements 中的 pin。

优先检查：

1. 当前 Python 是否确实来自 `.venv`；
2. Python 是否为 64-bit；
3. Microsoft C++ Build Tools 是否完整；
4. pip / wheel 是否已升级；
5. 错误包是否在官方 `requirements.txt` 中针对当前 Python 有专门 marker。

只有定位原因后再处理。

---

## 8. Phase F — Node / rtlcss

检查：

```powershell
node --version
npm --version
```

安装官方 Source Install 文档要求的 `rtlcss`：

```powershell
npm install -g rtlcss
```

验证：

```powershell
rtlcss --version
```

注意：`rtlcss` 属于 Node 全局工具，不属于 Python `.venv`。这不改变 Python 依赖隔离策略。

---

## 9. Phase G — PostgreSQL 本地开发用户

### 目标

为 Odoo 创建独立 PostgreSQL 登录角色：

```text
role: odoo_dev
```

建议该角色仅用于本地开发。

### PowerShell 示例

如果 `psql` 已在 PATH：

```powershell
psql -U postgres
```

进入 PostgreSQL 后：

```sql
CREATE ROLE odoo_dev WITH LOGIN PASSWORD 'CHANGE_ME_LOCAL_ONLY' CREATEDB;
```

如果角色已经存在，不要重复创建。

可以检查：

```sql
\du
```

退出：

```sql
\q
```

### 安全要求

- 不把真实密码提交到 Git。
- POC 可以使用本地开发密码，但配置文件必须被 `.gitignore` 排除，或后续改为模板 + 私有配置。
- 不给 `odoo_dev` 超级用户权限。

---

## 10. Phase H — 创建本地配置

创建：

```text
config/odoo.conf
```

示例：

```ini
[options]
admin_passwd = CHANGE_ME_MASTER_PASSWORD

db_host = localhost
db_port = 5432
db_user = odoo_dev
db_password = CHANGE_ME_LOCAL_ONLY

http_port = 8069

addons_path = C:/ABSOLUTE/PATH/TO/PROJECT_ROOT/upstream/odoo/addons,C:/ABSOLUTE/PATH/TO/PROJECT_ROOT/custom-addons
data_dir = C:/ABSOLUTE/PATH/TO/PROJECT_ROOT/data

logfile = C:/ABSOLUTE/PATH/TO/PROJECT_ROOT/logs/odoo.log
```

Codex 必须将上面的路径替换为当前项目实际绝对路径。

在 Windows 配置里优先使用 `/` 作为路径分隔符，减少转义问题。

---

## 11. Phase I — `.gitignore`

如果 `PROJECT_ROOT` 是你自己的开发仓库，建议创建：

```gitignore
# Python
.venv/
__pycache__/
*.py[cod]

# Runtime
data/
logs/
*.log

# Local secrets/config
config/odoo.conf

# Upstream checkout is a separate git repository
upstream/odoo/

# IDE / OS
.vscode/
.idea/
.DS_Store
Thumbs.db
```

后续可以提交一个脱敏模板：

```text
config/odoo.conf.example
```

---

## 12. Phase J — 第一次启动

确保 `.venv` 已激活：

```powershell
.\.venv\Scripts\Activate.ps1
```

然后运行：

```powershell
python .\upstream\odoo\odoo-bin -c .\config\odoo.conf
```

访问：

```text
http://localhost:8069
```

### 首次验收

应能看到 Odoo 数据库管理 / 初始化页面，或已创建数据库后的登录页。

如果浏览器打不开，检查：

```powershell
Get-NetTCPConnection -LocalPort 8069 -ErrorAction SilentlyContinue
Get-Content .\logs\odoo.log -Tail 100
```

---

## 13. Phase K — 初始化验证

Codex 执行并保存输出：

```powershell
python --version
python -c "import sys; print(sys.executable)"
python -m pip check

git -C upstream/odoo branch --show-current
git -C upstream/odoo rev-parse HEAD
git -C upstream/odoo status --short

node --version
npm --version
rtlcss --version
psql --version
```

然后运行：

```powershell
python .\upstream\odoo\odoo-bin --version
```

---

## 14. 生成 `INIT_STATE.md`

成功后写入至少以下内容：

```markdown
# Odoo Initialization State

- Initialized at:
- OS:
- Shell:
- Python:
- Python executable:
- Odoo branch:
- Odoo commit:
- PostgreSQL:
- Node:
- npm:
- rtlcss:
- Odoo URL: http://localhost:8069
- Custom addon path:
- Known warnings:
- Manual steps still required:
```

不要写入数据库密码。

---

## 15. 本阶段停止条件

达到以下状态后停止，不继续业务开发：

- [ ] `.venv` 成功建立；
- [ ] Odoo 19.0 官方源码已拉取；
- [ ] Python requirements 安装成功；
- [ ] PostgreSQL 开发账号可用；
- [ ] Odoo 可以启动；
- [ ] 浏览器可以访问 `localhost:8069`；
- [ ] `custom-addons/` 已建立但没有实验室代码；
- [ ] Odoo 上游源码没有本地修改；
- [ ] `INIT_STATE.md` 已生成。

---

## 16. 下一阶段预留，但本次不要执行

后续用户明确批准后才开始：

```text
custom-addons/
└─ lab_management/
   ├─ __init__.py
   ├─ __manifest__.py
   ├─ models/
   ├─ views/
   ├─ security/
   ├─ data/
   ├─ report/
   └─ tests/
```

第一阶段 Lab MVP 预计只覆盖：

```text
合同评审
→ 收样
→ 入库
→ 检验状态
→ 报告
→ 样品返回
→ 原始文档留档
```

---

## 17. 给 Codex 的最终执行提示

读取本文件后：

1. 先做 Phase A。
2. 把环境检查结果展示给用户。
3. 若不存在阻塞问题，再按 Phase B → K 顺序执行。
4. 每个阶段完成后简短记录结果。
5. 出现错误时不要越过错误继续执行。
6. 不要修改 Odoo 核心源码。
7. 不要开始 Lab 功能开发。
8. 初始化完成后生成 `INIT_STATE.md` 并停止。

---

## 18. 上游参考

- Odoo Community GitHub  
  https://github.com/odoo/odoo

- Odoo 19.0 README  
  https://github.com/odoo/odoo/blob/19.0/README.md

- Odoo 19.0 Source Install  
  https://www.odoo.com/documentation/19.0/administration/on_premise/source.html

- Odoo 19.0 CLI  
  https://www.odoo.com/documentation/19.0/developer/reference/cli.html

- Odoo 19.0 requirements.txt  
  https://github.com/odoo/odoo/blob/19.0/requirements.txt

---

**文档基线检查日期：2026-08-12**
