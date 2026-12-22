set -uo pipefail
cd apple/helper
bin=.build/debug/gbrain-apple-helper
swift test --filter AttachmentTests 2>&1 | grep -E 'error:|✘|passed after|failed' | tail -40
$bin self-test
sed -i '' '/com.apple.MTLCompilerService/d' Sources/HelperCore/Worker.swift
swift build 2>&1 | grep -E 'error|Compiling|complete'
echo "expect: attachment_extract_failed"; $bin self-test
