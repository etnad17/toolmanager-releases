#!/usr/bin/env bash
# MuaTool — cài đặt nhanh trên Linux (Ubuntu/Debian).
# Dùng:  curl -fsSL https://github.com/etnad17/toolmanager-releases/raw/main/install.sh | bash
set -euo pipefail

REPO="etnad17/toolmanager-releases"

if [ "$(uname -s)" != "Linux" ]; then
  echo "❌ Script này dành cho Linux."
  echo "   • macOS: tải .dmg   • Windows: tải Setup.exe   tại: https://github.com/$REPO/releases/latest"
  exit 1
fi

# Nhận diện kiến trúc
case "$(uname -m)" in
  x86_64|amd64)  ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *) echo "❌ Kiến trúc chưa hỗ trợ: $(uname -m)"; exit 1 ;;
esac

echo "🔎 Tìm bản .deb ($ARCH) mới nhất..."
URL="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" \
  | grep -oE "https://[^\"]+-linux-${ARCH}\.deb" | head -1)"
[ -n "$URL" ] || { echo "❌ Không tìm thấy bản .deb cho $ARCH"; exit 1; }

TMP="$(mktemp --suffix=.deb)"
echo "⬇️  Tải: $URL"
curl -fSL --progress-bar "$URL" -o "$TMP"

echo "📦 Cài đặt (cần quyền sudo)..."
if command -v apt >/dev/null 2>&1; then
  sudo apt install -y "$TMP"
else
  sudo dpkg -i "$TMP" || sudo apt-get -f install -y
fi
rm -f "$TMP"
echo "✅ Cài xong! Mở 'MuaTool' từ menu ứng dụng, hoặc chạy: muatool"
