# Xbox Developer Mode build

The launcher bundles the single-threaded Godot web export and opens it inside
the Xbox WebView2 runtime. This is a sideloadable UWP app for a console in
Developer Mode. Build it on x86-64 Linux with Godot, matching Godot web export
templates, Nix with flakes, Git, curl, and unzip. The first build downloads the
Windows SDK from Microsoft and runs the SDK metadata compiler through Wine.

Run the build from the repository root.

```sh
platforms/xbox/build.sh
```

The script exports the last committed game and writes `backyard-unsigned.msix`
and the Microsoft WinUI framework package to
`${XDG_CACHE_HOME:-$HOME/.cache}/backyard-xbox/output`. Set `GODOT_BIN` to
select a Godot executable or `XBOX_WEB_TEMPLATE` to point to a matching
`web_nothreads_release.zip`. Add `--prepare-only` to export the web payload
and stage the launcher without compiling it.

For an existing nix-portable installation, set `XBOX_NIX_PORTABLE` to its
executable and `XBOX_NIX_STORE_DIR` to its physical Nix store. The build was
tested with its bubblewrap backend.

## Sign and install

Create a development signing certificate with [openappx](https://github.com/gianlucamazza/openappx).
Keep the private key outside the repository. Reuse the same certificate for
later builds of this app.

```sh
release="${XDG_CACHE_HOME:-$HOME/.cache}/backyard-xbox/output"
certificate="$HOME/.local/share/backyard-xbox/BackyardDev"
mkdir -p "$(dirname "$certificate")"
(umask 077; openappx sign --make-test-cert "CN=Genevieves Backyard Dev" --cert-out "$certificate")
cp "$release/backyard-unsigned.msix" "$release/Genevieves-Backyard-Xbox.msix"
openappx sign --package "$release/Genevieves-Backyard-Xbox.msix" --pfx "$certificate.pfx"
```

Register the resulting `.cer` through Xbox Device Portal and upload the signed
MSIX with `Microsoft.UI.Xaml.2.8.appx` as a dependency. Launch
**Genevieve's Backyard 3D** from Xbox Dev Home. The console's WebView2 runtime
determines which web graphics and controller features the game can use.
