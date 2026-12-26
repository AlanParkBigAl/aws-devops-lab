# aws-devops-lab

A small AWS tooling project for practising DevOps skills: CI pipelines, containers, scanning, monitoring and runbooks.

| Piece | What it shows | Status |
|---|---|---|
| [app](app/) | Python tool that inventories EC2/S3 and checks tag compliance (18 tests) | Done |
| [CI pipeline](bitbucket-pipelines.yml) | Bitbucket Pipelines runs tests, builds the image and scans it with Trivy | Done |
| [docker](docker/) | Non-root container image, Trivy triage, pipeline gate | Done |
| [terraform](terraform/) | Log metric filter, CloudWatch alarm and SNS email, with a real incident timeline | Done |
| [runbooks](runbooks/) | CloudWatch alarm response, container scan triage, database dump and restore | Done |

The tool in `app/` was first written for my [FinOps portfolio](https://github.com/AlanParkBigAl/finops-automation-portfolio). This repo is about how it is built, tested, containerised and run.

## Pipeline

![Pipeline with Trivy](docs/bitbucket-pipeline-trivy-green.png)

## Run the tests locally

    cd app && python -m pytest -q
