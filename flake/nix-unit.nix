## nix-unit suites in tests/nix (see tests/nix/default.nix). They import only
## nixpkgs' lib and the Terranix sources, so they run in the sandbox without
## re-evaluating the flake. Locally: `nix-unit --flake .#tests` in the devshell.
{lib, ...}: {
  flake.tests = import ../tests/nix {inherit lib;};

  perSystem = {pkgs, ...}: let
    src = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [../tests/nix ../terranix ../data];
    };
  in {
    checks.nix-unit = pkgs.runCommand "qezta-nix-unit" {nativeBuildInputs = [pkgs.nix-unit];} ''
      export HOME=$TMPDIR
      ## No daemon in the sandbox: give nix-unit a private store to open.
      export NIX_REMOTE=$TMPDIR/store
      nix-unit --expr 'import ${src}/tests/nix { lib = import ${pkgs.path}/lib; }'
      touch $out
    '';
  };
}
