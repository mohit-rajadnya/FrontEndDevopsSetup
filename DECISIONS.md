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
| Budget amount and alert levels | Stage 0 | The learner's limit is a couple of dollars a month (D-002) |
| Node version, and how the laptop follows the pin | Stage 1 | |
| Lint and TypeScript: oxlint with TypeScript 7, or ESLint with TypeScript 6 | Stage 1 | |
| Exact versions in `package.json`, or ranges plus the lock file | Stage 1 | |
| How GitHub settings are kept: UI, JSON with `gh api`, or Terraform | Stage 3 | |
| How `prod` buckets are protected from destroy | Stage 5 | |
| CloudFront price class: 100 (no India) or 200 (with India) | Stage 5 | The learner is in India |
| Domain: a cheap domain from another registrar, or theory | Stage 6 | D-002 |
| The `plan` role and the state lock | Stage 7 | |
| How old hashed files are cleaned up | Stage 10 | |
| Smoke test: curl only, or a real browser | Stage 10 | |
| Alarm thresholds | Stage 11 | |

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
