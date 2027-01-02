# aws-devops-lab

A small AWS tooling project for practising DevOps skills: CI pipelines, containers, scanning, monitoring and runbooks.

| Piece | What it shows | Status |
|---|---|---|
| [app](app/) | Python tool that inventories EC2/S3 and checks tag compliance (18 tests) | Done |
| [CI pipeline](bitbucket-pipelines.yml) | Bitbucket Pipelines runs tests, lints CloudFormation, builds the image and scans it with Trivy | Done |
| [docker](docker/) | Non-root container image, Trivy triage, pipeline gate | Done |
| [terraform](terraform/) | Log metric filter, CloudWatch alarm and SNS email, with a real incident timeline | Done |
| [cloudformation](cloudformation/) | The same alarm as a CloudFormation stack, tested end to end | Done |
| [runbooks](runbooks/) | CloudWatch alarm response, container scan triage, database dump and restore | Done |
| [k8s](k8s) | Local kind cluster: self-healing, rollback and Service troubleshooting (nginx, practice only) | Done |

The Kubernetes practice in k8s/ uses nginx, not the inventory tool.

The tool in `app/` was first written for my [FinOps portfolio](https://github.com/AlanParkBigAl/finops-automation-portfolio). This repo is about how it is built, tested, containerised and run.

## CloudFormation

The same alarm as my Terraform version, rebuilt in [cloudformation/alarm.yaml](cloudformation/alarm.yaml), deployed, tested and torn down.

A metric filter turns `ERROR` log lines into a number, a CloudWatch alarm watches it, and SNS sends an email alert when the threshold is breached.

Test on 29 Dec (AEST): ERROR line counted in the 22:40 minute, ALARM at 22:41, OK at 22:47.

![CloudFormation validate denied](docs/cfn-access-denied.png)
*Problem: `AccessDenied` on ValidateTemplate. Cause: `finops-deploy` had no CloudFormation permissions. Fix: attached a new policy, with stack actions limited to `aws-devops-lab-*`, and re-ran validation.*

![Pipeline with CloudFormation lint](docs/pipeline-cfn-lint.png)
*The pipeline lints the template on each push to `main`.*

## Pipeline

![Pipeline with Trivy](docs/bitbucket-pipeline-trivy-green.png)

## Run the tests locally

    cd app && python -m pytest -q
