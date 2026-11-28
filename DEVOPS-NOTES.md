# DevOps notes

The production lessons from this course, by stage and by part. Every lesson has the same four lines:

- **Rule:** what production teams do.
- **Why:** the reason, in the five questions: **safe**, **recoverable**, **fast**, **cost**, **operable** (can someone run it at 3 a.m.?).
- **Seen here:** where it happened in this project.
- **Interview:** a one-line answer.

Terms are explained in [GLOSSARY.md](GLOSSARY.md). Choices and their trade-offs are in [DECISIONS.md](DECISIONS.md). The tutor adds the lessons at the end of each part.

## Index

| # | Stage | Part | Lesson | Five questions |
|---|---|---|---|---|
| 1 | Setup | Repository | The repository decides, not each laptop | safe, operable |
| 2 | 0 | Tasks 0.2–0.3: root and daily user | Root is for emergencies only | safe |
| 3 | 0 | Task 0.4: `aws login` | No long-lived keys | safe, recoverable |
| 4 | 0 | Task 0.4: `aws login` | Authentication first, then authorization | operable |
| 5 | 0 | Task 0.5: budgets | Watch real usage, not the bill after credits | cost |
| 6 | 0 | Clean-up | Inventory every region before deleting | cost, safe |
| 7 | 0 | Clean-up | Every public IPv4 address costs money | cost |
| 8 | 0 | Clean-up | Change the desired state, not reality | operable |
| 9 | 1 | Part 1: scaffold | Pin what runs on every build | safe, recoverable |
| 10 | 1 | Part 1: scaffold | The build output decides the infrastructure | cost, operable |
| 11 | 1 | Part 1: scaffold | Build once, deploy many | safe, recoverable, fast |
| 12 | 1 | Part 1: scaffold | Cache by fingerprint | fast, cost |
| 13 | 1 | Part 2: pages and routing | Browser routes need an edge rewrite, for page paths only | operable |
| 14 | 1 | Part 2: pages and routing | Same scripts on the laptop and in CI; exit codes decide | fast, operable |
| 15 | 1 | Part 2: pages and routing | Know the app's contract, not its internals | operable |

---

## Setup

### 1. The repository decides, not each laptop
- **Rule:** anything that must be the same for everyone lives in the repository: `.gitattributes` (line endings), `.gitignore` (secrets, Terraform state, build output) and `.npmrc` (how versions are saved). Commits use GitHub's noreply email, not a personal one.
- **Why:** safe: secrets and state are never committed by accident. Operable: CI runs on Linux. A Windows checkout with CRLF line endings makes files look changed and gives different hashes.
- **Seen here:** `* text=auto eol=lf` in `.gitattributes`. `git ls-files --eol` showed LF everywhere. GitHub refuses pushes that would expose a private email (error GH007).
- **Interview:** "Repository-level config (gitattributes, gitignore, npmrc), so every laptop and CI behave the same."

**Commands:** `git ls-files --eol` (line endings in the index and on disk) · `git check-ignore -v <path>` (which ignore rule matches)

---

## Stage 0: Account safety net

### Tasks 0.2–0.3: Root user and daily user

#### 2. Root is for emergencies only
- **Rule:** root has MFA and no access keys, and nobody uses it for daily work. People use named identities with only the permissions they need, ideally through SSO (IAM Identity Center). Every human sign-in has MFA (CIS AWS Foundations Benchmark).
- **Why:** safe: root can do anything, including closing the account, and no IAM policy can limit it.
- **Seen here:** root has MFA and no keys. The daily IAM admin user has no MFA. That is a recorded exception, and it would not pass a real security review (D-008).
- **Interview:** "Root is locked away with MFA and no keys. People sign in through SSO with least privilege."

### Task 0.4: `aws login`

