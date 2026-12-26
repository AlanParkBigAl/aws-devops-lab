# Runbook: respond to the application error alarm

> Status: commands not yet tested against a live stack.

**Alarm:** `aws-devops-lab-app-errors` (CloudWatch, Sydney)
**Fires when:** one or more log lines containing `ERROR` arrive in `/aws-devops-lab/app` within 60 seconds.
**Notifies:** SNS topic `aws-devops-lab-alerts`, which emails the subscribed address.

## 1. Recognise the alert

The email comes from "AWS Notifications". The body gives the alarm name, the state change (`OK -> ALARM`), the reason, the time in UTC and a link to the console.

## 2. Check the logs

    aws logs filter-log-events --log-group-name /aws-devops-lab/app --filter-pattern ERROR --max-items 20

Note which messages appear and when. The same list is in the console under CloudWatch, Log groups.

## 3. Decide

- One isolated line, or a known test: note it and wait. The alarm returns to OK once no new ERROR lines arrive.
- Repeated lines, or a message that matches a real fault (for example a timeout): escalate to the owner of the service and include the log lines and the alarm time.

## 4. Confirm recovery

    aws cloudwatch describe-alarms --alarm-names aws-devops-lab-app-errors --query "MetricAlarms[].StateValue" --output text

Expect `OK`. An OK email is also sent when the alarm recovers.

## Observed timeline (lab test, 26 Dec 2026, UTC)

| Time | Event |
|---|---|
| 04:09:29 | test line `ERROR payment service timeout` sent |
| 04:10:04 | alarm entered ALARM, email sent |
| 04:16:04 | alarm returned to OK |
| 04:16:04 | second test line sent |
| 04:17:04 | ALARM again |
| 04:23:04 | OK again |

Evidence: `docs/cloudwatch-alarm-history.png`, `docs/cloudwatch-log-error-lines.png`, `docs/sns-alarm-email.png`, `docs/sns-ok-email.png`.

## Rollback / cleanup

Remove the lab stack with `terraform destroy` in `terraform/`, then confirm the alarm and log group no longer exist.

## Lessons

The alarm reacted in about 35 seconds after the ERROR line, but took about 6 minutes to return to OK. I don't know exactly why recovery was slower. I think it relates to how CloudWatch treats missing data in the alarm settings (`treat_missing_data`) and the period length, and I would check the alarm's history details and AWS's documentation to confirm. In a real service I would tune this so the alarm is neither noisy nor slow to recover.
