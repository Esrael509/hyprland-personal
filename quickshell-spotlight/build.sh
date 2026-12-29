#!/usr/bin/env bash
# Build the Spotlight launcher.
#
#   ./build.sh              check the sources and create dist/quickshell-spotlight-<ver>.tar.gz
#   ./build.sh --pkg        also build the Arch/CachyOS package (makepkg) into dist/
#   ./build.sh --install    build the package and install it with pacman (asks for sudo)
#
# Packaging (--pkg / --install) must not run as root: makepkg refuses to.
set -euo pipefail
cd "$(dirname "$0")"

NAME=quickshell-spotlight
VER="$(grep -m1 '^pkgver=' PKGBUILD | cut -d= -f2)"
MODE="${1:-}"

echo "==> Checking shell scripts"
for f in bin/qs-spotlight build.sh install.sh shell/scripts/*.sh; do
    bash -n "$f"
done

echo "==> Checking QML (warnings about Quickshell imports are normal)"
LINT="$(command -v qmllint6 || command -v qmllint || ls /usr/lib/qt6/bin/qmllint 2>/dev/null || true)"
if [ -n "$LINT" ]; then
    (cd shell && "$LINT" *.qml 2>&1 | grep -E '^Error' || echo "no syntax errors") || true
else
    echo "qmllint not found, skipping"
fi

echo "==> Creating source tarball"
rm -rf dist build
mkdir -p dist build
tar czf "dist/$NAME-$VER.tar.gz" --transform "s,^,$NAME-$VER/," shell bin hypr
echo "    dist/$NAME-$VER.tar.gz"

case "$MODE" in
    --pkg|--install)
        [ "$(id -u)" -ne 0 ] || { echo "Run '$0 $MODE' as a normal user, not root (makepkg refuses root)." >&2; exit 1; }
        command -v makepkg >/dev/null || { echo "makepkg not found: this step needs Arch/CachyOS." >&2; exit 1; }
        cp PKGBUILD "dist/$NAME-$VER.tar.gz" build/
        echo "==> Building package"
        if [ "$MODE" = "--install" ]; then
            (cd build && makepkg -f -si)
        else
            (cd build && makepkg -f)
        fi
        cp build/*.pkg.tar.* dist/
        echo "==> Package ready:"
        ls dist/*.pkg.tar.*
        echo "    Install with:  sudo pacman -U dist/$NAME-$VER-*.pkg.tar.zst"
        ;;
    "")
        echo "==> Done. Next: ./build.sh --pkg  (package)  or  ./install.sh  (install without a package)"
        ;;
    *)
        echo "Unknown option: $MODE" >&2; exit 2 ;;
esac
