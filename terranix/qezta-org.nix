## Organization-level settings, Actions policy and membership. Each needs a
## token with the admin:org scope.
##
## - Actions policy: on by default, so a normal plan/apply keeps it. Turn off
##   with QEZTA_MANAGE_ACTIONS_POLICY=false.
## - Org settings and membership: off by default. Turn on with
##   QEZTA_MANAGE_ORG_SETTINGS=true and QEZTA_ORG_BILLING_EMAIL set.
##
## Both variables are read in orgs/Qezta/terragrunt.hcl.
##
## Not settable through the API or provider (do these by hand in
## Settings → Authentication security): requiring two-factor authentication.
{lib, ...}: let
  members = import ./qezta-members.nix;
  enabled = "\${var.manage_org_settings ? 1 : 0}";
  actionsPolicy = "\${var.manage_actions_policy ? 1 : 0}";
in {
  variable = {
    manage_org_settings = {
      description = "Manage org settings and membership (needs admin:org).";
      type = "bool";
      default = false;
    };
    manage_actions_policy = {
      description = "Manage the org Actions policy: allowed actions and required SHA pins (needs admin:org).";
      type = "bool";
      default = true;
    };
    org_billing_email = {
      description = "Billing email for the Qezta org. From the environment; never committed.";
      type = "string";
      default = "";
      sensitive = true;
    };
  };

  resource.github_organization_settings.qezta = {
    count = enabled;
    billing_email = "\${var.org_billing_email}";
    default_repository_permission = "read";
    ## Repositories are created through this repository, not by hand.
    members_can_create_repositories = false;
    members_can_create_public_repositories = false;
    members_can_create_private_repositories = false;
    members_can_fork_private_repositories = false;
    dependabot_alerts_enabled_for_new_repositories = true;
    dependabot_security_updates_enabled_for_new_repositories = true;
    dependency_graph_enabled_for_new_repositories = true;
    secret_scanning_enabled_for_new_repositories = true;
    secret_scanning_push_protection_enabled_for_new_repositories = true;
    lifecycle.precondition = [
      {
        condition = "\${var.org_billing_email != \"\"}";
        error_message = "Set QEZTA_ORG_BILLING_EMAIL to manage org settings.";
      }
    ];
  };

  ## Actions run only from GitHub, from Qezta itself, or from the publishers
  ## listed here, and every `uses:` must name a full commit SHA. Pins live in
  ## infra-nixCfg's lib/gha-pins.nix; a new third-party action needs a line
  ## here before a workflow can use it.
  resource.github_actions_organization_permissions.qezta = {
    count = actionsPolicy;
    enabled_repositories = "all";
    allowed_actions = "selected";
    allowed_actions_config = {
      github_owned_allowed = true;
      verified_allowed = false;
      patterns_allowed = [
        "DeterminateSystems/magic-nix-cache-action@*"
        "DeterminateSystems/update-flake-lock@*"
        "googleapis/release-please-action@*"
        "lowlighter/metrics@*"
        "nixbuild/nix-quick-install-action@*"
        "peter-evans/create-pull-request@*"
      ];
    };
    sha_pinning_required = true;
  };

  locals.org_members = members;

  resource.github_membership.members = {
    for_each = "\${{for login, role in local.org_members : login => role if var.manage_org_settings}}";
    username = "\${each.key}";
    role = "\${each.value}";
    lifecycle.prevent_destroy = true;
  };

  import =
    lib.mapAttrsToList (login: _: {
      for_each = "\${toset([for l in [\"${login}\"] : l if var.manage_org_settings])}";
      to = "github_membership.members[\"${login}\"]";
      id = "Qezta:${login}";
    })
    members;
}
