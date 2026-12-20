## nix-unit suites over the Terranix sources, one group per file. They need only
## nixpkgs' lib, so they run in the sandbox as `checks.<system>.nix-unit` and
## from the flake's `tests` output (`nix-unit --flake .#tests`).
##
## tests/test_terranix.py checks the generated OpenTofu JSON; these check the
## Nix side: data maps a typo would silently default, and the logic that turns
## them into resources.
{lib}: {
  repositories = import ./repositories.nix {inherit lib;};
  rulesets = import ./rulesets.nix {inherit lib;};
  teams = import ./teams.nix {inherit lib;};
}
