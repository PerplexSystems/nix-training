{ bash, system }:

builtins.derivation {
  name = "greeting";
  inherit system;
  builder = "${bash}/bin/bash";
  GREETING = "Hello from a derivation!";
  args = [
    "-c"
    ''printf '%s\n' "$GREETING" > "$out"''
  ];
}
