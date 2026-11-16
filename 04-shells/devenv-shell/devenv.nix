{ pkgs, lib, ... }:

{
  stdenv = pkgs.stdenvNoCC;
  containers = lib.mkForce { };
  packages = [ pkgs.jq ];
  env.REPORT_TITLE = "Gambiconf training";

  scripts.report.exec = ''
    jq --exit-status --raw-output '.title, (.topics[] | "- " + .)' site.json
  '';
  scripts.render.exec = ''
    jq --exit-status --raw-output --from-file render.jq site.json
  '';

  enterShell = ''
    printf 'Run report, or render > index.html\n'
  '';
}
