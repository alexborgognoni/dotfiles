{
  lib,
  stdenvNoCC,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  installShellFiles,
  makeBinaryWrapper,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  alsa-lib,
  libpulseaudio,
  libxcb,
  wayland,
}:
let
  assets = {
    x86_64-linux = {
      archive = "opencode-linux-x64.tar.gz";
      hash = "sha256-kIAsV65sGqsyJ0QxSBLJykya7l6plNP3nVXUgDbl6gI=";
    };
    aarch64-linux = {
      archive = "opencode-linux-arm64.tar.gz";
      hash = "sha256-y9MyRrbkdm/J8PxurlYX++nckmqshB1ubBCQrU+JJbE=";
    };
  };
  asset = assets.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "opencode";
  version = "2.6.1";

  src = fetchurl {
    url = "https://github.com/anomalyco/opencode/releases/download/v${finalAttrs.version}/${asset.archive}";
    inherit (asset) hash;
  };
  sourceRoot = ".";
  dontBuild = true;
  # The Bun executable contains the bundled application.
  dontStrip = true;
  strictDeps = true;

  nativeBuildInputs = [
    autoPatchelfHook
    installShellFiles
    makeBinaryWrapper
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 opencode "$out/bin/opencode"
    wrapProgram "$out/bin/opencode" \
      --set OPENCODE_DISABLE_AUTOUPDATE true \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          stdenv.cc.cc
          wayland
          libxcb
          alsa-lib
          libpulseaudio
        ]
      }
    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckProgramArg = "--version";
  postInstallCheck = ''
    # OpenCode creates $TMPDIR/opencode, which would collide with the archive's
    # executable in the default build directory.
    export TMPDIR="$(mktemp -d)"
    for shell in bash fish zsh; do
      "$out/bin/opencode" --completions "$shell" > "opencode.$shell"
    done
    installShellCompletion --cmd opencode --bash opencode.bash --fish opencode.fish --zsh opencode.zsh
  '';

  meta = {
    description = "AI coding agent built for the terminal";
    homepage = "https://opencode.ai";
    changelog = "https://github.com/anomalyco/opencode/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "opencode";
    platforms = builtins.attrNames assets;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
