{
  description = "Linux cross-build of the Genevieve's Backyard Xbox Dev Mode launcher";
  inputs.nixbox.url = "github:mbrock/nixbox/e163646767158024316a7a59c8394fb7bc33313f";
  outputs = { self, nixbox }:
    let
      system = "x86_64-linux";
      xbox = nixbox.lib.${system};
      toolchain = nixbox.packages.${system};
      projection = xbox.pkgs.runCommand "backyard-webview-projection" {
        nativeBuildInputs = [ toolchain.cppwinrt ];
      } ''
        mkdir -p "$out/include"
        cppwinrt -input ${./metadata} \
          -reference "${toolchain.sdk}/Windows Kits/10/UnionMetadata/10.0.22621.0/Windows.winmd" \
          -output "$out/include"
      '';
    in {
      packages.${system}.default = xbox.mkXboxApp {
        pname = "backyard";
        version = "0.3.2";
        entryPoint = "BackyardLauncher.App";
        manifest = ./AppxManifest.xml;
        assets = ./Assets;
        idl = ./app.idl;
        src = ./.;
        nativeBuildInputs = with xbox.pkgs; [ cmake ninja ];
        cmakeFlags = [ "-DWEBVIEW_PROJECTION=${projection}/include" ];
      };
    };
}
