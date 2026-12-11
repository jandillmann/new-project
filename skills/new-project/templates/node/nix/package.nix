{
  lib,
  stdenv,
  fetchPnpmDeps,
  makeWrapper,
  nodejs_26,
  pnpmConfigHook,
  pnpm_12,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "@@NAME@@";
  version = (lib.importJSON ../package.json).version;

  # The build sees only these files. A new top-level file that the build needs goes here.
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../package.json
      ../pnpm-lock.yaml
      ../pnpm-workspace.yaml
      ../tsconfig.json
      ../vite.config.ts
      @@THE SOURCE DIRECTORIES AND CONFIG FILES OF THE FRAMEWORK, for example ../app ../public ../react-router.config.ts@@
    ];
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    # `just pnpm-hash` updates it after a change of pnpm-lock.yaml.
    hash = "";
  };

  nativeBuildInputs = [
    makeWrapper
    nodejs_26
    pnpmConfigHook
    pnpm_12
  ];

  env.CI = "1";

  buildPhase = ''
    runHook preBuild
    pnpm build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    # `pnpm prune --prod` hangs in the sandbox; a fresh offline install keeps only the runtime dependencies.
    rm -rf node_modules
    pnpm install --offline --frozen-lockfile --ignore-scripts --prod
    mkdir -p $out/lib/@@NAME@@
    cp -r build node_modules package.json $out/lib/@@NAME@@/
    makeWrapper ${lib.getExe nodejs_26} $out/bin/@@NAME@@ \
      --chdir $out/lib/@@NAME@@ \
      --add-flags "@@THE SERVER ENTRY, for example $out/lib/<name>/node_modules/@react-router/serve/bin.cjs $out/lib/<name>/build/server/index.js@@" \
      --set-default NODE_ENV production
    runHook postInstall
  '';

  meta = {
    description = "@@DESCRIPTION@@";
    mainProgram = "@@NAME@@";
    platforms = lib.platforms.linux;
  };
})
