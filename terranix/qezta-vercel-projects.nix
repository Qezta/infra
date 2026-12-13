## Qezta's Vercel projects, shared by the Vercel stack (qezta-vercel.nix) and
## the GitHub stack, which grants the Vercel GitHub app access to each
## project's repository (qezta-vercel-github-app.nix).
##
## divit and site already exist (re-linked from the old qezta-website monorepo
## on 2026-11-19) and are adopted with import blocks. A project without an
## `id` is created by OpenTofu, along with its domains.
##
## Per-project keys:
##   repo              "Qezta/<name>", the linked GitHub repository
##   domains           [string]
##   id                Vercel project id; set = import, unset = create
##   framework         Vercel framework preset (default "sveltekit-1"; null = Other)
##   output_directory  default ".svelte-kit/output"
{
  divit = {
    id = "prj_ic8E9d2QWI3dRQzqFIQiNIV3Cq0S";
    repo = "Qezta/divit";
    domains = ["divit.qezta.com" "www.divit.qezta.com"];
  };
  site = {
    id = "prj_szHMwhdvbqe9p6ZodaKI0iAfm7e4";
    repo = "Qezta/site";
    domains = ["qezta.com" "www.qezta.com"];
  };
  ## Zola static site. Its vercel.json installs a pinned Zola and builds
  ## into public/, so the project only needs the Other preset.
  blog = {
    repo = "Qezta/blog";
    domains = ["blog.divit.qezta.com"];
    framework = null;
    output_directory = "public";
  };
}
