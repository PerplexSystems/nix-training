{
  runCommand,
  jq,
  data ? builtins.fromJSON (builtins.readFile ./site.json),
}:

let
  # Ignore JSON whitespace so an editor and jq produce the same build input.
  fixture = builtins.toFile "site.json" (builtins.toJSON data);
in
runCommand "training-site" { nativeBuildInputs = [ jq ]; } ''
  mkdir -p "$out"
  jq --exit-status --raw-output --from-file ${./render.jq} ${fixture} > "$out/index.html"
''
