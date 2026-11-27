#!/bin/bash
# 服务器端构建脚本:纯 sphinx 构建,不做 git 操作,没有任何 AI 逻辑。
#
# 由服务器的 /usr/local/bin/docs-autodeploy 在仓库 sync 到 origin 之后调用,
# timer 是 docs-autodeploy@django-reference.timer(每 5 分钟看一眼有没有新提交),也可手动跑。
#
# - Python 依赖只在 requirements 变化时安装,pip 用本地缓存
# - 构建输出到 _build/html.new,成功后再 rsync 原子替换 _build/html
# - 构建失败线上保持旧版,下个周期自动重试
set -euo pipefail

cd "$(dirname "$0")"

VENV=${DOCS_VENV:-/var/lib/docs-deploy/venv/django-reference}
STATE_DIR=${DOCS_STATE:-/var/lib/docs-deploy}
PIP_CACHE=${PIP_CACHE_DIR:-$HOME/.cache/pip}
STATIC_STAMP="$STATE_DIR/django-reference.static.sha"

mkdir -p "$STATE_DIR"

# ── 1. Python 依赖:requirements 变了才装(pip 用本地缓存) ──────────────
if [ -f requirements-docs.txt ]; then REQ_FILE=requirements-docs.txt; else REQ_FILE=requirements.txt; fi
# 选 Python:requirements 若锁了需要新 Python 的 Sphinx(如 sphinx==9.2 要 3.13),
# 优先用 uv 装的对应版本,没有就退回系统 python3。
PYTHON_BIN=${DOCS_PYTHON:-}
if [ -z "$PYTHON_BIN" ] || [ ! -x "$PYTHON_BIN" ]; then
    PYTHON_BIN=python3
    for uvpy in "$HOME"/.local/share/uv/python/cpython-3.13*/bin/python3.13; do
        if [ -x "$uvpy" ]; then PYTHON_BIN="$uvpy"; fi
    done
fi

REQ_SHA=$(sha256sum "$REQ_FILE" | cut -d' ' -f1)
if [ ! -x "$VENV/bin/sphinx-build" ] || [ "$(cat "$VENV/.requirements.sha" 2>/dev/null)" != "$REQ_SHA" ]; then
    echo "同步 Python 依赖($REQ_FILE 有变化,pip 缓存: $PIP_CACHE)"
    [ -x "$VENV/bin/python" ] || { rm -rf "$VENV"; "$PYTHON_BIN" -m venv "$VENV"; }
    PIP_CACHE_DIR="$PIP_CACHE" "$VENV/bin/pip" install -q --disable-pip-version-check -r "$REQ_FILE"
    echo "$REQ_SHA" > "$VENV/.requirements.sha"
fi

# ── 2. 前端静态依赖:_static 里有 package.json 才用 pnpm(本地 store) ────
if [ -f _static/package.json ]; then
    STATIC_SHA=$(for f in _static/package.json _static/pnpm-lock.yaml; do
        if [ -f "$f" ]; then sha256sum "$f"; fi
    done | sha256sum | cut -d' ' -f1)
    if [ ! -d _static/node_modules ] \
        || [ "$(cat "$STATIC_STAMP" 2>/dev/null || true)" != "$STATIC_SHA" ]; then
        NODE_BIN=$(ls -d "$HOME"/.nvm/versions/node/*/bin 2>/dev/null | sort -V | tail -1 || true)
        [ -n "${NODE_BIN:-}" ] && export PATH="$NODE_BIN:$PATH"
        if command -v pnpm >/dev/null 2>&1; then
            echo "同步前端静态依赖(_static,pnpm store 缓存)"
            if [ -f _static/pnpm-lock.yaml ]; then
                pnpm_install=(pnpm install --frozen-lockfile --prefer-offline --reporter=append-only)
            else
                pnpm_install=(pnpm install --prefer-offline --reporter=append-only)
            fi
            if (cd _static && CI=true "${pnpm_install[@]}"); then
                echo "$STATIC_SHA" > "$STATIC_STAMP"
            else
                echo "警告: pnpm install 失败,继续构建(mermaid 图可能不渲染),下个周期重试" >&2
            fi
        else
            echo "警告: 找不到 node/pnpm,跳过 _static 依赖同步" >&2
        fi
    fi
fi

# ── 3. 构建:先出临时目录,成功后才替换线上目录 ─────────────────────────
rm -rf _build/html.new
"$VENV/bin/sphinx-build" -q -b html . _build/html.new -d _build/doctrees
rsync -a --delete _build/html.new/ _build/html/
rm -rf _build/html.new

echo "构建完成: _build/html $(du -sh _build/html | cut -f1)"
