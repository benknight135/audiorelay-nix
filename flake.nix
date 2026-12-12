{
  description = "Nix flake packaging AudioRelay";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          audiorelay = pkgs.callPackage ./package.nix { };
        in
        {
          inherit audiorelay;
          default = audiorelay;
        }
      );

      checks = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          audiorelay = pkgs.callPackage ./package.nix { };
          desktopItem = builtins.head audiorelay.desktopItems;
        in
        {
          audiorelay-desktop = pkgs.runCommand "audiorelay-desktop-check" {
            nativeBuildInputs = [ pkgs.desktop-file-utils ];
          } ''
            desktop_file=${desktopItem}/share/applications/audiorelay.desktop
            desktop-file-validate "$desktop_file"
            grep -Fxq "Exec=audiorelay" "$desktop_file"
            grep -Fxq "Icon=audiorelay" "$desktop_file"
            ! grep -Eq '(/build/|/tmp/)' "$desktop_file"
            touch "$out"
          '';

          audiorelay-installation = pkgs.runCommand "audiorelay-installation-check" {
            nativeBuildInputs = [ pkgs.desktop-file-utils ];
          } ''
            test -x ${audiorelay}/bin/audiorelay
            test -x ${audiorelay}/libexec/audiorelay/bin/AudioRelay
            test -d ${audiorelay}/libexec/audiorelay/lib/runtime
            test -f ${audiorelay}/share/applications/audiorelay.desktop
            test -f ${audiorelay}/share/icons/hicolor/512x512/apps/audiorelay.png

            desktop_file=${audiorelay}/share/applications/audiorelay.desktop
            desktop-file-validate "$desktop_file"
            grep -Fxq "Exec=audiorelay" "$desktop_file"
            grep -Fxq "Icon=audiorelay" "$desktop_file"
            ! grep -Eq '(/build/|/tmp/)' "$desktop_file"

            test ! -w ${audiorelay}/bin/audiorelay
            test ! -w ${audiorelay}/libexec/audiorelay
            touch "$out"
          '';
        }
      );
    };
}
