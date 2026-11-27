# AGENTS.md — django-reference

给在本仓写文档、跑构建的 AI agent 和协作者的说明书。
只记录**仓库现状、坑和验证方式**：Django 官方文档里有的内容不重复，各篇正文的结论也不在这里复述。

## 1. 这是什么

Django 的**速查笔记仓**，不是可运行的 Django 项目：

- 全部内容是 Markdown（根目录 33 篇 + `rest-framework/` 6 篇），由 Sphinx + MyST 编译成静态站点；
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

- 最近提交：见 `git log`（2026-11-27 做过一轮整理：新增本文件、修构建与 mermaid、补 utils 页、全仓代码块标语言、部署示例归到 `deploy/`）。
- 仓里有 `.gitignore`（`_build/`、`node_modules/`、`log/`、`*.log`、`.DS_Store`）；全局
  `core.excludesFile` 也忽略了 `_build`/`node_modules`，两层保险。

## 3. 文件清单

| 路径 | 作用 |
|---|---|
| `index.rst` | 站点根目录，两个 toctree（正文 9 篇 + 第三方包 5 篇） |
| `README.md` | 主入口 + FAQ，内含 15 个 `{toctree}` 块（站点大部分文档从它挂进来） |
| `conf.py` | Sphinx 配置：`myst_parser`、`sphinxcontrib.mermaid`、`sphinx.ext.todo`、`sphinx.ext.autodoc` |
| `Makefile` | `make html` → `_build/html` |
| `run_server.sh` | `sphinx-autobuild` 常驻预览，端口 **18001**（会先删 `_build`） |
| `requirements.txt` | 6 个依赖，**全部锁版本**（含 `sphinxcontrib-mermaid`，别删） |
| `_static/` | `custom.css`（正文宽度 90%）+ `package.json`（mermaid / elk / d3，见 §7） |
| `img/` | 正文图片（目前只有 `command_style.png`） |
| `*.md` / `rest-framework/*.md` | 正文，拓扑见 §5 |
| `deploy/` | 部署示例：`nginx.conf` / `supervisor.ini` / `publish.sh` / `README.md`，见 §8 |
| `.readthedocs.yaml` | Read the Docs 构建配置（另一条发布路径，见 §8） |
| `.gitignore` | 忽略 `_build/`、`node_modules/`、`log/`、`*.log` |
| `apache2部署.md`、`uwsgi部署.md`、`gunicorn.md` | 讲 Django 部署的**正文**，和 `deploy/` 里的配置无关 |
| `csrf_ajax.js` | 2017 年的 CSRF 取 token 示例，正文引用 |

## 4. 构建与预览（2026-11-27 在本机实测）

本机 Python 3.13.3，仓内没有 venv，全局也没装 sphinx。用临时 venv 构建，别往仓里装依赖：

```bash
python3 -m venv /tmp/dr-venv
/tmp/dr-venv/bin/pip install -r requirements.txt                     # 依赖已补全,直接装
/tmp/dr-venv/bin/sphinx-build -b html . /tmp/dr-html                  # 输出到仓外,保持工作区干净
```

要用本地 mermaid 资源（离线看图）再加一步 `cd _static && npm install`，见 §7。

**构建基线：`build succeeded.`（0 warning）。** 2026-11-27 之前是 5 条
`toc.not_included`（孤儿文档），现已全部挂进 toctree，这条基线必须保持干净 ——
出现任何 warning 都是你这次改出来的，先修掉再提交。

依赖已锁版本（Sphinx 9.2.0 / myst-parser 5.2.0 / sphinx_rtd_theme 3.1.0 /
sphinxcontrib-mermaid 2.1.1），升级要单独走一遍：改 `requirements.txt` → 重建 → 确认 0 warning。

**坑 1：别把 `sphinxcontrib-mermaid` 从 requirements 删掉。** 删了 `conf.py` 直接
`ExtensionError: Could not import extension sphinxcontrib.mermaid`。

