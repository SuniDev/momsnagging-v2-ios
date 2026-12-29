#!/bin/bash
# boards.html의 그림을 docs/readme/*.png로 저장한다. Google Chrome이 있어야 한다.
# 하나만 만들려면 이름을 적는다. 예: docs/readme/source/render.sh compare
set -euo pipefail
cd "$(dirname "$0")"

chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
out="$(cd .. && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

render() {
  local name=$1 size=$2 shot="$work/$1.png"
  "$chrome" --headless=new --disable-gpu --no-first-run --user-data-dir="$work/$name" \
    --allow-file-access-from-files --hide-scrollbars --default-background-color=00000000 \
    --force-device-scale-factor=2 --window-size="${size/x/,}" --virtual-time-budget=3000 \
    --screenshot="$shot" "file://$PWD/boards.html#$name" >/dev/null 2>&1 &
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
while read -r name size; do
  if [ $# -gt 0 ] && [[ " $* " != *" $name "* ]]; then continue; fi
  render "$name" "$size" & jobs+=($!)
  # 한 번에 네 개씩만 돌린다.
  if [ $((${#jobs[@]} % 4)) -eq 0 ]; then wait "${jobs[@]: -4}"; fi
done < <(sed -nE 's/.*class="board" id="([^"]+)" data-size="([^"]+)".*/\1 \2/p' boards.html)
for job in "${jobs[@]}"; do wait "$job"; done
