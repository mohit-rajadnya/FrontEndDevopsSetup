# Tutor notes

Preparation for the tutor (Claude), written on 2026-11-24, before session 1.

**Learner:** you may read this file. But it names mistakes we want you to meet yourself, because errors you have seen are remembered better. The best time to read a stage's section is after that stage is done.

**Tutor:** read the current stage's section before you teach it. In a "You" stage, do not mention a pitfall from here before the learner has hit it or asked for a hint. Versions and prices are in `RESEARCH.md`. Check them again before you use them.

## Learner context

- Windows 10, Windows PowerShell 5.1, Git Bash, VS Code, winget.
- Missing on 2026-11-24: AWS CLI, Terraform, GitHub CLI. See `SETUP.md`.
- Git: default branch `master`, no name or email set, `core.autocrlf=true`.
- AWS: an existing account on the free plan (learner, 2026-11-25). AWS Organizations and IAM Identity Center are not available on it. **Upgraded to the paid plan on 2026-12-01 (D-007), so both are available now.** Budget: a couple of dollars a month. The learner wants to finish in about a month (`DECISIONS.md` D-002).
- Update 2026-11-25 (session 1): the free plan ends on **2026-11-30**, so "about a month" no longer holds. The learner aims to finish by 2026-11-29, working 5 hours a day at the weekend. The open decision is in `PROGRESS.md`.
- Credits on 2026-11-25: $67.09 estimated remaining. About $39 used in November so far (finalized $53.52, estimated $92.91). The learner earned the Explore AWS credits for a budget (2026-08-20), an EC2 instance (2026-08-21) and an RDS or Aurora database (2026-08-23).
  - The learner says an EC2 instance and Redshift are running (2026-11-25). The credit list says RDS or Aurora. The bill by service will show which.
  - In stage 0, first find the November cost by service.
  - A budget probably exists already. Look at it before creating a new one. If it includes credits, it saw about $0 and never warned. Let the learner discover that.
  - Result, 2026-11-27: the learner found three old budgets at $0.00 and worked out why (credits included). The cost was not EC2 plus Redshift: it was a console-made web stack in eu-north-1 (Auto Scaling group, 2 × t3.micro, ALB, 2 Elastic IPs). The learner deleted it the same day, and a sweep of all 17 regions found nothing left except the free `shiptrack` state bucket and lock table. The learner then chose no new budgets (D-010), so the budget proof of stage 0 was not seen. The three old budgets (credits included, an email at 100% of $1, $5 and $10) are the guard on money that reaches the card.
  - Good example for teaching later: an Auto Scaling group re-creates instances you terminate by hand. The fix is to change the desired state, not reality. This is the same idea as Terraform.
- The learner is in India. Region (D-003): S3 in Mumbai (`ap-south-1`); CloudFront's helpers and the log bucket in us-east-1. See the Region thread below.
- Terraform is new to the learner (2026-11-25). Give basic definitions of Terraform terms as they come up, even at fast pace (D-004).
- ~~The learner plans to teach this project later to someone else. Offer a "teach it back" exercise at the end of each stage.~~ **Replaced 2026-11-28 by the learner:** justify every choice by what production teams actually do, never by "your future student". If common production practice differs from a course rule, say so and name the course rule as a course rule. Later the same day the learner said teach-it-back exercises are fine: keep them as an optional extra at the end of each stage, after the production understanding. Example that triggered this: pinning `create-vite@9.4.0`. Production teams scaffold with `@latest`, because it runs once. Pin what runs on every build or deploy.
- The project folder sits under `InterviewPreparation`. In session 1, ask whether this is interview practice. If yes, offer a short exercise at the end of each stage: explain the stage in 60 seconds, as in an interview. It fits the course goal: explain and rebuild every part without the tutor.

## Session 1 plan

Follow `prompt.md` "How to start". Prepared material for each step:

1. **Before you speak:** run the read-only tool check from `SETUP.md` again. The learner may have installed tools since.
2. **What we build, in a few lines:** a small React site and a production pipeline around it. Stages 0–3: account safety, the app, CI, CI made required. 4–8: Terraform, the site on S3 and CloudFront, an optional domain, keyless GitHub-to-AWS login, Terraform in the pipeline. 9–10: build once, deploy many times. 11–13: logs, alarms and WAF, incident drills, upkeep and teardown.
3. **Questions, one at a time:**
   - Pace: full or fast. Record it in `PROGRESS.md` and `DECISIONS.md`.
   - Accounts: AWS is known: an existing account on the free plan. Ask the learner to read the credit balance and the plan's end date (Billing and Cost Management → Home). The course needs a few weeks. Then ask about GitHub.
   - Tools: show the `SETUP.md` table. The learner runs the installs. Then check the versions together.
   - Domain and WAF: answered on 2026-11-25 (`DECISIONS.md` D-002): WAF for real for a day or two on `dev`; the domain is decided at stage 6. Confirm it.
   - Region: decided on 2026-11-25 (`DECISIONS.md` D-003): S3 in Mumbai. Just confirm it.
   - Interview practice (optional, see above).
4. **Git and GitHub walkthrough.** The learner types every command.
   - Terminal: recommend Git Bash in VS Code, because CI uses bash. Record the choice.
   - `git config --global init.defaultBranch main`. Then name and email. Suggest the GitHub noreply email, because the repo is public.
   - `git init`.
   - Tutor writes `.gitattributes` (`* text=auto eol=lf`). Explain `core.autocrlf=true`, and why LF everywhere keeps the laptop and CI the same.
   - Tutor writes a short `.gitignore` and explains each line. It covers `node_modules/`, `dist/`, `coverage/`, `.terraform/`, `*.tfstate`, `*.tfstate.*`, `*.tfplan` and `.env*`. Say why state and plan files never go into Git: they can hold secrets, and state belongs in the state bucket.
   - Before the first commit, ask which course files go into the public repo. `TUTOR-NOTES.md`, `PROGRESS.md` and `DECISIONS.md` mention the learner's budget, credits and country. `INCIDENTS.md` holds the drill answers. Options: commit them all, as an honest learning log, or list some in `.gitignore`. The learner decides.
   - First commit.
   - `gh auth login`, then `gh repo create <name> --public --source . --push`. Or create it on the web page, then `git remote add` and `git push`. Explain why the repo is public (`COURSE.md` ground rules).
5. **`PROGRESS.md`** already exists. Fill in the pace and the session line.
6. **Start stage 0** (plan below). It may run into session 2. Stop at a clean point and record where.

## Diagram map

`CLAUDE.md` asks you to point at the diagram number for each stage.

| Stage | Box on the diagram |
|---|---|
| 0 | None: the AWS account under everything |
| 1 | 1 Code + PR |
| 2, 3 | 2 CI |
| 4 | 9 Terraform + remote state, and 5 the artifact bucket |
| 5 | 8 site bucket and 7 CloudFront |
| 6 | 7 CloudFront, with its own name and certificate |
| 7 | 9 the IAM roles, used by 6 the deploy job and by CI |
| 8 | 9 Terraform, now run by the pipeline |
| 9 | 3 tag, 4 build once, 5 artifact bucket |
| 10 | 6 deploy job, which writes to 8 (no invalidation of 7: D-036) |
| 11 | 10 Operate, and WAF on 7 |
| 12, 13 | 10 Operate |

## Threads that cross stages

Decide these early. Later stages depend on them.

