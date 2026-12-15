# Runbook: stages 7 to 13 ("single go", D-031)

Run the steps in order, in Git Bash, from the repository root. Each pull request (PR) must be green and proven before the next one.
**Stop at the first surprise** (a red run, an unexpected plan, an error) and paste the failing step's log to the tutor.

You run every command that changes AWS or GitHub. Never paste a secret, a token or your email address into the chat.

## Before you start

```bash
aws login                                    # as mohit-admin
aws sts get-caller-identity --query Arn      # expect ...:user/mohit-admin, never root
gh auth status                               # expect: logged in to github.com
git switch main && git pull
```

**Cost of everything below** (prices read 2026-12-14, RESEARCH.md section 10). All of it comes from credits ($63.09 on 2026-12-14):

| Part | Cost |
|---|---|
| IAM roles, GitHub settings, Actions (public repository) | free |
| prod site (S3, CloudFront, certificate) at this traffic | about $0 |
| Logs (S3), 4 alarms (8 alarm metrics, 10 are free), SNS email | about $0 |
| **WAF on dev for 1–2 days** (web ACL $5 + 2 rules $2 a month, by the hour) | **about $0.23 a day, ~$0.50 in all** |

## PR 1, stage 7: keyless login, plus the laptop-only settings for stages 8–13

What it holds: the four pipeline roles and their permissions, the write-once rule for releases, the alarm-email parameter, the GitHub environments, the release-tag ruleset and the security settings. These are applied from the laptop only, never by the pipeline (D-028).

```bash
git switch -c stage-7-oidc
git add infra/bootstrap infra/github .github/workflows/oidc-proof.yml \
        RUNBOOK.md PROGRESS.md DECISIONS.md GLOSSARY.md RESEARCH.md TUTOR-NOTES.md DEVOPS-NOTES.md docs/pipeline-map.html
git commit -m "Stage 7: keyless login from GitHub, and the laptop-only settings for stages 8-13"
git push -u origin stage-7-oidc
gh pr create --fill
gh pr checks --watch                          # expect ci-success: pass
gh pr merge --squash --delete-branch
git switch main && git pull
```

Apply both laptop folders from `main` (the `.tfplan` files are gitignored):

```bash
terraform -chdir=infra/bootstrap plan -out=stage7.tfplan    # expect: Plan: 17 to add, 1 to change, 0 to destroy.
terraform -chdir=infra/bootstrap apply stage7.tfplan
terraform -chdir=infra/github plan -out=stage7.tfplan       # expect: Plan: 7 to add, 0 to change, 0 to destroy.
terraform -chdir=infra/github apply stage7.tfplan
```

Set the alarm address once (type it yourself; it never goes into git):

```bash
aws ssm put-parameter --region ap-south-1 --name /frontend-devops/alarm-email --overwrite --value "<your address>"
# expect: {"Version": 2, "Tier": "Standard"}
```

**Proof of stage 7:**

```bash
gh workflow run oidc-proof.yml
gh run watch                                  # the prod job waits: approve it in the browser (Review deployments → prod)
```

Expect all green: `dev` and `prod` print their role and `Key type: ASIA` (temporary keys); `main, no environment (plan)` and `(publish)` print "Refused, as it should be."; `refused (deploy-prod)` and `refused (deploy-dev)` pass.

## PR 2, stage 8: Terraform in the pipeline

What it holds: `.github/workflows/infra.yml`, and one new response header (`Permissions-Policy`) as the change to ship. `waf.tf` comes along switched off.

```bash
git switch -c stage-8-infra-pipeline
git add .github/workflows/infra.yml infra/modules/static-site/cloudfront.tf infra/modules/static-site/waf.tf
git commit -m "Stage 8: Terraform plans on pull requests, applies on merge"
git push -u origin stage-8-infra-pipeline
gh pr create --fill
```

**Read the two plan comments on the PR:**
- `dev`: `Plan: 0 to add, 1 to change, 0 to destroy.` (the headers policy).
- `prod`: everything to create. prod has never been applied; the pipeline creates it now.

```bash
gh pr merge --squash --delete-branch && git switch main && git pull
gh run watch                                  # workflow "Infra": apply dev → plan prod → apply prod waits
```

Read the `plan prod` log, then approve `apply prod` (10–20 minutes: certificate and distribution).