#### 3. No long-lived keys
- **Rule:** people and pipelines get short-lived credentials. On a laptop: `aws login` or SSO (refreshed for up to 12 hours). In CI: OIDC role assumption (stage 7). Never an access key in a repository or a CI secret.
- **Why:** safe: a leaked key works for anyone, from anywhere, until someone notices and deletes it. Recoverable: short-lived credentials expire by themselves, so there is nothing to rotate.
- **Seen here:** no `~/.aws/credentials` file on the laptop.
- **Interview:** "No static keys: SSO for people, OIDC for CI."

#### 4. Authentication first, then authorization
- **Rule:** debug access in two steps. First: who am I (authentication)? Then: which policy allows or denies this (authorization)?
- **Why:** operable: "not signed in" and "access denied" need different fixes.
- **Seen here:** `aws sts get-caller-identity` needs no permissions, so it tests only the sign-in. After `aws logout` it failed with "Please reauthenticate".
- **Interview:** "First get-caller-identity to confirm who I am, then find the policy that denies."

**Commands:** `aws login` · `aws logout` · `aws sts get-caller-identity`

### Task 0.5: Budgets

#### 5. Watch real usage, not the bill after credits
- **Rule:** a budget that includes credits sees about $0 while credits pay. To watch real usage, exclude credits. Add a separate guard for money that reaches the card. Budget data updates a few times a day, so alerts are not instant.
- **Why:** cost: the old budgets showed $0.00 while credits paid $39 in one month. An empty setting means AWS's default, and for credits the default is "include".
- **Seen here:** found with `aws budgets describe-budgets`. D-009, D-010.
- **Interview:** "Budgets per account with credits excluded, plus cost anomaly detection."

**Commands:** `aws budgets describe-budgets --account-id "$(aws sts get-caller-identity --query Account --output text)"`

### Clean-up

#### 6. Inventory every region before deleting
- **Rule:** before you delete anything, list what exists with read-only commands, in every enabled region. Look for what costs money while idle: instances, load balancers, public IPs, NAT gateways, databases and snapshots. Tags make this easy.
- **Why:** cost and safe: memory is often wrong. The cost was a forgotten web stack in Stockholm, not Redshift. One of 17 regions held everything.
- **Seen here:** a read-only sweep script, then deletion on 2026-11-27, then a second sweep.
- **Interview:** "Tag everything, inventory across regions (Resource Explorer or describe calls), then delete."

#### 7. Every public IPv4 address costs money
- **Rule:** AWS charges for each public IPv4 address by the hour, attached or not (since February 2024). Release Elastic IPs you don't use.
- **Why:** cost: two Elastic IPs and the load balancer's addresses were part of the $1.60 a day.
- **Interview:** "Public IPv4 is billed hourly, so we release unused Elastic IPs and avoid public addresses where we can."

#### 8. Change the desired state, not reality
- **Rule:** when a controller keeps a desired state, change that state. An Auto Scaling group that wants 2 instances replaces any instance you terminate. Terraform works the same way.
- **Why:** operable: manual fixes get undone, or leave drift.
- **Seen here:** deleting `Web-ASG` with `--force-delete` removed its instances too.
- **Interview:** "Declarative systems reconcile: I change the spec, and the controller converges."

**Commands:** `aws ec2 describe-regions --query 'Regions[].RegionName' --output text` · `aws autoscaling delete-auto-scaling-group --auto-scaling-group-name <name> --force-delete`

---

## Stage 1: The small app

### Part 1: Scaffold

#### 9. Pin what runs on every build
- **Rule:** exact dependency versions plus a committed lock file, and CI installs with `npm ci`. Also pin the runtime (Node), CI actions and Terraform providers. A one-time tool such as `npm create vite@latest` needs no pin. Type definitions match the runtime (`@types/node` 24 for Node 24).
- **Why:** safe and recoverable: an unpinned piece can change a release when nobody changed the code.
- **Seen here:** `app/.npmrc` with `save-exact=true`. D-011, D-013.
- **Interview:** "Reproducible builds: lock file and npm ci, a pinned runtime, actions pinned by commit SHA."

