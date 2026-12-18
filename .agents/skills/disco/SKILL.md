---
name: disco
description: Deploy and operate web apps on a server running Disco (self-hosted PaaS). Use when asked to deploy an app with Disco, write a disco.json, set env vars, read logs, add a domain, or manage a Disco server with the disco CLI.
---

# Disco

Disco turns an Ubuntu 24.04 server you control into a private PaaS: zero-downtime deploys from git push or from a directory, HTTPS via Caddy, env vars, logs, volumes, cron jobs, a web dashboard and a CLI. App traffic goes straight to the server, Disco's own servers only host the dashboard.

Everything below is the `disco` CLI. For the flags of any command, run `disco <command> --help`. The full reference: https://disco.cloud/docs/cli/reference/

## The loop

1. The repo has a `Dockerfile` and a `disco.json` at its root (see references/disco-json.md).
2. `disco projects:add --name NAME --github USER/REPO` creates the project and deploys it.
3. Every `git push` deploys again (GitHub sends a webhook to the server).
4. `disco deploy:output --project NAME` shows the build and deploy log, `disco logs --project NAME` the app's logs.

## Deploy without GitHub

```bash
disco deploy --project NAME --dir .
```

Sends the directory (minus `.dockerignore`, `.gitignore` and `.git`) to the server and deploys it. The project must exist: `disco projects:add --name NAME` with no `--github`. Good for CI, other forges, or a first try before setting up a GitHub app.

## Which server

If the CLI knows a single server, commands just work. With several, add `--disco SERVER` to every command. `disco discos:list` shows them. `disco meta:info` checks the connection.

## Domains

- `disco projects:add` without `--domain` gives the project `NAME.<server host>` when the server uses a Disco-provided host (something.ondis.co) or its host has a wildcard DNS record. `--no-domain` for workers and other services that do not serve HTTP.
- Your own domain: create a CNAME (or A record) pointing at the server first, then `disco projects:add ... --domain app.example.com`, or later `disco domains:add app.example.com --project NAME`. HTTPS is automatic.
- The server's own host (disco.example.com) can never be a project domain.

## Env vars

Never in disco.json or the repo. `disco env:set --project NAME KEY=VALUE KEY2=VALUE2` (redeploys), `disco env:list --project NAME`, `disco env:remove --project NAME KEY`.

## The other things you will need

```bash
disco projects:list
disco deploy:list --project NAME          # deployments, --json for scripts
disco deploy --project NAME               # redeploy the latest commit
disco logs --project NAME --service web   # live logs, ctrl-c to stop
disco run --project NAME "python manage.py createsuperuser"   # a one-off command in the project's image
disco scale:set --project NAME web=2
disco volumes:export --project NAME --volume data --output data.tar.gz
disco volumes:import --project NAME --volume data --input data.tar.gz
disco projects:remove NAME
disco postgres:create --project NAME      # a Postgres database for the project, DATABASE_URL set for you
```

## Setting up a server (only if there is none yet)

Two ways. The dashboard way: SSH into a fresh Ubuntu 24.04 server, run `curl -fsSL https://disco.cloud/install.sh | sh`, open the printed URL, log in with GitHub, then "Setup CLI Access" in the sidebar gives the `disco invite:accept URL` command to run on the dev machine. The CLI way: install the CLI on the dev machine with `curl https://cli-assets.letsdisco.dev/install.sh | sh`, then `disco init root@disco.example.com`, where `disco.example.com` is an A record for the server (not an IP, not a name you want for a project).

GitHub app, once per server, only for git push deploys: `disco github:apps:add` opens a browser to create a self-hosted GitHub app and pick the repos it may deploy. `disco github:repos:list` shows what is authorized.

## Do not

- Do not put secrets or env vars in disco.json, the Dockerfile or the repo.
- Do not SSH into the server to edit containers, files or Docker: every change goes through the CLI or dashboard, deploys are immutable.
- Do not run `disco init` on a server that already runs Disco.
- Do not guess flags: `disco <command> --help`.

## When something fails

- Build fails: `disco deploy:output --project NAME`, fix locally, push (or `deploy --dir` again).
- App up but no response: is the `web` service listening on the `port` in disco.json, on 0.0.0.0?
- Domain not working: does it resolve to the server (`dig +short app.example.com`)? HTTPS takes up to a minute the first time.
- "No disco.json": the project root needs one, see references/disco-json.md.
- More: https://disco.cloud/docs/ and the Discord https://discord.gg/7J4vb5uUwU

## Examples to copy from

See references/examples.md (Node, Flask, static, Vite, Go, Rust).
