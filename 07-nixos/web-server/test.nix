{
  name = "training-web-server";
  nodes = {
    server = { ... }: {
      imports = [ ./web-server.nix ];
    };
    client = { pkgs, ... }: {
      environment.systemPackages = [ pkgs.curl ];
    };
  };
  testScript = ''
    start_all()
    server.wait_for_unit("nginx.service")
    server.wait_for_open_port(80)
    client.wait_for_unit("network.target")
    client.wait_until_succeeds("curl --fail --silent --show-error --max-time 5 http://server/ | grep -F '<h1>Hello, Gambiconf!</h1>'")
  '';
}
