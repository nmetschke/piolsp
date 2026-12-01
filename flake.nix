{
  description = "LSP Server for Raspberry Pi PIO assembly";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
  outputs =
    { self, ... }@inputs:
    let
      supportedSystems = [ "x86_64-linux" ];
      forEachSupportedSystem =
        f:
        inputs.nixpkgs.lib.genAttrs supportedSystems (
          system: f (import inputs.nixpkgs { inherit system; })
        );
    in
    {
      packages = forEachSupportedSystem (
        pkgs:
        let
          packages = self.packages.${pkgs.stdenv.hostPlatform.system};
        in
        {
          piolsp = pkgs.callPackage ./packages/piolsp.nix { inherit (packages) doc; };
          doc = pkgs.callPackage ./packages/doc.nix { };
          default = packages.piolsp;
        }
      );
      devShells = forEachSupportedSystem (pkgs: {
        default = pkgs.mkShell {
          inputsFrom = builtins.attrValues self.packages.${pkgs.stdenv.hostPlatform.system};

          packages = with pkgs; [
            pioasm
            clang
            cmake
            clippy
            rust-analyzer
            rustfmt
            pioasm
          ];
        };
      });
    };
}
