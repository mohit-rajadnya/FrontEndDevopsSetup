# DevOps notes

For each stage and part: what we worked on, what a DevOps engineer should know, and the questions we discussed.

---

## Setup

**Worked on:** Git, GitHub and a public repository.

**Know:**
- Settings that must match for everyone belong in the repo: `.gitattributes` (LF line endings) and `.gitignore` (secrets, Terraform state, build output).
- Commit with GitHub's noreply email, so your real email stays private.

**Questions:**
- *What is `.gitattributes` for?* It makes Git store every text file with LF line endings, whatever each laptop's settings are. Windows and Linux CI then see identical files.
- *GitHub blocks pushes that expose my email. How do we push?* Commit with the noreply address. The block only checks the email inside commits.
- *Can the repo name differ from the folder name?* Yes. The remote URL links them, not the name.

---

## Stage 0: Account safety net

**Worked on:** root MFA and no root keys, a daily IAM admin user, `aws login`, budgets, and cleaning up a forgotten stack.

**Know:**
- Root: MFA on, no access keys, never used day to day. People sign in as named users (SSO in companies), with MFA.
- No long-lived keys anywhere. People use `aws login` or SSO. CI uses OIDC (stage 7).
- `aws sts get-caller-identity` shows who you are and needs no permissions. Check the sign-in first, then the permissions.
- By default, budgets count credits as payment, so they show $0 while credits pay. Exclude credits to see real usage.
- Before deleting, list resources in every region with read-only commands. Idle resources still cost money: instances, load balancers, public IPv4 addresses, NAT gateways, databases, snapshots.
- An Auto Scaling group replaces instances you terminate. Delete the group (change the desired state), not the instances. Terraform works the same way.

**Questions:**
- *Does the paid plan just mean adding a card?* Credits are still used first. The card pays only what credits don't cover: tax, a domain registration, anything after the credits end.
- *Why did the old budgets show $0.00 while $39 was used?* They included credits. An empty setting means AWS's default, which is "include".
- *Why not put an AWS access key in GitHub secrets?* It never expires. Anyone who gets it can use it until someone deletes it.
- *After the upgrade, will I pay something?* Usage is billed, but credits pay it. Credits never pay tax, so with GST (18%) a few cents can reach the card. The first bill shows whether GST is worked out before or after credits.
- *Could I open a new AWS account instead of upgrading?* AWS gives the free plan and credits only to people who never had an account. A new one starts on the paid plan with $0 credits, and the account setup is redone. Upgrading kept the $63.60.

---

## Stage 1: The small app

### Part 1: Scaffold

**Worked on:** a Vite + React + TypeScript app in `app/`, with exact dependency versions and a lock file.

**Know:**
- Pin what runs on every build: exact versions, the lock file (`npm ci` in CI), Node, CI actions and Terraform providers. One-time tools such as `npm create vite@latest` need no pin.
- The build output decides the infrastructure. Static files need a bucket and a CDN. Server rendering needs servers in every later stage.
- Build once, deploy many: one artifact goes from dev to prod unchanged. Settings come at deploy time and are never baked into the build.
- Files with a hash in the name (`index-BS5gG-G_.js`) are cached for a year. `index.html` and `config.json` are never cached.

**Questions:**
- *What is Vite?* It builds the source into static files in `dist/`, and runs a dev server while you code.
- *What are the alternatives?* webpack, Rspack and Parcel give the same output, so only the build step changes. Next.js with server rendering needs servers, which changes every later stage.
- *Why not `vite@latest`?* For one-time scaffolding, production teams do use `@latest`. Pin what runs on every build.
- *Setting in `src/` or `public/`?* In `src/` it is baked into the bundle, so prod needs a rebuild. In `public/` it stays a separate file that the deploy can replace.

### Part 2: Pages and routing

**Worked on:** three pages and a "not found" page, with routing in the browser.

**Know:**
- Pages like `/form` exist only in the browser; S3 has no such file. The CDN must send page paths (no file extension) to `index.html` (stage 5), and let missing files fail.
- Local dev servers return `index.html` with 200 for every unknown path, even a missing JS file. That hides errors, so the real CDN setup must not do it.
- CI runs the same `npm run` scripts as your laptop. Exit code 0 passes; anything else fails the job.
- What you need from an app: how to build and test it, what it outputs, where its settings come from, how its URLs work, and how to see the running version.
- Blank page? Check the requests in order: `index.html`, then the hashed JS and CSS, then `/config.json`.

**Questions:**
- *What do `npm run lint`, `build` and `dev` do?* Lint checks the code for likely bugs. Build checks the types and creates `dist/`. Dev runs a local server, for coding only.
- *Does a DevOps engineer need the app's internals?* No, only the contract above.
- *Why not hash URLs (`/#/form`)?* They need no rewrite, but clean URLs are better for sharing, analytics and search.

### Part 3: The form

**Worked on:** a contact form with validation. Nothing is sent, because a static site has no server.

