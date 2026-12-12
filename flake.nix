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
    };
}