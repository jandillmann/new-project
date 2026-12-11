{
  lib,
  rustPlatform,
  cacert,
  removeReferencesTo,
}:

let
  cargoToml = lib.importTOML ../Cargo.toml;
in
rustPlatform.buildRustPackage {
  pname = "@@NAME@@";
  version = cargoToml.workspace.package.version or cargoToml.package.version;

  # The build sees only these files. A test that reads another file needs it here.
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../Cargo.toml
      ../Cargo.lock
      ../rustfmt.toml
      ../src
      # ../crates
      # ../tests
      # ../assets
    ];
  };

  cargoLock.lockFile = ../Cargo.lock;

  nativeBuildInputs = [ removeReferencesTo ];
  # Keeps the libraries that the -sys crates bundle (SQLite, AWS-LC) instead of the system ones.
  dontCargoUseSystemLibs = true;
  # An HTTP client fails to build its tests without CA certificates.
  nativeCheckInputs = [ cacert ];

  postInstall = ''
    # Panic messages contain source paths of the standard library.
    remove-references-to -t ${rustPlatform.rust.rustc} $out/bin/*
  '';

  disallowedReferences = [ rustPlatform.rust.rustc ];

  meta = {
    description = "@@DESCRIPTION@@";
    mainProgram = "@@NAME@@";
  };
}
