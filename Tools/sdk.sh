# Где взять macOS SDK. Подключается из остальных скриптов через source.
# Сначала SDK 26.5 из Command Line Tools: он быстрее и не требует Xcode. Нет его, берём тот, что внутри Xcode.
# Более новый SDK из Command Line Tools не подходит: в них нет плагинов для макросов SwiftUI.
sdk=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk
if [[ ! -d $sdk || -n $LUCID_XCODE ]]; then
  export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
  sdk=$(xcrun --sdk macosx --show-sdk-path)
fi