**Know:**
- Browser validation is only for the user's convenience. The server must always validate again and answer `400 Bad Request`.

**Questions:**
- *What if someone calls the API directly with `curl`?* The browser's checks are skipped, so the server's own validation must reject bad data.

### Part 4: Config loading

**Worked on:** the app reads `/build-info.json` and `/config.json` when it starts.

**Know:**
- `/build-info.json` (the version) comes from the build. `/config.json` (the environment) comes from the deploy job.
- They are plain files, so the smoke test can check them with `curl` after every deploy.
- A missing file can come back as the home page with status 200, so a smoke test checks the content, not just the status.
- `config.json` is public. Never put a secret in it.

### Part 5: Tests and CI scripts

**Worked on:** 14 tests and four check scripts: lint, typecheck, test and build.

**Know:**
- CI runs these four scripts on every pull request. Separate scripts show exactly which check failed. Exit code 1 fails the job.
- Tests run in a simulated browser inside Node (jsdom). There is no real browser to install, so they run on any CI machine in seconds.
- Test tools are dev dependencies: they check the code and are never shipped. `dist/` is the same with or without tests.
- A smoke test must check values (the expected environment and version), not just "the page loads". A forgotten `config.json` doesn't fail: the site silently shows `local`.

**Questions:**
- *What is in `dist/`, and how do the other pages load?* `index.html`, one JS file holding every page, one CSS file, and the files from `public/`. Pages aren't separate files: the JS reads the URL and draws the page.
- *Why is it called "dist"?* It's short for distribution, the files you ship. It's Vite's default output folder.
- *What does typecheck do?* `tsc -b` checks that the types fit across all the code, and writes nothing. Vite's build skips this check, so without it, type errors would ship.
- *The deploy forgets prod's `config.json`. What happens, and is that DevOps knowledge?* The site loads and says `local`, with no error. Yes, it is: the deploy is yours, silent failures are the dangerous ones, and the smoke test must check the value.

## Stage 2: CI on pull request

### Part 1: Node pin

**Worked on:** one exact Node version (`24.22.3`) in `app/.nvmrc`. CI and fnm on the laptop both read it.

**Know:**
- One pin file for the laptop and CI. With an exact version, the same commit always builds on the same runtime. A Node bump is a one-line pull request that CI tests before the merge.
- A loose pin like `24` changes whenever GitHub updates the runner image, with no commit in your repo.
- A process reads environment variables such as PATH once, when it starts. A changed setting reaches only processes started afterwards. Servers and containers work the same way: they need a restart or a redeploy.
- `npm ci` is the install for CI. `npm install` is for changing dependencies on purpose.

**Questions:**
- *What does `npm ci` run?* A clean install: it deletes `node_modules` and installs exactly what `package-lock.json` lists. It fails if the lock and `package.json` disagree, and it never changes the lock. It runs no lint, tests or build.
- *What happens when `.nvmrc` is bumped in a pull request?* CI uses the new version on that pull request, so the upgrade is tested before the merge. On the laptop, fnm says the version is not installed yet and offers to install it.

### Part 2: Triggers, permissions, concurrency

**Worked on:** when CI runs (every pull request, every merge to `main`), what its token can do, and cancelling outdated runs.

**Know:**
- Also run on pushes to `main`. It checks `main` again after merges, and the cache saved on `main` serves every pull request. A pull request's cache is only its own.
- Write `permissions` in the workflow. Naming one scope sets all the others to `none`, so a leaked token can do very little.
- A concurrency group lets only one run per group name be in progress. Cancel outdated runs on a pull request, but never cancel runs on `main`.
- `defaults.run` applies only to `run:` steps, not to `uses:` steps.

**Questions:**
- *Do two people's pull requests cancel each other?* No. The group name contains the pull request number, so different pull requests never interact.
- *What does concurrency mean here?* One in-progress run per group name. A new run either cancels the old one (pull requests) or waits for it (`main`).

### Part 3: The `checks` job

**Worked on:** a pinned runner and a timeout, then checkout, Node from `.nvmrc` with the npm cache, install, lint, type check, test, build.

**Know:**
- Each job gets a fresh virtual machine. Its steps share it, and it is destroyed afterwards. Only caches and artifacts survive.
- On a pull request, CI tests a merge commit: the pull request merged into the current `main`.
- Pin actions by full commit SHA, because tags can be moved (tj-actions/changed-files, 2025). Bots such as Dependabot or Renovate update the pins by pull request (stage 13).
- Pin the runner image. Set `timeout-minutes`, because the default is 360.
- Use `persist-credentials: false` when no step pushes.
- `npm ci` checks every package against the hash in the lock file, so a tampered package fails the install.
- In a red run, read which step failed first. A failure in a setup step points to the workflow or the environment. A failure in a check points to the code.

