# Decisions

A short record of each choice we make, and why.

Real teams keep a log like this. It is often called an ADR log (architecture decision records). It also prepares you for the interview question "Why did you do it this way?"

At full pace, you write each entry and the tutor reviews it. At fast pace, the tutor writes it and you check it.

## Format

```markdown
### D-NNN: <title>
- Date and stage:
- Decision:
- Options we looked at:
- Why: the five questions that apply: safe, recoverable, fast, cost, operable.
- How to change it later:
```

## Coming up

| Decision | When | Notes |
|---|---|---|
| Daily AWS sign-in: IAM user with `aws login`, or IAM Identity Center | Stage 0 | Identity Center is not available on the free plan |
| ~~How `prod` buckets are protected from destroy~~ | Stage 5 | Decided: D-024 |
| ~~CloudFront price class: 100 (no India) or 200 (with India)~~ | Stage 5 | Decided: D-024 |
| ~~Domain: a cheap domain from another registrar, or theory~~ | Stage 6 | Decided: D-025 |
| ~~Where `prod` and `dev` live: the apex or `www`, and HSTS on subdomains~~ | Stage 6, part 2 | Decided: D-027 |
| ~~The `plan` role and the state lock~~ | Stage 7 | Decided: D-029 |
| ~~How old hashed files are cleaned up~~ | Stage 10 | Decided: D-036 |
| ~~Smoke test: curl only, or a real browser~~ | Stage 10 | Decided: D-037 |
| ~~Alarm thresholds~~ | Stage 11 | Decided: D-038 |

## Log

### D-001: The domain and WAF are theory only
- Status: replaced by D-002 on the same day, after the learner set a small monthly budget.
- Date and stage: 2026-11-25, before session 1. The tutor wrote it from the learner's request. The learner checks it.
- Decision: we do not create the domain (stage 6) or WAF (stage 11). We learn them with theory, a console tour, free read-only data from AWS, and `terraform plan` with the feature switched on. We never apply it.
- Options we looked at:
  - Build both for real. A domain costs real money ($3–16 a year; credits cannot pay for it) and probably needs the paid plan. WAF costs about $9 a month for each environment, paid from credits on the free plan.
  - Theory only for both (chosen).
  - WAF for real for one day on `dev` (about $0.30 of credits), and the domain as theory.
- Why: Cost: the account is on the AWS free plan, and a domain needs real money. Safe: nothing paid can be left running by mistake.
- What we lose: two real proofs, "the site loads on my domain" (stage 6) and "a burst of requests is blocked" (stage 11).
- How to change it later: at stage 11, switch the WAF variable on for one day on `dev`. For a domain, buy one, upgrade the plan if AWS asks, and run stage 6 for real.

### D-002: Paid parts within a couple of dollars a month
- Status: the "stay on the free plan" part is replaced by D-007 (upgrade). The WAF part still applies (D-023 confirms it). The domain part is replaced by D-023: the cheapest real option, which may now be a Route 53 registration.
- Date and stage: 2026-11-25, before session 1. The tutor wrote it from the learner's message. The learner checks it.
- Decision:
  - Stay on the AWS free plan. On that plan AWS cannot charge the card. Anything above the always-free allowances is paid from credits.
  - WAF: build it for real at stage 11. Switch it on for one or two days on `dev` only, then off. About $0.30–0.60, paid from credits.
  - Domain: decide at stage 6. The real option within budget: buy a cheap domain from another registrar for one year (auto-renew off; check the renewal price), and keep its DNS in a Route 53 hosted zone ($0.50 a month, from credits). The other option: theory only.
  - Do not register the domain in Route 53. Credits cannot pay for it, and it would probably need the paid plan, which ends the no-charge guarantee.
  - The learner plans to finish in about a month.
- Options we looked at: everything as theory (D-001); the domain registered in Route 53 (real money, and probably the paid plan); WAF for real and a domain from another registrar (chosen).
- Why: Cost: about $1 a month of credits, plus a few dollars once if a domain is bought. Safe: the free plan is a hard limit, so a forgotten resource uses credits but cannot reach the card. Recoverable: WAF stays behind a variable, and stage 13 tears everything down.
- How to change it later: keep WAF off and do its part as theory. Skip the domain.

### D-003: S3 in Mumbai, CloudFront's helpers in us-east-1
- Date and stage: 2026-11-25, before session 1. The tutor wrote it from the learner's choice. The learner checks it.
- Decision:
  - The main region is `ap-south-1` (Mumbai). The state, artifact and site buckets live there.
  - The parts CloudFront needs from `us-east-1` live there: the certificate (if we build the domain), WAF, the CloudFront alarms and their email topic, the log delivery setup, and the log bucket.
  - Terraform uses two providers: the default one for Mumbai, and a second one named `us_east_1` for those parts.
- Options we looked at: everything in `us-east-1` (the course default, and the simplest); Mumbai for S3 with the helpers in `us-east-1` (chosen); Hyderabad (`ap-south-2`), an opt-in region we do not need.
- Why: Realistic: the shape Indian companies on AWS use. Fast: the two never-cached files come from Mumbai. Cost: the same. The price: about 1–2 extra hours, and always asking "which region?".
- Not like a typical company: the log bucket is in `us-east-1` only because the free plan does not support cross-Region features. On a paid account it would usually be in Mumbai, because logs hold visitors' IP addresses.
- How to change it later: hard. S3 buckets cannot move between regions. We would create new buckets, copy the data and move the Terraform state. That is why we decide now.

### D-004: Fast pace
- Status: replaced by D-023 (express pace) on 2026-12-07. The fast pace stays in `CLAUDE.md` for other learners.
- Date and stage: 2026-11-25, session 1. The learner chose it. The tutor wrote this entry; the learner checks it.
- Decision: fast pace. In every stage the tutor writes the first draft, one small piece at a time, and explains what each piece does, why, and how it connects to its neighbours on the diagram. The learner reads it, predicts the effect of one change the tutor names, and runs every command. One check question per stage, about how that stage connects to another.
- Options we looked at: full pace (the learner writes most files, with hints in three levels; about 20–28 hours); fast pace (chosen; about 14–18 hours).
- Why: Fast: it fits the plan to finish in about a month (D-002), at about 3–4 hours a week. Safe: the proofs, safety rules and cost warnings are the same at both paces. Recoverable: the pace can change at any time.
- How to change it later: say so at the start of any stage. A good use: switch to full pace for one stage you want to rebuild from memory.
- Change, same day: Terraform is new to the learner. The tutor gives basic definitions of Terraform terms as they come up, although fast pace usually skips definitions.

### D-005: Git Bash as the terminal
- Date and stage: 2026-11-25, session 1. The tutor wrote this entry; the learner checks it.
- Decision: Git Bash is the default terminal in VS Code.
- Options we looked at: Git Bash (chosen); Windows PowerShell 5.1.
- Why: Fast and operable: CI runs bash on Linux, so the commands on the laptop look like the ones in CI. PowerShell 5.1 has a different `curl`, no `&&`, and harder JSON quoting.
- How to change it later: Ctrl+Shift+P → "Terminal: Select Default Profile". Commands in the course would then need PowerShell versions.
- Watch out: Git Bash turns arguments that start with `/` into Windows paths. Put `MSYS_NO_PATHCONV=1` in front of such a command.

