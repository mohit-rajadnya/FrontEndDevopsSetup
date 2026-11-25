# DevOps Practice Course

A production-grade delivery pipeline for a small static site, built by you one stage at a time.

## What you will build

```text
 Developer
    │  pull request
    ▼
 1. Code + PR
    ▼
 2. CI: lint, types, tests, build           (blocks the merge when red)
    ▼
    merge to main ──► build ──► builds/<version>/ ──► deploy to dev (automatic)
    ▼
 3. Tag a release, for example 1.4.0
    ▼
 4. Build once ──► site.zip + build-info.json
    ▼
 5. Artifact bucket: releases/<version>/    (never overwritten)
    ▼
 6. Deploy job: pick version + environment  (prod waits for approval)
    │  write config.json ──► upload ──► invalidate ──► smoke test
    ▼
 8. Private S3 site bucket ◄── 7. CloudFront: HTTPS, cache, headers, WAF ◄── Browser

 9. Terraform + remote state    creates 5, 7, 8 and the IAM roles
10. Operate                     logs, alarms, rollback, drift check, teardown
```

**Where the design comes from.** It combines two common shapes. The first is a static React site on S3 and CloudFront that is built once and deployed many times. The second is a modern GitHub Actions pipeline with tag-based releases, keyless AWS login and approval before production. The app is small on purpose. The infrastructure is not.

## Ground rules

- **Nothing is created by clicking**, except the account safety settings in stage 0. Everything else is Terraform.
- **One region:** `us-east-1`. CloudFront certificates, CloudFront WAF and CloudFront metrics all live there, so using it for everything removes a class of mistakes.
- **Two environments:** `dev` and `prod`, fully separate. Each has its own bucket, distribution, Terraform state and IAM role. Real companies usually put them in separate AWS accounts. One account is enough here; stage 13 covers what a second account would add.
- **Public GitHub repository.** On a free personal account, required checks and approval rules may not be available for private repositories. The tutor checks the current plan limits. A public repo is safe here because nothing secret is ever stored in it.
- **Money.** The site itself should cost very little. Two things cost real money: a domain (stage 6) and WAF (stage 11). Both are optional. The tutor states the current price before you turn either on.
- **Two paces.** Full: you write most of it yourself, about 20 to 28 hours. Fast: the tutor writes one small piece at a time and explains what it wrote and why before the next piece. You read, predict and run. About 14 to 18 hours with six drills. Both figures are estimates. Proofs are the same at both paces. Tell the tutor which one you want.

## How settings are chosen

Ask five questions of every setting: Is it safe? Can I recover? Is it fast? What does it cost? Can I operate it at 3 a.m.?

| Setting | Production choice | Reason |
|---|---|---|
| **S3 site bucket** | | |
| Public access | Blocked. Only CloudFront can read it, through origin access control | Nobody can skip CloudFront, and with it HTTPS, headers and WAF |
| Deletion | `dev`: deletable with its contents. `prod`: protected from destroy | Protect what you cannot rebuild. The site bucket can be rebuilt from an artifact. The artifact and state buckets cannot, so they are always protected |
| Versioning | On. Old versions expire after 30 days | Undo a bad upload or delete. The expiry stops the bill growing |
| Encryption | S3-managed keys, the default | The content is public anyway. Your own KMS key adds cost and key-policy work for no gain here |
| ACLs | Disabled (bucket owner enforced) | One place to reason about access: the bucket policy |
| **CloudFront** | | |
| Origin | The S3 REST endpoint, not the S3 website endpoint | The website endpoint cannot be kept private and only speaks plain HTTP to CloudFront |
| HTTPS | Redirect HTTP to HTTPS. TLS 1.2 minimum | The TLS minimum only takes effect with your own certificate, which is one reason stage 6 exists |
| Caching | Hashed files: one year, immutable. `index.html` and `config.json`: never cached | The long cache makes the site fast and cheap at any traffic. No cache on the entry files makes a release visible at once |
| Cookies, query strings, headers | Not forwarded to S3 | S3 ignores them, and forwarding them splits the cache into many copies |
| Page routes | A CloudFront function rewrites page paths such as `/form` to `/index.html` | The common shortcut, turning every 403 into the home page, also hides real errors |
| Security headers | A response headers policy: HSTS, nosniff, frame options, referrer policy, CSP | Same result as an edge function, with no code to run |
| Compression and HTTP | Gzip and Brotli on. HTTP/2 and HTTP/3 | Free speed |
| Price class | The cheapest: North America and Europe | Change it only when your users are elsewhere |
| Logs | Access logs to a log bucket. Logs expire after 90 days | You cannot debug an incident without them |
| WAF | AWS managed rules plus a rate limit, behind an on/off variable | Blocks common attacks and floods. Costs money every month |
| **Everything else** | | |
| Terraform state | An S3 bucket: versioned, encrypted, private, locked during changes | A lost or corrupt state file is the worst day in infrastructure work |
| Artifact bucket | Versioned. A version is never overwritten. `builds/` expire after 30 days, `releases/` are kept | What you tested is what you ship, and rollback needs old versions |
| AWS login from GitHub | OIDC. One role per environment. Trust limited to this repo and that environment | No long-lived keys to leak or rotate |
| Tags | `project`, `environment`, `managed-by` on everything | Cost tracking and safe teardown |

