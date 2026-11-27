#!/bin/bash
# 示例:构建后把产物同步到静态站点目录。
# 默认发到 /var/www/django-reference;换目录就覆盖 DEPLOY_DIR:
#   DEPLOY_DIR=/srv/www/docs ./deploy/publish.sh
set -euo pipefail

cd "$(dirname "$0")/.."
DEPLOY_DIR="${DEPLOY_DIR:-/var/www/django-reference}"

make html
mkdir -p "$DEPLOY_DIR"
rsync -a --delete _build/html/ "$DEPLOY_DIR/"
echo "已发布到 ${DEPLOY_DIR}"
