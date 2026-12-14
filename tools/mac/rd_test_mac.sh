#!/bin/bash
# Builds the Redis demo with the Mac's Igor (VM) and runs its autotest in the logged-in desktop session.
#     bash rd_test_mac.sh [host] [port] [password]      (default: the throwaway server of ../../_testserver; "" = no AUTH)
# Igor's .app signing fails over SSH (locked keychain), but the game data and the extension are built by then.
set -u
REPO=$(cd "$(dirname "$0")/../.." && pwd)
YYP="$REPO/source/Redis_gml/Redis.yyp"
HOST="${1:-127.0.0.1}"; PORT="${2:-6390}"; PASS="${3-$(cat "$REPO/_testserver/password" 2>/dev/null)}"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
WORK="$REPO/_work_mac"; BIN="$WORK/bin"
rm -rf "$WORK/cache" "$WORK/temp" "$BIN"; mkdir -p "$BIN"

echo "building with $(basename "$RT") ..."
( cd "$WORK" && "$IGOR" -j=8 "--project=$YYP" --config=Default "--rp=$RT" "--uf=$UF" "--cache=$WORK/cache" "--temp=$WORK/temp" \
    "--of=$BIN/game.ios" "--tf=$BIN/game.zip" -r=VM -- mac PackageZip ) > "$WORK/igor.log" 2>&1
if [ ! -f "$BIN/game.zip" ] && [ ! -f "$BIN/assets/game.ios" ]; then echo "COMPILE FAILED"; grep -E "Error|error" "$WORK/igor.log" | head -20; tail -15 "$WORK/igor.log"; exit 1; fi
echo "build ok"
# Run it the way the IDE does: the stock YoYo Runner on the zip's assets/ folder (game.ios and libGMRedis.dylib side by side)
GAME="$BIN/zipx/assets"
( cd "$BIN" && rm -rf zipx && mkdir zipx && cd zipx && unzip -q ../game.zip )
xattr -cr "$GAME"
ls "$GAME" | grep -i dylib | sed 's/^/  /'

OUT="$WORK/out"; rm -rf "$OUT"; mkdir -p "$OUT"
SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"
rm -f "$SAVE"/redis_autotest_*
open -n -W -a "$RT/mac/YoYo Runner.app" --env GMREDIS_AUTOTEST=1 --env GMREDIS_HOST="$HOST" --env GMREDIS_PORT="$PORT" \
    --env GMREDIS_PASSWORD="$PASS" --stdout "$OUT/runner.log" --stderr "$OUT/runner.log" --args -game "$GAME/game.ios" &
OPENPID=$!
T=0
while kill -0 $OPENPID 2>/dev/null && [ $T -lt 300 ]; do sleep 1; T=$((T + 1)); done
if kill -0 $OPENPID 2>/dev/null; then echo "TIMEOUT: killing"; pkill -f "game $GAME/game.ios"; fi
wait $OPENPID 2>/dev/null
cp "$SAVE"/redis_autotest_* "$OUT/" 2>/dev/null
grep -iE "\[Redis|error|exception" "$OUT/runner.log" | grep -v "^\[Redis demo\]" | head -20
if [ -f "$OUT/redis_autotest_log.txt" ]; then cat "$OUT/redis_autotest_log.txt"; else echo "no redis_autotest_log.txt (did the runner start? is someone logged in?)"; fi