**Scaling note.** S3 and CloudFront grow with traffic by themselves. There are no servers to size. For a static site, "scalable" means the cache is set up correctly, which is why the cache rows above matter most.

## Stages

### Stage 0. Account safety net
- **Who:** you, in the AWS console.
- **Build:** MFA on the root user and no root access keys. A separate admin sign-in for daily use. A budget with an email alert at a small amount.
- **Why:** an unguarded account is how practice turns into a bill or a breach.
- **Proof:** `aws sts get-caller-identity` shows your admin identity, not root. The budget alert email is confirmed.

### Stage 1. The small app
- **Who:** the tutor writes it. You read it and run it.
- **Build:** Vite, React and TypeScript. Three pages: home, a form with validation, and a status page that shows the version and environment. Page routing happens in the browser. The app loads `/config.json` when it starts. Lint, type check, and 10 to 15 tests, including tests for the form.
- **Why:** you need something real to ship, but the app is not the lesson.
- **Proof:** lint, tests and build pass on your laptop. `dist/` holds only static files.
- **If the language or library changes:** this build produces files, so a bucket can serve it. A server-rendered framework produces a program that must run somewhere, which adds compute (Lambda or containers) to every later stage.

### Stage 2. CI on pull request
- **Who:** you.
- **Build:** a workflow that runs on every pull request: install from the lockfile, lint, type check, test, build. Pin the Node version in one file used by both your laptop and CI. Cache dependencies. Read-only permissions. Cancel older runs of the same pull request. Add a last job, `ci-success`, that passes only when every other job passes.
- **Why:** CI is the cheapest place to catch a mistake. It must be fast, repeatable and identical to what you run locally.
- **Discuss:** cheap checks first. Under five minutes. Pinned action versions. What a pull request from a stranger's fork can and cannot do.
- **Proof:** a pull request with a failing test goes red. Fix it and it goes green.
- **If the language or library changes:** Python swaps the install and test commands and the cache key. Java or Go add a compile step and a bigger cache. A monorepo needs "only test what changed" and test shards.

### Stage 3. Make CI required
- **Who:** you.
- **Build:** a rule on `main`: changes only by pull request, `ci-success` must pass, no direct pushes.
- **Why:** CI that is not required is only advice.
- **Proof:** a direct push to `main` is rejected. A red pull request cannot be merged.

### Stage 4. Terraform basics, run from your laptop
- **Who:** the tutor writes the bootstrap. You run every command.
- **Build:** folders `infra/bootstrap`, `infra/modules/static-site`, `infra/envs/dev` and `infra/envs/prod`. The bootstrap creates the state bucket and the artifact bucket. It starts with local state, then moves its own state into the bucket it created. Pinned Terraform and provider versions, a committed lock file, default tags.
- **Why from the laptop first:** you should see a plan, a state file, drift and a lock with your own eyes before a pipeline hides them. From stage 8 the pipeline runs Terraform and you stop.
- **Proof:** after apply, `terraform plan` shows no changes. Change a tag in the console, and the plan shows the drift. Start two applies, and the lock stops the second.
- **If the tool changes:** CloudFormation keeps the state for you inside AWS and rolls back a failed change by itself. Terraform gives you the state file to protect, and it works beyond AWS. CDK, Pulumi and SST let you write infrastructure in a programming language instead of a config language.

### Stage 5. The site module
- **Who:** the tutor writes it. You explain each block back before running it.
- **Build:** the private site bucket, origin access control, the CloudFront distribution with two cache behaviours, the page-route function and the response headers policy. Every row of "How settings are chosen" is discussed. You write the `dev` and `prod` differences as variables.
- **Why:** this is where most production decisions live.
- **Proof:** `curl -I` on the CloudFront URL shows the security headers. The S3 URL returns Access Denied. Refreshing `/form` works. A second request for an asset shows `x-cache: Hit from cloudfront`.

### Stage 6. Domain, certificate, DNS (optional, costs money)
- **Who:** the tutor writes it. You run it.
- **Build:** a hosted zone, a certificate validated by DNS, and one name for each environment pointing at its distribution. TLS 1.2 minimum.
- **Why:** a real product has its own name, and the TLS minimum only applies with your own certificate.
- **Proof:** the site loads on your domain over HTTPS, and plain HTTP redirects.

