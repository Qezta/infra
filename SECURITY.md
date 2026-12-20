# Security policy

This repository declares Qezta's live organization infrastructure. A mistake
or a vulnerability here can change GitHub org settings, repositories, teams,
`qezta.com` DNS, Vercel projects, Hugging Face repositories, CI workflows, or
how secrets and OpenTofu state are handled.

## Scope

In scope:

- Configuration in this repository that manages the GitHub organization,
  repositories, teams, rulesets, and Actions policy
- `qezta.com` DNS, Email Routing, and the nameserver cutover
- Vercel projects and domains declared here
- The Hugging Face organization (`huggingface.co/Qezta`) as managed here
- CI workflows, the `infra-apply` environment, and remote-state design
- How credentials are loaded from [Qezta/secrets](https://github.com/Qezta/secrets)
  and kept out of git, state, and logs

Out of scope:

- Vulnerabilities in third-party providers or dependencies; report those to
  their maintainers
- Testing, scanning, or exploiting live production infrastructure, DNS, mail,
  Vercel, Hugging Face, or GitHub org settings

Do not test against live production infrastructure or DNS. Use the Terranix
outputs, `nix flake check`, and `tofu validate`. If you need a provider-backed
plan, coordinate with the maintainers first.

## Reporting a vulnerability

**Do not open a public issue for suspected security vulnerabilities.**

Report privately by either:

- Emailing **security@qezta.com**
- Opening a [GitHub Security Advisory](https://github.com/Qezta/infra/security/advisories/new)
  on this repository

A useful report includes:

1. What is affected (stack, resource, workflow, or credential path)
1. The impact you expect on the org, DNS, or hosted services
1. Steps to reproduce from this repository, without exercising the issue
   against production
1. Any known mitigations

If a secret, token, or state file may have leaked, say so in the private
report so it can be rotated. Do not paste the secret into a public issue,
pull request, or advisory comment that others can see.

## Response timeline

- **Acknowledgement:** within 3 business days
- **Triage and severity assessment:** within 7 business days
- **Fix for critical issues:** targeted as soon as a safe change can be
  planned and applied; live DNS and org settings may need a staged rollout

We will keep you updated until the issue is resolved.

## Disclosure

We follow coordinated disclosure. We will work with you on a fix and agree on
a disclosure date before any public announcement. Please give us a reasonable
window before publishing details, especially when the issue affects live DNS
or organization access.
