## The Vercel GitHub app's access to the repositories that Vercel projects
## build from (qezta-vercel-projects.nix). Vercel can only link and deploy a
## repository the app can see, so this stack must apply before vercel/Qezta
## creates a project.
##
## Needs:
##   - the Vercel installation on the Qezta org set to "Only select
##     repositories" (GitHub rejects per-repo changes on "All repositories");
##   - a user token with admin on the repositories. The provider calls
##     PUT /user/installations/{id}/repositories/{repo_id}, which takes a
##     user token (gh's OAuth token, a classic PAT, or a fine-grained PAT with
##     "GitHub App installation repository access") but not an app
##     installation token. This stack's token is `gh auth token` or
##     GITHUB_TOKEN_QEZTA, so both work.
##
## installationId is null until it's filled in, and then nothing is managed.
## It's the number at the end of the URL of Vercel's Configure page under
## github.com/organizations/Qezta/settings/installations.
{lib, ...}: let
  installationId = null;

  projects = import ./qezta-vercel-projects.nix;
  repoName = p: lib.removePrefix "Qezta/" p.repo;
  qeztaProjects = lib.filterAttrs (_: p: lib.hasPrefix "Qezta/" p.repo) projects;

  ## Keyed by repository name. Projects that already exist on Vercel already
  ## have access (it's how they deploy), so those are imported, not created.
  access = lib.mapAttrs' (_: p: lib.nameValuePair (repoName p) {existing = p ? id;}) qeztaProjects;
in
  lib.optionalAttrs (installationId != null) {
    locals.vercel_app_repos = lib.attrNames access;

    resource.github_app_installation_repository.vercel = {
      for_each = "\${toset(local.vercel_app_repos)}";
      installation_id = toString installationId;
      repository = "\${github_repository.repos[each.key].name}";
    };

    import = lib.mapAttrsToList (name: _: {
      to = "github_app_installation_repository.vercel[\"${name}\"]";
      id = "${toString installationId}:${name}";
    }) (lib.filterAttrs (_: a: a.existing) access);
  }
