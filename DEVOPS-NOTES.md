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
