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
        }
      );
    };
}
