# aws-devops-lab

A small AWS tooling project used to practise DevOps skills: CI pipelines, containers, monitoring and runbooks.

## Current status
- `app/`: Python tool that inventories EC2/S3 resources and checks tag compliance (18 tests).
- CI: Bitbucket Pipelines runs the tests on every push.

![Green pipeline](docs/bitbucket-pipeline-green.png)

## Run the tests locally
    cd app && python -m pytest -q

## Related work
Earlier FinOps project: https://github.com/AlanParkBigAl/finops-automation-portfolio
- Docker: `Dockerfile` builds the tool as a non-root user (`appuser`). Trivy scan: in progress.
