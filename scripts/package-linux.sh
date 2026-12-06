#!/usr/bin/env bash
# Linux packages of a built Taktloom binary: an AppImage (one file, runs on most distributions) and a .tar.gz
# (folder with install.sh for a per-user install). Both carry the .desktop entry, the icon and the .lynx file type.
#
# usage: scripts/package-linux.sh <Taktloom binary> <label> <output folder> [Demo.lynx]
# Variables: APPIMAGETOOL (path to appimagetool; downloaded into ~/opt when missing), ARCH (default x86_64; aarch64 for
# the Linux arm64 build, made on an arm64 machine: appimagetool runs on the machine that packages)
set -euo pipefail
cd "$(dirname "$0")/.."

BIN="$1"; LABEL="$2"; OUTDIR="$3"; DEMO="${4:-}"
ARCH="${ARCH:-x86_64}"
NAME="Taktloom-$LABEL-linux-$ARCH"            # .tar.gz
APPIMAGE="Taktloom-$LABEL-$ARCH.AppImage"     # AppImage names leave out "linux" (all AppImages are for Linux)
APPID=com.nofears00.taktloom                 # AppStream component id = desktop file name inside the AppImage
APPIMAGETOOL_VERSION=1.9.0
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUTDIR"

# --- folder for the .tar.gz --------------------------------------------------------------------------------
PKG="$WORK/$NAME"
mkdir -p "$PKG"
install -m 755 "$BIN" "$PKG/Taktloom"
strip --strip-unneeded "$PKG/Taktloom" 2> /dev/null || true
case "$ARCH" in
    x86_64) ./scripts/fetch-onnxruntime.sh linux "$PKG" ;;
    aarch64) ./scripts/fetch-onnxruntime.sh linux-aarch64 "$PKG" ;;
    *) echo "package-linux: unknown ARCH '$ARCH' (x86_64 or aarch64)" >&2; exit 1 ;;
esac
install -m 644 resources/linux/taktloom.desktop resources/linux/lynx-mime.xml LICENSE THIRD_PARTY.md PRIVACY.md "$PKG/"
./scripts/collect-licenses.sh "$PKG/licenses"   # third-party licence texts (round 190nk)
install -m 644 resources/taktloom/icon-256.png "$PKG/taktloom.png"
mv "$PKG/lynx-mime.xml" "$PKG/taktloom-mime.xml"
install -Dm644 resources/taktloom/icon-256.png "$PKG/icons/hicolor/256x256/apps/taktloom.png"
install -m 755 resources/linux/install.sh "$PKG/install.sh"
[[ -n "$DEMO" && -f "$DEMO" ]] && install -m 644 "$DEMO" "$PKG/Demo.lynx"
tar -C "$WORK" -czf "$OUTDIR/$NAME.tar.gz" "$NAME"

# --- AppImage ----------------------------------------------------------------------------------------------
APPDIR="$WORK/Taktloom.AppDir"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/applications" "$APPDIR/usr/share/icons" \
    "$APPDIR/usr/share/mime/packages" "$APPDIR/usr/share/metainfo"
install -m 755 "$PKG/Taktloom" "$PKG"/libonnxruntime.so.* "$APPDIR/usr/bin/"
install -m 644 resources/linux/taktloom.desktop "$APPDIR/usr/share/applications/$APPID.desktop"
install -m 644 resources/linux/taktloom.desktop "$APPDIR/$APPID.desktop"
# AppStream metadata with this build's version and date (validated by appimagetool when appstreamcli is installed)
RELDATE="$(git log -1 --format=%cs 2> /dev/null || date -u +%F)"
sed -e "s/@VERSION@/$LABEL/" -e "s/@DATE@/$RELDATE/" resources/linux/$APPID.appdata.xml > "$APPDIR/usr/share/metainfo/$APPID.appdata.xml"
cp -r "$PKG/icons/hicolor" "$APPDIR/usr/share/icons/hicolor"
install -m 644 resources/taktloom/icon-256.png "$APPDIR/taktloom.png"
ln -sf taktloom.png "$APPDIR/.DirIcon"
install -m 644 resources/linux/lynx-mime.xml "$APPDIR/usr/share/mime/packages/taktloom-mime.xml"
for f in LICENSE THIRD_PARTY.md PRIVACY.md; do install -m 644 "$f" "$APPDIR/usr/share/$f"; done
cp -r "$PKG/licenses" "$APPDIR/usr/share/licenses"
cat > "$APPDIR/AppRun" <<'EOF'
#!/bin/sh
here="$(dirname "$(readlink -f "$0")")"
exec "$here/usr/bin/Taktloom" "$@"
EOF
chmod 755 "$APPDIR/AppRun"

