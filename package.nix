{ lib, rustPlatform }:
let
  cargoToml = fromTOML (builtins.readFile ./Cargo.toml);
in
rustPlatform.buildRustPackage {
  pname = "piolsp";
  inherit (cargoToml.package) version;

  __structuredAttrs = true;
  strictDeps = true;

  src = lib.sources.cleanSource ./.;
  cargoLock.lockFile = ./Cargo.lock;

  stripAllList = [ "bin" ];

  checkFlags = [ "--skip=formatter::test::format_pico_examples" ]; # requires submodule

  meta = {
    description = "LSP Server for Raspberry Pi PIO assembly";
    homepage = "https://github.com/nmetschke/piolsp";
    mainProgram = "piolsp";
    license = lib.licenses.mit;
  };
}
