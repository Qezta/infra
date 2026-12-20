<div id="top">
    <div align="center">
        <img alt='Animated Qezta torus logo' title='Qezta' height=250 width=250 src='https://qezta.com/qezta.gif' /><sup>™</sup>
        <p>The Qezta torus logo, including its animated version, is a trademark of Qezta (OPC) Pvt. Ltd.</p>
        <h1 align='center'>infra</h1>
        <strong>Qezta's infrastructure as code: GitHub org, repositories, teams and DNS (OpenTofu, Terranix, Terragrunt)</strong>
    </div>

</div>

______________________________________________________________________

<div align='center'>
    <a href="https://github.com/Qezta/infra/stargazers">
        <img src="https://img.shields.io/github/stars/Qezta/infra?&style=for-the-badge&logoColor=white&color=purple&logo=starship" alt="stars"/>
    </a>
    <a href="https://github.com/Qezta/infra/">
        <img src="https://img.shields.io/github/repo-size/Qezta/infra?&style=for-the-badge&logoColor=white&color=purple&logo=github" alt="size"/>
    </a>
    <a href="https://github.com/nixos/nixpkgs">
        <img src="https://img.shields.io/badge/Nixpkgs-unstable-blue.svg?style=for-the-badge&logo=NixOS&logoColor=white&color=purple" alt="nixpkgs"/>
    </a>
    <a href="https://opentofu.org">
        <img src="https://img.shields.io/badge/OpenTofu-1.11+-purple.svg?style=for-the-badge&logo=opentofu&logoColor=white" alt="opentofu"/>
    </a>
    <img src="https://img.shields.io/github/languages/top/Qezta/infra?style=for-the-badge&color=purple" alt="repo-top-language"/>
</div>

______________________________________________________________________

<div align='center'>
    <a href="https://github.com/Qezta/infra/actions/workflows/flake-check.yml">
        <img src="https://github.com/Qezta/infra/actions/workflows/flake-check.yml/badge.svg" alt="flake-check"/>
    </a>
    <a href="https://github.com/Qezta/infra/actions/workflows/tofu-plan.yml">
        <img src="https://github.com/Qezta/infra/actions/workflows/tofu-plan.yml/badge.svg" alt="tofu-plan"/>
    </a>
</div>

______________________________________________________________________

## Contents