**Questions:**
- *Whose commits are the action SHAs?* The actions' own repositories. `git ls-remote <repo> refs/tags/<tag>` shows where a tag points.
- *How was v7 chosen?* It is the latest stable release. Its release notes were read, and it is months old, not days.
- *What happens without `cache-dependency-path`?* "Set up Node" fails, because it looks for the lock file at the repo root. No later step runs.
- *What does setup-node do?* It puts Node from `.nvmrc` on PATH, using the runner's preinstalled copy if there is one. It restores `~/.npm` by a hash of the lock file, and saves it at the end, only if the job succeeded.

### Part 4: `ci-success`

**Worked on:** a last job that passes only when every other job passed. It is the one check that stage 3 makes required.

**Know:**
- Require one summary job, not each job by name. Then adding or renaming a job does not change the rule.
- Give it `if: always()`. Otherwise it is skipped when a job it needs fails, and a skipped required check counts as passing.
- Pass only on `success`, so any other result fails. Pass values into scripts through `env:`, not as `${{ }}` inside the script. That habit prevents script injection.
- Each job runs on its own machine. A job without checkout has no repo files, so set `defaults.run.working-directory` per job, not for the whole workflow.

**Questions:**
- *What happens without `if: always()`?* `ci-success` is skipped, which counts as passing, so a red pull request could be merged.
- *What do the two timeouts limit?* Each one limits only its own job's running time. `checks` gets 10 minutes for all its steps together. `ci-success` gets 2 minutes for itself, and the time it waits on `needs` doesn't count. A timed-out job is not `success`, so `ci-success` fails.
- *What is `${{ }}`?* GitHub's expressions. GitHub replaces them with values before the step runs.
- *How does `env:` prevent script injection?* With `${{ }}` inside `run:`, the value is pasted into the script first, and then bash reads it as code. With `env:`, bash reads the script first and only then fills in `"$VAR"`. A filled-in value is never read as code. It is the same idea as a parameterized SQL query.
- *What is `|` in `run: |`?* It is YAML, not the shell: the indented lines below form one block, with the line breaks kept. GitHub runs that block with `bash -e`, which stops at the first failing command.

### Part 5: The proof

**Worked on:** a workflow error went red on `main` (no `cache-dependency-path`), and a failing test went red on PR #1. Both went green after the fix, and the fix was merged.

**Know:**
- For `pull_request`, GitHub runs the workflow from the pull request's merge commit, so a pull request can add or change CI and test itself. Scheduled and manual runs use the copy on `main`.
- Pull requests from forks run with a read-only token and no secrets. `pull_request_target` runs with secrets, so never run a fork's code there.
- A direct push to `main` skips review and CI before the merge. A red `main` turns every open pull request red, because pull requests are tested merged with `main`. Fix forward or revert quickly. Stage 3 blocks direct pushes.
- Caches belong to a branch. The same cache was saved twice, once for the pull request and once for `main`, and the copy on `main` serves every pull request. setup-node saves the cache only when the job succeeds.
- Each job takes about 20 seconds, far below the 5-minute target.

**Questions:**
- *How can a workflow that is not on `main` run?* A `pull_request` run uses the workflow from the pull request's merge commit.
- *Who owns CI workflows, the dev team or DevOps?* Usually the dev team owns its repo's workflows. Platform or DevOps owns the shared layer: reusable workflows, runners, organization rules, AWS access, security scanning and deploys. Either way, a DevOps engineer must be able to design and review CI.
- *What is a merge queue?* Clicking Merge queues the pull request. GitHub tests it combined with `main` and the pull requests ahead of it (`on: merge_group`), and merges only when that is green. Teams pair it with affected-only tests on each push.
- *Can a stranger's fork pull request reach AWS in stage 7?* There are no stored keys, and a fork's run gets no secrets and a read-only token (documented). GitHub's docs don't say whether it can get an OIDC token, so don't rely on that alone: require approval for all external contributors (stage 3) and test it in stage 7.

## Stage 3: Make CI required

### Part 1: Where the GitHub settings live

**Worked on:** checked GitHub's plan limits and the repo's current settings, then chose Terraform's GitHub provider for the settings (D-018).

