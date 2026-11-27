# AGENTS.md — django-reference

给在本仓写文档、跑构建的 AI agent 和协作者的说明书。
只记录**仓库现状、坑和验证方式**：Django 官方文档里有的内容不重复，各篇正文的结论也不在这里复述。

## 1. 这是什么

Django 的**速查笔记仓**，不是可运行的 Django 项目：

- 全部内容是 Markdown（根目录 32 篇 + `rest-framework/` 6 篇），由 Sphinx + MyST 编译成静态站点；
- 仓里**没有** `manage.py`、模型、迁移、测试、数据库；示例代码是从真实项目里摘出来的**速查片段**，
  经常不完整（没有 import、只留关键几行）。不要为了「能跑通」去补全它们，那会毁掉速查的价值；
- `README.md` 是主入口 + FAQ 页，被 `index.rst` 当一篇文档收进站点，改动最频繁；
- `rest-framework/` 是 DRF 子专题，有自己的一层 toctree。

## 2. 仓库形态（先读这段再动手）

- 本仓是 `~/github` 主仓的**子模块**：
  - 工作区 `github/django/django-reference`，真实 gitdir `~/github/.git/modules/django/django-reference`
  - remote `git@github.com:ramwin/django-reference.git`，**默认分支是 `master`，不是 `main`**
  - **公开仓库**：内容纪律见 §10
- 工作区为空时的初始化：

  ```bash
  cd ~/github && git submodule update --init django/django-reference
  cd django/django-reference && git checkout master   # 别停在 detached HEAD
  ```

- 最近提交：`526ada7`（2026-11-27，新增本文件）、`423787d`（2026-10-22，`docs: 新增websocket和轮询对比`）。
- 仓里**没有 `.gitignore`**，但全局 `core.excludesFile`（`linux-reference/git/gitignore_global`）
  已忽略 `_build/` 和 `node_modules/`，可用 `git check-ignore -v _build node_modules` 自证。

## 3. 文件清单

| 路径 | 作用 |
|---|---|
| `index.rst` | 站点根目录，两个 toctree（正文 9 篇 + 第三方包 5 篇） |
| `README.md` | 主入口 + FAQ，内含 11 个 `{toctree}` 块 |
| `conf.py` | Sphinx 配置：`myst_parser`、`sphinxcontrib.mermaid`、`sphinx.ext.todo`、`sphinx.ext.autodoc` |
| `Makefile` | `make html` → `_build/html` |
| `run_server.sh` | `sphinx-autobuild` 常驻预览，端口 **18001**（会先删 `_build`） |
| `requirements.txt` | 7 个依赖（含 `sphinxcontrib-mermaid`，别删） |
| `_static/` | `custom.css`（正文宽度 90%）+ `package.json`（mermaid / elk / d3，见 §7） |
| `img/` | 正文图片（目前只有 `command_style.png`） |
| `*.md` / `rest-framework/*.md` | 正文，拓扑见 §5 |
| `nginx.conf`、`supervisor*.ini`、`发布.sh`、`.readthedocs.yaml` | 部署遗留物，**别照抄**，见 §8 |
| `apache2部署.md`、`uwsgi部署.md`、`gunicorn.md` | 讲 Django 部署的**正文**，和上面那些配置文件无关 |
| `csrf_ajax.js` | 2017 年的 CSRF 取 token 示例，正文引用 |

## 4. 构建与预览（2026-11-27 在本机实测）

本机 Python 3.13.3，仓内没有 venv，全局也没装 sphinx。用临时 venv 构建，别往仓里装依赖：

```bash
python3 -m venv /tmp/dr-venv
/tmp/dr-venv/bin/pip install -r requirements.txt                     # 依赖已补全,直接装
/tmp/dr-venv/bin/sphinx-build -b html . /tmp/dr-html                  # 输出到仓外,保持工作区干净
```

要用本地 mermaid 资源（离线看图）再加一步 `cd _static && npm install`，见 §7。

