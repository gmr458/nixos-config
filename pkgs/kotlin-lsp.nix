{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
}:

let
  version = "271.3588.0";

  # Nix system -> upstream tarball suffix + hash.
  # x86_64 has no suffix, aarch64 has "-aarch64".
  sources = {
    x86_64-linux = {
      suffix = "";
      hash = "sha256-AjLPlZ/1nhOMfOLoZlAYykYiytEIjWOqcn5bT2znNxc=";
    };
    aarch64-linux = {
      suffix = "-aarch64";
      hash = "sha256-oxg1dUkE+2KGqXS7QV7b3pcaGfuBZG/UMWAfV88z/1I=";
    };
  };

  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "kotlin-lsp: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "kotlin-lsp";
  inherit version;

  src = fetchurl {
    url = "https://download.jetbrains.com/language-server/kotlin-server/${version}/kotlin-server-${version}${source.suffix}.tar.gz";
    inherit (source) hash;
  };

  nativeBuildInputs = [ makeWrapper ];
  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true; # leave the bundled JBR and native libs alone

  installPhase = ''
    runHook preInstall

    mkdir unpacked
    tar -xzf $src -C unpacked

    launcher=$(find unpacked -path '*/bin/intellij-server' | head -n1)
    root=$(dirname "$(dirname "$launcher")")

    mkdir -p $out/lib/kotlin-lsp $out/bin
    cp -r "$root"/. $out/lib/kotlin-lsp

    makeWrapper $out/lib/kotlin-lsp/bin/intellij-server $out/bin/intellij-server
    ln -s intellij-server $out/bin/kotlin-lsp

    runHook postInstall
  '';

  meta = {
    description = "Kotlin language server by JetBrains";
    homepage = "https://github.com/Kotlin/kotlin-lsp";
    license = with lib.licenses; [
      asl20
      unfree
    ]; # repo is Apache-2.0, binary bundles proprietary parts
    sourceProvenance = with lib.sourceTypes; [
      binaryNativeCode
      binaryBytecode
    ];
    platforms = builtins.attrNames sources;
    mainProgram = "intellij-server";
  };
}