**坑 2：代码块标了语言，就必须是 Pygments 认识的、且内容真的能被词法分析。**
仓库里 99% 的块已标语言；把「代码 + 中文说明」混在一个块里（例如
`Entry.objects.filter(...)  找到发布3天后...` 这种没有 `#` 的行）会让 Pygments 报
`Lexing literal_block ... resulted in an error ... [misc.highlighting_failure]`。
处理办法：把说明挪到块外，或整块降级成 `text`。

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

README.md 里的 15 个 toctree:
  Model: aggregation聚集.md | queryset.md(+queries.md) models_action数据操作.md advanced.md
         pagination.md | views.md(+urls.md, +classbaseView.md) | request_response.md
  settings.md | available_commands.md(+customcommand.md) | test测试.md
  Deployment: uwsgi部署.md | gunicorn.md | apache2部署.md
  timezone时区.md | logging.md | validator表单验证.md | auth认证模块.md | utils.md

rest-framework/README.md 的 toctree:
  mixin.md view.md serializer.md filter.md request_and_response.md
```

**进 toctree 才算「站点收录」**；正文里普通的 `[xxx](./y.md)` 链接**不算**。
2026-11-27 之前有 5 篇孤儿文档（只被普通链接提到或完全没人链），构建报
`toc.not_included`，现已全部挂进 toctree。新增 `.md` 时同步挂进去，否则构建会多 1 条 warning。

## 6. 写文档的约定

- 中文正文；文件名可中文（`test测试.md`、`aggregation聚集.md`），新文件沿用「英文主题词 + 中文限定」。
- 一篇一个 `#` 一级标题，再 `##` / `###` 分节。`myst_heading_anchors = 7`，跨文件锚点写
  `./model.md#field-options-字段选项`（标题转小写、空格变 `-`、中文原样保留）。
- **代码块必须标语言**（2026-11-27 已把全仓 270 个裸块补齐）：可用
  `python`（多数）、`bash`、`django`（含 `{% %}` / `{{ }}` 的模板）、`html`、`ini`、`nginx`、
  `sql`、`pycon`（`>>>` 会话）、`json`、`yaml`；实在分类不了就 `text`。
  混着「代码 + 中文说明」的块要么拆开，要么标 `text`（见 §4 坑 2）。
- MyST 已开 `colon_fence` / `tasklist` / `deflist` / `fieldlist` / `strikethrough`，
  可用 ` ```{toctree} `、`- [ ]` 任务列表、`:::{note}`。
- 表格用 GFM 表格。`websocket和轮询对比.md` 是范例：**先给结论速查表，再展开推导**。
- 新文档必须挂进 toctree（`index.rst` 或所属父文档），否则多一条 `toc.not_included` 警告。
- 引用 Django 资料一律用官方链接 `https://docs.djangoproject.com/en/stable/...`
  （新链接统一 `en/stable/`，跟着上游走，不用写死版本号）。历史上用过个人域名镜像
  `http://ramwin.com:8888/...`，2026-11-27 已全部换掉，别再引入。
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

## 8. 部署与预览

2026-11-27 把原来散在仓库根的四份「别的机器留下的」配置收进了 `deploy/`，并去掉个人域名、
家目录、`rm -r` 错目录这类问题。`deploy/` 在 `exclude_patterns` 里，不会进站点。

| 文件 | 作用 | 要改 |
|---|---|---|
| `deploy/nginx.conf` | 把 `_build/html` 当静态站点发布（含 `/_sources/` 屏蔽） | `server_name`、`root` |
| `deploy/supervisor.ini` | 常驻 `sphinx-autobuild`（127.0.0.1:18001），改文档自动重建 | `<PROJECT_DIR>` |
| `deploy/publish.sh` | `make html` + `rsync --delete` 到 `${DEPLOY_DIR:-/var/www/django-reference}` | `DEPLOY_DIR` |
| `.readthedocs.yaml` | Read the Docs 构建（另一条发布路径） | 不用改；RTD 只装 requirements，不跑 `npm install`，mermaid 走 CDN |

- 只是本机看效果用 `./run_server.sh`，不需要上面这些。
- 旧版 `发布.sh` 会 `rm -r /var/www/github/python-reference/`（**别的仓的目录名**），
  历史版本已删，别去 `git log` 里捞回来照抄。