#### 10. The build output decides the infrastructure
- **Rule:** if the build makes static files, a bucket and a CDN are enough. If it makes a server (server-side rendering, for example Next.js), every later stage needs compute: an image or a Lambda package, scaling, health checks and server alarms.
- **Why:** cost and operable: compute costs money even with zero visitors, and there is more to run at 3 a.m.
- **Seen here:** Vite builds four static files into `dist/`. Swapping Vite for webpack or Rspack would change only the build step.
- **Interview:** "First question for a front-end pipeline: does it output files or a server?"

#### 11. Build once, deploy many
- **Rule:** build each version once, test it on dev, then promote the same artifact to prod. Settings arrive at deploy time: a `config.json` for a static site, environment variables for a server. Never put a secret in `config.json`: anyone can read it.
- **Why:** safe: prod runs exactly what was tested. Recoverable: rollback means redeploying an old artifact. Fast: promotion is a copy, not a build.
- **Seen here:** a setting in `src/` ended up inside the JavaScript bundle, and changing it produced a new file name, so a new build. A setting in `public/` stayed a separate file.
- **Interview:** "The same artifact in every environment, with config injected at deploy time, never baked in."

#### 12. Cache by fingerprint
- **Rule:** files with a content hash in their name (`index-BS5gG-G_.js`) are cached for a year. `index.html` and `config.json` are never cached.
- **Why:** fast and cost: most requests are served from the CDN cache. A new release changes the file names, so the long cache never serves old code.
- **Seen here:** the `vite build` output. The cache rules come in stage 5.
- **Interview:** "Immutable hashed assets with a long max-age; the entry HTML with no-cache."

**Commands:** `npm install` (adds packages, updates the lock file) · `npm ci` (installs exactly the lock file; used in CI)

### Part 2: Pages and routing

#### 13. Browser routes need an edge rewrite, for page paths only
- **Rule:** pages like `/form` exist only in the browser. The CDN sends page paths (no file extension) to `index.html`, and lets missing files fail with a real error. An unknown page shows the app's "not found" page with HTTP 200 (a "soft 404"), a known limit of single-page apps.
- **Why:** operable: Vite's local server returned `index.html` with 200 even for `/assets/missing.js`. That would hide a broken deploy from a health check.
- **Seen here:** `BrowserRouter` and the `*` route in `App.tsx`. The rewrite is a CloudFront function in stage 5. Hash URLs (`/#/form`) would need no rewrite, but they are worse for sharing, analytics and search.
- **Interview:** "SPA routing: rewrite extensionless paths to index.html at the edge, and keep real errors for assets."

#### 14. Same scripts on the laptop and in CI; exit codes decide
- **Rule:** CI calls the same `npm run` scripts that developers run. Exit code 0 passes. Anything else fails the job and, with required checks, blocks the merge.
- **Why:** fast: problems show up on the laptop before CI. Operable: one definition of "it works".
- **Seen here:** `npm run lint; echo $?` printed 0. Part 5 adds separate `typecheck` and `test` scripts.
- **Interview:** "CI is the project's own scripts plus exit codes, with no CI-only logic."

#### 15. Know the app's contract, not its internals
- **Rule:** a DevOps engineer needs five facts about an app: how to build and test it, what the build produces, where its settings come from, how its URLs work, and how to see the running version. The React code itself belongs to the app team.
- **Why:** operable: at 3 a.m. you debug the request chain: `index.html`, then the hashed JS and CSS, then `/config.json`. The first request that fails tells you where to look.
- **Interview:** "I treat the app as a contract: build command, artifact, runtime config, routing, version endpoint."

**Commands:** `npm run lint` · `npm run build` · `npm run dev` · `npm run preview` (serves the finished `dist/` locally)

### Part 3: The form

(Added when Part 3 is done.)