### Stage 7. Keyless AWS login from GitHub
- **Who:** the tutor writes it. You run it, then try to break it.
- **Build:** the GitHub OIDC provider in AWS. Three roles: `plan` (read-only), `deploy-dev` and `deploy-prod`. Each role trusts only this repository and one trigger: pull requests for `plan`, the `dev` environment for `deploy-dev`, the `prod` environment for `deploy-prod`. GitHub Environments `dev` and `prod`, where `prod` needs your approval.
- **Why:** stored access keys leak and never expire. A short-lived token tied to one repo and one environment cannot be reused elsewhere.
- **Proof:** a workflow prints its AWS identity with no stored keys. A job that asks for the `prod` role without the `prod` environment is refused.

### Stage 8. Terraform in the pipeline
- **Who:** you, with hints.
- **Build:** on a pull request that touches `infra/`, run `plan` and show the result in the pull request. On merge, apply to `dev`. Apply to `prod` after approval. One apply per environment at a time, never cancelled midway. The `prod` buckets carry `prevent_destroy`.
- **Why:** infrastructure changes deserve the same review and history as code changes. A reviewer should read the plan, not guess from the diff.
- **Proof:** change one header in a pull request and read the plan there. Merge, and `dev` changes. `prod` waits for you.

### Stage 9. Version, build once, store the artifact
- **Who:** you.
- **Build:** a release workflow that takes a version such as `1.4.0`, checks its format, refuses a version that already exists, creates the tag, builds, and uploads `site.zip` and `build-info.json` to `releases/<version>/`. Merges to `main` do the same into `builds/<version>/`, with a version made from the last tag, the commit count and the short commit id.
- **Why:** what you tested is exactly what you ship, and rollback needs yesterday's artifact to still exist.
- **Proof:** two releases give two folders. Releasing the same version twice is refused.
- **If the language or library changes:** a container app stores an image in a registry instead of a zip in a bucket. Many front-end tools bake settings into the bundle at build time, which forces one build per environment unless the app loads its settings when it starts. That is why this app has `config.json`.

### Stage 10. The deploy job
- **Who:** you, with hints.
- **Build:** inputs are version and environment. The steps:
  1. Check the artifact exists, then download it.
  2. Write `config.json` for that environment.
  3. Upload the hashed files first, with a one-year cache.
  4. Upload `index.html` and `config.json` last, with no cache.
  5. Invalidate those two paths.
  6. Run a smoke test: the page loads and reports the expected version and environment.

  Old hashed files stay for a few days. `dev` deploys by itself after every merge. `prod` is started by hand and waits for approval.
- **Why:** the order of the upload decides whether users see a broken page during a release.
- **Proof:** the same version is live on `dev` and `prod`, and each status page shows its own environment.

### Stage 11. Logs, alarms, WAF
- **Who:** the tutor writes the Terraform. You choose the alarm thresholds and test them.
- **Build:** access logs with expiry. Alarms on the 5xx and 4xx error rates that email you. A scheduled smoke test. WAF with AWS managed rules and a rate limit, switched by a variable.
- **Why:** you want to learn about a problem from an alarm, not from a user.
- **Proof:** you make an alarm fire on purpose and get the email. You find your own request in the logs. A burst of requests is blocked on `dev`.

### Stage 12. Incident drills
- **Who:** the tutor breaks something on `dev`. You find it and fix it.
- **How:** see "Incident drills" below.

### Stage 13. Upkeep and teardown
- **Who:** you.
- **Build:** automatic dependency update pull requests. A dependency check in CI. Secret scanning with push protection. A nightly `terraform plan` that alerts on drift. A teardown workflow for `dev`.
- **Why:** most of a pipeline's life is maintenance, not building.
- **Proof:** tearing down `dev` leaves nothing behind (search by tag). Destroying `prod` is refused until you remove the protection on purpose.
- **Discuss:** what a second AWS account for `prod` would add: a hard wall for access, cost and mistakes.

## Incident drills

You are told only the symptom, written like a support ticket. Treat `dev` as production while a drill runs.

1. Investigate with the browser tools, the logs, the AWS CLI and `terraform plan`.
2. Restore service first. Find the full cause second.
3. Write a five-line note: what users saw, how you found it, the cause, the fix, and what will catch it earlier next time.
4. Build that prevention.

Do not open `INCIDENTS.md`. It holds the answers.

## Progress file

The tutor keeps `PROGRESS.md` in this shape:

```markdown
# Progress

Current stage: 0
Pace: full
Last session: <date> — <one line on what was done>

| Stage | Status | Proof seen | Notes |
|---|---|---|---|
| 0 | not started | no | |

## Drills done
(numbers only)

## Things to revisit
```
