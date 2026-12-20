# Contributing

This repository is Qezta's infrastructure as code: the GitHub organization,
repositories, teams, `qezta.com` DNS, Vercel projects, and the Hugging Face
org. Changes here can affect live systems. Read the [README](README.md) before
opening a pull request.

## Workflow

1. Open an issue first for anything non-trivial, so the approach can be agreed
   before a plan is written.
1. Work on a branch (`feat/...`, `fix/...`, `docs/...`). `main` only accepts
   pull requests.
1. Use [Conventional Commits](https://www.conventionalcommits.org):
   `feat(dns): add record`, `fix(github): ...`, `docs: ...`.
1. Keep each pull request focused on one stack or concern when you can.

## Development

The repository is a Nix flake. Enter the environment, format, and run the same
checks CI runs:

```sh
nix develop              # opentofu, terragrunt, gh, alejandra, age
nix fmt                  # alejandra, mdformat, tofu fmt, deadnix, statix
nix flake check -L       # invariant tests and pre-commit hooks
```

Plan a stack with Terragrunt. Terranix compiles the Nix modules to OpenTofu
JSON at plan time:

```sh
cd orgs/Qezta            # or dns/qezta.com, vercel/Qezta, huggingface/Qezta
terragrunt plan
```

Edit the Terranix sources under `terranix/`, the Terragrunt units, and the
flake. Do not hand-edit generated files:

- `main.tf.json` and `backend.tf` in each stack (git-ignored; Terragrunt
  writes them)
- `.github/workflows/*.yml` (rendered from `flake/actions/`; change the Nix
  and run `nix run .#render-workflows`)
- `data/company/projection.json` (exported from the private
  [Qezta/company](https://github.com/Qezta/company) spec; see
  [data/company/README.md](data/company/README.md))

Provider credentials come from [Qezta/secrets](https://github.com/Qezta/secrets)
as age-encrypted files and are decrypted at plan time. Never commit plaintext
secrets, tokens, `.tfvars`, Terraform state, or unencrypted `.env` files. See
[secrets/README.md](secrets/README.md) and the README's credential setup.

## Pull requests

A useful pull request includes:

- Why the change is needed
- Which stacks it touches (`orgs/Qezta`, `dns/qezta.com`, `vercel/Qezta`,
  `huggingface/Qezta`)
- The `terragrunt plan` output, or a note that you could not plan (no
  credentials, remote state not enabled) and what you ran instead
  (`nix flake check`, `tofu validate`)
- Blast radius: what would change on GitHub, DNS, Vercel, or Hugging Face if
  this were applied, including anything that is hard to undo

Do not apply from a pull request. Merges to `main` apply only after approval
in the `infra-apply` environment, once remote state is enabled. Until then,
maintainers apply by hand after reviewing the plan.

CI currently runs `nix flake check` and `tofu validate` on every relevant
pull request. `tofu plan` comments appear once `REMOTE_STATE_ENABLED` is set;
see [docs/remote-state.md](docs/remote-state.md).

## Reporting issues

Open an issue with a clear title, what you expected, what happened, and the
stack or command involved. Do not paste tokens, state files, or decrypted
secrets.

## Code of Conduct

All contributors follow [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).

## Security

Report security issues privately as described in [`SECURITY.md`](SECURITY.md).
Do not open a public issue for suspected vulnerabilities, leaked credentials,
or live-infrastructure findings.

## License

By contributing, you agree that your contributions are licensed under the
same license as the project (see [`LICENSE`](LICENSE)).
