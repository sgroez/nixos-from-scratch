{
  description = "Minimal x86_64 Linux distribution";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      formatter = forAllSystems (system: (import nixpkgs { inherit system; }).nixfmt-tree);
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.callPackage ./nix/image.nix { };
        }
      );

      apps = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          image = pkgs.callPackage ./nix/image.nix { };
        in
        {
          default = {
            type = "app";
            program = "${(pkgs.callPackage ./nix/qemu.nix { inherit image; })}/bin/nixos-from-scratch-qemu";
          };
        }
      );
    };
}