- [Overview](#overview)
- [Quick Start](#quick-start)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [GitHub Organization](#github-organization)
- [DNS](#dns)
- [Hugging Face](#hugging-face)
- [State and CI](#state-and-ci)
- [Decisions](#decisions)

______________________________________________________________________

## Overview

Everything about the [Qezta](https://github.com/Qezta) GitHub organization and
`qezta.com` that can be declared, is declared here and applied with
[OpenTofu](https://opentofu.org) through [Terragrunt](https://terragrunt.com).
Configuration is written in Nix with [Terranix](https://terranix.org) and
compiled to OpenTofu JSON at plan time.

Who belongs to which team comes from the private
[Qezta/company](https://github.com/Qezta/company) spec, built with
[company-framework](https://github.com/Qezta/company-framework). Only its
public-safe projection (roles, team names, GitHub logins, repositories) is
committed here.

## Quick Start

```sh
nix develop                      # opentofu, terragrunt, gh, alejandra
cd orgs/Qezta
terragrunt plan                  # uses GITHUB_TOKEN_QEZTA, else `gh auth token`
```

The org Actions policy (allowed actions, required SHA pins) is managed by
default and needs a token with `admin:org`; set
`QEZTA_MANAGE_ACTIONS_POLICY=false` to leave it alone. Org settings and
membership also need `admin:org` and are off unless
`QEZTA_MANAGE_ORG_SETTINGS=true` (with `QEZTA_ORG_BILLING_EMAIL` set). Never
commit state, `.tfvars` or tokens.

## Architecture

```mermaid
flowchart LR
  company["<b>Qezta/company</b> (private)<br/>qezta.nix"]
  proj["data/company/<br/>projection.json"]
  repos["terranix/<br/>qezta-repositories.nix"]
  terranix(["Terranix<br/>nix build .#qezta-github-json"])
  tg["Terragrunt + OpenTofu<br/>orgs/Qezta"]
  gh["GitHub<br/>repos · teams · rulesets"]

  company -- "company-framework<br/>public projection" --> proj
  proj --> terranix
  repos --> terranix
  terranix --> tg --> gh
```

## Project Structure

```mermaid
flowchart LR
  root(["infra/"])
  root --> rh["root.hcl<br/>state: local or encrypted R2"]
  root --> orgs["orgs/Qezta/<br/>GitHub org unit"]
  root --> dns["dns/qezta.com/<br/>Cloudflare DNS unit"]
  root --> data["data/company/<br/>public projection"]
  root --> tn["terranix/"]
  root --> docs["docs/<br/>remote state · decisions"]
  root --> fl["flake/<br/>devshell · checks · workflows"]
  root --> ts["tests/<br/>pytest on the JSON · nix-unit on the Nix"]
  tn --> t1["qezta-github.nix<br/>repositories · workflow permissions"]
  tn --> t2["qezta-repositories.nix<br/>repository map"]
  tn --> t3["qezta-teams.nix<br/>teams · members · access"]
  tn --> t4["qezta-rulesets.nix<br/>default-branch rulesets"]
  tn --> t5["qezta-org.nix<br/>Actions policy · org settings (flagged)"]
  tn --> t6["qezta-ci.nix<br/>infra-apply environment"]
  tn --> t7["qezta-dns.nix<br/>Cloudflare DNS · Email Routing"]
```

Two test suites run in `nix flake check` and so gate every PR.
`tests/test_terranix.py` (pytest) checks the generated OpenTofu JSON.
`tests/nix/` (nix-unit) checks the Nix side: the repository map's keys and
values, the rulesets built from it, and the team access derived from the
company projection. Run them alone with `nix-unit --flake .#tests` in the
devshell.

## GitHub Organization

| What | Where | Notes |
| --- | --- | --- |
| Repositories | `terranix/qezta-repositories.nix` | `existing = false` creates a repo instead of importing it; `prevent_destroy` on all |
| Teams and members | `data/company/projection.json` | Flat teams (`founders`, `engineering`, `security`); org owners are maintainers |
| Repository access | derived | Each system's owner team gets its role's permission; CODEOWNERS teams get at least `push` |
| Rulesets | `terranix/qezta-rulesets.nix` | Public repos: PRs required, no force push or deletion; admins bypass only within a PR |
| Actions policy | `terranix/qezta-org.nix` | On by default (`QEZTA_MANAGE_ACTIONS_POLICY`); allow-listed actions only, every `uses:` pinned to a SHA |
| Org settings | `terranix/qezta-org.nix` | Behind a flag (`QEZTA_MANAGE_ORG_SETTINGS`); requiring 2FA must be done by hand (not in the API) |

## Credential setup

The GitHub, Hugging Face, DNS, and Vercel provider credentials come from
`Qezta/secrets`. Check it out at `~/Projects/qezta/secrets` or set
`QEZTA_ORG_SECRETS_REPO`. The reader uses the committed `origin/main` files
by default (`QEZTA_ORG_SECRETS_REF` overrides that) and the age identity at
`~/.ssh/agenix/id_ed25519` (`AGE_IDENTITY` overrides that). The portfolio's
Gemini input still reads the existing personal key. Do not rotate it or
delete shared credentials as part of this migration.

Before rolling out the infra wiring, publish and fetch the org ciphertexts,
verify decryption with the deployment identity, and run provider-backed DNS
and Vercel plans without applying. The org Cloudflare token, Spaceship API
secret, and Vercel token differ from the personal values, so decryption is
not proof of provider access. Check the Spaceship key and secret together.
For local pre-publication checks, set `QEZTA_ORG_SECRETS_REF=HEAD` with the
org secrets checkout at the intended commit.

The legacy OS configuration repository was removed as a flake input because
no flake output, module, or script consumed it. This flake builds from its
own Terranix modules and pinned tooling, without a personal OS checkout.

## DNS

`qezta.com` is moving from Spaceship DNS to Cloudflare (Spaceship stays the
registrar). `dns/qezta.com` declares the zone, every record, and Cloudflare
Email Routing forwards for `divit@`, `hello@`, `hi@`, `security@`,
`privacy@` and `legal@`. The nameserver cutover is a flagged stage, guarded
against DNSSEC breakage; follow [docs/dns-migration.md](docs/dns-migration.md).

## Hugging Face

`huggingface/Qezta` manages [huggingface.co/Qezta](https://huggingface.co/Qezta)
from `terranix/qezta-huggingface.nix`:

| What | How | Notes |
| --- | --- | --- |
| Model repositories | [`m11s-io/huggingface`](https://registry.terraform.io/providers/m11s-io/huggingface) (pinned `= 0.1.0`) | Identity and visibility only; destroy always retains the repo |
| Org card | `huggingface/org-card/` pushed to the `Qezta/README` Space by the `hf` CLI | Re-pushed only when the card's files change |

`HF_TOKEN` is decrypted from [Qezta/secrets](https://github.com/Qezta/secrets)
(`forge/huggingface/tofu.age`), or taken from `HF_TOKEN_QEZTA` when set. It
needs write access to the Qezta org.

```sh
cd huggingface/Qezta
terragrunt plan
```

## State and CI

State is local today. [docs/remote-state.md](docs/remote-state.md) describes
the move to an encrypted, locked Cloudflare R2 backend. Once it's done and the
`REMOTE_STATE_ENABLED` variable is set, pull requests get a `tofu plan`
comment and merges to `main` apply after approval in the `infra-apply`
environment.

```mermaid
flowchart LR
  pr["pull request"] --> plan["tofu-plan.yml<br/>plan, posted as a comment"]
  pr --> merge["merge to main"]
  merge --> gate{"infra-apply<br/>reviewer approves?"}
  gate -- yes --> apply["tofu-apply.yml<br/>terragrunt apply"]
  apply --> gh["GitHub org"]
  state[("R2 state<br/>encrypted, locked")] <--> plan
  state <--> apply
```

## Decisions

- [0001: GitHub teams and access come from the company projection](docs/decisions/0001-org-from-company-projection.md)
- [0002: Flat GitHub teams](docs/decisions/0002-flat-github-teams.md)
- [0003: CODEOWNERS through pull requests](docs/decisions/0003-codeowners-sync-via-ci.md)
- [0004: DNS and email routing on Cloudflare](docs/decisions/0004-dns-on-cloudflare.md)

<div align="right">

[![][back-to-top]](#top)

</div>

[back-to-top]: https://img.shields.io/badge/-BACK_TO_TOP-151515?style=flat-square&color=purple