### D-006: All course files are public
- Date and stage: 2026-11-25, session 1. The learner chose it. The tutor wrote this entry; the learner checks it.
- Decision: commit every course file to the public repository, including `TUTOR-NOTES.md`, `PROGRESS.md` and `INCIDENTS.md`.
- Options we looked at: commit everything (chosen); keep the working notes (`TUTOR-NOTES.md`, `PROGRESS.md`, `INCIDENTS.md`) local only.
- Why: an honest learning log that the learner can later use to teach someone else. Safe: the files hold no email address, password, key or account ID (checked before the first commit). They do mention the country, the budget and the credit balance, and the learner accepts that.
- How to change it later: add the files to `.gitignore` and run `git rm --cached <file>`. Files already pushed stay in the Git history, so treat anything once pushed as public forever.
- Changed on 2026-12-01 by D-021: the repository now contains the AWS account ID, on purpose.

### D-007: Upgrade the AWS account to the paid plan
- Date and stage: 2026-11-26, stage 0. The learner decided. The tutor wrote this entry; the learner checks it.
- Decision:
  - Upgrade to the paid plan before the free plan ends on 2026-11-30. The credits (about $67) stay until 2027-06-01.
  - First, close every other service in the account: the EC2 instance and Redshift, and anything left from the August RDS task. The tutor checks with read-only commands after task 0.4.
  - Finish the course 1–2 days after 2026-11-29, then close the AWS account.
  - The tutor flags anything that credits do not pay for, before the step that causes it.
- Options we looked at: stay on the free plan and stop on 2026-11-29 (the account closes on 2026-11-30); upgrade now; decide on 2026-11-29.
- Why: Recoverable: no hard deadline in the middle of a stage. Cost: the course uses about $1 a month of credits. The card is reached only by what credits do not pay for (see below), and two guards watch for it.
- What credits do not pay for, in this course:
  - Taxes on AWS usage. AWS's credit terms say credits are not applied to taxes. If the account is billed with GST, a small tax may reach the card. The first paid-plan bill will show it.
  - A domain registration (stage 6). It is never paid by credits. The hosted zone ($0.50 a month) is paid by credits.
  - Anything after the credits are used up or expire (2027-06-01), for example resources left running if the account is not closed.
  - Not affected: every service this course builds (S3, CloudFront, CloudFront Functions, IAM, CloudWatch, SNS, WAF, ACM, Route 53 hosted zones, Budgets). None is on AWS's list of services that credits exclude. GitHub Actions is free in a public repository.
- Guards:
  - At upgrade: set the monthly spend limit to the minimum, $20. AWS's FAQ: "If your project reaches its spend limit, AWS will pause your project and stop its resources until the next month, unless you increase the spend limit." Notifications come at 50%, 75% and 90%. The FAQ does not say whether credits or taxes count towards it.
  - Task 0.5: a budget that excludes credits ($3, real usage), and a budget that includes credits with a $0.01 alert (anything that reaches the card).
- How to change it later: it cannot be undone. AWS: "you cannot downgrade your Paid plan to the Free plan."
- Status (2026-12-01): done, as root, on the last day of the free plan. Read the same day: `PAID`, `ACTIVE`, credits $63.597195. The course runs longer than the 1–2 days planned above; the paid plan has no deadline, so that is fine.
- Looked at again on 2026-12-01: a new account instead of the upgrade. AWS gives the free plan and credits only to new customers, not to anyone who has had an account (RESEARCH section 7), so a new account would start with no credits, and stage 0 would be done again. The learner upgraded.

### D-008: No MFA on the daily admin user
- Date and stage: 2026-11-26, stage 0. The learner decided. The tutor wrote this entry; the learner checks it.
- Decision: the IAM user for daily work (`AdministratorAccess` and `SignInLocalDevelopmentAccess`) has a password but no MFA. The root user keeps its MFA.
- Options we looked at: the same authenticator app or passkey as root; a passkey on the laptop (Windows Hello) or the phone, with no new app; no MFA (chosen).
- Why: the learner does not want another MFA step for daily work.
- The risk, in the five questions: Safe: the password alone protects full control of the account, and with `aws login` also the laptop's AWS access. A leaked or phished password means someone can read, delete or create anything. Cost: the $20 spend limit and the budgets limit the bill, but not the damage. Recoverable: root, which has MFA, can lock the user out.
- What reduces it: a strong, unique password kept in a password manager; no access keys; the account is closed at the end of the course.
- In a real company this would not pass a security review. MFA on every human sign-in is a standard rule, for example in the CIS AWS benchmark. Expect that as an interview question.
- How to change it later: Security credentials → Assign MFA device, at any time.

### D-009: A budget that emails when 80% of the credits are used
- Status: replaced by D-010 on the same day. It was never created.
- Date and stage: 2026-11-27, stage 0, task 0.5. The learner chose it. The tutor wrote this entry; the learner checks it.
- What we found first: three old budgets (`shiptrack-*`, $1, $5, $10) show $0.00 used, although credits paid about $39 this month. They have no filter, and their credits setting is empty, so AWS uses the default: credits count as payment. While credits pay the bill, such a budget always sees about $0.
- Decision: one cost budget, created with the CLI from a JSON file:
  - Amount: the credits left on the day it is created (from `aws freetier get-account-plan-state`): $64 on 2026-11-27. The alert comes at $51.20 of usage.
  - Period: custom, from 2026-11-27 to 2027-06-01, the day the credits expire. AWS deletes the budget after its end date.
  - It counts usage before credits are subtracted (credits excluded), and without tax (credits never pay tax). That is the amount the credits pay.
  - One email alert when actual usage passes 80% of the amount.
- Options we looked at: the course plan ($3 a month of real usage, plus a $0.01 alert on money that reaches the card); a credits budget at 80% (chosen); the console's credit page only (it shows the balance, but sends no alert we choose).
- Why: Cost: it warns before the credits run out, while there is time to delete things. Operable: one number to watch.
- What it does not see: money that never touches credits, for example tax or a domain. So the learner also chose the $0.01 "reaches the card" budget (2026-11-27).
- How to change it later: `aws budgets update-budget`, or delete it and create it again.

### D-010: No new budgets
- Date and stage: 2026-11-27, stage 0, task 0.5. The learner decided. The tutor wrote this entry; the learner checks it.
- Context: the same day, the learner deleted the only thing that cost money (a web stack in eu-north-1, about $1.60 a day). A read-only sweep of all 17 regions found nothing else that costs money. The course will use about $1–2 of the $64 of credits, and the account closes around 2026-12-01.
- Decision: create no new budgets. Keep the three old ones.
- What still guards the bill:
  - The three old budgets (`shiptrack-*`) count credits as payment, so they see only money that credits do not pay. Each sends one email when that money passes 100% of $1, $5 or $10 in a month. They were set up before 2026-09-30, so their email needs no new verification.
  - The $20 monthly spend limit, set at the upgrade (D-007). AWS emails at 50%, 75% and 90% of it. **Not confirmed:** on 2026-12-01 the learner had not yet said whether the upgrade offered it.
- What we lose:
  - Stage 0's proof that a budget alert email arrives. It was not seen.
  - Any warning while credits pay for a forgotten resource. Credits would just go down, with no email.
- Options we looked at: two budgets ($3 of real usage, and $0.01 that reaches the card); one budget at 80% of the credits (D-009); no new budgets (chosen).
- Why: Cost and operable: nothing is left running, so the old budgets and the spend limit cover what matters for a few days. Safe: the guard on card money stays.
- In a real company: a budget per account with credits excluded is a standard first step. Without one, a forgotten resource can burn credits for months, as the eu-north-1 stack did.
- How to change it later: create a budget at any time (`aws budgets create-budget`, or the console). It is free.

