{ pkgs }:

pkgs.mkShellNoCC {
  packages = [ pkgs.jq ];
  REPORT_TITLE = "Gambiconf training";
  shellHook = ''
    printf 'Try: bash report.sh, or jq -r -f render.jq site.json\n'
  '';
}
