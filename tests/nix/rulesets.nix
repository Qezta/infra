## terranix/qezta-rulesets.nix: one ruleset resource per active public repo,
## named from the repo name.
{lib}: let
  repos = import ../../terranix/qezta-repositories.nix;
  rulesets = (import ../../terranix/qezta-rulesets.nix {inherit lib;}).resource.github_repository_ruleset;
  byRepo = lib.mapAttrs' (_: r: lib.nameValuePair r.name r) rulesets;
  eligible = lib.attrNames (lib.filterAttrs (_: r: r.visibility == "public" && !(r.archived or false)) repos);
in {
  testOneRulesetPerActivePublicRepo = {
    expr = lib.sort lib.lessThan (lib.attrNames byRepo);
    expected = lib.sort lib.lessThan eligible;
  };

  testResourceNamesAreUnique = {
    expr = lib.length (lib.attrNames rulesets);
    expected = lib.length (lib.attrNames byRepo);
  };

  testResourceNamesAreValidIdentifiers = {
    ## OpenTofu resource names: a letter or underscore, then letters, digits,
    ## underscores or hyphens.
    expr = lib.filter (n: builtins.match "[A-Za-z_][A-Za-z0-9_-]*" n == null) (lib.attrNames rulesets);
    expected = [];
  };

  testRequiredChecksMatchTheRepoMap = {
    expr = lib.mapAttrs (_: r: map (c: c.context) (r.rules.required_status_checks.required_check or [])) byRepo;
    expected = lib.genAttrs eligible (n: repos.${n}.required_checks or []);
  };

  testPullRequestsRequiredUnlessOptedOut = {
    expr = lib.mapAttrs (_: r: r.rules ? pull_request) byRepo;
    expected = lib.genAttrs eligible (n: repos.${n}.ruleset_require_pr or true);
  };

  testSignedCommitsFollowTheRepoMap = {
    expr = lib.mapAttrs (_: r: r.rules.required_signatures) byRepo;
    expected = lib.genAttrs eligible (n: repos.${n}.require_signed_commits or false);
  };
}
