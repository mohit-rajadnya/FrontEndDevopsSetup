# Setup checklist

What your laptop and accounts need before stage 0.

The tutor checked this laptop on 2026-11-24 with read-only commands. Nothing was installed or changed.

## 1. Laptop check (2026-11-24)

| Tool | Needed for | Found | Latest on 2026-11-24 | Action |
|---|---|---|---|---|
| Git | everything | 2.55.0 | 2.56.1 | OK. Upgrading is optional |
| Node.js and npm | stage 1 onward | Node 24.19.0, npm 11.17.0 | Node 26.13.1 (Active LTS) | Works. We choose the version in stage 1 |
| VS Code | everything | 1.147.0 | — | OK |
| AWS CLI v2 | stage 0 onward | missing | 2.42.2 | Install |
| Terraform | stage 4 onward | missing | 1.17.2 | Install |
| GitHub CLI (`gh`) | session 1, stages 3, 7, 8 | missing | 2.105.0 | Install (recommended) |
| fnm (Node version manager) | stage 2 | missing | 1.39.0 | Wait. We decide in stage 1 |
| curl | stages 5, 10, 11 | `curl.exe` (built into Windows) | — | OK. See the PowerShell note in section 4 |

**Session 1 (2026-11-25):** the learner installed the AWS CLI 2.42.2, Terraform 1.17.2 and gh 2.105.0, and the tutor checked them. Git is set up: `init.defaultBranch=main`, name, and the GitHub noreply email. Line endings are handled by `.gitattributes` in the repository. `gh` is logged in over HTTPS, with the `repo` and `workflow` scopes.

Your shell is Windows PowerShell 5.1. Git Bash is installed too, and it is the default terminal in VS Code (D-005).

VS Code extensions found: Prettier and Claude Code. Useful later: HashiCorp Terraform (`hashicorp.terraform`) and GitHub Actions (`github.vscode-github-actions`).

**2026-11-29 (stage 3):** VS Code is 1.148.0. The learner installed `hashicorp.terraform` 2.40.1 (colours, hover docs from the provider, completion, format on save).

## 2. Install the missing tools (you run these)

Open PowerShell. Run one line at a time.

```powershell
winget install --id Amazon.AWSCLI -e
winget install --id Hashicorp.Terraform -e --version 1.17.2
winget install --id GitHub.cli -e
```

- Windows may ask you to allow an installer to make changes. That is the UAC prompt.
- The first time, winget may ask you to accept its terms. Read them and decide yourself.

Then close and reopen VS Code, so it sees the new tools. Check them:

```powershell
git --version
node --version
aws --version
terraform -version
gh --version
```

Expected: `aws-cli/2.42.x ...`, `Terraform v1.17.2`, `gh version 2.105.x ...`. We check these together in session 1.

Do not install fnm or a new Node version yet. That choice is part of stage 1.

## 3. Git settings found on this laptop

| Setting | Found | Why it matters | When we fix it |
|---|---|---|---|
| `init.defaultBranch` | `master` (Git for Windows default) | The course uses `main` | Session 1 |
| `user.name` and `user.email` | not set | Git refuses to commit without them | Session 1 |
| `core.autocrlf` | `true` | Windows line endings (CRLF) differ from the Linux line endings (LF) that CI uses | Session 1, with a `.gitattributes` file |

About `user.email`: your repository will be public, and every commit shows its email address. GitHub gives you a private "noreply" address for this. Find it on GitHub under Settings → Emails, after you turn on "Keep my email addresses private".

## 4. Which terminal to use

CI runs on Linux, in bash. The commands in this course are written for bash. You have two choices.

- **Git Bash in VS Code (recommended).** Your commands then look like the ones CI runs. To make it the default: Ctrl+Shift+P → "Terminal: Select Default Profile" → Git Bash.
  - One trap: Git Bash changes arguments that start with `/` into Windows paths. When a command needs a path such as `/index.html`, put `MSYS_NO_PATHCONV=1` in front of the command.
- **PowerShell 5.1.** It works, with three differences:
  - `curl` is a different tool here (`Invoke-WebRequest`). Type `curl.exe` instead.
  - `&&` does not work.
  - Quoting JSON is harder.

## 5. Accounts

**GitHub**
- Turn on two-factor authentication.
- Settings → Emails: turn on "Keep my email addresses private" and "Block command line pushes that expose my email".

**AWS**
- **Your account is on the free plan** (you told the tutor on 2026-11-25). Before session 1, open Billing and Cost Management → Home. Note your credit balance and the date the plan ends. The course needs a few weeks.
- If you already have an account: have the root email, the password and your MFA device ready for stage 0.
- If you need a new account: AWS asks you to choose a plan when you sign up.
  - **Free plan:** $100 in credits, and up to $100 more for small tasks. You cannot be charged. It lasts 6 months or until the credits run out. Then the account closes unless you upgrade (you get 90 days). Some services are not available. Credits cannot pay for a domain.
  - **Paid plan:** every service, pay as you go. You get the same credits.
  - For this course, the free plan covers everything except buying a domain (stage 6, optional). You can upgrade later. Treat the upgrade as one-way.
- Do not create access keys for this course. Stage 0 sets up a sign-in that needs none.
- Never paste a password, key or token into the chat.

## 6. What the course costs (checked 2026-11-24)

In session 1 the tutor asks whether you want the optional domain and WAF. These are the prices:

| Item | Cost |
|---|---|
| The site itself (S3, CloudFront, alarms, logs), with no domain and no WAF | About $0–1 a month. Most of it fits inside AWS's always-free allowances |
| Domain (stage 6, optional) | `.com` $16 a year, `.click` $3, `.link` $5. Not refundable. Plus $0.50 a month for the DNS zone |
| WAF (stage 11, optional) | About $9 a month for each environment that has it on, plus $0.60 per million requests. It is charged by the hour, so one day on `dev` for the test costs about $0.30 |

Your choice (2026-11-25): a budget of a couple of dollars a month, on the free plan. WAF for real for a day or two on `dev`, paid from credits. The domain is decided at stage 6; a cheap domain from another registrar fits the budget. See `DECISIONS.md` D-002.

Details and sources are in `RESEARCH.md`.
