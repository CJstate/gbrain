report() { # newest crash reports and refusals
  sleep 6
  for f in $(ls -t ~/Library/Logs/DiagnosticReports/*apple-helper* /Library/Logs/DiagnosticReports/*apple-helper* 2>/dev/null | head -2); do echo "report: $f"; sudo python3 - "$f" <<'PY'
import json,sys
t=open(sys.argv[1]).read().split('\n',1)[1]; d=json.loads(t); print(d.get('procPath'),d.get('exception'),d.get('termination'),json.dumps(d.get('asi'))[:900])
im=d['usedImages']
for th in d['threads']:
    if th.get('triggered'):
        for fr in th['frames'][:34]: print('  ',im[fr['imageIndex']].get('name'),fr.get('symbol'))
PY
  done; sudo rm -f ~/Library/Logs/DiagnosticReports/*apple-helper* /Library/Logs/DiagnosticReports/*apple-helper*
}
denied() { sudo log show --start "$1" --style compact --predicate 'sender == "Sandbox" AND eventMessage CONTAINS "gbrain-apple-helper"' | sed -E 's/.*gbrain-apple-helper\([0-9]+\)/   /' | grep -v 'gbrain-self-test\|Timestamp' | sort | uniq -c | sort -rn | head -${2:-20}; }
npm i -g bun@1.4.4 >/dev/null 2>&1; bun install --frozen-lockfile >/dev/null 2>&1
at=$(date '+%Y-%m-%d %H:%M:%S')
bash apple/helper/scripts/attachment-e2e.sh 2>&1; code=$?; echo "== end to end: exit $code"; tail -12 ~/Library/Logs/gbrain-apple-helper.log
report; denied "$at" 45
app="$HOME/Applications/GBrain Helper.app"
codesign -dvv --entitlements - "$app/Contents/Helpers/gbrain-attachment-reader" 2>&1 | head -12; codesign --verify --strict --deep -v "$app" 2>&1
if [ $code != 0 ]; then
  C="$HOME/Library/Caches/io.gbrain.apple-helper.attachments"; cp "$HOME/Library/Messages/Attachments/b/2/plan.pdf" /tmp/plan.pdf
  mkdir -p /tmp/alone; cp "$app/Contents/MacOS/gbrain-apple-helper" /tmp/alone/
  for b in "$app/Contents/Helpers/gbrain-attachment-reader" /tmp/alone/gbrain-apple-helper; do
    (cd /; env -i HOME="$C" CFFIXED_USER_HOME="$C" "$b" extract-worker 1 5 20.0 100000000 200000 </tmp/plan.pdf >/tmp/out 2>/tmp/err); echo "== $b: exit $?, $(grep -c '"page":' /tmp/out) pages"; report
  done
fi
cd apple/helper && swift test 2>&1 | grep -E 'error|✘|recorded|Test run|failed' | cut -c1-300
exit 0
