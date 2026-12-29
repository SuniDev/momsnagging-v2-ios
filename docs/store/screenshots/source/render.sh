#!/bin/bash
# boards.html의 그림을 App Store 스크린샷으로 저장한다. Google Chrome이 있어야 한다.
# 6.3형: docs/store/screenshots/source/render.sh
# 6.9형: docs/store/screenshots/source/render.sh 1320 2868 저장할_폴더
set -euo pipefail
width=${1:-1206} height=${2:-2622} out=${3:-"$(dirname "$0")/.."}
mkdir -p "$out"
out="$(cd "$out" && pwd)"
cd "$(dirname "$0")"

chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
names=(cover-1 cover-2 add-habit recommended push personality)
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

render() {
  local number=$1 name="$1-$2" shot="$work/$1.png"
  "$chrome" --headless=new --disable-gpu --no-first-run --user-data-dir="$work/$name" \
    --allow-file-access-from-files --hide-scrollbars --force-device-scale-factor=1 \
    --window-size="$width,$height" --virtual-time-budget=4000 \
    --screenshot="$shot" "file://$PWD/boards.html?b=$number&w=$width" >/dev/null 2>&1 &
  local pid=$!
  # 그림을 저장한 뒤에도 Chrome이 꺼지지 않을 때가 있어서 직접 끈다.
  for _ in {1..60}; do
    if [ -s "$shot" ] || ! kill -0 "$pid" 2>/dev/null; then break; fi
    sleep 0.5
  done
  sleep 0.5
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  [ -s "$shot" ] || { echo "실패: $name"; return 1; }
  mv "$shot" "$out/$name.png"
  echo "$name.png"
}

jobs=()
for index in "${!names[@]}"; do
  render $((index + 1)) "${names[$index]}" & jobs+=($!)
done
for job in "${jobs[@]}"; do wait "$job"; done