**坑 1：依赖全部不锁版本。** 2026-11 解析到 Sphinx 9.2.0 / myst-parser 5.2.0 /
sphinx_rtd_theme 3.1.0 / sphinxcontrib-mermaid 2.1.1，构建能过；升级抖动是潜在风险。
（历史上 `requirements.txt` 漏过 `sphinxcontrib-mermaid`，构建会直接
`ExtensionError: Could not import extension sphinxcontrib.mermaid`；2026-11-27 已补上，别再删。）

**构建基线：`build succeeded, 5 warnings.`** 这 5 条是**既有噪声**（孤儿文档，见 §5），
不是改动引入的：

```
aggregation聚集.md / apache2部署.md / auth认证模块.md / classbaseView.md / models_action数据操作.md
WARNING: document isn't included in any toctree [toc.not_included]
```

| 命令 | 作用 | 备注 |
|---|---|---|
| `sphinx-build -b html . /tmp/x` | 一次性构建到仓外 | 推荐 |
| `make html` | 构建到仓内 `_build/html` | 已被全局 gitignore |
| `./run_server.sh` | 自动重建，<http://127.0.0.1:18001> | 先 `rm -r _build` |

## 5. 文档拓扑（改文档前对照）

```
index.rst
├── templates.md / model.md / queryset.md / README.md / admin.md / available_commands.md
├── signal信号.md / 一种利用pending状态实现锁的方案.md / websocket和轮询对比.md
└── 第三方包: django_channels.md / rest-framework/README.md / import-export导入导出.md
              django-redis.md / lib.md

README.md 的 11 个 toctree:
  queryset.md(+queries.md) advanced.md pagination.md | views.md(+urls.md) | request_response.md
  settings.md | available_commands.md customcommand.md | test测试.md | uwsgi部署.md | gunicorn.md
  timezone时区.md | logging.md | validator表单验证.md

rest-framework/README.md 的 toctree:
  mixin.md view.md serializer.md filter.md request_and_response.md
```

两种情况必须分清：

- **进了 toctree 才算「站点收录」**；正文里的普通链接 `<a href>` 式 `[xxx](./y.md)` **不算**。
  所以 `aggregation聚集.md`、`auth认证模块.md`（`README.md` 里链了）、`classbaseView.md`
  （`views.md` 里链了）依然报 `toc.not_included`；`apache2部署.md`、`models_action数据操作.md`
  连入链都没有。
- `README.md:269` 的 `[utils](./utils.md)` 是**死链**（仓里没有 `utils.md`）。因为 `conf.py` 把
  `myst.xref_missing` 静音了，构建不报警，产物里生成的是 `href="#./utils.md"` 的假锚点。
  要么补文件，要么删链接。

## 6. 写文档的约定

- 中文正文；文件名可中文（`test测试.md`、`aggregation聚集.md`），新文件沿用「英文主题词 + 中文限定」。
- 一篇一个 `#` 一级标题，再 `##` / `###` 分节。`myst_heading_anchors = 7`，跨文件锚点写
  `./model.md#field-options-字段选项`（标题转小写、空格变 `-`、中文原样保留）。
- **代码块标语言**：现存 438 个裸 ` ``` ` 对 37 个 ` ```python `。裸块不高亮，新写内容请标
  `python` / `bash` / `html`。
- MyST 已开 `colon_fence` / `tasklist` / `deflist` / `fieldlist` / `strikethrough`，
  可用 ` ```{toctree} `、`- [ ]` 任务列表、`:::{note}`。
- 表格用 GFM 表格。`websocket和轮询对比.md` 是范例：**先给结论速查表，再展开推导**。
- 新文档必须挂进 toctree（`index.rst` 或所属父文档），否则多一条 `toc.not_included` 警告。
- 引用 Django 资料优先给官方链接 `https://docs.djangoproject.com/...`；**不要新增**
  `http://ramwin.com:8888/...` 这类个人域名镜像（历史数据还有 7 处，见 §9）。
- 文档级产出（新写一篇完整文章）按全局习惯在文末带「版本记录」小节；
  `websocket和轮询对比.md` 是唯一照此格式写的，旧文不强求回填。

## 7. mermaid：本地资源优先，缺则回退 CDN

