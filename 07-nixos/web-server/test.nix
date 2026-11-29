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
    with subtest("nginx becomes ready"):
        server.wait_for_unit("nginx.service", timeout=60)
        server.wait_for_open_port(80, timeout=30)
    with subtest("client receives generated content"):
        client.wait_until_succeeds(
            "curl --fail --silent --show-error --max-time 5 http://server/ | grep -F '<h1>Hello, Gambiconf!</h1>'"
            " && curl --fail --silent --show-error --max-time 5 http://server/ | grep -F '<li>NixOS</li>'",
            timeout=60,
        )
  '';
}
