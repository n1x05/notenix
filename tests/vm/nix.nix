{ vmTest, ... }:
vmTest {
  name = "nix-trusted-public-keys";

  nodes.machine.notenix.preset = "minimal";
  nodes.machine.notenix.boot.systemd-boot.enable = false;
  nodes.machine.notenix.applications.flatpak.enable = false;

  testScript = ''
    start_all()
    machine.wait_for_unit("multi-user.target")
    machine.succeed("nix show-config | grep -F 'nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs='")
    machine.succeed("nix show-config | grep -F 'devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw='")
  '';
}
