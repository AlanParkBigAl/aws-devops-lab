# Terraform: error alarm with email notification

Creates a small CloudWatch alerting chain in `ap-southeast-2` (Sydney):

    log line containing ERROR -> metric filter -> CloudWatch alarm -> SNS topic -> email

## What it creates (5 resources)

| Resource | Job |
|---|---|
| Log group `/aws-devops-lab/app` | Where application logs arrive (1 day retention) |
| Metric filter | Counts log lines containing `ERROR` |
| SNS topic `aws-devops-lab-alerts` | Notification channel |
| SNS email subscription | Puts an email address on the topic |
| CloudWatch alarm `aws-devops-lab-app-errors` | Goes to ALARM at 1 or more errors in 60 seconds, and sends a message on ALARM and on OK |

Every resource gets the tags `Project`, `Environment` and `ManagedBy` through the provider's `default_tags`.

## Files

- `versions.tf`: Terraform and provider versions, region, default tags.
- `variables.tf`: inputs. `alert_email` has no default, so the address never appears in the repo.
- `main.tf`: the five resources.
- `.terraform.lock.hcl`: pins the provider version, so it is committed.

## Deploy and clean up

    export AWS_PROFILE=<your profile>
    export TF_VAR_alert_email="you@example.com"
    cd terraform
    terraform init
    terraform plan
    terraform apply
    terraform destroy

After `apply`, click the confirmation link in the email from AWS. Without it, the alarm fires but nothing is delivered.

## Cost and safety


- No compute is created. The log group, metric filter and SNS topic cost almost nothing, and one standard alarm is about $0.10 a month.
- Run `terraform destroy` when finished, then confirm the alarm and log group are gone.
- State files are never committed (`.gitignore`).
- The IAM user needs only SNS, CloudWatch Logs and CloudWatch alarm permissions on resources named `aws-devops-lab-*`. I started from broader EC2 and S3 policies and added a narrow inline policy for these actions.

## Result

I triggered the alarm by sending a test log line. Detection took about 35 seconds, and recovery to OK took about 6 minutes. The timeline is in `runbooks/cloudwatch-alarm-response.md`.

## Evidence

Alarm history from the test, with each state change and the SNS action that followed:

![Alarm history](../docs/cloudwatch-alarm-history.png)

The alert email when the alarm entered ALARM:

![Alarm email](../docs/sns-alarm-email.png)

The OK email, sent when the alarm recovered:

![OK email](../docs/sns-ok-email.png)

## What I learned

The metric filter counts ERROR lines, the alarm decides when that count is a problem, and the SNS topic delivers the message to my email. I used `terraform destroy` afterwards so nothing keeps costing money. I found the `finops-deploy` user had no CloudWatch or SNS permissions, so I added a narrow inline policy instead of using a broader one. The thing I would change is the recovery time, which I would check against how CloudWatch treats missing data.