**Know:**
- Rulesets work in public repositories on GitHub Free. Private ones need a paid plan. A merge queue needs a repository owned by an organization.
- With no rule, anyone with write access can push or force-push to `main`, skipping review and CI.
- Tie a required check to one app (GitHub Actions is app `15368`), so a status with the same name from anything else does not count.
- In companies, a platform team sets organization-level rulesets as code (Terraform's GitHub provider or safe-settings), applied from CI with a GitHub App token. Repo admins cannot weaken them.
- Settings as code gives review (pull request), a preview (`terraform plan`), drift detection and recovery (`apply` again). Providers lag behind new features: fill a gap with one small API call, written down next to the code.
- `terraform destroy` on a Terraform-managed repository deletes the repository. Guard it with `archive_on_destroy` and `prevent_destroy`.

**Questions:**
- *Is JSON + `gh api` weaker than Terraform in an interview?* Somewhat: it has no preview and no drift detection, and those are the usual follow-up questions. Terraform's GitHub provider is the recognised pattern.
- *Can we require an approval from an admin or owner?* Not usefully alone: GitHub never counts the author's own approval. Keep 0 approvals as a variable. Teams use 1–2 approvals plus CODEOWNERS. A solo approval works for deployments (stage 7, `prod`).

### Part 2: The repository in Terraform, and its merge settings

**Worked on:** pinned Terraform and the GitHub provider, adopted the existing repository with an import that changes nothing, then set squash-only merges (D-019).

**Know:**
- Terraform knows only two things: the code and its state. It never looks at the folder or the Git repo it runs in. Each root module (the folder you run it in) has its own state.
- Pin exact versions. Commit `.terraform.lock.hcl` with Windows and Linux checksums, so CI downloads the same verified plugin.
- Never let a default pick the account. Without `owner`, the provider silently uses `GITHUB_OWNER` or the token's account.
- Adopt what already exists with an `import` block. First a change-nothing step, then the real changes, so a reviewer can tell adoption from change. Without the import, Terraform plans a create: GitHub refuses a second repo with the same name, but a CloudFront distribution would simply be duplicated.
- Read every line of the first plan after an import. Settings with no provider default (`has_issues`) switch off if you leave them out.
- `plan -generate-config-out=file.tf` writes the config for an import (still "experimental"). Cut it down to the settings you mean.
- `prevent_destroy` stops destroy plans, but it disappears if the block is deleted. `archive_on_destroy` is kept in state and still archives. A token without the `delete_repo` scope can't delete a repo at all.
- A plan can pass and the apply still fail: the plan doesn't ask the platform whether a change is allowed. The plan counts resources, not settings.
- Squash only: one commit per PR on `main`, so one revert undoes one change. After a squash, `git branch -d` says "not fully merged": use `-D`.

**Questions:**
- *Who writes the HCL: by hand, or generated?* By hand for new resources (provider docs, modules). Imports are generated, then cut down. The real skill is reading the plan.
- *How is `gh` logged in?* `gh auth login` once (browser). The token sits in Windows Credential Manager, and the provider borrows it with `gh auth token`. `git push` uses Git Credential Manager instead.
- *Does squash make one commit titled with the PR title?* Yes, with `PR_TITLE`. GitHub adds ` (#N)`. The body is the PR description (`PR_BODY`).
- *Why Terraform and not a workflow?* A workflow is where code runs; Terraform describes the settings (plan, drift). Teams run Terraform from a pipeline in a separate admin repo with a GitHub App token. `GITHUB_TOKEN` can't change admin settings, and a repo shouldn't be able to loosen its own rules.
- *What is `terraform plan` for?* A dry run: it compares the code with the real settings and lists the exact changes, without changing anything. Used for PR review (stage 8), drift checks, and catching surprises before `apply`.

### Part 3: The ruleset on `main`

**Worked on:** a ruleset (`protect-main`). `main` takes changes only through pull requests, with no force pushes and no deletion. `ci-success` from GitHub Actions must pass on an up-to-date branch. Nobody can bypass it. Approvals are a variable (0).

**Know:**
- Rulesets bind admins too. Only the bypass list can skip them; classic branch protection lets admins skip by default.
- Target `~DEFAULT_BRANCH`, so renaming the branch can't leave it unprotected.
- Require one summary check (`ci-success`), not each job. Adding jobs then never touches the ruleset.
- Pin the required check to an app (`integration_id`; GitHub Actions is `15368`). Otherwise anyone with write access can fake it through the statuses API.
- Strict: the branch must contain the latest `main` before merging. It costs a re-run when `main` moves. A merge queue does the same at scale (organization repos only).
- A required check that never reports blocks every merge ("Expected — Waiting for status to be reported"). Never path-filter the workflow behind it. Skip jobs inside it with `if:` instead, because a skipped job counts as passed.
- Refer to other resources (`github_repository.this.name`) instead of copying their values. The reference tells Terraform what to do first.
- When approvals go above 0, also turn on `dismiss_stale_reviews_on_push` and add CODEOWNERS.

**Questions:**
- *What do the three merge options do, and what if two are on?* Squash: one new commit. Merge commit: every commit plus a joining commit. Rebase: each commit copied onto `main`. With two or more on, the merge button gets a dropdown and history gets mixed.
- *A plain string instead of the reference: does it work?* Yes, and the plan is the same. But Terraform loses the order (repo first, then ruleset), so a fresh setup can fail.
- *Is Terraform for GitHub settings really the industry standard? Is JSON + `gh api` fine in interviews?* Terraform is the standard for cloud infrastructure. For GitHub settings, companies vary: the UI (often org-wide rulesets), or Terraform or `safe-settings` in platform teams; JSON scripts are rare. Interviews test the what and the why: PR-only `main`, a required check pinned to Actions, no bypass, reviewed changes.
- *Where does `integration_id` come from?* GitHub Actions is a GitHub App. Its ID (`15368`) shows in any check run (`gh api repos/<owner>/<repo>/commits/main/check-runs`).
- *With strict, do I rebase on `main` before merging?* Yes, or click "Update branch". The branch must contain `main`'s latest commit; CI runs again, then you can merge. With squash, either way gives one clean commit.
- *Does a DevOps engineer know `15368` by heart?* No. The ruleset UI fills it in when you pick "GitHub Actions" as the source, or you read it from any check run. It decides whose report counts, not what runs. Any workflow runs as that app, so teams also guard `.github/workflows/` with CODEOWNERS.
- *Terraform basics?* Code (`.tf`) is what you want, state is Terraform's notebook, `plan` shows the difference, `apply` makes it real. Providers let it manage anything with an API (AWS, GitHub). In a plan, watch for `-/+` (replace).
- *Where is `integration_id` in the GitHub UI?* Nowhere as a number. The UI shows the source app's name ("GitHub Actions") next to the check. The number is only in the API: check runs (`app.id`) or the ruleset itself.

### Part 4: Actions settings

**Worked on:** made SHA-pinned actions required (Terraform) and prepared approval for every outside contributor's fork PR (one `gh api` command, a provider gap).

**Know:**
- A tag (`@v7`) can be moved to other code; a full commit SHA can't. Requiring SHA pins blocks a whole class of supply-chain attacks (`tj-actions/changed-files`, March 2025).
- With pinning required, an unpinned `uses:` fails its job before any step runs. Then `ci-success` fails and the ruleset blocks the merge. Every new action must be pinned.
- Some Terraform resources are groups of settings, not objects. They need no import: "create" just writes the settings.
- A fork PR's workflow runs code its author wrote. "Approval for all external contributors" holds it until a maintainer clicks "Approve and run".
- Fill a provider gap with one API call written next to the code, and accept that `plan` can't see drift on it.

**Questions:**
- *A VS Code extension for `.tf` files?* HashiCorp Terraform (`hashicorp.terraform`): colours, hover docs from the provider, completion, format on save.

### Part 5: Apply and proof

**Worked on:** applied from `main` with a saved plan (1 imported, 2 added, 1 changed), set fork approval with `gh api`, then proved the rules on PR #3: a direct push and a red PR were refused, even for the admin.

**Know:**
- Apply exactly what you reviewed: `plan -out=file`, then `apply file`. Then `plan` again: "No changes" proves the code and the platform agree.
- State maps each code name to a real ID (`github_repository_ruleset.main` → `28411294`) and stores the dependencies, which set the order; independent resources run in parallel. Never edit it by hand. Git ignores it because it can hold secrets.
- A direct push to a protected branch fails with `GH013` and lists only the rules it broke.
- `mergeable` asks "can Git combine the code?". `mergeStateStatus: BLOCKED` means the rules say no.
- With an empty bypass list, `gh pr merge --admin` is refused too.
- GitHub logs every rule check (Settings → Rules → Insights): pass, fail or bypass, with who and which rule.
- `git revert` undoes a commit with a new commit, without rewriting history: the safe undo on shared branches.
- After a squash merge, Git can't see the branch's commits on `main`, so `git branch -d` refuses (or only warns while a stale `origin/` copy exists). Use `-D`, and `git pull --prune` to drop stale remote branches.

**Questions:**
- *Prediction: what if `bypass_actors` had the admin role?* With `always`, the push and the `--admin` merge go through, logged as "bypass". With `pull_request` mode, only the merge would. Production keeps the list empty or tiny: a break-glass team, a release bot.
- *Why is stage 7's "deploy `prod` only from `main`" weak without this ruleset?* (Not sure at first.) That rule checks the branch name, not what's in it. Without the ruleset, anyone with write access (or a stolen token) pushes straight to `main`, even a changed deploy workflow, and it counts as "from `main`". The chain: ruleset (what reaches `main`) → environment (only `main` deploys) → cloud role (only that environment gets `prod` credentials).

## Stage 4: Terraform basics, run from the laptop

### Part 1: Pins and the provider

**Worked on:** started `infra/bootstrap`, the folder that creates the state and artifact buckets: exact pins, `locals`, an AWS provider with `allowed_account_ids` and default tags, and a lock file for Windows and Linux.

**Know:**
- A bootstrap is run by hand, once: a pipeline can't create the bucket its own state will live in.
- Pin Terraform and every provider exactly, and commit the lock file with checksums for every platform that runs Terraform (the laptop and the Linux CI runner).
- `locals`: write a fact once (project, region, account), and build names from it.
- `allowed_account_ids` stops a run in the wrong account. It doesn't stop the wrong person: root in the same account passes.
- `default_tags` in the provider: one place for the cost and teardown tags. Shared resources get `environment = shared`, so a dev teardown can't match them.
- Before any apply, run `aws sts get-caller-identity`. Someone else's `aws login` on the laptop (root, during the upgrade) replaces your session.
- S3's account regional namespace (`<prefix>-<account>-<region>-an`): only your account can ever create those names, even after you delete a bucket. AWS calls it a security best practice. The price: the account ID is written in the code.

**Questions:**
- *Prediction: would `allowed_account_ids` have stopped an apply run as root?* No. It checks the account, not the person, and root is in the same account. In production nobody has a root session to use: root has MFA and no keys, people use roles, and AWS Organizations can remove the root password from member accounts.

### Part 2: The two buckets, locked down

**Worked on:** wrote the state and artifact buckets (`for_each`), with versioning, encryption, Block Public Access, ACLs off, an HTTPS-only bucket policy, lifecycle rules and outputs. Plan: 14 to add.

**Know:**
- `for_each` over a map makes one resource per entry (`aws_s3_bucket.this["tfstate"]`). `for_each = aws_s3_bucket.this` gives every bucket the same settings, and the reference sets the order.
- A bucket can't be renamed: a new name means destroy and create (`-/+`, "forces replacement"). `prevent_destroy` turns that plan into an error. `force_destroy = false` stops a non-empty bucket being deleted.
- Each S3 setting is its own resource. Removing one resets the setting, not the data. Without versioning resource: suspended (never back to "off"), and old versions stay.
- The provider's defaults can be weaker than AWS's: Block Public Access flags default to `false`. Write every security flag, and write AWS defaults you rely on (`blocked_encryption_types`) so a change shows as drift.
- With ACLs off, the bucket policy is the one place that decides access.
- AWS checks a request in three steps: a matching Deny refuses it, otherwise a matching Allow allows it, otherwise it's refused. A Deny never grants. A wrong Deny condition locks out everyone, admins too; only the account's root user can always delete a bucket policy.
- `depends_on` sets an order Terraform can't see: S3 refuses two settings changes on one bucket at once, and old-version rules need versioning first.
- Lifecycle rules cap the bill: state history kept 90 days (never fewer than 10 versions), `builds/` gone after 30 days, `releases/` kept for rollback, leftovers cleaned. A bucket has one rule list.

**Questions:**
- *Prediction: `project` changes later?* (Not sure.) S3 can't rename, so the plan wants `-/+`, and `prevent_destroy` makes it an error. A tag-only change would be `~`.
- *Prediction: delete the versioning block?* Versioning is paused (suspended), old versions stay, new writes keep no history.
- *Prediction: delete the four Block Public Access lines?* All four become `false`: the provider's default, not AWS's.
- *Public ACLs vs turning ACLs off?* `BucketOwnerEnforced` turns the whole ACL system off; the two ACL flags stop only public ACLs, kept as a second layer.
- *Prediction: `values = ["true"]`?* (Wrong at first: "it would accept HTTP".) It denies every HTTPS request, so every tool is locked out; only root can delete the policy.
- *With the right policy, what keeps strangers out?* No Allow for them. Only this account's IAM identities with permission get in; Block Public Access stops a public Allow being added.

### Part 3: Apply from `main`, proof 1, the state

**Worked on:** merged PR #4, applied from `main` with a saved plan (14 added), saw "No changes", looked inside the state, refreshed it, and triggered `prevent_destroy` on purpose.

**Know:**
- Apply only what's merged: `plan -out`, then apply that file. A second plan saying "No changes" proves the code and AWS agree.
- Check the platform too: `aws s3api get-…` shows the real settings, not Terraform's record of them.
- The state file: `serial` goes up on every write, `lineage` names its history, and `resources` maps each code address to a real ID. Lose it and Terraform forgets what it owns; the resources stay.
- State is a snapshot from the last write. A normal plan re-reads AWS but doesn't save it, and reports only what matters to the code. `plan -refresh-only` lists every difference; `apply -refresh-only` saves them and changes nothing in AWS.
- Read a setting from the resource that manages it (`aws_s3_bucket_versioning`), not from the deprecated copy inside `aws_s3_bucket`.
- `prevent_destroy` stops any plan that would replace a bucket ("Instance cannot be destroyed"): no plan, no change.
- Even local state is locked during a run: a second Terraform process is refused.

**Questions:**
- *Why does `state show` say `versioning { enabled = false }`?* The bucket's old inline copy was recorded before the versioning resource ran. `plan -refresh-only` shows it changed; `apply -refresh-only` updates the state.

### Part 4: Remote state in S3

**Worked on:** added an S3 backend to `infra/bootstrap` and `infra/github`, merged PR #5, and moved both states from the laptop into the state bucket. Both plans: "No changes".

**Know:**
- The backend decides where state lives. In S3, any machine (a new laptop, a CI runner) gets the same state with `terraform init`. A laptop should never hold the only copy.
- One bucket, one `key` per folder: each folder has its own state, so a mistake in one can't touch another.
- `use_lockfile = true`: each run writes a `.tflock` file next to the state and deletes it at the end. No DynamoDB table needed any more.
- A backend block can't use variables or locals: Terraform reads it before anything else.
- After a backend change, every command stops with "Backend initialization required" until `terraform init`. A guard: the old state can't be used by mistake.
- `init -migrate-state` copies the state, then empties the local file. `-force-copy` answers "yes" for you: only safe when the target key is empty, so look first.
- `plan -detailed-exitcode`: 0 = no changes, 2 = changes, 1 = error. Use it to gate a script (here: delete local copies only after "No changes"; later: drift alerts).
- The bucket's versions are the state backup now. Delete stray local copies. `.terraform/terraform.tfstate` is the backend setting, not state.

**Questions:**
- *Do credits pay for WAF, logs and alarms?* Yes. Credits exclude only domain registrations, Marketplace, support plans, training, and tax. Logs and alarms fit the always-free allowances anyway.
- *Free or near-free domain?* A subdomain of a domain you own ($0), a Route 53 `.click` ($3 a year, card), or a registrar's first-year deal. is-a.dev can't delegate DNS for this.
- *Is it okay to delete the local state files after the move?* Yes. The state is in S3 with all its versions, and Terraform no longer reads local state in that folder. Keeping stray copies is the real risk.

### Part 5: Drift and lock

**Worked on:** changed a bucket tag in the console and saw the plan report it, then held the state lock with one `apply` and saw a second one refused.

**Know:**
- Drift: a hand change shows as "changed outside of Terraform", and the next apply puts the code's value back. Fix drift through code: re-apply, or change the code if the hand change was right. A second console edit leaves no record.
- The lock (`.tflock` in S3) stops two runs on one state, for example your laptop and the pipeline (stage 8). A plan takes it too.
- With versioning on, every lock leaves an old version behind; the lifecycle rule trims them.
- If the tool changes: CloudFormation keeps each stack's state and lock inside AWS and rolls back a failed change by itself, so part 4 wouldn't exist. But it manages only AWS: `infra/github` would need a second tool.

## Stage 5: The site module

### Part 1: The site bucket and the `dev` folder

**Worked on:** `infra/modules/static-site` (the private site bucket) and `infra/envs/dev` (pins, provider, its own state key, one module call). Plan: 6 to add.

**Know:**
- One module, one small folder per environment: `dev` and `prod` can't drift apart in shape, and each has its own state.
- A module states the oldest versions it works with (`>=`); the environment folders pin exact versions and keep the lock file.
- The site bucket: private (all four Block Public Access flags, ACLs off), versioned with a 30-day expiry for old versions, S3-managed encryption.
- `prevent_destroy` can't take a variable (Terraform 1.17). Pattern: two copies of the resource, and `count` keeps one: protected for `prod`, `force_destroy` for `dev`.
- Pass single fields between resources, not a whole resource: whole objects drag deprecated fields along and cause warnings.

### Part 2: CloudFront

**Worked on:** origin access control, the page-route function, the security headers policy, a distribution with two cache behaviours, and a bucket policy that lets in only this distribution. Plan: 11 to add.

**Know:**
- Origin access control: CloudFront signs its requests, and the bucket policy lets in only this distribution (`AWS:SourceArn`), only over HTTPS. The bucket stays private.
- Two cache behaviours: `/assets/*` (hashed names) is cached up to a year; everything else (`index.html`, `config.json`, page routes) is not cached, so a release shows at once. Neither sends cookies, query strings or headers to S3.
- Page routes: a CloudFront Function sends paths with no file extension to `/index.html`. A missing file stays a real 404 (`ListBucket` turns S3's 403 into a 404).
- Security headers come from a response headers policy (HSTS, nosniff, `DENY` frames, referrer policy, strict CSP). No code runs.
- HTTP redirects to HTTPS; HTTP/2, HTTP/3 and compression are on. A TLS 1.2 minimum needs our own certificate (stage 6).
- Price class 200 includes India; inside the free allowance it costs the same as class 100.

### Part 3: The `prod` folder, apply `dev`, proofs

**Worked on:** added `infra/envs/prod` (plan only), merged PR #6, applied `dev` from `main` (11 added), uploaded the stage 1 build by hand, and saw every proof pass.

**Know:**
- `prod` is the same module with its own state key and a few visible differences. It changes only through the pipeline (stage 8), never from a laptop.
- Upload order: hashed assets first (`max-age=31536000, immutable`), then `index.html` and the other entry files (`no-cache`).
- Reading `curl -I`: `x-cache` says Hit or Miss; `Age` says how long the copy has been cached; `X-Amz-Cf-Pop` names the edge location (`BOM78` is Mumbai). An edge location has many servers, so the first request or two can miss.
- Failing on purpose is part of the proof: the S3 URL gives 403, and a missing file gives 404.
- After any infrastructure change, `terraform plan -destroy` on `dev` must list everything with no error: teardown still works.
- If the app changes: a server-rendered app (Next.js with SSR, for example) needs compute behind CloudFront (Lambda or containers), not a bucket, and the page-route function goes away. Its inline scripts would also need extra work (nonces) to pass a strict CSP.

**Questions:**
- *Why upload by hand?* The pipeline that deploys arrives in stages 8–10. This is a one-time test on `dev`, for the course only.
- *Is a hand upload standard?* No. Teams deploy through a pipeline (build once, store with its commit, sync, clear the cache), so they know what is live and can roll back. The `aws s3 sync` command itself is standard: the pipeline runs it.
- *How do engineers remember CLI options?* They don't. They write a command into a script or pipeline once, look options up (`aws s3 sync help`), and remember the shape and the reasons.

## Stage 6: Domain, certificate, DNS

### Before part 1: Buying the domain

**Worked on:** compared domain options and bought `163259874.xyz` at Namecheap for $0.85 a year (renewal the same). DNS will live in Route 53.

**Know:**
- Three roles: the registry runs the ending (`.xyz`), the registrar sells you the name (Namecheap), and DNS can be hosted anywhere (Route 53). Four NS records at the registrar connect them.
- Route 53 has one fixed price per ending, renewal included (cheapest: `.click` at $3). Other registrars sell first-year deals that renew higher, so check both prices.
- Buy domains by hand, not with Terraform: contact details are personal data, and a destroy must never delete a domain. Turn on two-factor login at the registrar.
- AWS credits never pay for domains.
- Cheap endings work the same, but some company networks block often-abused ones (`.click`, `.xyz`).

**Questions:**
- *Why is Route 53's cheapest domain $3?* One fixed price per ending and no deals; `.click` is the lowest of its 413 endings.
- *Which sites are genuine?* ICANN-accredited registrars, such as Porkbun, Namecheap or Spaceship. Not Cloudflare Registrar for this: it forces Cloudflare's DNS.
- *Free domains or credits for a month?* No. Domains are sold by the year, and credits don't pay for them. Free services are slow (eu.org) or risky (DigitalPlat).
- *Can a friend's project use this domain?* Yes, through subdomains. For another AWS account, hand over a subdomain with 4 NS records. Keep the domain renewed, serve HTTPS on every name (HSTS), and remember that subdomains share the parent's cookies.
- *Does a cheap domain support subdomains?* Yes. Subdomains are records in your own zone; the price doesn't matter.

### Part 1: The hosted zone and the delegation

**Worked on:** a Route 53 hosted zone in its own Terraform folder (`infra/dns`), protected from destroy. Its 4 name servers were set at Namecheap (Custom DNS).

**Know:**
- Delegation: the registry (`.xyz`) tells the world which name servers answer for the domain, and you set them at the registrar. Route 53 answers only after the registry publishes them.
- The change spreads in steps. First the registry's database (RDAP), then its DNS servers, then resolvers once their cached copy expires (the TTL, here 1 hour). Ask the registry's server directly: `nslookup -type=NS <domain> y.nic.xyz`.
- Keep the zone in its own long-lived folder with `prevent_destroy`, and let environments only read it. A new zone gets new name servers, so recreating it breaks the domain until the registrar is updated.
- Cost: $0.50 a month per zone (charged in full on creation and on the 1st) and $0.40 per million queries. Alias queries to CloudFront are free.

**Questions:**
- *Where does `aws_route53_zone` come from, and who gives the 4 name servers and the zone ID?* The AWS provider defines the resource type. Route 53 fills in the ID and name servers when it creates the zone ("known after apply").
- *Where do the name servers go at Namecheap?* Domain tab → Nameservers → Custom DNS. "Personal DNS Server" is for glue records, which is something else.
- *`nslookup` still showed Namecheap's servers. Was something wrong?* No. The registry had the change but hadn't published it yet. Nothing to do but wait.

### Part 2: Certificates, names and the TLS minimum

**Worked on:** one ACM certificate per environment (us-east-1, DNS-validated), A and AAAA alias records, and the distribution's own name with a TLS 1.2 minimum. `dev` now runs on `https://dev.163259874.xyz`.

**Know:**
- CloudFront uses certificates only from ACM in us-east-1. Provider 6 can send one resource to another region with `region`, so no second provider is needed.
- ACM renews a certificate by itself only while its validation CNAME resolves in public DNS and the certificate is in use. Keep the record forever. Certificates last 198 days now, and the industry limit falls to 47 days by 2029, so renewal must be automatic.
- One certificate per environment: a `dev` teardown can't break `prod`.
- Alias A and AAAA records point a name at CloudFront. They work on the apex, follow CloudFront's addresses, and their queries are free.
- `sni-only` is free; dedicated IPs (`vip`) cost extra every month. Only with your own certificate can you choose the TLS policy (`TLSv1.2_2021`: TLS 1.2 and 1.3).
- Keep the platform's own URL as an output (`cloudfront_url`). If it works and your name doesn't, look at DNS.
- A plan can show an update that changes nothing, because a data source is read during the apply. Terraform skips it at apply time, and the next plan says "No changes".
- A negative test must fail for the reason it claims. OpenSSL 3 refuses TLS 1.1 by itself (`no protocols available`). With `SECLEVEL=0` it does offer TLS 1.1, and CloudFront's alert 70 is the real proof.
