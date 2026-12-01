{
  lib,
  rustPlatform,
  versionCheckHook,

  doc ? null, # use doc from repo if null, else generate with doc derivation
}:
let
  cargoToml = fromTOML (builtins.readFile ../Cargo.toml);
in
rustPlatform.buildRustPackage {
  pname = "piolsp";
  inherit (cargoToml.package) version;

  __structuredAttrs = true;
  useNextest = true;

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../Cargo.toml
      ../Cargo.lock
      ../src
      ../benches
    ];
  };
  cargoLock.lockFile = ../Cargo.lock;

  # scrape documentation from the pdf
  preBuild = lib.optionalString (doc != null) ''
    cp ${doc}/doc.rs src/doc.rs
  '';

  stripAllList = [ "bin" ];

  checkFlags = [
    # requires submodule
    "--skip"
    "formatter::test::format_pico_examples"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "LSP Server for Raspberry Pi PIO assembly";
    homepage = "https://github.com/nmetschke/piolsp";
    mainProgram = "piolsp";
    license = lib.licenses.mit;
  };
}
