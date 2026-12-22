echo "== the attack itself, with macOS's own sandbox tool"
T=$(cd "$HOME/Library/Caches" && pwd -P)/f6-probe; 
for rule in "" "(deny file-write* (literal \"$T\"))"; do
  rm -rf "$T"; mkdir "$T"; echo x > "$T/x"
  sandbox-exec -p "(version 1)(allow default)(deny file-write*)(allow file* (subpath \"$T\"))$rule" /bin/bash -c "echo inside > '$T/y'; rm -f '$T/x' '$T/y'; rmdir '$T' && ln -s '$HOME' '$T'" 2>&1
  echo "rule [$rule]: $(ls -ld "$T")"
done; rm -rf "$T"
cd apple/helper; swift build 2>&1 | grep -E 'error|Build comp'
echo "== self-test with the fix"; .build/debug/gbrain-apple-helper self-test
C="$HOME/Library/Caches/io.gbrain.apple-helper.attachments"; mv "$C" "$C.kept"; ln -s "$HOME" "$C"; echo "== self-test with a link in place of the folder"; .build/debug/gbrain-apple-helper self-test; rm "$C"; mv "$C.kept" "$C"
cp Sources/HelperCore/Worker.swift /tmp/W; sed -i '' '/(deny file-write\* (literal/d' Sources/HelperCore/Worker.swift; swift build 2>&1 | grep -E 'error|Build comp'
echo "== self-test without the new rule"; .build/debug/gbrain-apple-helper self-test; ls -ld "$C"; cp /tmp/W Sources/HelperCore/Worker.swift
swift test 2>&1 | grep -E 'error|✘|recorded|Test run|failed' | cut -c1-300
cd ../..; npm i -g bun@1.4.4 >/dev/null 2>&1; bun install --frozen-lockfile >/dev/null 2>&1
bash apple/helper/scripts/attachment-e2e.sh 2>&1; echo "== end to end: exit $?"
exit 0
