{
  lib,
  stdenv,
  blood,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bgrep";
  version = "0.1.9";

  __structuredAttrs = true;
  strictDeps = true;

  # bgrep lives in the compiler's repository and has no tags of its own.
  # Its sources must match the compiler and standard library that build it.
  inherit (blood) src;

  nativeBuildInputs = [
    blood
    writableTmpDirAsHomeHook
  ];

  env = {
    # The default on x86_64-linux is x86-64-v3, which requires AVX2.
    BLOOD_CPU = "generic";
    BLOOD_OFFLINE = "1";
  };

  buildPhase = ''
    runHook preBuild

    export BLOOD_JOBS=$NIX_BUILD_CORES
    blood build bgrep.main -o bgrep

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 bgrep -t $out/bin

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Recursive line-oriented searcher compatible with ripgrep";
    homepage = "https://github.com/anomalyco/blood/tree/v${blood.version}/apps/bgrep";
    changelog = "https://github.com/anomalyco/blood/blob/v${blood.version}/apps/bgrep/CHANGELOG.md";
    license = lib.licenses.AND [
      lib.licenses.mit
      lib.licenses.unicode-30
    ];
    maintainers = with lib.maintainers; [ anntnzrb ];
    inherit (blood.meta) platforms;
    mainProgram = "bgrep";
  };
})
