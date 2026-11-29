{
  lib,
  stdenvNoCC,
  marp-cli,
  chromium,
  qpdf,
  fontconfig,
  inter,
  jetbrains-mono,
  makeFontsConf,
}:

stdenvNoCC.mkDerivation {
  pname = "nix-training-slides";
  version = "1";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./01-nix-language.md
      ./02-nix-store.md
      ./03-derivations.md
      ./04-shells.md
      ./05-flakes.md
      ./06-nixpkgs.md
      ./07-nixos.md
      ./theme
    ];
  };

  nativeBuildInputs = [
    marp-cli
    chromium
    qpdf
    fontconfig
  ];

  FONTCONFIG_FILE = makeFontsConf {
    fontDirectories = [
      inter
      jetbrains-mono
    ];
  };

  buildPhase = ''
    runHook preBuild

    export HOME="$TMPDIR/home"
    export XDG_CACHE_HOME="$TMPDIR/cache"
    export XDG_CONFIG_HOME="$TMPDIR/config"
    mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME" rendered

    for source in [0-9][0-9]-*.md; do
      marp \
        --browser-path ${chromium}/bin/chromium \
        --pdf \
        --pdf-outlines \
        --theme-set theme/nix-training.css \
        --output "rendered/''${source%.md}.pdf" \
        "$source"
    done

    qpdf --empty --pages rendered/[0-9][0-9]-*.pdf -- rendered/nix-training.pdf

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp rendered/*.pdf "$out/"
    runHook postInstall
  '';

  meta = {
    description = "Markdown-authored PDF slides for the Nix training modules";
    platforms = lib.platforms.linux;
  };
}
