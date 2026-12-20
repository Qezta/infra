## terranix/qezta-repositories.nix: the repository map's shape. Optional keys
## fall back to defaults via `or`/`try`, so a misspelt key is silently ignored
## unless something checks for it.
{lib}: let
  repos = import ../../terranix/qezta-repositories.nix;

  ## Read without a default by qezta-github.nix (`each.value.<key>`).
  required = ["delete_branch_on_merge" "description" "topics" "visibility"];
  ## Documented at the top of qezta-repositories.nix.
  optional = [
    "actions_can_create_prs"
    "archived"
    "existing"
    "homepage_url"
    "require_signed_commits"
    "required_checks"
    "ruleset_require_pr"
    "workflow_permissions"
  ];

  ## Repo names whose entry fails `pred`.
  failing = pred: lib.attrNames (lib.filterAttrs (_: r: !(pred r)) repos);
  bools = ["actions_can_create_prs" "archived" "delete_branch_on_merge" "existing" "require_signed_commits" "ruleset_require_pr"];

  ## GitHub topics: lowercase letters, digits and hyphens, starting with a
  ## letter or digit, at most 50 characters; at most 20 per repository.
  validTopic = t: builtins.match "[a-z0-9][a-z0-9-]*" t != null && lib.stringLength t <= 50;
in {
  testEveryRepoHasRequiredKeys = {
    expr = failing (r: lib.all (k: r ? ${k}) required);
    expected = [];
  };

  testNoUnknownKeys = {
    expr = lib.filterAttrs (_: ks: ks != []) (lib.mapAttrs (_: r: lib.subtractLists (required ++ optional) (lib.attrNames r)) repos);
    expected = {};
  };

  testVisibilityIsPublicOrPrivate = {
    ## "internal" exists only on Enterprise Cloud.
    expr = failing (r: lib.elem r.visibility ["public" "private"]);
    expected = [];
  };

  testDescriptionsFitGitHubLimit = {
    expr = failing (r: lib.stringLength r.description <= 350);
    expected = [];
  };

  testTopicsAreValidGitHubTopics = {
    expr = failing (r: lib.all validTopic r.topics && lib.length r.topics <= 20);
    expected = [];
  };

  testTopicsAreUnique = {
    expr = failing (r: lib.length (lib.unique r.topics) == lib.length r.topics);
    expected = [];
  };

  testHomepagesUseHttps = {
    expr = failing (r: !(r ? homepage_url) || lib.hasPrefix "https://" r.homepage_url);
    expected = [];
  };

  testFlagsAreBooleans = {
    expr = failing (r: lib.all (k: !(r ? ${k}) || lib.isBool r.${k}) bools);
    expected = [];
  };

  testRequiredChecksAreNonEmptyStrings = {
    expr = failing (r: lib.all (c: lib.isString c && c != "") (r.required_checks or []));
    expected = [];
  };

  testWorkflowPermissionsAreReadOrWrite = {
    expr = failing (r: lib.elem (r.workflow_permissions or "read") ["read" "write"]);
    expected = [];
  };
}
