{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:
let
  version = "0.19.0";
in
stdenv.mkDerivation {
  pname = "archon";
  inherit version;

  src = fetchurl {
    url = "https://github.com/coleam00/Archon/releases/download/v${version}/archon-linux-x64";
    sha256 = "bb198d6ccfe8183c22ac26148f9d1b7c5927418c9bda7c9b5bcbb01f0ec4428e";
  };

  dontUnpack = true;
  # strip corrupts the bun standalone binary
  dontStrip = true;

  nativeBuildInputs = [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/archon
    runHook postInstall
  '';

  meta = with lib; {
    description = "Harness builder for AI coding: YAML workflows run by coding agents";
    homepage = "https://github.com/coleam00/Archon";
    license = licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "archon";
  };
}
