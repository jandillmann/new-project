# Boots a VM with services.@@NAME@@ and checks the unit, the health route and the data directory. A web app adds a check of a page and one of its assets.
{ pkgs, module }:

pkgs.testers.runNixOSTest {
  name = "@@NAME@@";

  nodes.machine = {
    imports = [ module ];
    services.@@NAME@@ = {
      enable = true;
      port = 8080;
    };
  };

  testScript = ''
    url = "http://127.0.0.1:8080"

    machine.wait_for_unit("@@NAME@@.service")
    machine.wait_for_open_port(8080)

    with subtest("health"):
        machine.succeed(f"curl -sf {url}/healthz | grep -x ok")

    with subtest("the data directory belongs to the service"):
        machine.succeed("stat -c '%a' /var/lib/private/@@NAME@@ | grep -x 700")
  '';
}