### D-011: Node 24
- Date and stage: 2026-11-27, stage 1. The learner chose it. The tutor wrote this entry; the learner checks it.
- Decision: the app uses Node 24 ("Krypton", maintenance LTS, supported until 2028-04-30). The laptop keeps its Node 24.19.0. GitHub Actions supports Node 24, so CI will use the same line.
- Options we looked at: Node 26 with the version manager fnm (the tutor's recommendation: Active LTS until April 2029, current security fixes); Node 24 (chosen).
- Why: Fast: nothing to install, and every library we use supports it (Vite 8, React Router 8, Vitest 5 and jsdom 31 all need at least 24.15 on this line). Operable: one less tool.
- Watch out: 24.19.0 is behind the newest 24.x on security fixes. `@types/node` must match the major version you run (24, not the template's 26). Otherwise TypeScript allows Node features your runtime does not have.
- How to change it later: in stage 2 the pin file decides the version for CI. Changing it to 26 is one line plus a laptop install.

### D-012: ESLint 10 with TypeScript 6
- Date and stage: 2026-11-27, stage 1. The learner chose it. The tutor wrote this entry; the learner checks it.
- Decision: ESLint 10 with typescript-eslint, React Hooks and React Refresh rules, and TypeScript 6.0.3. create-vite 9.4.0 generates this with `--eslint`.
- Options we looked at: oxlint with TypeScript 7 (the template's default, the tutor's recommendation: fast native tools); ESLint 10 with TypeScript 6 (chosen).
- Why: Operable: it is the setup most existing company codebases run, so it is what the learner will meet at work and in interviews. The price: slower lint and type checks. TypeScript 6 is the last line before the native compiler.
- Why not TypeScript 7 with ESLint: typescript-eslint 8.74 needs `typescript <6.1.0`. TypeScript 7.0 has no programmatic API yet (planned for 7.1), and typescript-eslint needs that API.
- How to change it later: when typescript-eslint supports TypeScript 7, upgrade TypeScript in one pull request. Or move to oxlint (`create-vite` without `--eslint` shows its config).

### D-013: Exact versions in package.json
- Date and stage: 2026-11-27, stage 1. The learner chose it. The tutor wrote this entry; the learner checks it.
- Decision: every dependency in `package.json` has an exact version (`19.3.1`, not `^19.3.1`). `app/.npmrc` holds `save-exact=true`, so `npm install <package>` writes exact versions too.
- Options we looked at: exact versions (chosen); ranges plus the lock file (npm's default).
- Why: Safe: an upgrade is always a visible change in a pull request, never a side effect. Operable: anyone reading `package.json` sees the real version. The lock file still pins the dependencies of our dependencies.
- How to change it later: delete the `.npmrc` line and use ranges again.

### D-014: The app lives in `app/`
- Date and stage: 2026-11-27, stage 1. The tutor chose it as a default. The learner checks it.
- Decision: the React app goes in the `app/` folder, next to `infra/` (stages 4–8) and the course files at the root.
- Options we looked at: the repository root; an `app/` folder (chosen).
- Why: Operable: each part has its own folder, so CI can run app checks only when `app/` changes and Terraform plans only when `infra/` changes (stage 8). Safe: create-vite never touches the course files. The price: CI steps need `working-directory: app`.
- How to change it later: `git mv` the files to the root and remove `working-directory` from the workflows.

### D-015: Two plain files tell the app its version and its environment
- Date and stage: 2026-11-28, stage 1, part 4. The tutor proposed it; `TUTOR-NOTES.md` asks for these file names to be planned in stage 1. The learner checks it.
- Decision:
  - `/build-info.json` holds `version` and `commit`. The build writes it (stage 9). It says which artifact this is.
  - `/config.json` holds `environment`: `local`, `dev` or `prod`. The deploy job writes it (stage 10). It says where the artifact runs.
  - `app/public/` holds local defaults for both (`0.0.0-local` and `local`), so the app runs on a laptop.
  - When the app starts, it loads both files, checks the HTTP status, the content type and the shape, and shows a clear error screen if anything is wrong.
- Options we looked at:
  - Bake the version into the bundle with Vite's `define`. But curl cannot run JavaScript, so a smoke test could not read it.
  - Let the deploy job write the version into `config.json`. But then the label comes from the deploy input, not from the artifact, so it could name a version that is not deployed.
  - A build-info file made by the build, plus a config file made by the deploy job (chosen).
- Why: Safe: the version comes from the artifact itself. Operable: the stage 10 smoke test and a person at 3 a.m. can both read the files with `curl`. Fast: no rebuild per environment (build once: lesson 11 in `DEVOPS-NOTES.md`).
- Watch out: `vite build` copies the local defaults into `dist/`, so the artifact carries them until the pipeline writes the real files. If a step forgets, the site shows `local` or `0.0.0-local`. The stage 10 smoke test is what catches that.
- How to change it later: rename both files in one pull request that changes the app, the build step and the deploy step together.

### D-016: One exact Node pin in `app/.nvmrc`, followed by fnm on the laptop
- Date and stage: 2026-11-28, stage 2, piece 1. The learner chose it. The tutor wrote this entry; the learner checks it.
- Decision: `app/.nvmrc` holds `24.22.3`, the newest 24.x and a security release. CI reads it through setup-node's `node-version-file`. The laptop uses fnm, a Node version manager: when you `cd` into `app/`, it reads the same file and switches Node.
- Options we looked at:
  - Exact pin, with fnm on the laptop (chosen; the tutor's recommendation).
  - Exact pin, with Node upgraded on the laptop by hand. No new tool, but every bump means a manual reinstall, and nothing warns you when the laptop and CI drift apart.
  - Major version only (`24`). CI then uses whichever 24.x the runner image holds, so Node can change without a commit.
- Why: Safe: the laptop moves from 24.19.0 to 24.22.3, which has the latest security fixes. Recoverable and operable: a build is repeatable. A red run means your change broke it, not a quiet Node update, and one file says which Node each commit used. Fast: a Node bump is a one-line pull request, and CI tests it before the merge. This is what most teams do: `.nvmrc` plus nvm, fnm, Volta or mise.
- Watch out: this reverses the "nothing to install" part of D-011. Node 24 itself stays. The file lives in `app/`, next to `package.json`, because it belongs to the app. Terraform pins its own version in `infra/` (stage 4).
- How to change it later: edit the one line in a pull request, for example to `24.23.0`, or to `26.x.y` together with `@types/node` (D-011). Stage 13 can open these pull requests automatically.

### D-017: The shape of the CI workflow
- Date and stage: 2026-11-29, stage 2. The tutor wrote it piece by piece (fast pace). The learner reviewed each piece and checks this entry.
- Decision: one workflow, `.github/workflows/ci.yml`:
  - Triggers: every pull request, and every push to `main`.
  - Token: `contents: read` only.
  - Concurrency: a newer push cancels the older run of the same pull request. Runs on `main` are never cancelled.
  - One `checks` job: `npm ci`, then lint, type check, test and build, cheapest first. Runner `ubuntu-26.04`, a 10-minute timeout, and actions pinned by commit SHA.
  - A last job, `ci-success`, with `if: always()`. It passes only when every job in its `needs` succeeded. It is the one check that stage 3 requires.
- Options we looked at:
  - Pull requests only (the course spec). Then `main` is never checked again after a merge, and every new pull request starts with an empty cache.
  - Parallel jobs for lint, type check, test and build. All results arrive at once, but every job pays again for checkout, Node and install. At this size one job is faster. Split it when the run gets slow.
  - Requiring each job by name in stage 3 instead of `ci-success`. Every new or renamed job would then need a rule change.
- Why: Fast: about 20 seconds per job, using the cache saved on `main`. Safe: a read-only token, SHA-pinned actions, and a red job always blocks (`if: always()`). Operable: the step that failed tells you whether the workflow or the code is at fault.
- How to change it later: add a job and list it in `ci-success`'s `needs`. Split `checks` into parallel jobs when the run gets slow.

### D-018: GitHub settings as code, with Terraform's GitHub provider
- Date and stage: 2026-11-29, stage 3, part 1. The learner chose it. The tutor wrote this entry; the learner checks it.
- Decision:
  - The repository's GitHub settings live in Terraform, in `infra/github/`, with the `integrations/github` provider (6.13.0): the ruleset on `main`, the merge settings (on the `github_repository` resource) and SHA pinning for Actions.
  - Applied from the laptop. The provider uses the GitHub CLI's login (`gh auth token`), so no token is stored anywhere.
  - The provider has no resource for the fork pull request approval setting, so that one is applied with a single `gh api` command, written down next to the code.
  - State: a local file (Git ignores it) until stage 4, which moves it into the S3 state bucket.
  - The repository resource gets `archive_on_destroy = true` and `prevent_destroy`, because destroying it would delete the repository.
- Options we looked at:
  - (a) The UI only. Quick, but no one reviews a change and nothing records it.
  - (b) JSON files in the repo, applied with `gh api`. Reviewed in a pull request and no stored token, but no preview of a change and no drift detection.
  - (c) Terraform's GitHub provider (chosen).
- Why: Operable: `terraform plan` previews every change, and shows drift when someone changes a setting in the UI. Recoverable: `terraform apply` puts the settings back. Safe: every change goes through a pull request, and no token is stored. It is the pattern production teams use, usually run from CI with a GitHub App token and often at organization level. It reuses the Terraform skills of stages 4–8. The learner also chose it because interviewers recognise it.
- The price: Terraform starts one stage early (about one extra hour). One setting stays outside Terraform. Applies are manual, so drift shows only when someone runs `plan`.
- How to change it later: take the resources out of Terraform without destroying them (a `removed` block, or `terraform state rm`), then use the UI. Or run the apply from a pipeline with a GitHub App token.

### D-019: Squash merges only
- Date and stage: 2026-11-29, stage 3, piece 2b. The learner chose it. The tutor wrote this entry; the learner checks it.
- Decision: pull requests merge into `main` only by squash. The squash commit's title is the PR title (GitHub adds ` (#N)`), and its body is the PR description. GitHub deletes the branch after the merge. Set in `infra/github/repository.tf`.
- Options we looked at:
  - Squash only (chosen).
  - Merge commits (GitHub's default; PR #1 used one): every branch commit plus a merge commit. History becomes a graph, and undoing a merge needs `git revert -m 1`.
  - Rebase merges: a straight history that keeps every branch commit, but each of those commits lands on `main` without having passed CI on its own.
- Why: Recoverable: one commit per change, so one `git revert` undoes one pull request. Operable: `git log` on `main` reads as a list of reviewed changes with their PR numbers, and `git bisect` only stops on commits that passed CI. Safe: what lands on `main` is exactly what the pull request tested (with the ruleset's up-to-date rule, piece 3). It is a common default in production teams.
- The price: the branch's own commits are not on `main`; they stay in the pull request. Locally, `git branch -d` says "not fully merged" after a squash, so use `git branch -D` once the pull request shows as merged. Stacked pull requests are harder.
- How to change it later: set `allow_merge_commit` or `allow_rebase_merge` to `true` in `repository.tf`, then plan and apply.

### D-020: The rules on `main` (ruleset `protect-main`)
- Date and stage: 2026-11-30, stage 3, piece 3; proved on PR #3. The course set these values and the learner accepted them. The tutor wrote this entry; the learner checks it.
- Decision: one ruleset on the default branch (`~DEFAULT_BRANCH`). Changes arrive only through a pull request, with 0 approvals (the variable `required_approvals`). `ci-success` must pass, reported by GitHub Actions (`integration_id = 15368`), on a branch that contains the latest `main` (strict). `main` can't be deleted or force-pushed. The bypass list is empty, so admins are bound too.
- Options we looked at:
  - Classic branch protection: older, and admins can skip it unless that is turned off.
  - A ruleset (chosen): binds everyone who isn't on its bypass list, and GitHub logs every check (Settings → Rules → Insights).
  - A bypass entry for admins (break-glass): an emergency path that GitHub logs as "bypass". Not needed for one person.
  - 1 approval: impossible alone, because GitHub never counts the author's own approval.
  - Strict off: no re-runs, but two PRs that each passed alone can break `main` together.
- Why: Safe: nobody, admins included, can put untested code on `main` (proved: GH013 on a direct push; a red PR refused, even with `gh pr merge --admin`). Recoverable: no force push or deletion, so `main`'s history can't be lost. Operable: the rule log shows who tried what. Easy to extend: only `ci-success` is required, so CI jobs can be added without touching the ruleset.
- The price: every change, even a note, waits for CI. Under strict, a PR re-runs CI whenever `main` moves. With no bypass, a broken CI blocks every merge until a fixing PR passes.
- How to change it later: raise `required_approvals` (and add CODEOWNERS) when a second person joins, or add a `bypass_actors` block for a break-glass team or a release bot. Then plan and apply.

### D-021: Bucket names in S3's account regional namespace; the account ID is public
- Date and stage: 2026-12-01, stage 4, part 1. The learner chose it. The tutor wrote this entry; the learner checks it.
- Decision:
  - The state and artifact buckets are created in the account regional namespace (`bucket_namespace = "account-regional"`). Their names are `<prefix>-<account-id>-ap-south-1-an`, with the prefixes `frontend-devops-tfstate` and `frontend-devops-artifacts`.
  - The account ID is written in the code: once in `infra/bootstrap/locals.tf`, and in every backend block (a backend block cannot use variables).
  - Because the ID is in the code anyway, the provider also gets `allowed_account_ids`: Terraform stops if the laptop is signed in to another account.
- Options we looked at:
  - Account regional namespace, ID in the repo (chosen; the tutor's recommendation).
  - Global namespace with a random suffix, such as `frontend-devops-tfstate-7f3a9c`. No ID in the repo, but after we delete a bucket, any account can re-create its name.
  - Account regional namespace with the name kept out of the repo: passed to every `terraform init` with `-backend-config`, and to CI as a repository variable. More moving parts.
- Why: Safe: only this account can ever create a name in its namespace, even after a bucket is deleted, so no one else can receive requests meant for one of our buckets. AWS calls this "a security best practice" (S3 user guide, launched March 2026). Operable: every name is written out in the code, so `grep` finds it, and it reads the same in every backend block.
- The price: the ID is public forever, because Git history keeps it. AWS: account IDs "are not considered secret, sensitive, or confidential information", but they "should be used and shared carefully". A public ID makes targeted phishing and guessing role names a little easier. Nothing in this course depends on the ID staying hidden.
- In a real company: the repository is usually private, and account IDs appear all over the infrastructure code (ARNs, backend blocks, `allowed_account_ids`).
- How to change it later: a bucket can't be renamed. It would take new buckets, a copy of the data, and moving every state. That's why we decided now.

### D-022: The three tags
- Date and stage: 2026-12-01, stage 4, part 1. The learner chose the project name; the tutor proposed `shared`. The learner checks it.
- Decision: every resource gets `project = frontend-devops` and `managed-by = terraform` through the provider's `default_tags`. `environment` is `dev` or `prod` in each environment, and `shared` for the bootstrap (the state and artifact buckets serve both).
- Options we looked at: `frontend-devops` (chosen) or `fe-devops`. For the bootstrap: `shared`, or no `environment` tag.
- Why: Cost: the bill can be grouped by `project` and `environment` once they are turned on as cost allocation tags. Safe: stage 13's teardown search (`environment=dev`) can never list or delete the shared buckets. Operable: someone who finds a resource in the console sees which project owns it and that only Terraform should change it.
- How to change it later: edit the tags in the provider block, then plan and apply. Tags change in place. But `project` is also the start of each bucket name (D-021), and a new name means a new bucket. Change the name only together with a bucket migration.

### D-023: Express pace, with stages 6 and 11 kept real
- Date and stage: 2026-12-07, stage 4, part 4. The learner chose it, and added the stage 6 and stage 11 conditions. The tutor wrote this entry.
- Decision:
  - Express pace, now described in `CLAUDE.md` next to full and fast, which stay for other learners. The tutor writes a whole part per turn and explains it in a few bullets. No predictions or teach-back; at most one question per stage. One pull request per stage; commands come in copy-paste blocks.
  - Shorter stages: stage 4's folder skeleton moves into stage 5; stages 9 and 10 run as one; stage 12 runs two drills.
  - Stage 6 stays: the cheapest real domain option, chosen at stage 6. In order: a subdomain of a domain the learner already owns ($0), a Route 53 `.click` ($3 a year, on the card), or another registrar's first-year deal. Plan-only is the fallback.
  - Stage 11 stays fully real: credits pay WAF; logs and alarms fit the always-free allowances.
- Options we looked at: keep fast; express with stages 6 and 11 cut to theory or plan-only (the tutor's first proposal); express with both kept (chosen).
- Why: Fast: most of the time went to round trips (a stop and a prediction after every resource, a pull request per part), not to content. The tutor's rough estimate for everything left is 10–12 hours. Safe: no proof, safety rule or cost warning is skipped, and the learner still runs every command that changes AWS or GitHub. Cost: WAF on `dev` for a day or two is about $0.30–0.60 from credits; a domain is $0–3 for a year, on the card.
- The price: the learner writes less of the code, so rebuilding a part alone will take longer.
- How to change it later: say so at the start of any stage. Fast and full are still in `CLAUDE.md`.

### D-024: The site module's choices
- Date and stage: 2026-12-07, stage 5, parts 1 and 2. The tutor chose them at express pace (D-023); the learner can overrule any of them.
- Decision:
  - `prod`'s site bucket refuses deletion with `prevent_destroy`. Terraform 1.17 refuses a variable there, so the module writes the bucket twice and `count` keeps one: `site` (`dev`, with `force_destroy`) or `site_protected` (`prod`).
  - Price class 200, which includes India, instead of the cheapest class (100).
  - AWS-managed cache policies: `CachingDisabled` for the default behaviour (entry files and page routes), `CachingOptimized` for `/assets/*`.
  - CloudFront may also `ListBucket`, so a missing file is a 404, not a 403.
  - A strict CSP: `default-src 'self'`. The build has no inline code and no `data:` URLs.
  - `prod` is first applied by the pipeline (stage 8), never from the laptop.
- Options we looked at: a guard resource in the `prod` folder, or protection only through IAM; price class 100, as the course table says; our own cache policies; leaving missing files as 403.
- Why: Safe: `prod`'s bucket is refused at plan time, before anything changes, and `prod` changes only through a reviewed pipeline. Fast: the learner, the main user, is in India, and class 100 has no edge location there. Cost: the same inside the free allowance. Operable: at 3 a.m., a 404 says "missing file" and a 403 says "access problem"; AWS maintains the managed policies.
- How to change it later: price class and cache policies change in place in a pull request. Removing `prod`'s protection means editing the `prevent_destroy` literal in the module, on purpose (stage 13).

### D-025: The domain for stage 6
- Date and stage: 2026-12-08, stage 6. The learner chose it and bought it.
- Decision:
  - `163259874.xyz`, a numeric `.xyz`, registered at Namecheap for $0.85 a year (renewal the same), with free WHOIS privacy.
  - DNS is a Route 53 hosted zone that Terraform creates in its own long-lived folder. Namecheap points to the zone's 4 name servers.
  - The learner may reuse the domain for a friend's project: subdomains, or a delegated subdomain for another AWS account.
- Options we looked at:
  - `.click` in Route 53: $3, everything in AWS.
  - `.in` in Route 53: $8, but Route 53 can't hide the contact details.
  - Free services: eu.org takes weeks to months; DigitalPlat's namespace can be suspended for abuse.
  - Plan-only: $0, but no real proof.
- Why: Cost: the cheapest real option, about $1 on the card; the zone ($0.50 a month) comes from credits. Operable: keeping the registrar and the DNS in different places is common in production, and it teaches delegation. Safe: two-factor login on the registrar account, and the contact details stay out of Terraform and the public repo.
- The price: a second account outside AWS. Some company networks block cheap endings.
- How to change it later: point Namecheap at other name servers, or buy another domain and change the zone name in a pull request. The domain expires on 2027-12-08 unless it is renewed.

### D-026: The DNS zone in its own protected folder; two pull requests for stage 6
- Date and stage: 2026-12-09, stage 6, part 1. The tutor chose it at express pace (D-023); the learner can overrule it.
- Decision:
  - The hosted zone lives in `infra/dns`, with its own state (`dns/terraform.tfstate`) and `environment = shared`, like the bootstrap. It is applied from the laptop, like `infra/bootstrap` and `infra/github`.
  - The zone has `prevent_destroy`.
  - Stage 6 has two pull requests instead of one (an exception to D-023): the zone first, then the certificates and names. Part 2's plan reads the zone, and a certificate can only be proved after Namecheap points at the zone.
- Options we looked at:
  - The zone in `infra/bootstrap`: one folder fewer, but "bootstrap" means "what Terraform needs before it can run".
  - The zone in `envs/prod`: then `dev`'s name depends on `prod`'s state.
  - One pull request, with the zone applied from the branch before the merge. Some teams work this way (with Atlantis, for example), but this course applies from `main`.
- Why: Safe: a `dev` or `prod` destroy can't delete the zone, because their states don't contain it, and a plan that would delete it is refused. Recoverable: a re-created zone gets 4 new name servers, so the domain would go dark until someone fixed Namecheap by hand and the 1-hour registry cache ran out. Operable: DNS changes rarely, and in most companies a platform or network team owns it, so it gets its own folder.
- How to change it later: removing the protection means editing the literal in `zone.tf` on purpose. To move the zone to another folder, move it in the state (`removed` and `import` blocks); never destroy and re-create it.

### D-027: Names, certificates and the TLS policy
- Date and stage: 2026-12-09, stage 6, part 2. The tutor chose them at express pace (D-023); the learner can overrule any of them.
- Decision:
  - `dev` lives at `dev.163259874.xyz`, `prod` at the apex `163259874.xyz`. No `www` for now.
  - One ACM certificate per environment, for exactly its own name, made inside the site module and validated by DNS. The validation record stays for good.
  - The certificate goes to us-east-1 through provider 6's per-resource `region` argument, not through a second, aliased provider.
  - `sni-only`, and the security policy `TLSv1.2_2021`.
  - Alias records, A and AAAA, point each name at its distribution.
- Options we looked at:
  - Names: `prod` on `www` with nothing on the apex.
  - One wildcard certificate (`*.163259874.xyz`) in `infra/dns`, shared by both environments.
  - A second provider with `alias = "us_east_1"` passed into the module (the older pattern, and the first plan in TUTOR-NOTES).
  - `TLSv1.2_2025`: the same as `TLSv1.2_2021` without the ChaCha20 ciphers; for FIPS-style rules. `TLSv1.3_2025`: TLS 1.3 only, which cuts off clients that only speak TLS 1.2.
- Why: Safe: a `dev` teardown removes only `dev`'s certificate and records, and TLS 1.0 and 1.1 are refused. HSTS with `includeSubDomains` on the apex makes every subdomain HTTPS-only in browsers that visited `prod`. Operable: the apex is the name people type; ACM renews the certificates by itself while the validation records exist; one provider keeps the tags and the account guard in one place; the `cloudfront_url` output tells a DNS problem from a CloudFront problem. Cost: certificates, SNI and alias queries are free. A shared wildcard would tie `dev` and `prod` together, and an ACM certificate can't be used from another AWS account (stage 13).
- The price: a friend's project on a subdomain must serve HTTPS too (HSTS). Two certificates to watch instead of one.
- How to change it later: change a name in the environment's `locals.tf`. The plan replaces that certificate (the new one is issued before the old one goes) and moves the records. Adding `www` means a second name on `prod`'s certificate and a redirect.

### D-028: The pipeline's AWS roles (keyless login from GitHub)
- Date and stage: 2026-12-12, stage 7, part 1. The tutor chose them at express pace (D-023); the learner can overrule any of them.
- Decision:
  - Three IAM roles in `infra/bootstrap`, applied from the laptop: `frontend-devops-plan`, `frontend-devops-deploy-dev` and `frontend-devops-deploy-prod`. No role has any IAM permission, so the pipeline can't change its own access.
  - Trust: a token from GitHub's OIDC provider, with audience `sts.amazonaws.com` and an exact subject (`StringEquals`, no wildcards) in GitHub's immutable form `repo:mohit-rajadnya@72739396/FrontEndDevopsSetup@1472735240:...`. The suffix is `:pull_request` for `plan`, and `:environment:dev` or `:environment:prod` for the deploy roles. The deploy roles also require `ref = refs/heads/main`.
  - The account's GitHub OIDC provider already existed: it was made on 2026-08-26 for an earlier project, and an account allows one per URL. This folder reads it with a data source and checks on every plan that it accepts `sts.amazonaws.com`. It doesn't manage it.
  - Permissions:
    - `plan` reads the `dev` and `prod` state, the site buckets' settings, CloudFront, ACM and Route 53. It writes nothing (D-029).
    - Each deploy role gets its own state and lock file, and its own site bucket (`s3:*`). It also gets all of CloudFront and ACM, in us-east-1 only.
    - DNS: each deploy role may change only its own names (`dev.163259874.xyz` or the apex, plus `_*` validation records), and only records of type A, AAAA or CNAME.
    - A Deny covers anything tagged with the other environment (CloudFront distributions and ACM certificates).
  - `aws_iam_role_policies_exclusive` and `aws_iam_role_policy_attachments_exclusive`: a policy added by hand shows up in the next plan, and the apply removes it.
  - The roles carry `environment = shared` (D-022), so a `dev` teardown never deletes the role that runs it.
- Options we looked at:
  - Import the existing OIDC provider into `infra/bootstrap`: drift would be visible, but the provider is shared with another project's role, and our destroy could delete it.
  - The roles in their own folder, or in `infra/github` next to the environments (one apply for both halves).
  - One role with `StringLike` and `repo:<owner>/<repo>:*`: every branch and every pull request could deploy.
  - AWS managed policies: `ReadOnlyAccess` for `plan` (it reads every bucket's files and every state), and `PowerUserAccess` for the deploy roles (everything except IAM, in both environments).
  - Exact action lists, generated from a Terraform plan with IAM Policy Autopilot: tighter, but it needs Python and uv on the laptop, and an exact list breaks when a provider upgrade adds a call.
- Why:
  - Safe: no stored keys. A token from another repository, branch, pull request or environment is refused. Unreviewed code (a pull request) gets read access only. The `ref` check holds even if someone loosens the GitHub environment's branch rule. A deploy role can't widen its own access.
  - Recoverable: `dev`'s role can't touch `prod`'s state, bucket, distribution, certificate or DNS name.
  - Operable: IAM Access Analyzer and the IAM policy simulator checked the policies before the first apply (24 cases, all as designed).
  - Cost: IAM roles are free.
- The price:
  - In one account, CloudFront objects without tags (origin access controls, response headers policies, the page-route function) can't be split by environment, so `deploy-dev` could still change `prod`'s helpers. A second account (stage 13) is the full wall.
  - The roles' permissions grow with the pipeline: stage 9 adds the artifact bucket.
  - The subjects hard-code the repository's numeric IDs.
- How to change it later: edit `pipeline_roles.tf` or `pipeline_permissions.tf` in a pull request, then apply `infra/bootstrap` from the laptop. To let tag runs deploy to `prod`, add a `refs/tags/...` value to that role's `ref`.

### D-029: Pull request plans run with `-lock=false`; the `plan` role writes nothing
- Date and stage: 2026-12-12, stage 7, part 1. The tutor chose it at express pace (D-023); the learner can overrule it.
- Decision: the `plan` role has no write permission anywhere, not even on the `.tflock` files. So stage 8's pull request plan runs `terraform plan -lock=false`. Only the deploy roles take the lock, each for its own environment.
- Options we looked at: let the `plan` role write and delete only `envs/<env>/terraform.tfstate.tflock`, and plan with the lock.
- Why:
  - Safe: a pull request is unreviewed code, and it can change the workflow file. A role that may delete a lock file can delete an apply's lock in the middle of the apply, and two applies at once can corrupt the state. With no write access, a pull request can't block or break an apply.
  - Fast: a pull request plan never waits for an apply's lock.
- The price: a plan that runs during an apply may read the state from just before it, so it may be out of date. It is only for review: the apply job makes its own plan, under the lock.
- How to change it later: add a statement for the two `.tflock` keys to the `plan` policy, and drop `-lock=false`.

### D-030: The GitHub environments `dev` and `prod`
- Date and stage: 2026-12-12, stage 7, part 2. The tutor chose them at express pace (D-023); the learner can overrule any of them.
- Decision:
  - Two environments, managed in `infra/github/environments.tf` (D-018).
  - Both may deploy only from `main`, through a custom branch rule (`branch_pattern = "main"`). They don't use "protected branches only".
  - `prod` needs the learner's approval (one required reviewer, user ID 72739396). `dev` needs none: it deploys by itself after every merge.
  - Admin bypass is off on both (`can_admins_bypass = false`; the provider's default is `true`).
  - "Prevent self-review" is off.
- Options we looked at:
  - "Protected branches only": GitHub counts classic branch protection there, not rulesets. This repository has only a ruleset, so every branch could deploy.
  - Let any branch deploy to `dev` (common, for testing a branch): but `deploy-dev` can run `terraform apply`, and an unreviewed branch shouldn't.
  - Admin bypass on: an emergency path, but then the approval proves nothing, because the only reviewer is also the admin.
  - Prevent self-review on: right for a team, but impossible alone: you start the runs you approve.
  - A wait timer on `prod`: not needed while a person approves.
- Why: Safe: only reviewed code (on `main`) reaches either environment, and `prod` also needs a person. The AWS roles check the same branch (`ref`, D-028), so loosening one side alone opens nothing. Operable: every approval is recorded in the run's history and the repository's deployments list. Cost: free in a public repository on GitHub Free.
- The price: every `prod` deploy and `prod` apply waits for the learner. A run from a tag can't enter either environment; stage 9 adds a tag rule if it needs one.
- How to change it later: edit `environments.tf` in a pull request, then plan and apply `infra/github` from the laptop. A second reviewer goes into `reviewers.users`, and a team would turn on `prevent_self_review`.

### D-031: "Single go" for the rest of the course
- Date and stage: 2026-12-14, stage 7 (code written, not run yet). The learner's choice, made after a cost check (RESEARCH section 7, "Cost check on 2026-12-14").
- Decision:
  - First, stage 7's run and proof, as planned. Every later stage logs in with its roles.
  - Then the tutor writes stages 8, 9+10, 11 and 13 in one go, with one runbook in stage order. Each stage's applies and proof come before the next stage starts. The learner stops at the first surprise and pastes it.
  - Stage 12's two drills (D-023) come after the build. The learner sees nothing of them before then.
  - Then an interactive explainer page (an artifact). It shows the diagram in `COURSE.md` with clickable parts: for each part, the file and line where the setting lives, the decision behind it, and the proof that showed it works. The learner asks questions against it.
  - Unchanged:
    - the learner runs every command that changes AWS or GitHub;
    - no proof is skipped;
    - stage 11's cost is stated before its apply;
    - at most one question, asked up front: stage 11's alarm thresholds, and how long WAF stays on in `dev`.
- Options we looked at: one whole stage per turn (the tutor's advice: smaller batches, each proven before the next is written); everything in one go (chosen).
- Why: Fast: the fewest round trips, and the learner's time is the limit. Cost: the same either way (credits $63.09 on 2026-12-14; the rest of the course costs about $1–2, mostly WAF). Safe: no safety rule, proof or cost warning is skipped.
- The price: later stages are written before the earlier ones are proven. An early mistake, often a missing IAM permission, can show up in several stages at once. Stopping at the first surprise limits the damage.
- How to change it later: say "one stage per turn" at any time.

### D-032: `plan` also trusts `main`; a fourth role, `publish`
- Date and stage: 2026-12-14, written with stages 8 to 13 (D-031). The tutor's choice; the learner can overrule it.
- Decision:
  - `plan` trusts two subjects: `:pull_request` and `:ref:refs/heads/main` (a job on `main` with no environment). It is still read-only. The prod plan after a merge and the daily drift check use it.
  - New role `frontend-devops-publish`: trusts only `:ref:refs/heads/main`, with `ref = refs/heads/main`. It may only `s3:PutObject` into `builds/` and `releases/` of the artifacts bucket: no read, no delete.
  - `oidc-proof.yml` now proves both from `main`: each logs in, then its one forbidden write is refused.
- Options we looked at: a third environment (`release`) for publishing; running the prod plan with `deploy-prod` (it would need your approval just to look).
- Why: Safe: reviewed code only (`main`), and each role does one job. Fast: no approval to read a plan or to publish a build. Operable: the prod approval comes only when there is something to approve (D-033).
- The price: any job on `main` without an environment can read the state. Access Analyzer warns about `plan`'s trust, because a `pull_request` subject has no branch; expected for a read-only role.
- How to change it later: edit `pipeline_roles.tf`, apply `infra/bootstrap` from the laptop.

### D-033: Terraform in the pipeline (stage 8)
- Date and stage: 2026-12-14, stage 8, in `.github/workflows/infra.yml`.
- Decision:
  - Pull request: plan `dev` and `prod` with `plan` (`-lock=false`, D-029); post each plan as one comment per environment, updated on every push; check `terraform fmt`.
  - Merge to `main`: apply `dev` (deploy-dev, saved plan, applied exactly); then plan `prod` with `plan`; only if it shows changes, `apply prod` waits for your approval, plans again under the lock, and applies.
  - The plan file is not passed between jobs: it holds every value in clear text (the alarm address too), and anyone can download a public repository's artifacts.
  - One Terraform run per environment at a time (`terraform-dev`, `terraform-prod`), never cancelled half-way. Pull request plans of an older push are cancelled.
  - `infra/bootstrap`, `infra/dns` and `infra/github` stay laptop-only (D-028).
  - The plan is not a required check: the workflow runs only when `infra/` changes, and GitHub would wait forever for a required check that never starts.
- Options we looked at: approve every merge for prod (approval fatigue); apply prod from the saved plan (leaks values in a public repository); Atlantis or HCP Terraform (another service to run or pay for).
- Why: Safe: a person reads the plan before prod changes; dev goes first, so a change that breaks dev stops before prod. Operable: the plan sits on the pull request where it is reviewed. Fast: no approval when prod doesn't change.
- The price: the prod apply re-plans, so in theory it could differ from what you read; the concurrency group and the review of `main` keep that rare. Read the apply job's plan in its log.
- How to change it later: edit `infra.yml`.

### D-034: Versions, releases and what prod may run (stage 9)
- Date and stage: 2026-12-14, stage 9.
- Decision:
  - Two kinds of artifact in the artifacts bucket: `builds/<commit SHA>/` for every app merge (version from `git describe`, like `1.0.1-3-g1a2b3c4`; deleted after 30 days), and `releases/<version>/` (kept forever).
  - A release is made by hand from `main`: `gh workflow run release.yml -f version=1.0.0`. Versions are `MAJOR.MINOR.PATCH`.
  - Write once: the bucket policy refuses any upload to `releases/` without `If-None-Match: *`, for every caller, admins included; a second upload of a version gets 412. `publish` can't delete. The release workflow then tags the commit `v<version>`, and the ruleset `protect-release-tags` refuses moving or deleting it.
  - `prod` deploys `releases/` only: the deploy workflow checks it, and the `deploy-prod` role can't read `builds/`.
- Options we looked at: release on a tag push (a tag can point at unreviewed code, and the roles would have to trust tags); semantic-release from commit messages (needs a commit convention); promote the `builds/` object by copying it (CopyObject is blocked by the write-once rule, and its `build-info.json` carries the build version).
- Why: Safe and recoverable: a version always means the same bytes and the same commit, so a rollback is exact. Operable: `build-info.json` on the live site names the version and commit.
- The price: a release rebuilds from `main` instead of reusing the `builds/` artifact; the same bytes still go to dev and then prod. If the tag step fails after the upload, make the tag by hand.
- How to change it later: edit `build.yml` and `release.yml`; the bucket rule is in `infra/bootstrap/buckets.tf`.

### D-035: `config.json` is written at deploy time, not shipped in the artifact
- Date and stage: 2026-12-14, stage 9. Closes the design question from 2026-11-28 (PROGRESS, "Things to revisit").
- Decision: the build deletes `config.json` from `dist/`. The deploy job writes `{"environment": "<env>"}` and uploads it as `application/json`, before `index.html`.
- Options we looked at: ship the local default and overwrite it (a forgotten write silently shows `local`, D-015).
- Why: Safe: an artifact can't carry the wrong environment, and a forgotten write fails loudly (404, and the smoke test goes red). This is the build-once, configure-per-environment pattern.
- How to change it later: `build.yml` (the `rm`) and `deploy.yml` (the write).

### D-036: Upload order, caching, no invalidation, old hashed files kept (stage 10)
- Date and stage: 2026-12-14, stage 10.
- Decision:
  - Upload order: `assets/` first (`max-age=31536000, immutable`), then the other files (`no-cache`, with `--delete`), then `config.json`, then `index.html` last. Users switch version when they get the new `index.html`, and everything it points to is already there.
  - No CloudFront invalidation: `index.html`, `config.json` and `build-info.json` use the CachingDisabled policy, and hashed files get new names.
  - Old hashed files stay. They are small, and a browser still holding an old `index.html` can still load its files.
- Options we looked at: invalidate `/*` after each deploy (slower, and the first 1,000 paths a month are free, then paid); delete old assets with `--delete` (breaks open tabs mid-deploy); clean them after N days with a script.
- Why: Safe: no moment where the page points to missing files. Fast: the new version is live the moment `index.html` lands. Cost: nothing to invalidate.
- The price: `assets/` grows by a few hundred KB per deploy; S3 versioning keeps replaced files 30 days (D-024).
- How to change it later: `deploy.yml`, step "Upload".

### D-037: Smoke test: curl only
- Date and stage: 2026-12-14, stage 10. Closes "Smoke test: curl only, or a real browser".
- Decision: `scripts/smoke-test.sh`: four requests (`/`, `/form`, `/config.json`, `/build-info.json`), all expected 200, plus the six security headers, the environment and the version. Run after every deploy, and every 6 hours by `smoke.yml`.
- Options we looked at: a browser test (Playwright): it would catch a JavaScript error at start-up, but adds minutes and a browser download to every deploy, and the unit tests already cover the app.
- Why: Fast: seconds. Operable: it checks what users and the pipeline rely on. It never asks for a missing file, so it never feeds the 4xx alarm.
- How to change it later: add a Playwright job after the smoke test if the app grows logic in the browser.

### D-038: Alarm thresholds and where the email goes (stage 11)
- Date and stage: 2026-12-14, stage 11. The learner's choice (D-031's one question): 5xx over 1%, 4xx over 10%, averaged over 5 minutes, with one or two days of WAF on dev.
- Decision:
  - Two CloudWatch alarms per environment, in us-east-1, on CloudFront's free default metrics: `5xxErrorRate` over 1 and `4xxErrorRate` over 10, average over 300 seconds, one period.
  - Metric math: the value counts only when there were at least 20 requests in the 5 minutes; otherwise 0. No traffic is "not breaching".
  - Both send to an SNS topic with one email subscription, on alarm and on recovery.
  - The address lives in SSM Parameter Store (`/frontend-devops/alarm-email`), set by hand with the CLI. The repository is public, so it never goes into git; plans show it as sensitive.
- Options we looked at: thresholds on counts (CloudFront publishes counts only as paid additional metrics); no traffic guard (one 404 among three requests would page); a GitHub secret for the address (then laptop plans can't read it).
- Why: Operable: an email when users really see errors, not on bot noise. Cost: 8 alarm metrics, inside the 10 free; SNS email at this volume is free.
- The price: a 5-minute average reacts in 5 to 10 minutes; a short burst can hide in the average.
- How to change it later: `infra/modules/static-site/monitoring.tf` (`error_rate_alarms`, `alarm_min_requests`).

### D-039: Access logs: CloudFront standard logging (v2) to S3
- Date and stage: 2026-12-14, stage 11.
- Decision: one private log bucket per environment (`frontend-devops-logs-<env>-...-an`, ap-south-1), JSON lines, every field, deleted after 30 days. The delivery is made through CloudWatch Logs in us-east-1. `dev`'s bucket empties itself on teardown; `prod`'s refuses a destroy while it holds logs.
- Options we looked at: CloudWatch Logs as the destination (searchable at once, but billed per GB); the legacy S3 logging (needs ACLs, which our buckets turn off); real-time logs to Kinesis (paid per shard).
- Why: Cost: delivery to S3 is free. Safe: logs hold IP addresses, so they are private and short-lived. Operable: one line per request answers "what did this user get?".
- The price: files arrive minutes late; searching means download and `grep` (or Athena later).
- How to change it later: `infra/modules/static-site/logging.tf`.

### D-040: WAF in the module, off by default; on for dev for a day or two
- Date and stage: 2026-12-14, stage 11 (code shipped dormant with stage 8, because it touches `cloudfront.tf`).
- Decision: `waf_enabled` (default `false`) makes a web ACL in us-east-1 with two rules: a rate limit of 100 requests per IP in 60 seconds (block), and AWS's common rule set. `dev` turns it on with a one-line pull request, for one or two days, then off.
- Options we looked at: on in both (about $7 a month each); a separate firewall folder shared by both distributions; more managed groups ($1 a month each until February 2027).
- Why: Safe: a flood from one address is blocked within about 30 seconds. Cost: about $0.23 a day while on, so about $0.50 for two days (D-002).
- The price: the proof is short-lived; prod has no firewall. From 2027-02-01 the price becomes $0.01 an hour per protected resource.
- How to change it later: `waf_enabled = true` in an env's `main.tf`; the rules are in `infra/modules/static-site/waf.tf`.

### D-041: Upkeep: Dependabot, security alerts, drift checks, teardown (stage 13)
- Date and stage: 2026-12-14, stage 13.
- Decision:
  - `.github/dependabot.yml`: actions and npm, weekly (Monday 06:00 IST), grouped, with a 7-day cooldown (30 for npm majors). Terraform and its providers are updated by hand (exact pins, RESEARCH.md).
  - `infra/github/security.tf`: Dependabot alerts and security updates on. Secret scanning and push protection stay on, now written in `repository.tf`.
  - `ci.yml`: a dependency review on every pull request; high or critical vulnerabilities fail `ci-success`.
  - `drift.yml`: every day, `plan -detailed-exitcode` for `dev` and `prod` with `plan`; drift turns the run red.
  - `teardown-dev.yml`: destroy `dev`, then prove nothing is left: an empty state, and a tag search in both regions.
  - Course-only: the workflows keep `setup-node` v7.1.0 (v7.2.0 exists), so Dependabot's first pull request shows the update flow.
- Options we looked at: Renovate (more options, another app to install); a weekly drift check (slower to notice); teardown from the laptop (the admin user can do anything; the pipeline role proves dev can be rebuilt by the pipeline alone).
- Why: Safe: known-bad versions are blocked or fixed, and a console change is noticed within a day. Recoverable: dev is disposable and rebuilt by the pipeline. Cost: all free on a public repository.
- The price: schedules stop after 60 days without a commit; dev's drift and smoke runs are red while dev is torn down.
- How to change it later: the files named above.
