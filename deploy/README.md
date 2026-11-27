# 部署示例

这里放的是「怎么把这个文档站跑起来/发出去」的**通用化示例**，不是文档正文
（`deploy/` 在 `conf.py` 的 `exclude_patterns` 里，不会进站点）。

| 文件 | 用途 | 要改什么 |
|---|---|---|
| `nginx.conf` | 把 `_build/html` 当静态站点发布 | `server_name`、`root` |
| `supervisor.ini` | 常驻 `sphinx-autobuild`（127.0.0.1:18001），改文档自动重建 | `<PROJECT_DIR>` |
| `publish.sh` | `make html` + `rsync` 到 `DEPLOY_DIR` | `DEPLOY_DIR`（默认 `/var/www/django-reference`） |

只在本机临时看效果，用仓库根的 `run_server.sh` 就够了，不需要这些。

`.readthedocs.yaml` 是另一条路：推到 GitHub 由 Read the Docs 构建，注意它只装
`requirements.txt`，不跑 `npm install`，所以 mermaid 会走 CDN。
