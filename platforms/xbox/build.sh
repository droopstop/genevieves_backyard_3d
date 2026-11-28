#!/usr/bin/env bash
set -euo pipefail

launcher_source=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo=$(git -C "$launcher_source" rev-parse --show-toplevel)
build_dir=${XBOX_BUILD_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/backyard-xbox}
prepare_only=false
case "${1:-}" in
    --prepare-only) prepare_only=true ;;
    "") ;;
    *) printf 'Usage: %s [--prepare-only]\n' "$0" >&2; exit 2 ;;
esac

mkdir -p -- "$build_dir/cache" "$build_dir/output"
build_dir=$(cd -- "$build_dir" && pwd)
stage=$(mktemp -d "$build_dir/stage.XXXXXX")
cleanup() {
    if [[ $prepare_only != true ]]; then
        rm -rf -- "$stage"
    fi
}
trap cleanup EXIT

game="$stage/game"
launcher="$stage/launcher"
mkdir -p -- "$game" "$launcher"/{WebCode,Runtime,metadata}
git -C "$repo" archive HEAD | tar -x -C "$game"
cp -- "$launcher_source/export_presets.cfg" "$game/export_presets.cfg"
if [[ -n ${XBOX_WEB_TEMPLATE:-} ]]; then
    template=$(realpath -- "$XBOX_WEB_TEMPLATE")
    template=${template//\\/\\\\}
    template=${template//\"/\\\"}
    printf 'custom_template/release="%s"\n' "$template" >> "$game/export_presets.cfg"
fi

godot=${GODOT_BIN:-godot}
"$godot" --headless --path "$game" --editor --import > "$build_dir/import.log" 2>&1 || {
    cat "$build_dir/import.log" >&2
    exit 1
}
"$godot" --headless --path "$game" --export-release "Xbox Web Payload" "$launcher/WebCode/index.html"

fetch_nuget() {
    local package=$1 version=$2 expected=$3 path download
    path="$build_dir/cache/$package.$version.nupkg"
    if [[ ! -f $path ]] || ! printf '%s  %s\n' "$expected" "$path" | sha256sum --check --status; then
        download=$(mktemp "$stage/package.XXXXXX")
        curl --fail --location --silent --show-error --retry 2 \
            "https://api.nuget.org/v3-flatcontainer/$package/$version/$package.$version.nupkg" \
            -o "$download"
        if ! printf '%s  %s\n' "$expected" "$download" | sha256sum --check --status; then
            printf 'Checksum mismatch for %s %s.\n' "$package" "$version" >&2
            return 1
        fi
        mv -- "$download" "$path"
    fi
    printf '%s\n' "$path"
}

winui=$(fetch_nuget microsoft.ui.xaml 2.8.7 79207b10fe243eb1a8dcdc29beceba2f472f145ed31f147f7ae3f43b0659c9f7)
webview=$(fetch_nuget microsoft.web.webview2 1.0.3719.77 2f6be3a10a1a8d6d1fde986af4131dab344f8181fffe75590824e0f4b037ed73)

cp -r -- "$launcher_source"/{App.cpp,App.h,AppxManifest.xml,Assets,CMakeLists.txt,app.idl,flake.lock,flake.nix,pch.h} "$launcher/"
unzip -p "$winui" lib/uap10.0/Microsoft.UI.Xaml.winmd > "$launcher/metadata/Microsoft.UI.Xaml.winmd"
unzip -p "$webview" lib/Microsoft.Web.WebView2.Core.winmd > "$launcher/metadata/Microsoft.Web.WebView2.Core.winmd"
cp -- "$launcher/metadata/Microsoft.Web.WebView2.Core.winmd" "$launcher/Runtime/"
unzip -p "$webview" runtimes/win-x64/native_uap/Microsoft.Web.WebView2.Core.dll > "$launcher/Runtime/Microsoft.Web.WebView2.Core.dll"
unzip -p "$webview" runtimes/win-x64/native/WebView2Loader.dll > "$launcher/Runtime/WebView2Loader.dll"
unzip -p "$winui" tools/AppX/x64/Release/Microsoft.UI.Xaml.2.8.appx > "$stage/Microsoft.UI.Xaml.2.8.appx"

if [[ $prepare_only == true ]]; then
    printf 'Launcher prepared at %s\n' "$launcher"
    exit 0
fi

nix_command=(nix)
if [[ -n ${XBOX_NIX_PORTABLE:-} ]]; then
    nix_command=("$XBOX_NIX_PORTABLE" nix)
fi
store_result=$("${nix_command[@]}" --extra-experimental-features 'nix-command flakes' build \
    --option accept-flake-config false --print-build-logs --no-link --print-out-paths "path:$launcher")
package_dir="${XBOX_NIX_STORE_DIR:-/nix/store}/${store_result##*/}"
install -m 0644 -- "$package_dir/backyard.msix" "$build_dir/output/backyard-unsigned.msix"
install -m 0644 -- "$stage/Microsoft.UI.Xaml.2.8.appx" "$build_dir/output/"
printf 'Xbox packages written to %s/output\n' "$build_dir"
