## terranix/qezta-teams.nix: teams, memberships and repository access derived
## from data/company/projection.json. Checked as properties, so they hold for
## any projection the company repo exports.
{lib}: let
  projection = builtins.fromJSON (builtins.readFile ../../data/company/projection.json);
  members = import ../../terranix/qezta-members.nix;
  inherit ((import ../../terranix/qezta-teams.nix {inherit lib;}).locals) teams team_memberships team_access;

  rank = {
    pull = 0;
    triage = 1;
    push = 2;
    maintain = 3;
    admin = 4;
  };
  orgPrefix = "Qezta/";
  orgSystems = lib.filterAttrs (_: s: s.repo != null && lib.hasPrefix orgPrefix s.repo) projection.systems;
  teamOf = role: projection.roles.${role}.githubTeam or null;

  ## Every (team, repo) pair a CODEOWNERS rule hands to a team.
  codeownerPairs = lib.concatLists (lib.mapAttrsToList (_: s:
    lib.concatMap (rule:
      lib.concatMap (role:
        lib.optional (teamOf role != null) "${teamOf role}:${lib.removePrefix orgPrefix s.repo}")
      rule.owners)
    s.codeowners)
  orgSystems);
in {
  testRolePermissionsAreGitHubPermissions = {
    expr = lib.attrNames (lib.filterAttrs (_: r: !(rank ? ${r.githubPermission})) projection.roles);
    expected = [];
  };

  testMemberRolesAreAdminOrMember = {
    expr = lib.attrNames (lib.filterAttrs (_: role: !(lib.elem role ["admin" "member"])) members);
    expected = [];
  };

  testAccessUsesGitHubPermissions = {
    expr = lib.attrNames (lib.filterAttrs (_: a: !(rank ? ${a.permission})) team_access);
    expected = [];
  };

  testAccessTargetsKnownTeams = {
    expr = lib.attrNames (lib.filterAttrs (_: a: !(teams ? ${a.team})) team_access);
    expected = [];
  };

  testCodeOwnerTeamsCanPush = {
    ## CODEOWNERS ignores teams without write access.
    expr = lib.filter (k: !(team_access ? ${k}) || rank.${team_access.${k}.permission} < rank.push) (lib.unique codeownerPairs);
    expected = [];
  };

  testAccessIsAtLeastTheOwnerRolePermission = {
    expr = lib.filter (x: x != null) (lib.mapAttrsToList (_: s: let
      t = teamOf s.owner;
      key = "${t}:${lib.removePrefix orgPrefix s.repo}";
    in
      if t == null || rank.${team_access.${key}.permission} >= rank.${projection.roles.${s.owner}.githubPermission}
      then null
      else key)
    orgSystems);
    expected = [];
  };

  testMembershipsTargetKnownTeams = {
    expr = lib.attrNames (lib.filterAttrs (_: m: !(teams ? ${m.team})) team_memberships);
    expected = [];
  };

  testOrgOwnersAreTeamMaintainers = {
    ## GitHub makes org owners team maintainers; "member" would diff forever.
    expr = lib.mapAttrs (_: m: m.role) (lib.filterAttrs (_: m: members.${m.username} == "admin") team_memberships);
    expected = lib.mapAttrs (_: _: "maintainer") (lib.filterAttrs (_: m: members.${m.username} == "admin") team_memberships);
  };
}