- **Stage 1 → 5 (CSP).** A strict Content-Security-Policy blocks inline scripts and inline `style` attributes. Write the app with CSS classes and no inline scripts. Then the CSP can be `default-src 'self'` plus only what the app needs.
- **Stage 1 → 9, 10 (version and environment).** The status page shows the version, fixed at build time, and the environment, read from `/config.json` at run time. The stage 10 smoke test uses curl, and curl cannot run JavaScript. So it needs plain files: `/config.json` for the environment, and a deployed `/build-info.json` (or a version field) for the version. Plan the file names in stage 1.
- **Stage 1 → 5 (paths).** Vite puts hashed files in `/assets/`. That is the path pattern for the long-cache behaviour. Page routes (`/`, `/form`, `/status`) have no file extension. That is the rule for the rewrite function.
- **Stage 3 → 7 (GitHub settings as code).** `COURSE.md` says "nothing by clicking" for AWS. It says nothing about GitHub settings. Options:
  - (a) click in the UI, then export the ruleset as JSON into the repo;
  - (b) keep JSON files in the repo and apply them with `gh api`. Repeatable and reviewable, with no stored token;
  - (c) Terraform's GitHub provider. It needs a GitHub token stored somewhere, so avoid it.

  Recommend (b). Use the same approach for the environments in stage 7.

  **Chosen 2026-11-29: (c)** (D-018). The stored-token concern does not apply on the laptop: provider 6.13.0 falls back to `gh auth token`. Stage 7: manage the environments the same way in `infra/github/` (`github_repository_environment` and its deployment branch policy; check the provider docs then).
- **Stage 4 → 8 (lock file platforms).** The provider lock file must hold checksums for Windows and Linux. See `RESEARCH.md` section 3.
- **Stages 5 and 13 (tags).** Some resources cannot carry tags: the CloudFront function, origin access control, and cache and response headers policies. "Tags on everything" means "on everything that supports tags". The stage 13 search by tag will not list them. `terraform destroy` still removes them.
- **Free-plan AWS account (the learner had one; upgraded to paid on 2026-12-01, so these limits no longer apply).** AWS lists AWS Organizations and IAM Identity Center as not supported on it, "unless you Activate advanced AWS features". Cross-Region features are not supported either; we use one region, so there is no impact. Lambda@Edge is not supported; we use CloudFront Functions, which are. This affects stage 0 (the sign-in method) and the stage 13 discussion (a second account).
- **Region: S3 in Mumbai (`DECISIONS.md` D-003, 2026-11-25).** This overrides the one-region rule in `COURSE.md`. The tutor recommended us-east-1; the learner chose Mumbai because it is realistic for Indian companies.
  - Mumbai (`ap-south-1`): the state, artifact and site buckets. The AWS CLI default region and the workflows' `aws-region` are `ap-south-1`.
  - No region: CloudFront with its function, origin access control and policies; IAM; Route 53. CloudFront resources work from the Mumbai provider.
  - us-east-1, through a second provider with `alias = "us_east_1"`: the certificate (stage 6, if built), WAF, the CloudFront alarms and their SNS topic, the log delivery setup, and the log bucket. The log bucket sits there because AWS calls log delivery to another region "cross Region delivery", and the free plan does not support cross-Region features.
  - Introduce the second provider when it is first needed: stage 6 if the domain is built, otherwise stage 11. The site module then declares `configuration_aliases = [aws.us_east_1]`, and each environment passes both providers. Repeat the default tags in both provider blocks.
  - A wrong-region mistake fails quietly: an alarm in Mumbai never gets data, and a CLI command without `--region us-east-1` returns an empty list.
  - CloudTrail shows IAM, CloudFront and Route 53 changes in us-east-1, and S3 changes in Mumbai. The stage 13 tag search runs in both regions.

## Paid parts: real within budget, theory as fallback

`DECISIONS.md` D-002 (2026-11-25) replaced D-001. Since 2026-12-01 the account is on the paid plan (D-007): credits pay first, and what credits never pay (a domain registration, taxes) reaches the card. D-023 (2026-12-07) keeps stages 6 and 11 real at express pace.

- **WAF (stage 11): build it for real.** Say the cost first. Switch it on for one or two days on `dev` only, run the proof, switch it off. About $0.30–0.60, from credits.
- **Domain (stage 6): the cheapest real option** (D-023). The certificate is free; the hosted zone is $0.50 a month from credits (not prorated). The learner picks one:
  - A subdomain of a domain the learner (or a friend) already owns: $0. Terraform creates a hosted zone for the subdomain, and four NS records at the parent's DNS delegate it. Teaches delegation. Best if available.
  - A Route 53 `.click`: $3 for a year on the card (credits never pay registrations), auto-renew off, not refundable. Simplest, all in AWS. The registration creates the zone and hides delegation, so show it with `dig NS` instead.
  - A first-year deal at another registrar: copy the zone's four name servers there. Check the renewal price; auto-renew off.
  - Not a free subdomain service: is-a.dev allows NS records only with a reason, and only after 30 days (RESEARCH section 6).
  - Fallback: plan-only (layer 4 below).

The four layers, for any part we do not build, and as preparation before building one:

1. **Theory.** What it does, why it matters, the five questions, and what changes when it is missing.
2. **Console tour.** The learner opens the page and looks. Nothing is created before the final button (Create, Request, Submit). Say "stop before that button" every time. The learner may take screenshots. Keep them out of the public repo, or crop out the account ID and email.
   - Stage 6: Route 53 → Registered domains → Register domains: search a name, see the price, stop before checkout. Route 53 → Hosted zones. Certificate Manager in us-east-1 → Request: see DNS validation, then cancel. The CloudFront distribution → Edit settings: alternate domain names, custom SSL certificate, security policy. Then cancel.
   - Stage 11: WAF & Shield → Web ACLs → Create web ACL, with resource type "Amazon CloudFront distributions": the AWS managed rule groups and their capacity, the rate-based rule form, the association step. Cancel at the review step. Warn: an "enable security protections" button on a CloudFront page creates a web ACL.
