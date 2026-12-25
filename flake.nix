{
  description = "Murglar Desktop — music streaming and downloader (AppImage with integrated libvlc).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      overlays.default = final: prev: {
        murglar = final.callPackage ./package.nix { };
      };

      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          murglar = pkgs.callPackage ./package.nix { };
          default = self.packages.${system}.murglar;
        }
      );
    };
}
