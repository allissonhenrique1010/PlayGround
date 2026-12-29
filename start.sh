#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${PORT:-3000}"
export PORT
: "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR must be set by the preview runtime}"

cd "$PROJECT_DIR"
/usr/bin/time -p npm install --no-audit --no-fund
/usr/bin/time -p npm run build
/usr/bin/time -p node -e 'const fs=require("node:fs");const path=require("node:path");const project=process.cwd();const directory=path.join(project,"dist");fs.mkdirSync(process.env.OPENCODE_WEB_DIR,{recursive:true});fs.writeFileSync(path.join(process.env.OPENCODE_WEB_DIR,"deployment-output.json"),JSON.stringify({project,directory},null,2)+"\n")'
test -f "$PROJECT_DIR/dist/index.html"
echo "Serving $PROJECT_DIR/dist on port $PORT"
/usr/bin/time -p python3 -m http.server "$PORT" --directory "$PROJECT_DIR/dist" --bind 0.0.0.0