3. **Real data from AWS, free and read-only** (after stage 0 sets up the CLI):
   - `aws route53domains list-prices --tld com --region us-east-1`
   - `aws route53domains check-domain-availability --domain-name <name>.click --region us-east-1`
   - `aws wafv2 list-available-managed-rule-groups --scope CLOUDFRONT --region us-east-1`
   - `aws wafv2 describe-managed-rule-group --vendor-name AWS --name AWSManagedRulesCommonRuleSet --scope CLOUDFRONT --region us-east-1`
   - The AWS Pricing Calculator (https://calculator.aws) needs no sign-in.
4. **Plan before apply.** Write the Terraform behind a switch that is off by default (`waf_enabled`, `domain_name`). On the laptop, run `terraform plan -var waf_enabled=true` (or with the domain) and read the plan together. For a part we do not build, stop there: `plan` creates nothing and costs nothing. To build it for real, turn the switch on in a pull request like any other change (from stage 8 a merge applies `dev`), and turn it off again with a second pull request.

Record it honestly. For a part done as theory: status "theory only" and proof "no (theory only)" in `PROGRESS.md`. Without a domain, HTTPS and the HTTP-to-HTTPS redirect still work on the `*.cloudfront.net` address, but the TLS 1.2 minimum needs an own certificate, so it stays theory.

## Stage notes

### Standing rule from D-007 (2026-11-26)
- The account is moving to the paid plan. Before any step that could cause a charge credits don't pay for, say so first: taxes, a domain registration, anything after the credits run out (2027-06-01).
- After task 0.4, check read-only, in every enabled region, that nothing is left from earlier work: EC2 instances, EBS volumes and snapshots, AMIs, Elastic IPs, Redshift clusters, Redshift Serverless workgroups and namespaces, and their snapshots, RDS and Aurora instances, clusters and snapshots, and NAT gateways.
- Task 0.5 has two budgets: real usage with credits excluded ($3), and "what reaches the card" with credits included and a $0.01 alert.

### Stage 0. Account safety net (learner, in the console)
- **Decision: the daily admin sign-in.**
  - IAM user with a console password, MFA, `AdministratorAccess` and `SignInLocalDevelopmentAccess`. On the laptop: `aws login`. Works on the free plan. Simple. No keys.
  - IAM Identity Center is the multi-account standard, but it is not available on the learner's free plan. Explain it as theory.
  - So: the IAM user with `aws login`.
- Pitfall: an IAM user cannot see Billing or Budgets until the root user turns on "IAM user and role access to Billing information" on the Account page.
- Budget: the learner picks the amount. Their limit is a couple of dollars a month (D-002), so suggest about $3. Suggest alerts at 50%, 80% and 100% of actual spend, and at 100% of forecast. Untick credits, and explain why (`RESEARCH.md` section 7). Budget data updates a few times a day, so alerts are not instant.
- Root user: MFA on, no access keys (IAM → Security credentials shows none). Then stop using root.
- Set the CLI profile's default region to `ap-south-1` (D-003).
- GitHub safety (suggest; not in `COURSE.md`): 2FA and the private email setting. This repo will control production deploys.
- Proof: `aws sts get-caller-identity` shows `...:user/<name>`, or an SSO role, and never `:root`. Agree with the learner what "the budget alert email is confirmed" means: the address is right, and AWS's email arrives.
- Check questions: Why not use root every day? What does a thief get from a laptop with access keys, compared with one that uses `aws login`? Why untick credits in the budget?

### Stage 1. The small app (tutor writes, in 4–5 parts)
- **Decision: Node version.** Recommend 26 (Active LTS, supported to April 2029), managed with fnm. Then the pin file from stage 2 drives the laptop too. The laptop's 24.19.0 works, but it is behind on fixes and leaves support sooner.
- **Decision: lint and TypeScript.** Today's Vite template uses oxlint and TypeScript 7. typescript-eslint cannot run on TypeScript 7 yet.
  - Recommend the template's choice (oxlint + TS 7): fast, current, no workaround.
  - Alternative: ESLint 10 + typescript-eslint + TypeScript 6.0.3. More common in older codebases.
  - A good interview point either way.
- **Decision: exact versions** in `package.json` (`save-exact=true` in `.npmrc`), or ranges plus the lock file. `CLAUDE.md` asks for exact pins.
- **Chosen 2026-11-27:** Node 24 (D-011), ESLint 10 + TypeScript 6.0.3 via `create-vite@9.4.0 --eslint` (D-012), exact versions (D-013), app in `app/` (D-014). Fix the template's `@types/node` 26 to 24.19.4. Make the versions exact before the first `npm install`, so the lock file is right from the start.
- **2026-11-28:** the learner asked whether a DevOps engineer needs to know app internals. The answer given: no for the React code, yes for the app's contract with the pipeline (build commands, what the build produces, where config comes from, how URLs work, how to see the running version), plus the three-request chain (`index.html` → hashed JS and CSS → `/config.json`). For Parts 3–5: go light on React, and spend the words on config loading and on tests as CI gates. **Tightened later the same day:** the learner said the walkthrough of the Part 4 source files wasted their time. From now on, for app work: no app file names or code explanations. Give only the DevOps takeaway (2–4 lines), the proof commands and the commit. The learner is short on time.
- Router: React Router 8 in declarative mode (`BrowserRouter` from `react-router`).
- Tests: Vitest 5, jsdom 31, Testing Library and jest-dom 8. 10 to 15 tests, most of them on the form.
- Parts:
  1. scaffold (`npm create vite`, explain each generated file);
  2. pages and routing;
  3. the form with validation;
  4. config loading (`public/config.json` for local runs, with a loading state and an error state);
  5. tests and scripts.
- Keep the cross-stage threads above in mind.
- Windows: the npm lock file is made on Windows. Vite 8 (Rolldown) and oxlint ship native binaries as optional dependencies. If `npm ci` on Linux CI later says a platform binary is missing, it is an npm lock file problem. Let it show in stage 2, then discuss.
- Proof: `npm run lint`, `npm test` and `npm run build` pass. Then list `dist/`: only HTML, JS, CSS, images and JSON.
- Language note example: Next.js with server rendering needs a running server (Lambda or containers) in every later stage.

### Stage 2. CI on pull request (learner writes)
- Facts: `RESEARCH.md` section 2, for the SHAs and the runner image.
- Pitfalls to let the tool show: a missing lock file breaks `npm ci`; a `ci-success` job that is skipped instead of failing; a Node version that differs from the laptop.
- Discuss: a `pull_request` from a fork gets a read-only token and no secrets (GitHub docs, checked 2026-11-29). Whether it can request an OIDC token is **not stated** in GitHub's docs (see `RESEARCH.md` section 8), so don't teach "no OIDC token" as a documented fact. `pull_request_target` runs with secrets, so never check out fork code there. checkout v7 now refuses to.
- Hints, only if asked: `node-version-file`, `cache: npm`, `permissions: contents: read`, a `concurrency` group per pull request with `cancel-in-progress: true`, and `ci-success` with `if: always()` that checks the results of its `needs`.

### Stage 3. Make CI required (learner)
- Plan limits: `RESEARCH.md` section 8. Check them again before starting.
- The ruleset on the default branch: require a pull request with **0 approvals** (you cannot approve your own pull request), require `ci-success`, block force pushes, restrict deletions, and leave the bypass list empty.
- Add `ci-success` after it has run at least once, so it appears in the list of checks.
- Pitfall: a required check that never reports blocks every merge. A path filter can cause this. `ci-success` must always run.
- Proof: `git push origin main` is rejected. A red pull request cannot be merged.
- **Session 4 (2026-11-29):** limits re-checked (RESEARCH section 8). The learner chose Terraform's GitHub provider (D-018), so Terraform starts here. Define `init`, `plan`, `apply`, state and import as they come (D-004); stage 4 then builds on them (backend, state migration, also for `infra/github`).
  - Pieces: 1 versions + provider; 2 the repository (import block, merge settings, `archive_on_destroy`, `prevent_destroy`; read the plan after import until only the intended changes remain; merge-method decision); 3 the ruleset (`required_approvals` variable, default 0; `integration_id = 15368`; strict); 4 Actions (`sha_pinning_required`) plus the fork-approval `gh api` command (provider gap).
  - Piece 2 is split: **2a** adopts the repo with a no-op import (written 2026-11-29; the tutor's read-only plan showed `1 to import, 0 to add, 1 to change, 0 to destroy`, and the only `+` lines were the state-only `archive_on_destroy` and `ignore_vulnerability_alerts_during_read`); **2b** changes the merge settings (the merge-method decision). Adopt first, change second: that's how production import PRs are reviewed.
  - Provider defaults (v6.13.0 source): `has_issues`, `has_projects` and `has_wiki` have no default, so leaving them out plans `true -> null` and the update sends `false`. The `allow_*` and `*_commit_title`/`*_message` defaults match GitHub's. The update is one full PATCH built from the config. `merge_commit_*` is sent only when `allow_merge_commit` is true, and `squash_*` only when `allow_squash_merge` is true.
  - 2b written 2026-11-29: squash only, `PR_TITLE` + `PR_BODY`, `delete_branch_on_merge`. `allow_update_branch` left out on purpose: GitHub shows the "Update branch" button anyway when the base branch requires up-to-date branches (strict, piece 3). Say so in piece 3.
  - Piece 3 is split: **3a** (written 2026-11-29) is the ruleset without the check: `variables.tf` and `ruleset.tf` with `protect-main`, `~DEFAULT_BRANCH`, `exclude = []` (the provider requires it), no `bypass_actors`, `deletion`, `non_fast_forward` and `pull_request` with `var.required_approvals`. **3b** (written 2026-11-29) adds `required_status_checks`: `ci-success` from app 15368 (checked against main's check runs), strict. The learner chose to keep Terraform (option A) after saying it felt hard. Keep the pace steady, not slow.
  - Piece 4 (written 2026-11-29): `actions.tf`. `sha_pinning_required` also covers reusable workflows. From now on every new action (stage 7 `configure-aws-credentials`, stage 8 `setup-terraform`) must be pinned to a full SHA, or its job fails at setup. The fork-approval command lives in a comment; `plan` can't see drift on it. The variable has no validation: GitHub's maximum for rulesets wasn't confirmed (docs suggest 10, classic protection allows 6). `allowed_merge_methods` is left computed, because the repo setting already enforces squash. Don't set `require_last_push_approval`: with a solo learner it may demand an approval from someone else.
  - The learner first ran `init`/`lock` from `app/`, which left an empty `app/.terraform.lock.hcl` (only the header). They delete it.
  - Flow: pull request with the code → merge → `plan` and `apply` from `main` → proof pull request.
  - Keep the path-filter pitfall for a "what happens if" question. Don't state it first.
  - **Closed on 2026-11-30.** Applied from `main` with a saved plan (1 imported, 2 added, 1 changed; ruleset id 28411294); fork approval set and read back. Proof on PR #3: a direct push got GH013 (`pull_request` + `required_status_checks`); the red PR was BLOCKED, and `gh pr merge --admin` was refused (the rule-suites log has both `fail` rows). Fixed with `git revert`, squash-merged as `c888dc1` "Stage 3: proof run and notes (#3)" (one parent, PR body as message); GitHub deleted the branch. The learner deleted the local branch before pulling, so `-d` probably only warned (stale `origin/stage-3-proof`). Bypass prediction right ("it would let me push"); `pull_request` mode and the bypass log added. Drift check skipped: stage 4's proof covers drift. Connection question (stage 7: `prod`'s branch rule trusts whatever is on `main`): "not sure"; explained with a guard who checks only the badge, and the chain ruleset → environment → OIDC role. Revisit it in stage 7, when the environment and roles are built.

### Stage 4. Terraform basics (tutor writes the bootstrap; learner runs it)
- Versions: Terraform 1.17.2 and the AWS provider (check again). Pin both. Commit the lock file with Windows and Linux checksums.
- Backend: `use_lockfile = true`. No DynamoDB. The provider, the backend and both buckets use `ap-south-1` (D-003).
- Bootstrap: start with local state, apply, add the backend block, run `terraform init -migrate-state`. Show the state file before and after.
- Buckets: state and artifact buckets with versioning, default encryption, Block Public Access, ACLs disabled, a bucket policy that refuses plain HTTP, and `prevent_destroy`. Artifact lifecycle: `builds/` expire after 30 days, `releases/` are kept. Bucket names must be unique across all of AWS.
- `default_tags` in the provider: `project`, `environment`, `managed-by`.
- Proofs: the plan shows no changes. Change a tag in the console and see the drift. Run two applies in two terminals: the second fails with "Error acquiring the state lock".
- **Session 6 (2026-12-01):** versions and `aws login` support re-checked (RESEARCH section 3). D-021: account regional namespace, so the names are `frontend-devops-tfstate-<id>-ap-south-1-an` and `frontend-devops-artifacts-<id>-ap-south-1-an` (50 and 52 characters), with `bucket_namespace = "account-regional"`. The account ID is in `locals.tf` and later in every backend block. D-022: tags, `environment = "shared"` for the bootstrap.
  - Parts: 1 `versions.tf` + `locals.tf` + `providers.tf` (`allowed_account_ids`, `default_tags`), then `init` + `providers lock` for Windows and Linux; 2 the buckets with `for_each` over a map of the two names (bucket + `prevent_destroy`; versioning, SSE-S3, public access block, `BucketOwnerEnforced`; a TLS-only policy from `aws_iam_policy_document`; lifecycle: `builds/` 30 days, noncurrent versions, delete markers, incomplete multipart uploads; outputs); 3 PR → merge → saved plan and apply from `main`, then plan shows "No changes" and read the local state; 4 `backend.tf` with `use_lockfile`, `init -migrate-state`, and the same for `infra/github` (delete its stale `github.tfplan` from 2026-11-30); 5 drift (a console tag edit) and the lock (an `apply` left waiting at the prompt, then a `plan` in a second terminal); 6 `envs/dev`, `envs/prod` and `modules/static-site` skeleton (may move to the start of stage 5).
  - **Root session found:** `~/.aws/config` had `login_session = arn:aws:iam::<id>:root`, from the upgrade on 2026-12-01; it had expired. `allowed_account_ids` would NOT stop root, because it checks the account, not the identity. That is the part 1 prediction question. Before every plan, `aws sts get-caller-identity` must show `:user/mohit-admin`.
  - SSE-C: since April 2026 S3 blocks it on new buckets. Decide in part 2 whether to set `blocked_encryption_types = ["SSE-C"]` explicitly (makes the default visible in code and drift-checked).
  - Provider 6.x `region` argument on every resource: for stages 6 and 11 this can replace the `us_east_1` aliased provider. Present both then.
  - Part 1 done 2026-12-02 (identity fixed to `mohit-admin`; lock file with 2 `h1:` lines). Prediction right ("allowed: same account, different user"). The part 1 commit didn't land at first: the learner ran `git add` with folder-relative paths; given again with paths from the repo root.
  - Part 2 pieces: 2a `buckets.tf` (names map + `aws_s3_bucket` with `for_each`, `bucket_namespace`, `prevent_destroy`; tutor's plan: 2 to add, `aws login` works); 2b versioning + SSE; 2c public access block + ownership; 2d TLS-only policy (`aws_iam_policy_document`); 2e lifecycle + outputs. 2a's prediction question: change `project` → names force replacement → `prevent_destroy` fails the plan.
  - 2a prediction (2026-12-02): "state won't match, or new buckets? not sure". Explained with code/state/plan; contrasted with a tag-only change (`~`). **Show it for real after part 3's apply:** change `project`, run `plan`, read "Instance cannot be destroyed", revert.
  - 2b written (versioning + SSE-S3 + `blocked_encryption_types = ["SSE-C"]`, which is optional+computed in the schema, so it is written out to make drift visible). Tutor's plan: 6 to add. 2b question: delete the versioning block → the provider suspends versioning (it can't go back to unversioned); old versions stay and keep costing.
  - 2b prediction: "can't be stopped; it'll pause or fail". Right about the pause; it doesn't fail. Missed: old versions stay, and after suspension a new write keeps no history.
  - 2c written (public access block with all four flags + `BucketOwnerEnforced`). Tutor's plan: 10 to add. The provider retries `OperationAborted` only for ownership controls (checked in the v6.74.0 source); the public access block and the policy don't, so 2d's policy gets `depends_on` the public access block. If an apply still stops with `OperationAborted`, run it again. 2c question: a teammate deletes the four flags because "AWS turns them on anyway" → the provider sends `false` for all four.
  - 2c prediction right. Learner's question: "public ACLs vs the ACLs we turn off?" Answered: ownership turns the whole ACL system off; the two ACL flags only stop *public* ACLs. Kept as a second layer and because scanners expect all four. ACLs still appear with CloudFront legacy logs (stage 11 uses v2).
  - 2d written: `data "aws_iam_policy_document" "https_only"` (Deny `s3:*` for `*` when `aws:SecureTransport` is false) + `aws_s3_bucket_policy` with `depends_on` the public access block. Tutor's plan: 12 to add, 2 data reads during apply. **Stage 9 adds the artifact statements to this same document** (one policy per bucket; a second `aws_s3_bucket_policy` would overwrite the first). 2d question: `values = ["true"]` → every HTTPS request denied, Terraform included. Fix: only the bucket owner account's root can always delete the policy (DeleteBucketPolicy API doc; with Organizations, a centralized root task).
  - 2d prediction weak (2026-12-03): "a new plan is needed; after it, it would accept HTTP". Right about plan → apply; wrong model of Deny + condition. Explained with the 3-step evaluation (Deny → Allow → default refuse) and asked a quick check: with `["false"]`, what keeps a stranger out? (No Allow for them, plus Block Public Access; not the Deny.) **Watch IAM policy logic in stage 7's trust policies:** re-use the 3 steps there.
  - 2e written: `lifecycle.tf` (two explicit resources: one rule list per bucket, and this resource replaces the whole list; tfstate: noncurrent 90 days but keep the 10 newest, expired delete markers, multipart 7 days; artifacts: `builds/` 30 days + noncurrent 7, cleanup rule; `depends_on` versioning) and `outputs.tf` (two names). Tutor's plan: 14 to add. Part 2 code complete; next: commit, PR, merge, apply from `main` (part 3).
  - Part 3 (2026-12-03): PR #4 squash-merged as `eb052e6`; applied from `main` with a saved plan (14 added; each lifecycle config took about 1 minute); proof 1 passed ("No changes"). The tutor read the real settings with `aws s3api` (all as coded). A `terraform state list` by the tutor was refused because the learner's plan held the local state file: a natural lock demo, mentioned as a teaser.
  - Learner's question: `state show` of the bucket says `versioning { enabled = false }`. Cause: the bucket resource's deprecated inline copy, recorded when the bucket was created, before `aws_s3_bucket_versioning` ran; a normal plan refreshes but doesn't save, and shows only changes that matter to the config. The tutor's `plan -refresh-only` showed `enabled false -> true`, plus the policy and lifecycle rules, as "changed outside of Terraform", on both buckets. The learner runs `apply -refresh-only` (state only). Good bridge to part 5's drift proof.
  - Part 3 closed: refresh-only applied (local serial 18), `prevent_destroy` error seen, `locals.tf` restored. Leftovers in `infra/bootstrap`: `terraform.tfstate.backup` (the local backend's previous copy) and the used `bootstrap.tfplan`.
  - Part 4 written (2026-12-03): `infra/bootstrap/backend.tf` and `infra/github/backend.tf` (S3, keys `bootstrap/` and `github/terraform.tfstate`, `encrypt`, `use_lockfile`, `allowed_account_ids`; the S3 backend has it, checked in the 1.17 docs). Flow: branch `stage-4-remote-state` → PR → merge → `init -migrate-state` from `main`. Before init, any command says "Backend initialization required … Initial configuration of the requested backend "s3"" (seen by the tutor), so nobody can use the old local state by mistake. Terraform 1.17 source (`meta_backend.go`): "We always delete the local state": after the copy it writes an empty state to the local file. The `.backup` keeps the last local copy: delete it, the stale plan files and the emptied file after `plan` says "No changes". Migrate bootstrap first, then let the learner do `infra/github` alone (same steps). Part 4 question: both folders with the same `key`? (Terraform warns that a non-empty state already exists there and asks before overwriting; "yes" would make the bootstrap forget its buckets.)
  - **2026-12-04, laptop switch.** Part 4 was explained (fields, commands, and the same-`key` question, still unanswered). The learner stopped before running anything, to move to another laptop. At their request the tutor committed and pushed branch `stage-4-remote-state` (both `backend.tf` files and the notes; not merged). At that point the state lived only on the old laptop, in the gitignored `infra/bootstrap/terraform.tfstate` (30 KB, serial 18, plus a `.backup`) and `infra/github/terraform.tfstate` (7 KB). The tutor's `aws s3 ls` failed (session expired), and the 30 KB file shows the migration had not run. Advice given: finish part 4 on the old laptop first (PR → merge → `aws login` → migrate both folders); if there's no time, copy the two files over privately. Resume steps: PROGRESS, "Next session". **Teaching use:** the switch is the live reason for remote state. A fresh laptop's `init` + `plan` → "No changes" is a stronger proof than the planned one. Tie it to stage 8: a CI runner is a fresh laptop on every run.
  - Lock files: `h1:` lines only for windows_amd64 and linux_amd64, plus `zh:` lines for every platform (15 per provider). If the new laptop is a Mac, expect `init` to verify the download against `zh:`, add a `darwin_*` `h1:` line, and say the lock file changed. Commit that in a PR, or run `terraform providers lock` for all three platforms.
  - **Stage 4 closed 2026-12-07 (express from part 4).** The first migration attempt didn't run `init` successfully (the `aws login` session had expired; the learner ran `plan` and pasted "Backend initialization required"). The second worked. The bootstrap line's `rm` didn't run (its plan must have exited non-zero once); the tutor's read-only plan (`-lock=false`) gave exit 0, then the learner deleted the leftovers. Drift and lock proofs were done before that; the tag was put back by hand, and the tutor gave the production way (re-apply). Language note given (CloudFormation).

### Stage 5. The site module (tutor writes; learner explains each block)
- Content for the proof: the bucket stays empty until stage 10. Upload the stage 1 `dist/` to the `dev` bucket by hand (`aws s3 sync`), and say that stage 10 replaces this step.
- Bucket policy for origin access control: allow `cloudfront.amazonaws.com`, with `AWS:SourceArn` set to this distribution. Without `s3:ListBucket`, a missing file returns 403, not 404. Discuss which is easier to operate at 3 a.m.
- Rewrite function: `cloudfront-js-2.0`, on viewer request. Rewrite paths with no file extension to `/index.html`.
- Response headers policy: HSTS, nosniff, frame options, referrer policy and CSP (see the CSP thread).
- Price class: `COURSE.md` says to change it only when the users are elsewhere. The main user, the learner, is in India. Price Class 100 has no Indian edge locations; Price Class 200 has them. Inside the free 1 TB a month, the bill is the same. Discuss it with the five questions and record the choice.
- The site buckets are in Mumbai (D-003). The origin uses the bucket's regional domain name. The S3 URL for the 403 proof is `https://<bucket>.s3.ap-south-1.amazonaws.com/index.html`.
- `prevent_destroy` cannot take a variable in older Terraform (check again, `RESEARCH.md` section 9). If that is still true, protect `prod` another way, for example two resource blocks switched by `count`. Explain the trade-off.
- Proof commands on Windows: `curl.exe -I https://<id>.cloudfront.net/`. The S3 URL gives 403. Refresh `/form`. Request one asset twice and look for `x-cache: Hit from cloudfront`.
- **2026-12-07 (express).** `prevent_destroy` still refuses a variable in Terraform 1.17.2 ("Variables not allowed", tested on the laptop). The module has two copies of the bucket resource, switched by `count` on `protect_from_destroy` (default true; `dev` sets false): `site` (`force_destroy`) and `site_protected` (`prevent_destroy`), joined with `one(concat(...))`. Removing `prod`'s protection on purpose (stage 13) means editing that literal in a PR. `prod` is first applied by the pipeline in stage 8 (production: `prod` changes only through the pipeline); part 3 only plans it.
- **Stage 5 closed 2026-12-07.** PR #6. `dev` applied from `main` by the learner: https://d27t6l401aponk.cloudfront.net, distribution `E5GR88M0NIYIQ`. Seen on this laptop:
  - Git Bash's curl speaks HTTP/1.1, so header names are capitalised.
  - The first two HEAD requests for the asset were both `Miss`; later requests were `Hit` with `Age`, from several servers (`Via`) in `BOM78`.
  - `.js` was served as `text/javascript`: no Windows registry content-type problem here.
  - The learner's first commit block probably ran from a subfolder. Start every git block with `cd "$(git rev-parse --show-toplevel)"`.

### Stage 6. Domain (optional, costs money)
- Follow `DECISIONS.md` D-002 and "Paid parts" above: a cheap domain from another registrar, with DNS in Route 53, or theory. Say the cost first.
- With another registrar: Terraform creates the hosted zone, and the learner copies its four name servers into the registrar. The change can take hours to spread. `nslookup -type=NS <domain>` shows the current state.
- Say the cost first (`RESEARCH.md` section 6), and that a registration is not refundable.
- Free-plan accounts: credits cannot pay for a domain, so registering probably needs the paid plan. Check.
- Registering a domain in Route 53 creates a hosted zone by itself. Import that zone into Terraform. Do not create a second zone: its name servers would not match.
- Certificate in us-east-1, DNS validation, a TLS 1.2 minimum security policy (check the current recommended name), `sni-only`.
- **2026-12-08 (express).** Domain chosen: `163259874.xyz` at Namecheap (numeric `.xyz`, $0.85 a year, renewal the same). Bought 2026-12-08. RDAP: registered 17:51 UTC, expires 2027-12-08, name servers `dns1/dns2.registrar-servers.com`. A few minutes later the `.xyz` DNS still answered "does not exist" (normal publishing delay). So Terraform creates the hosted zone; no import is needed. The learner copies the 4 name servers into Namecheap (Custom DNS).
  - The learner may reuse the domain for a friend's project. Keep the zone in its own long-lived root, not in `envs/dev`, so destroying `dev` never deletes it.
  - A friend's AWS account gets a delegated subdomain (NS records in our zone).
  - HSTS `includeSubDomains` on the apex makes every subdomain HTTPS-only. Decide where `prod` lives (apex or `www`) with that in mind.
- **2026-12-09 (express), part 1.** `infra/dns`: one `aws_route53_zone` with `prevent_destroy`, state key `dns/terraform.tfstate`, `environment = shared`; lock file copied from `envs/dev` (identical after `init`). The tutor ran `fmt -check` and `init -backend=false` + `validate`: both clean. Two PRs (D-026). Read-only checks the same day: `y.nic.xyz` delegates to Namecheap with TTL 3600; `1.1.1.1` gives Namecheap's SOA (`hostmaster.registrar-servers.com`). These are the "before" answers for the proof.
  - Plan for part 2: the certificate inside the site module, one per environment (a `dev` teardown can't break `prod`, and a later second account can't share an ACM certificate anyway). Use the provider 6.x per-resource `region = "us-east-1"` on `aws_acm_certificate` and `aws_acm_certificate_validation` instead of an aliased provider (no `configuration_aliases`, tags still come from the one provider). Verify at tag v6.74.0 first. The zone is found with `data "aws_route53_zone"` by name. Pass `aws_acm_certificate_validation...certificate_arn` to the distribution, so it waits until the certificate is issued. `sni-only` (a dedicated IP, `vip`, costs $600 a month). Records: A and AAAA alias (IPv6 is on), `evaluate_target_health = false`.
  - Keep the validation CNAME forever: ACM renews DNS-validated certificates by itself only while that record exists. Put it in the part 2 notes.
- **2026-12-09, part 1 applied.** PR #7 squash-merged as `5636587`; zone `Z00989841HX4WTX3U95Z` (ns-74.awsdns-09.com, ns-890.awsdns-47.net, ns-1342.awsdns-39.org, ns-1751.awsdns-26.co.uk), one zone of that name, three tags. The learner first opened Namecheap's **Advanced DNS** tab ("Personal DNS Server → Register Nameserver" is for glue records, the wrong place); Custom DNS is on the **Domain** tab. Namecheap's defaults there: a parking CNAME on `www`, a URL redirect on `@`, and a locked SPF TXT for email forwarding; all stop after the switch. RDAP had the new name servers by 06:21 UTC, but all four `.xyz` registry servers still served Namecheap's at 06:35 UTC: the registry's DNS publishing lags its database. Route 53 answered for the zone when asked directly.
- **2026-12-09, part 2 written** (express): `domain.tf` in the module (zone data source by name, certificate with `region = "us-east-1"`, validation record, validation wait, A and AAAA aliases), `aliases` and `viewer_certificate` in `cloudfront.tf`, `zone_name`/`domain_name` variables, env `locals` and outputs (`site_url` = the domain, new `cloudfront_url`). D-027. `fmt` and `validate` clean. Tutor's read-only plans: `dev` 5 to add, 2 to change; `prod` 16 to add, on the apex.
  - The second change in `dev` is the bucket policy: `aws_iam_policy_document.site` reads the distribution, which has pending changes, so the read waits for the apply. Harmless (same text); the plan after the apply says "No changes". A good plan-reading lesson; not worth rewriting stage 5's policy as `jsonencode`.
  - Apply gate: apply `dev` only after `1.1.1.1` shows the `awsdns` SOA. Otherwise ACM may get Namecheap's NXDOMAIN for the validation name and cache it (Namecheap's SOA TTL is 3601 s), and the 75-minute validation wait could run out.
  - After the apply: `plan -destroy` on `dev` should list 16 to destroy (11 + 5), with no error. Proofs: `https://dev.163259874.xyz` 200 with the headers; `http://` gives 301 to `https://`; TLS 1.1 refused. ~~Test TLS 1.1 with Windows' own curl~~ Corrected 2026-12-12: on this laptop both curls use Schannel, and their TLS 1.1 error (`SEC_E_UNSUPPORTED_FUNCTION`) doesn't say who refused. Use Git's `openssl s_client` instead (RESEARCH section 9).
  - Stages 7 and 8: the pipeline's roles now also need ACM (us-east-1) and Route 53 rights: the plan role reads both; the deploy roles change records and certificates.
- **2026-12-12, part 2 applied.** PR #8 squash-merged as `a1ef6d1`. The learner applied `dev` from `main`: `5 added, 1 changed` (the bucket policy's update became a no-op during the apply; RESEARCH section 3). The tutor's AWS session had expired, so only public checks so far, all passing: `y.nic.xyz` lists the 4 `awsdns` names and `1.1.1.1` gives `awsdns-hostmaster.amazon.com` (part 1's proof); `dev.163259874.xyz` has A and AAAA records (CloudFront addresses); HTTPS 200 with the five headers (POP `BOM78`); HTTP 301 to `https://dev.163259874.xyz/`; `openssl -tls1_2` connects with `CN=dev.163259874.xyz`, `Verification: OK`; `-tls1_1` gets alert 70 (`protocol version`).
  - The proof for the learner uses `openssl s_client`. The "wrong reason" lesson: without `-cipher 'DEFAULT@SECLEVEL=0'`, OpenSSL 3 fails by itself with `no protocols available`, before CloudFront is even asked. A negative test must fail for the reason it claims.
  - Done after the learner's `aws login` (2026-12-12): `terraform plan` "No changes", `plan -destroy` 16 with no error, the certificate's status, renewal eligibility and three tags (us-east-1). Then DEVOPS-NOTES part 2 and close stage 6.
- **2026-12-12, stage 6 closed.** The learner's proofs matched exactly, including alert 70. The tutor's checks after `aws login`: identity `mohit-admin`. The certificate is `ISSUED`, validation `SUCCESS`, renewal `ELIGIBLE`, in use by `E5GR88M0NIYIQ`, with the three tags (`environment = dev`). It was created 2026-12-10 22:32 IST, so the apply ran that day, and it expires 2027-06-26 (198 days). The distribution is `Deployed` with alias `dev.163259874.xyz`, `sni-only`, `TLSv1.2_2021`. Zone records: NS, SOA, A, AAAA and one validation CNAME. `dev` plan "No changes"; `plan -destroy` 16, exit 0; `infra/dns` "No changes". ACM renews 198-day certificates from 45 days before expiry, only while the CNAME resolves publicly and the certificate is in use (RESEARCH section 3). No language note (COURSE.md has none for stage 6); no stage question (express).

### Stage 7. Keyless AWS login (tutor writes; learner runs it, then tries to break it)
- Check the GitHub limits again first (`RESEARCH.md` section 8).
- **Immutable subject claims.** The repository is newer than 15 July 2026. Before writing trust policies, run the two `gh api` checks in `RESEARCH.md` section 8. Write the exact subjects with `StringEquals`.
- Create the OIDC provider and the three roles from the laptop, at bootstrap level, never from the pipeline. A role that can edit its own permissions is a privilege escalation.
- The `plan` role is read-only, but `use_lockfile` writes a `.tflock` object even during `plan`. Either let it write that one key, or run pull request plans with `-lock=false`. Decide together and explain.
- Environments `dev` and `prod`. On `prod`: the learner as required reviewer, "prevent self-review" off, **admin bypass off**, and deployments only from `main` and release tags.
- In the workflow: `permissions` with `id-token: write` and `contents: read`. `configure-aws-credentials` with `allowed-account-ids` as an extra guard, and `aws-region: ap-south-1` (D-003).
- The repo is public, so workflow logs and YAML are public too. AWS says account IDs are not secret, but decide together: role ARNs in the YAML or in repository variables, and whether to mask the account ID in logs.
- Proof: a workflow prints its AWS identity with no stored keys. A job that asks for the `prod` role without `environment: prod` fails with "Not authorized to perform sts:AssumeRoleWithWebIdentity".
- **Fork pull requests and the `plan` role (from the stage 2 question, 2026-11-29).** GitHub's docs don't say whether a fork's `pull_request` run can get an OIDC token. If it could, its subject would most likely name this repo plus `pull_request`, which is exactly what the `plan` role trusts. Don't rely on the undocumented behaviour alone:
  - Stage 3 sets "Require approval for all external contributors" (today's default only covers first-time contributors).
  - Optional proof here: fork the repo into a free organization the learner owns, open a pull request from it, and check whether the `plan` job gets AWS credentials. `github/actions-oidc-debugger` shows the claims.
  - Keep the `plan` role read-only, and remember that the state it can read may hold sensitive values.
- **2026-12-12 (express), session 10: stage 7 started.** Pre-checks (RESEARCH section 8, stage 7 block):
  - `use_immutable_subject: true`, prefix `repo:mohit-rajadnya@72739396/FrontEndDevopsSetup@1472735240`.
  - The AWS session was valid (`mohit-admin`).
  - GitHub 2FA: still unchecked. `gh api user` returns `null` for it (no `user` scope). The learner must confirm it before the apply.
  - **The account already has the GitHub OIDC provider** (2026-08-26, no tags). So `infra/bootstrap` reads it with a data source and a postcondition (D-028), and never creates it.
  - **The provider is also used by `github-actions-shiptrack`**: `StringLike` `repo:Manas-Rajadnya@195550427/shiptrack@1321421485:*`, another GitHub account's repository, any branch or pull request, with `AmazonEC2ReadOnlyAccess`. Last used 2026-08-26.
    - Told the learner as a finding; deleting the role is their call.
    - Warn every time: never delete the provider while cleaning up shiptrack, because our roles use it.
    - It is a good live example of the `:*` anti-pattern.
  - Facts checked: GitHub limits (Free, public repo: environments, reviewers and admin-bypass setting all available); configure-aws-credentials is now **v6.3.2** (`dc15517b…`).
  - **"Protected branches only" counts classic branch protection only, not rulesets.** With no classic rule, all branches can deploy. Use an explicit `main` rule (part 2).
- **Parts** (express, one PR for the stage; the stage 6 closing notes on `main` go into it):
  1. **AWS half: written 2026-12-12.** `infra/bootstrap/pipeline_roles.tf` holds the provider data source, three roles, and trust with exact `sub` (`StringEquals`), plus `ref = refs/heads/main` for the deploy roles. `pipeline_permissions.tf` holds the permissions (D-028), `-lock=false` for `plan` (D-029), and the two `*_exclusive` resources. `outputs.tf` gets `pipeline_role_arns`.
     - `fmt` and `validate` clean. The tutor's read-only plan (`-lock=false`): **12 to add, 0 to change, 0 to destroy**.
     - Access Analyzer: no findings on the 3 permission policies. On the trust policies, an informational `CONFIRM_AUDIENCE_CLAIM_TYPE`, plus `SPECIFIC_GITHUB_REPO_AND_BRANCH_RECOMMENDED` on `plan` only: pull requests have no fixed branch; read-only role. That warning is why the deploy roles got `ref`.
     - IAM policy simulator: 24 cases, all as designed. Examples: dev → prod distribution `explicitDeny`; dev → apex record `implicitDeny`; prod → apex NS `implicitDeny`; plan → lock write `implicitDeny`; dev → `iam:AttachRolePolicy` `implicitDeny`.
     - A Windows lesson: the CLI splits a `file://` value for a list parameter (`--policy-input-list`) at commas. Wrap the policy in a JSON list.
  2. **GitHub half: written 2026-12-12** (`infra/github/environments.tf`, D-030). `dev` and `prod` via `for_each`. Both deploy only from `main` (custom rule, not "protected branches"). `prod` has the learner as reviewer (`data "github_user"` by name gives 72739396); `prevent_self_review = false`; `can_admins_bypass = false` (provider default `true`).
     - Provider 6.13.0 docs live under `docs/resources/` and `docs/data-sources/` (not `website/docs/`).
     - The repository had no environments before.
     - `fmt` and `validate` clean. The tutor's read-only plan: **4 to add, 0 to change, 0 to destroy**.
  3. **Proof workflow: written 2026-12-12** (`.github/workflows/oidc-proof.yml`).
     - `dev` and `prod` use configure-aws-credentials v6.3.2 and print `get-caller-identity` and the key prefix (ASIA = temporary).
     - The `refused` matrix (`deploy-prod`, `deploy-dev`, `plan`) has no environment and does the two calls by hand: it gets the token with curl (masked), prints the claims `{sub, aud, ref, environment}`, then calls `aws sts assume-role-with-web-identity` and passes only if stderr says "Not authorized to perform sts:AssumeRoleWithWebIdentity".
     - The `prod` job uses the same ARN and succeeds, so the refusal is proved to come from the trust policy, not from a wrong ARN (the stage 6 "right reason" lesson).
     - `defaults.run.shell: bash` for `pipefail` (the "Things to revisit" item).
     - Runner image `ubuntu-26.04` (20261129) has AWS CLI 2.42.5, jq 1.8.1 and curl. No actionlint on the laptop.
     - Order after the merge: apply `infra/bootstrap`, then `infra/github`, then run the workflow. A job that names a missing environment makes GitHub create it with no rules. The `ref` check in AWS would still refuse a non-`main` run.
     - The original plan for part 3, kept for reference: `workflow_dispatch` only. Jobs:
     - `dev`: `environment: dev`, prints the identity.
     - `prod`: waits for approval, then prints the identity.
     - `prod` role without the environment: expected refusal, asserted by a later step.
     - `plan` role outside a pull request: expected refusal, asserted.
     - Settings: `permissions: id-token: write, contents: read`; v6.3.2 pinned by SHA; `allowed-account-ids`; `aws-region: ap-south-1`; role ARNs in the YAML (the ID is public, D-021); no account-ID masking. The `plan` role's positive path is proved by stage 8's first pull request plan.
     - Then: PR → merge → `aws login` → apply `infra/bootstrap` (12 added) → apply `infra/github` → `gh workflow run` → approve `prod`.
     - A refused login shows the real subject in CloudTrail (`AssumeRoleWithWebIdentity`, us-east-1? check the region it logs to).
- **Follow-ups for later stages** (all handled 2026-12-14 in PR 1 of the runbook, D-032):
  - Stage 8: the `plan` role reads only `envs/dev` and `envs/prod` state, so pull request plans cover only those two folders. `infra/bootstrap`, `infra/github` and `infra/dns` stay laptop-only.
  - Stages 9 and 10: the artifact bucket statements go into `pipeline_permissions.tf`. Done: a new `publish` role writes; the deploy roles read (`prod`: `releases/` only).
  - Stage 13: the nightly drift `plan` runs on `schedule` (subject `ref:refs/heads/main`). Done: `plan` trusts that subject too.
- **2026-12-14, session 11 ("single go", D-031): stage 7's PR grew.** PR 1 now also carries every laptop-applied change the later stages need: `publish` role, artifact/log/alarm/WAF/SSM permissions, the write-once bucket rule, the SSM parameter, the tag ruleset, Dependabot alerts and security updates, `security_and_analysis`. `oidc-proof.yml`: `refused` is now `deploy-prod` and `deploy-dev` only (plan trusts main now); new `main-roles` matrix proves `plan` can't write state and `publish` can't upload to `releases/` without `If-None-Match`. The tutor's read-only plans: bootstrap **17 to add, 1 to change**; github **7 to add**. 20 simulations as designed (RESEARCH section 10).
  - IAM Policy Autopilot (the aws-iam skill's preferred way to derive a Terraform role's actions from a plan JSON) needs uv or Python. Neither is on this laptop, and the learner runs installs, so the Service Authorization Reference was used. Offer it later as an optional tightening.

### Stage 8. Terraform in the pipeline (learner, with hints)
- Pitfalls to let the tool show: the plan comment fails without `pull-requests: write`; a lock file without Linux checksums; the `plan` role and the state lock.
- Hints, only if asked: a `concurrency` group per environment with `cancel-in-progress: false`; `-input=false`; `-detailed-exitcode`. A saved plan file can contain sensitive values, so keep its artifact retention short.
- **Written by the tutor 2026-12-14 (single go):** `infra.yml` (D-033), plus `cloudfront.tf` (Permissions-Policy header = the proof change; `web_acl_id = local.web_acl_arn`) and a dormant `waf.tf` in the same PR because both touch `cloudfront.tf`.
  - Expect on the PR: dev **0 to add, 1 to change** (the headers policy). prod: everything to create, because prod has never been applied (the first prod apply makes the bucket, distribution, certificate and DNS: 10 to 20 minutes after approval). Until the first prod deploy (PR 3), `https://163259874.xyz/` answers 404 with the security headers.
  - Known noise: when the distribution itself changes (WAF on), the site bucket policy shows "update in-place": its data source is read during apply. The JSON comes out the same.
  - Watch for: the plan comment step (needs `pull-requests: write`, set); a Dependabot PR that touches `infra.yml` skips the plan job (no OIDC for Dependabot).

### Stage 9. Version, build once (learner)
- Pitfalls to let the tool show: `git describe` fails on a shallow checkout, because it needs history and tags; `git describe` fails before the first tag exists, so the version needs a fallback; creating a tag needs `contents: write`.
- Discuss: no dependency cache in the release workflow (cache poisoning), or a restore-only cache. Extra protection for "never overwritten": `RESEARCH.md` section 9.
- **Written by the tutor 2026-12-14 (single go, D-034, D-035):** `build.yml` (reusable: version, test, build, stamp `build-info.json`, drop `config.json`, zip, upload with SHA-256; releases with `--if-none-match '*'`), `app-main.yml` (merge → build → dev), `release.yml` (build → tag via API → dev → prod with approval). `fetch-depth: 0` and the no-tag fallback are in. The version input reaches bash only through `env`.
  - Proof path: two releases (1.0.0, 1.0.1) → two folders; the same version again → red at "Upload the artifact" with the 412 message; moving the tag → GH013.
  - Watch for: the first `app-main` run deploys `builds/<sha>` to dev with version `0.0.0-g<sha>` (no tag yet). If the tag step fails after the upload, the fix is a hand-made tag, not a re-run.

### Stage 10. The deploy job (learner, with hints)
- Upload order: hashed files first, with a one-year immutable cache. Then `index.html` and `config.json`, with no cache. No `--delete`, so open browser tabs keep working. Agree how old hashed files are cleaned up.
- From Git Bash, invalidation paths need `MSYS_NO_PATHCONV=1`.
- Smoke test: curl reads `/config.json` and the version file (see the cross-stage thread). A real browser test with Playwright is optional.
- **Written by the tutor 2026-12-14 (single go, D-036, D-037):** `deploy.yml` (reusable + manual = rollback; inputs checked; prod takes `releases/` only; download with checksum; writes `config.json`; uploads assets → others with `--delete` excluding assets → `config.json` → `index.html`; no invalidation; smoke test; rollback hint on failure) and `scripts/smoke-test.sh` (four 200s, six headers, env, version; run with `bash` so the executable bit doesn't matter).

### Stage 11. Logs, alarms, WAF (tutor writes the Terraform; learner sets the thresholds)
- Region (D-003): everything in this stage that belongs to CloudFront goes through the `us_east_1` provider: the alarms, the SNS topic and subscription, the log delivery, the log bucket and WAF.
- Logs: standard logging v2 to S3. No ACLs and no delivery charge. Create the log delivery resources in us-east-1. Logs expire after 90 days.
- Alarms: `4xxErrorRate` and `5xxErrorRate` in the `AWS/CloudFront` namespace, with dimensions `DistributionId` and `Region=Global`, in us-east-1. The SNS email subscription stays "pending" until the learner clicks the link in the email.
- To make the 4xx alarm fire: request files that do not exist, such as `/missing.js`. Paths with no extension are rewritten to the home page, so they will not do it.
- Scheduled smoke test: a GitHub Actions `schedule`, free on a public repo. In a public repo, scheduled workflows are switched off after 60 days without activity. CloudWatch Synthetics costs money; skip it.
- WAF: scope `CLOUDFRONT`, in us-east-1, behind a variable that is off by default. D-002: build it for real. Say the cost first. Turn it on for the `dev` proof only, with a pull request, then off again with a second one. Keep the burst test small and on `dev` only.
- Discussion: CloudFront flat-rate plans (`RESEARCH.md` section 7).
- **Written by the tutor 2026-12-14 (single go, D-038 to D-040):** `logging.tf` (log bucket per env in ap-south-1, 30 days, not 90: logs hold IPs; delivery source/destination/delivery in us-east-1 via the provider's `region` argument), `monitoring.tf` (SNS topic + email subscription, two metric-math alarms with a 20-request guard), `waf.tf` (dormant; rate limit 100/60 s + AWS common rules), env `main.tf` reads `/frontend-devops/alarm-email` from SSM, `smoke.yml` every 6 hours.
  - Expect on the PR: dev and prod **13 to add** each (6 log bucket, 3 delivery, 2 SNS, 2 alarms).
  - Proofs: 60 requests to `/missing-N.js` on dev → ALARM email in 5 to 10 minutes, then OK; a curl with a unique user agent found in the log files; WAF PR (dev only; prod plan "no changes" so no approval) → 300-request burst shows 403s (which also trip the 4xx alarm).
  - Risks not proven yet: an IAM action the log delivery needs that isn't listed (watch `apply dev` for AccessDenied on `logs:` or `s3:`); AWS adding its own statement to the log bucket policy (the next plan would show it).

### Stage 12. Incident drills
- Open `INCIDENTS.md` only now. Nothing about it is written here.
- If the domain or WAF are not built, or are switched off by then, pick drills that need neither.
- The learner investigates in two regions (D-003): S3 in Mumbai; alarms, logs and CloudFront changes in us-east-1.

### Stage 13. Upkeep and teardown (learner)
- Dependabot for `npm`, `github-actions` and `terraform`. Dependency review, free on public repos. Secret scanning with push protection (check the defaults again).
- Nightly drift check: `terraform plan -detailed-exitcode`. Exit code 2 means drift.
- Teardown proof: `aws resourcegroupstaggingapi get-resources --tag-filters Key=environment,Values=dev` returns nothing, run once with `--region ap-south-1` and once with `--region us-east-1` (D-003). Remember the resources that cannot carry tags.
  - Resource Explorer is on in this account (RESEARCH section 7, 2026-12-14). Its four indexes are `LOCAL`, with no aggregator, and the views in us-east-1 and ap-south-1 are not set as the default. So `aws resource-explorer-2 search --view-arn <view> --query-string "tag:environment=dev"` covers one region at a time. It's a second view only: its index updates with a delay, so the tagging API stays the proof.
  - At the very end (account close or the course's last day): mention the Resource Explorer indexes. They aren't course resources and carry no course tags, and they cost about 1–2 cents a month through Payment Cryptography calls.
- Discuss a second account for `prod`: it needs AWS Organizations, which the learner's free plan does not support. The learner upgraded on 2026-12-01, so it is possible now. Default: theory; do it for real only if the learner asks.
- **Written by the tutor 2026-12-14 (single go, D-041):** `.github/dependabot.yml` (actions + npm; Terraform left out, RESEARCH section 10), `ci.yml` dependency review (in `ci-success`, skipped allowed only off pull requests), `drift.yml` (daily, plan role), `teardown-dev.yml` (confirm input, `terraform-dev` group, empty-state check, tag search with retries). Security settings went into PR 1 (`infra/github/security.tf`, `repository.tf`).
  - Deliberate drift for the proof: `aws cloudwatch disable-alarm-actions --region us-east-1 --alarm-names frontend-devops-dev-4xx-rate` (dev only), then `drift.yml` red, then `infra.yml` (Run workflow) fixes it.
  - After teardown: `infra.yml` rebuilds dev (prod "no changes", no approval), a new SNS confirmation email arrives, then `deploy.yml` with the latest release.
