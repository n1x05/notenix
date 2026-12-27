{
  self,
  nixpkgs,
  nixpkgs-unstable,
  disko,
  nix-snapd,
  system ? "x86_64-linux",
}:
let
  inherit (nixpkgs) lib;

  baseline = {
    imports = [
      self.nixosModules.default
      disko.nixosModules.disko
      nix-snapd.nixosModules.default
    ];
    _module.args.pkgs-unstable = import nixpkgs-unstable {
      inherit system;
      config.allowUnfree = true;
    };
  };

  args = {
    inherit self lib system;
    pkgs = nixpkgs.legacyPackages.${system};

    host =
      modules:
      (lib.nixosSystem {
        inherit system;
        modules = [
          baseline
          {
            boot.isContainer = true;
            system.stateVersion = "26.05";
          }
        ]
        ++ modules;
      }).config;

    failed =
      config:
      map (assertion: assertion.message) (lib.filter (assertion: !assertion.assertion) config.assertions);

    vmTest =
      test:
      nixpkgs.legacyPackages.${system}.testers.runNixOSTest {
        imports = [ test ];
        node.pkgsReadOnly = false;
        defaults = baseline;
      };
  };

  load =
    dir:
    lib.optionalAttrs (builtins.pathExists dir) (
      lib.mapAttrs' (
        file: _: lib.nameValuePair (lib.removeSuffix ".nix" file) (import (dir + "/${file}") args)
      ) (lib.filterAttrs (file: _: lib.hasSuffix ".nix" file) (builtins.readDir dir))
    );

  evalTests = load ./eval;
  vmTests = load ./vm;

  misnamed =
    set:
    lib.concatLists (
      lib.mapAttrsToList (
        name: value:
        if lib.hasPrefix "test" name then
          [ ]
        else if value ? expr then
          [ name ]
        else
          misnamed value
      ) set
    );
in
{
  inherit vmTests;

  tests = evalTests // {
    testCaseNames = {
      expr = misnamed evalTests;
      expected = [ ];
    };
    testVmTestsEvaluate = {
      expr = lib.mapAttrs (_: test: builtins.isString test.drvPath) vmTests;
      expected = lib.mapAttrs (_: _: true) vmTests;
    };
  };
}
