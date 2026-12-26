# Runbook: triage a Trivy finding in the container image

**When to use:** the `Build and scan image` step is red in Bitbucket Pipelines, or you need to check the image by hand.
**Gate:** the step fails only on fixable HIGH or CRITICAL findings (`--ignore-unfixed --exit-code 1`).

> Status: scan and count commands tested on 22-24 Dec 2026. The "fix available" path has not been needed yet.

## 1. Find out what failed

Open the failed run, open the `Build and scan image` step, and find the first red line. The Trivy table lists, for each finding: the package, the CVE ID, the severity, the installed version and the fixed version.

## 2. Reproduce it locally

    docker build -t aws-devops-lab:slim .
    sudo trivy image --scanners vuln --severity HIGH,CRITICAL aws-devops-lab:slim

## 3. Sort the findings

Count everything, then count only what has a fix:

    sudo trivy image --scanners vuln --severity HIGH,CRITICAL aws-devops-lab:slim | grep ""Total:"

Count distinct CVEs, because one bug is reported once per package built from the same source:

    sudo trivy image --pkg-types os --severity HIGH --scanners vuln --format json -o trivy-os.json aws-devops-lab:slim
    jq -r '.Results[].Vulnerabilities[].VulnerabilityID' trivy-os.json | sort -u | wc -l

Check where the findings are: OS packages (Debian) or Python packages. In this project the Python packages had 0 findings.

## 4. Decide
cat > runbooks/container-scan-triage.md << 'EOF'
# Runbook: triage a Trivy finding in the container image

**When to use:** the `Build and scan image` step is red in Bitbucket Pipelines, or you need to check the image by hand.
**Gate:** the step fails only on fixable HIGH or CRITICAL findings (`--ignore-unfixed --exit-code 1`).

> Status: scan and count commands tested on 22-24 Dec 2026. The "fix available" path has not been needed yet.

## 1. Find out what failed

Open the failed run, open the `Build and scan image` step, and find the first red line. The Trivy table lists, for each finding: the package, the CVE ID, the severity, the installed version and the fixed version.

## 2. Reproduce it locally

    docker build -t aws-devops-lab:slim .
    sudo trivy image --scanners vuln --severity HIGH,CRITICAL aws-devops-lab:slim

## 3. Sort the findings

Count everything, then count only what has a fix:

    sudo trivy image --scanners vuln --severity HIGH,CRITICAL aws-devops-lab:slim | grep ""Total:"

Count distinct CVEs, because one bug is reported once per package built from the same source:

    sudo trivy image --pkg-types os --severity HIGH --scanners vuln --format json -o trivy-os.json aws-devops-lab:slim
    jq -r '.Results[].Vulnerabilities[].VulnerabilityID' trivy-os.json | sort -u | wc -l


Check where the findings are: OS packages (Debian) or Python packages. In this project the Python packages had 0 findings.

## 4. Decide

| Situation | Action |
|---|---|
| No `Fixed Version` | Nothing to upgrade. Document it, keep the gate, rebuild later. |
| `Fixed Version` exists, in a Python package | Update the pinned version in `requirements-app.txt`, rebuild, rescan. |
| `Fixed Version` exists, in a Debian package | Rebuild on the latest base image, then rescan. |
| CRITICAL or an exposed service | Escalate to the security team and note the CVE ID. |


## 5. Confirm

Rescan and check that the fixable count is 0, then push and wait for a green run.

## Observed (this project)

- First scan: 53 HIGH findings, 0 CRITICAL, all in Debian 13 base packages.
- Distinct CVEs: 16 across 21 packages, mostly util-linux.
- With `--ignore-unfixed`: 0, because Debian had published no fixes.
- Slimming the image to boto3 only cut it from 668MB to 252MB. It did not change the OS findings.

## Rollback

If a rebuilt image fails the tests, revert the Dockerfile or requirements change with `git revert`, and push.

## Lessons

At first Trivy reported 53 findings, which sounded serious. After counting distinct CVEs I found only 16, and most came from util-linux, which is built into several packages, so the same bug was counted many times. When I filtered for fixable findings, the count was 0, because no fixed version  existed yet. So the number to act on is the fixable count, not the headline total.