**Proof of stage 8:**

```bash
curl -sI https://dev.163259874.xyz/ | grep -i permissions-policy   # the new header, shipped by the pipeline
curl -sI https://163259874.xyz/ | head -n 1                         # prod exists: 404 until its first deploy (PR 3)
```

You saw dev change by itself, and prod wait for you.

## PR 3, stages 9 and 10: build once, release, deploy

What it holds: `build.yml`, `deploy.yml`, `app-main.yml`, `release.yml` and `scripts/smoke-test.sh`.

```bash
git switch -c stage-9-10-release-deploy
git add .github/workflows/build.yml .github/workflows/deploy.yml .github/workflows/app-main.yml \
        .github/workflows/release.yml scripts/smoke-test.sh
git commit -m "Stages 9 and 10: build once, versioned releases, deploy with a smoke test"
git push -u origin stage-9-10-release-deploy
gh pr create --fill
gh pr checks --watch && gh pr merge --squash --delete-branch && git switch main && git pull
gh run watch                                  # "App main": build → deploy dev → smoke test green
```

**Release 1.0.0 to dev, then prod:**

```bash
gh workflow run release.yml -f version=1.0.0
gh run watch                                  # build → tag → deploy dev → deploy prod waits: check dev, then approve
curl -s https://dev.163259874.xyz/config.json https://dev.163259874.xyz/build-info.json
curl -s https://163259874.xyz/config.json https://163259874.xyz/build-info.json
```

Expect version `1.0.0` on both, with `"environment": "dev"` on dev and `"environment": "prod"` on prod: the same bytes, configured per environment.

**Release 1.0.1** (best after a small app change merged through a PR; releasing the same commit again is allowed too):

```bash
gh workflow run release.yml -f version=1.0.1        # approve prod when asked
aws s3 ls s3://frontend-devops-artifacts-175342148773-ap-south-1-an/releases/   # expect: PRE 1.0.0/ and PRE 1.0.1/
```

**The failure you should see:**

```bash
gh workflow run release.yml -f version=1.0.0        # expect red at "Upload the artifact":
                                                     # "releases/1.0.0 already exists. A version is written once ..."
```

**Rollback** (prod to 1.0.0, then forward again):

```bash
gh workflow run deploy.yml -f environment=prod -f artifact=releases/1.0.0   # approve; prod shows 1.0.0
gh workflow run deploy.yml -f environment=prod -f artifact=releases/1.0.1   # approve; back on 1.0.1
```

## PR 4, stage 11: logs, alarms, firewall

**Cost first:** logs, alarms and email cost about $0. The WAF step costs about $0.23 a day while it is on.
Check the alarm address is set (PR 1); the plan stops with "Set the alarm address first" if it isn't.

```bash
git switch -c stage-11-operate
git add infra/modules/static-site/logging.tf infra/modules/static-site/monitoring.tf infra/modules/static-site/outputs.tf \
        infra/envs/dev/main.tf infra/envs/dev/outputs.tf infra/envs/prod/main.tf infra/envs/prod/outputs.tf \
        .github/workflows/smoke.yml
git commit -m "Stage 11: access logs, error-rate alarms by email, scheduled smoke test"
git push -u origin stage-11-operate
gh pr create --fill                           # plan comments: dev and prod, 13 to add each
gh pr checks --watch && gh pr merge --squash --delete-branch && git switch main && git pull
gh run watch                                  # apply dev → plan prod → approve apply prod
```

Two emails, "AWS Notification - Subscription Confirmation": click **Confirm subscription** in both (dev and prod).

**Proof 1: an alarm fires and emails you** (dev only):

```bash
for i in $(seq 1 60); do curl -s -o /dev/null "https://dev.163259874.xyz/missing-$i.js"; done
aws cloudwatch describe-alarms --region us-east-1 --alarm-name-prefix frontend-devops-dev \
  --query 'MetricAlarms[].[AlarmName,StateValue]' --output table      # repeat after 5–10 minutes
```

Expect `frontend-devops-dev-4xx-rate` in `ALARM` within about 10 minutes, an "ALARM" email, then an "OK" email once the 5-minute window is clean.

**Proof 2: find your own request in the access logs:**