- 站点 `https://django-reference.ramwin.com/` 对外返回 401（要认证），具体托管在哪台机器
  本机未核实；部署前先确认目标机，别猜。

## 9. 已知问题清单

2026-11-27 一轮整理里修掉的（这些**不再成立**，别照着老印象行事）：

| 原问题 | 处理 |
|---|---|
| 5 篇孤儿文档（`toc.not_included` × 5） | 全部挂进 `README.md` / `views.md` 的 toctree，构建 0 warning |
| `README.md` 的 `[utils](./utils.md)` 死链 | 新建 `utils.md`（`django.utils` 速查）并挂进 toctree |
| 8 处 `http://ramwin.com:8888/ref/...` 个人域名镜像 | 换成 `https://docs.djangoproject.com/en/stable/...` |
| 依赖不锁版本 | `requirements.txt` 全部 `==` 锁死，并移除没用的 `sphinx-design` |
| `templates_path = ['_templates']` 指向不存在的目录 | 删掉该配置 |
| 270 个代码块没标语言 | 全部补 `python`/`bash`/`django`/`text`/`pycon`，并把混排的块拆开 |
| 根目录 `nginx.conf`、`发布.sh`、`supervisor*.ini` 是别的机器/仓的残留 | 收进 `deploy/` 并通用化，见 §8 |

**仍然存在的（都是取舍，不是缺陷）**：

1. **`myst.xref_missing` 被静音**（`conf.py` 的 `suppress_warnings`）。好处是标题层级不刷警告，
   坏处是**指向不存在文档的链接不会报警**（`utils.md` 死链就是这么潜伏的）。
   §11 的死链脚本就是补这个洞，改完跑一下。
2. **`conf.py` 里没启用 `sphinx-design`**，也没装它 —— 想用卡片/grid 再加依赖。
3. **`en/stable` 链接跟着上游漂**：Django 升级后锚点偶尔改名，死链要重新找。
4. **`_static/node_modules` 一旦存在，产物会多 173MB**（§7），发布前确认构建环境的取舍。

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
# 1) 构建: 期望 "build succeeded." 且 0 warning/traceback
/tmp/dr-venv/bin/sphinx-build -b html . /tmp/dr-html 2>&1 | tail -3

# 2) 扫仓内死链: 期望输出 "no dead links"
python3 - <<'EOF'
import re, glob, os
missing = set()
for f in glob.glob('**/*.md', recursive=True) + glob.glob('**/*.rst', recursive=True):
    if f == 'AGENTS.md' or f.startswith(('_build/', '_static/node_modules/', 'deploy/')):
        continue
    base = os.path.dirname(f)
    for t in re.findall(r'\]\((\./[^)#]+\.md)', open(f, encoding='utf-8').read()):
        if not os.path.exists(os.path.normpath(os.path.join(base, t))):
            missing.add(f + ' -> ' + t)
print('\n'.join(sorted(missing)) or 'no dead links')
EOF
```

## 版本记录

- v3（2026-11-27）：清理剩余 8 项——孤儿文档入 toctree（构建 0 warning）、补 `utils.md`、
  `ramwin.com` 镜像换官方链接、依赖锁版本并移除 `sphinx-design`、删 `templates_path`、
  全仓 270 个代码块补语言、部署配置收进 `deploy/` 并通用化、补 `.gitignore`。
  使用模型：DeepSeek Harness `deepseek-flash`。
- v2（2026-11-27）：随当天代码修复同步——`requirements.txt` 补 `sphinxcontrib-mermaid`、
  `conf.py` 修 mermaid 本地化（ESM 路径 / d3 绝对路径 / `mermaid_init_config` / 缺 npm 回退 CDN），
  §3、§4、§7、§8、§9 相应改写。使用模型：DeepSeek Harness `deepseek-flash`。
- v1（2026-11-27）：首版。使用模型：DeepSeek Harness `deepseek-flash`。
  本次会话（截至写文档时）实测：input 112,192 tokens / output 53,892 tokens /
  cache read 4,329,216 tokens，共 84 轮模型调用（大部分量在 sphinx 与 node 的实测输出上）。
