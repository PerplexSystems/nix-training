{ runCommand, jq }:

runCommand "training-site" { nativeBuildInputs = [ jq ]; } ''
  mkdir -p "$out"
  jq --exit-status --raw-output --from-file ${./render.jq} ${./site.json} > "$out/index.html"
''