```bash
proof="proof-$RANDOM$RANDOM"; echo "$proof"
curl -s -o /dev/null -A "$proof" "https://dev.163259874.xyz/?$proof"
# wait 5–10 minutes for the log file, then, in a temporary folder (not the repo):
cd "$(mktemp -d)"
B=frontend-devops-logs-dev-175342148773-ap-south-1-an
for key in $(aws s3api list-objects-v2 --bucket "$B" --prefix AWSLogs/ \
               --query 'sort_by(Contents,&LastModified)[-5:].Key' --output text); do
  aws s3 cp "s3://$B/$key" . --quiet
done
for f in *; do gzip -cdf "$f"; done | grep "$proof"            # one JSON line: your IP, path, status 200
cd - > /dev/null
```

**Proof 3: the firewall blocks a burst** (dev only, 1–2 days, about $0.23 a day). In `infra/envs/dev/main.tf`, inside `module "site"`, add one line:

```hcl
  waf_enabled          = true # stage 11 proof; remove after 1-2 days (D-040)
```

```bash
git switch -c stage-11-waf-on && git commit -am "Stage 11: WAF on dev for the proof" && git push -u origin stage-11-waf-on
gh pr create --fill          # dev: 1 to add, 2 to change (web ACL, distribution, bucket policy text); prod: no changes
gh pr checks --watch && gh pr merge --squash --delete-branch && git switch main && git pull
gh run watch                 # apply dev; prod has no changes, so nothing waits for you
for i in $(seq 1 300); do curl -s -o /dev/null -w "%{http_code}\n" https://dev.163259874.xyz/; done | sort | uniq -c
```

Expect mostly `200` and some `403` once you pass 100 requests in a minute (WAF reacts within about 30 seconds; if all are 200, run the loop again). A minute later, `200` again. The 403s also trip the 4xx alarm.
**After one or two days**, remove the line with another PR (`stage-11-waf-off`). The plan shows the web ACL destroyed.

Optional now: `gh workflow run smoke.yml` (it also runs every 6 hours by itself).

## PR 5, stage 13: upkeep and teardown

```bash
git switch -c stage-13-upkeep
git add .github/dependabot.yml .github/workflows/ci.yml .github/workflows/drift.yml .github/workflows/teardown-dev.yml
git commit -m "Stage 13: Dependabot, dependency review, daily drift check, dev teardown"
git push -u origin stage-13-upkeep
gh pr create --fill
gh pr checks --watch          # ci-success now also needs dependency-review
gh pr merge --squash --delete-branch && git switch main && git pull
```

**Dependabot:** within a day, `gh pr list --author app/dependabot` shows a grouped "actions" PR (setup-node v7.1.0 → v7.2.0, kept old on purpose, D-041). Read it, let CI pass, merge it.

**Drift check, green then red then green** (dev only):

```bash
gh workflow run drift.yml && gh run watch                         # both green: "no drift"
aws cloudwatch disable-alarm-actions --region us-east-1 --alarm-names frontend-devops-dev-4xx-rate   # "someone muted an alarm"
gh workflow run drift.yml && gh run watch                         # dev red: actions_enabled = false -> true
gh workflow run infra.yml && gh run watch                         # apply dev puts it back (prod: no changes)
gh workflow run drift.yml && gh run watch                         # green again
```

**Teardown dev, and prove nothing is left:**

```bash
gh workflow run teardown-dev.yml -f confirm=destroy-dev && gh run watch
# expect: "Terraform's state for dev is empty." and "Nothing tagged environment=dev is left ..."
for r in ap-south-1 us-east-1; do
  aws resourcegroupstaggingapi get-resources --region "$r" --tag-filters Key=environment,Values=dev \
    --query 'ResourceTagMappingList[].ResourceARN'
done                                                               # expect [] twice
```

**prod refuses a destroy** (a plan only; nothing changes):

```bash
terraform -chdir=infra/envs/prod init
terraform -chdir=infra/envs/prod plan -destroy -lock=false         # expect: Error: Instance cannot be destroyed (site_protected)
```

**Rebuild dev from the pipeline alone:**

```bash
gh workflow run infra.yml && gh run watch                          # apply dev; prod: no changes
# confirm the new dev SNS email, then:
gh workflow run deploy.yml -f environment=dev -f artifact=releases/1.0.1 && gh run watch
```

## Next session with the tutor

Stage 12: two incident drills on dev (nothing about them is written here). Then the explainer page and your questions.
