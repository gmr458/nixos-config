{
  lib,
  stdenv,
  fetchurl,
}:

let
  version = "0.1.0";
  sources = {
    x86_64-linux = {
      asset = "linux_x86_64";
      hash = "sha256-QPPkP3YtvxhZcgFzmm9kW63NBe2/nqNTgFxUU6kzbP0=";
    };
    aarch64-linux = {
      asset = "linux_arm64";
      hash = "sha256-Y1w4oBKP3HfP5PIl7NLiE+JPBP5l48y6/qXKIOBB0B8=";
    };
    x86_64-darwin = {
      asset = "macos_x86_64";
      hash = "sha256-EqwkoO6hRxNNdLBgdGOI5/GYHbmWwvvrR8IfL6/ZykU=";
    };
    aarch64-darwin = {
      asset = "macos_apple_silicon";
      hash = "sha256-YUPtfrK1vrrvpsS0j5fe3g6XZE1P3gdrYlgHbL7PxQQ=";
    };
  };
  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "roc-bin: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "roc-bin";
  inherit version;

  src = fetchurl {
    url = "https://github.com/roc-lang/roc/releases/download/${version}/roc-${source.asset}-${version}.tar.gz";
    inherit (source) hash;
  };

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 roc $out/bin/roc
    install -Dm644 LICENSE $out/share/licenses/roc/LICENSE
    install -Dm644 legal_details $out/share/licenses/roc/legal_details
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    cp -R darwin $out/bin/darwin
  ''
  + ''

    runHook postInstall
  '';

  meta = {
    description = "Fast, friendly, functional programming language (upstream prebuilt binary)";
    homepage = "https://www.roc-lang.org/";
    license = lib.licenses.upl;
    mainProgram = "roc";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources;
  };
}
