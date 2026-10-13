{
  stdenv,
  fetchFromGitHub,
  imlib2,
  libx11,
}:

stdenv.mkDerivation {
  pname = "icat";
  version = "0.5";

  src = fetchFromGitHub {
    owner = "atextor";
    repo = "icat";
    rev = "v0.5";
    sha256 = "0wyy2ksxp95vnh71ybj1bbmqd5ggp13x3mk37pzr99ljs9awy8ka";
  };

  buildInputs = [
    imlib2
    libx11
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 icat "$out/bin/icat"
    runHook postInstall
  '';

  meta.mainProgram = "icat";
}