2026-11-27 之前这份配置是**坏的**：`mermaid_use_local` 指向 `dist/mermaid.min.js`（UMD），
而 `sphinxcontrib-mermaid` 2.x 用 ES module 的 `import` 加载，页面加载必失败；`init` 键名也还是
旧扩展 `sphinxmermaid` 的。现已改成下面这套，**两条路径都实测过**：

| 构建时 `_static/node_modules` | 产物里的 mermaid | 产物大小 |
|---|---|---|
| 存在（`cd _static && npm install`） | `./_static/node_modules/mermaid/dist/mermaid.esm.min.mjs` + 本地 elk、`/_static/node_modules/d3/dist/d3.min.js` | 186MB（`node_modules` 整树被拷进去，实测 173MB） |
| 不存在（默认） | `https://cdn.jsdelivr.net/npm/mermaid@11.2.0/dist/mermaid.esm.min.mjs` + CDN elk、CDN d3 | 几百 KB |

判断逻辑就在 `conf.py`：检测到本地文件才写 `*_use_local`，否则留空走 CDN。
**所以不要硬编码本地路径**，也不要改回 `mermaid.min.js`（UMD 在 ESM `import` 下会报
`Cannot read properties of undefined (reading 'mermaid')`，node 实测）。

已启用的特性：`mermaid_include_elk = True`（支持 `%%{init: {"layout": "elk"}}%%`）、
`mermaid_d3_zoom = True`（图可拖拽缩放）、`mermaid_light_theme = "base"` + `mermaid_init_config`
里 `themeVariables.fontSize = 40px`（沿用原作者「base 主题 + 大字号」的意图）。

> 坑：`mermaid_init_config` 里写 `theme` 是**无效**的——扩展渲染时会用
> `mermaid_light_theme` / `mermaid_dark_theme` 把它盖掉（实测产物里是
> `theme: darkTheme ? "dark" : "base"`）。要改主题就改这两个配置。

写法（MyST 的 `colon_fence` 可用，但惯例是 backtick）：

````text
```{mermaid}
graph LR
  A --> B
```
````

两个容易踩的点：

- `mermaid_use_local` / `mermaid_elk_use_local` 是相对 `html_static_path`（即 `_static/`）的路径，
  所以 `npm install` 必须在 `_static/` 里执行（`package.json` 也在那儿）；
- `d3_use_local` 例外，它原样进 `add_js_file`，必须是 `/_static/...` 绝对路径，否则
  `rest-framework/` 这类子目录页会 404。

目前仍然**没有任何文档用 mermaid**，以上只是把配置修到能用；要不要给现有文档补图另说。

## 8. 部署相关（全是历史遗留，别当现状）

| 文件 | 里面写的 | 现实 |
|---|---|---|
| `nginx.conf` | `server_name django-reference.ramwin.com`；`root /var/www/github/django-reference/_build/html` | 对外 `https://django-reference.ramwin.com/` 返回 401（要认证）；具体哪台机器托管本机未核实 |
| `发布.sh` | `make html && rm -r /var/www/github/python-reference/ && mv _build/html /var/www/github/python-reference/` | **目录名是别的仓（`python-reference`）的残留**，照抄会删错/发错地方；它还会把 `_build/html` mv 走 |
| `supervisor.ini` / `supervisor_mac.ini` | `sphinx-autobuild --port 18001`，硬编码 `/home/wangx`（Linux）/ `/Users/wangx`（Mac） | 当年常驻 autobuild 的样例；本机没确认在跑，需要就用 `run_server.sh` |
| `.readthedocs.yaml` | ubuntu-22.04 + `pip install -r requirements.txt` | 2026-11-27 补齐 `sphinxcontrib-mermaid` 后能过了；RTD 上不会跑 `npm install`，所以 mermaid 图会走 CDN（见 §7）。别再把 mermaid 依赖从 requirements 里删掉 |

## 9. 已知问题清单

**已修（2026-11-27）**：`requirements.txt` 补上 `sphinxcontrib-mermaid`（原来缺，构建直接
`ExtensionError`）；`conf.py` 的 mermaid 本地化配置（UMD→ESM、d3 改绝对路径、`init` 键名改对、
缺 `node_modules` 时回退 CDN）。细节见 §4、§7。

