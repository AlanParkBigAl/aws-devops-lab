# Docker image and Trivy scan

The inventory tool (`app/`) is packaged as a container image and scanned in the pipeline.

## Build and run

    docker build -t aws-devops-lab:dev .
    docker run --rm aws-devops-lab:dev --help

No AWS credentials are stored in the image. At run time they come from the environment or an instance role.

## What the Dockerfile does

- Starts from `python:3.12-slim`.
- Creates a non-root user (`appuser`) and switches to it. `whoami` inside the container prints `appuser`; the plain base image prints `root`.
- Installs only `boto3` (`requirements-app.txt`). The full `requirements.txt` is for tests only.

## Trivy results

| | Before | After |
|---|---|---|
| Image size | 668 MB | 252 MB |
| HIGH findings | 53 | 53 |
| CRITICAL findings | 0 | 0 |

- All 53 findings are in Debian 13 base packages (21 packages, 16 distinct CVEs). Most come from util-linux, so one bug is counted once per package.
- Python packages: 0 findings.
- With `--ignore-unfixed`: 0 findings. Debian has not published fixes yet, so there is nothing to upgrade.

## Pipeline gate

Bitbucket Pipelines builds the image and runs Trivy with `--severity HIGH,CRITICAL --ignore-unfixed --exit-code 1`. The step fails only when a fixable HIGH or CRITICAL finding exists. A green run means none exist today. It does not prove the gate can fail.


## What I found and did

Trivy reported 53 HIGH findings. They were in the Debian 13 base image, not in my code, and mostly came from util-linux. With --ignore-unfixed the count was 0, because there was no fix available yet. I cut the image from 668MB to 252MB by installing only boto3 (via requirements-app.txt), which means fewer packages to scan. The container runs as a non-root user, which limits the damage if something is compromised. When Debian publishes a fix, I will rebuild the image and the pipeline will tell me if anything fixable remains.
