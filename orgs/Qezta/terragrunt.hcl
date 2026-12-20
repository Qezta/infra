include "root" {
  path = find_in_parent_folders("root.hcl")
}

generate "terranix" {
  path              = "main.tf.json"
  if_exists         = "overwrite"
  disable_signature = true
  contents = run_cmd(
    "--terragrunt-quiet",
    "--terragrunt-global-cache",
    "sh", "-c",
    "nix build --no-link --print-out-paths '${get_repo_root()}#qezta-github-json' | xargs cat",
  )
}

# Actions environment secrets (terranix/qezta-actions-environments.nix) come
# from Qezta/secrets, not infra-nixCfg-secrets. Override the checkout with
# QEZTA_ORG_SECRETS_REPO.
locals {
  secret = "${get_repo_root()}/scripts/read-secret"

  actions_secret_sources = {
    metrics_token = "forge/github/metrics.age"
  }
}

inputs = {
  # Org-level switches (terranix/qezta-org.nix). The Actions policy is on unless
  # QEZTA_MANAGE_ACTIONS_POLICY=false; org settings and membership stay off
  # unless QEZTA_MANAGE_ORG_SETTINGS=true.
  manage_actions_policy = get_env("QEZTA_MANAGE_ACTIONS_POLICY", "true") == "true"
  manage_org_settings   = get_env("QEZTA_MANAGE_ORG_SETTINGS", "false") == "true"
  org_billing_email     = get_env("QEZTA_ORG_BILLING_EMAIL", "")

  github_actions_secret_values = {
    for name, path in local.actions_secret_sources :
    name => run_cmd("--terragrunt-quiet", local.secret, "--org", path)
  }

  github_token = get_env(
    "GITHUB_TOKEN_QEZTA",
    run_cmd("--terragrunt-quiet", "gh", "auth", "token"),
  )
}
