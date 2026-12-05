# GitHub Actions Self-Hosted Runner

Scripts for installing and running an ephemeral self-hosted GitHub Actions runner on Linux.

## Requirements

- Linux with Bash
- `curl`, `jq`, and `tar`
- A GitHub token that can manage self-hosted runners for the target repository
  - Fine-grained token: **Administration** repository permission (read and write)
  - Classic token: `repo` scope with admin access to the repository

Supported architectures: `x64` (`x86_64`/`amd64`), `arm64` (`aarch64`/`arm64`), and `arm` (`armv7l`/`armv6l`).

## Setup

1. Clone this repository:

   ```bash
   git clone git@github.com:xavgru12/github-self-hosted-runner.git
   cd github-self-hosted-runner
   ```

2. Create the credentials file and add your token:

   ```bash
   cp credentials.template.txt credentials.txt
   chmod 600 credentials.txt
   ```

   Replace `<token>` in `credentials.txt` with a GitHub token. The file is ignored by Git.

3. Configure the target repository in `define`:

   ```bash
   REPOSITORY_API_URL="https://api.github.com/repos/OWNER/REPO"
   REPOSITORY_GIT_URL="git@github.com:OWNER/REPO.git"
   ```

   `ACTIONS_RUNNER_PATH` defaults to an `actions-runner/` directory next to the scripts. That directory is ignored by Git.

## Install the runner

Run the install script:

```bash
./install-runner.sh
```

The script detects the machine architecture, requests the matching runner package from the repository's runner download endpoint, and extracts it into `ACTIONS_RUNNER_PATH`.

The install is skipped if `actions-runner/run.sh` already exists. Delete the `actions-runner/` directory to force a clean reinstall or upgrade.

## Start the runner

```bash
./start-runner.sh
```

This generates a just-in-time (JIT) configuration for the repository, then starts the runner with it.

JIT runners are ephemeral: the runner picks up a single job, runs it, and exits. Run `./start-runner.sh` again for each additional job.

The runner is registered with the labels defined in `start-runner.sh`:

```
self-hosted, X64, Linux, no-gpu
```

Adjust those labels (and the runner name) in the script if your setup differs, especially when using an ARM machine.

## Trigger a workflow

Dispatch the `ci.yml` workflow for a branch:

```bash
./trigger-job.sh <branch>
```

Or trigger the workflow on the current branch's upstream and start a runner to execute it:

```bash
./execute-job.sh
```

`execute-job.sh` requires the current branch to have an upstream branch configured.

## Scripts

| Script | Purpose |
| --- | --- |
| `install-runner.sh` | Download and extract the runner package for this machine |
| `start-runner.sh` | Create a JIT runner configuration and start the runner |
| `trigger-job.sh <branch>` | Dispatch the `ci.yml` workflow for a branch |
| `execute-job.sh` | Dispatch the workflow for the current upstream branch, then start the runner |
| `define` | Shared configuration: repository URLs, runner path, and token |

## Troubleshooting

- **Failed to get download URL** — Check `REPOSITORY_API_URL` and that the token has access to the repository and its self-hosted runners.
- **Failed to generate JIT config** — Check the token permissions and make sure no runner with the same name already exists. Remove stale offline runners under **Settings → Actions → Runners**.
- **`git rev-parse --abbrev-ref @{u}` fails** — The current branch has no upstream. Set one with `git push -u origin <branch>` or call `./trigger-job.sh <branch>` directly.
- **Workflow dispatch fails** — The target repository must contain `.github/workflows/ci.yml` and the workflow must support `workflow_dispatch`.