HOST_ARCH="$(uname -m)"
TOOL="${APPIMAGETOOL:-$HOME/opt/appimagetool-$APPIMAGETOOL_VERSION-$HOST_ARCH.AppImage}"
if [[ ! -x "$TOOL" ]]; then
    mkdir -p "$(dirname "$TOOL")"
    curl -fsSL -o "$TOOL" "https://github.com/AppImage/appimagetool/releases/download/$APPIMAGETOOL_VERSION/appimagetool-$HOST_ARCH.AppImage"
    chmod +x "$TOOL"
fi
# no FUSE needed to run the tool itself (containers, CI)
# update information (Gear Lever, AppImageUpdate): a fixed address on lynx-share.com, no GitHub API (issue #48: its
# anonymous limit of 60 requests an hour shows up as "no updates"). scripts/publish-appimage-update.sh points that address
# at a published release's .zsync. Its URL line is absolute, because readers resolve a relative one against the fixed address.
UPDATE_INFO="${UPDATE_INFO:-}"
APPIMAGE_URL="${APPIMAGE_URL-https://github.com/nofears00/Taktloom/releases/download/v$LABEL/$APPIMAGE}"
APPIMAGE_EXTRACT_AND_RUN=1 ARCH="$ARCH" "$TOOL" ${UPDATE_INFO:+-u "$UPDATE_INFO"} "$APPDIR" "$OUTDIR/$APPIMAGE" \
    > "$WORK/appimagetool.log" 2>&1 || { cat "$WORK/appimagetool.log"; exit 1; }
if [[ -n "$UPDATE_INFO" && ! -f "$OUTDIR/$APPIMAGE.zsync" ]]; then
    [[ -f "$APPIMAGE.zsync" ]] && mv "$APPIMAGE.zsync" "$OUTDIR/"
    # appimagetool only writes the .zsync when zsyncmake is installed (the release job installs it)
    [[ -f "$OUTDIR/$APPIMAGE.zsync" ]] || ! command -v zsyncmake > /dev/null \
        || { echo "no $APPIMAGE.zsync written"; cat "$WORK/appimagetool.log"; exit 1; }
fi
chmod 755 "$OUTDIR/$APPIMAGE"
if [[ -n "$UPDATE_INFO" && -f "$OUTDIR/$APPIMAGE.zsync" ]]; then
    ( cd "$OUTDIR" && zsyncmake -u "$APPIMAGE_URL" -o "$APPIMAGE.zsync" "$APPIMAGE" )
fi
# issue #48 (Gear Lever, AppImageUpdate): what they read must stay right. The embedded update information is ours, the
# .zsync points at this release's AppImage, and its name still matches the pattern embedded up to 0.1.24, which those
# versions use to find it on the releases.
if [[ -n "$UPDATE_INFO" ]]; then
    if command -v readelf > /dev/null; then
        embedded="$(readelf --string-dump=.upd_info --wide "$OUTDIR/$APPIMAGE" | sed -n 's/^ *\[ *0\] *//p' | sed 's/ *$//')"
        [[ "$embedded" == "$UPDATE_INFO" ]] || { echo "update information is '$embedded', not '$UPDATE_INFO'"; exit 1; }
    fi
    case "$APPIMAGE.zsync" in Taktloom-*-$ARCH.AppImage.zsync) ;; *) echo "$APPIMAGE.zsync does not match Taktloom-*-$ARCH.AppImage.zsync"; exit 1 ;; esac
    if [[ -f "$OUTDIR/$APPIMAGE.zsync" ]]; then
        url="$(head -c 4096 "$OUTDIR/$APPIMAGE.zsync" | sed -n 's/^URL: //p' | head -1)"
        [[ "$url" == "$APPIMAGE_URL" ]] || { echo "$APPIMAGE.zsync points at '$url'"; exit 1; }
    fi
fi
ls -la "$OUTDIR/$NAME.tar.gz" "$OUTDIR/$APPIMAGE"*