**还没修的（既有，别当成你弄坏的）**：

| # | 问题 | 位置 |
|---|---|---|
| 1 | 5 篇孤儿文档（未进任何 toctree） | 构建那 5 条 warning 就是它们，名单见 §5 |
| 2 | `[utils](./utils.md)` 死链，`utils.md` 不存在 | `README.md:269` |
| 3 | 7 处个人域名镜像 `http://ramwin.com:8888/ref/...`，与「公开仓不放个人域名」冲突 | `README.md`、`model.md`、`queryset.md`、`settings.md`、`templates.md`、`signal信号.md` |
| 4 | 依赖全部不锁版本（Sphinx 9 / myst 5 能过，但会随上游抖动） | `requirements.txt` |
| 5 | 装了 `sphinx-design` 但全文没用（搜不到 `{grid}` / `{card}`） | `requirements.txt` |
| 6 | `templates_path = ['_templates']` 指向不存在的目录（Sphinx 不报警，无害） | `conf.py` 顶部 |
| 7 | 438 个代码块没标语言 → 不高亮 | 全文 |
| 8 | `nginx.conf` / `发布.sh` / `supervisor*.ini` 是别的机器、别的仓留下的配置 | 见 §8 |

**这些不要顺手「修」**：除非用户点名，改孤儿文档归属、删死链、重写部署脚本都属于推测性维护，
先在回复里说明，等确认再动。

## 10. 内容纪律与提交

- **这是公开仓**（GitHub public + 站点匿名可读）：新内容不要放个人域名、内网 IP、主机名、
  账号密码、真实家目录、磁盘 UUID；示例一律占位符（`https://example.com`、`/home/user`、
  `postgres://user:password@host:5432/db`）。真实值记在 `~/github/secret` 或私有仓。
- 正文里必须出现真实路径/域名时，标明是「示例」。
- 提交信息走 Conventional Commits，**中文 subject**（本仓现存风格：`docs: 新增websocket和轮询对比`、
  `fix: 缩进用--indent`），首行 ≤ 72 字符（全局 `commit-msg` hook 强制）。
- 子模块提交后父仓指针要单独提交：`git -C ~/github add django/django-reference`。
- `git add -A` 前扫一眼 `git status`，别把 `_build/`、`node_modules/` 带进来。

## 11. 验证基线

改完文档，最低跑这两条：

```bash
# 1) 构建: 期望 build succeeded, 5 warnings(新增警告说明你写坏了链接/标题)
/tmp/dr-venv/bin/sphinx-build -b html . /tmp/dr-html 2>&1 | tail -3

# 2) 扫仓内死链: 期望只输出下面这一条既有问题
python3 - <<'EOF'
import re, glob, os
missing = set()
for f in glob.glob('**/*.md', recursive=True) + glob.glob('**/*.rst', recursive=True):
    if f == 'AGENTS.md' or f.startswith(('_build/', '_static/node_modules/')): continue
    base = os.path.dirname(f)
    for t in re.findall(r'\]\((\./[^)#]+\.md)', open(f, encoding='utf-8').read()):
        if not os.path.exists(os.path.normpath(os.path.join(base, t))):
            missing.add(f + ' -> ' + t)
print('\n'.join(sorted(missing)) or 'no dead links')
EOF
# 期望: README.md -> ./utils.md
```

## 版本记录

- v2（2026-11-27）：随当天代码修复同步——`requirements.txt` 补 `sphinxcontrib-mermaid`、
  `conf.py` 修 mermaid 本地化（ESM 路径 / d3 绝对路径 / `mermaid_init_config` / 缺 npm 回退 CDN），
  §3、§4、§7、§8、§9 相应改写。使用模型：DeepSeek Harness `deepseek-flash`。
- v1（2026-11-27）：首版。使用模型：DeepSeek Harness `deepseek-flash`。
  本次会话（截至写文档时）实测：input 112,192 tokens / output 53,892 tokens /
  cache read 4,329,216 tokens，共 84 轮模型调用（大部分量在 sphinx 与 node 的实测输出上）。
