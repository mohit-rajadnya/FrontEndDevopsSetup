# Progress

Current stage: 2
Pace: fast (chosen in session 1, 2026-11-25; DECISIONS.md D-004)
Region: S3 in ap-south-1 (Mumbai); CloudFront's helpers and the log bucket in us-east-1 (DECISIONS.md D-003)

**How to teach this learner (set by the learner, 2026-11-28; also in the tutor's memory):**
- Explain every choice by what production teams actually do. Name course-only rules as course rules.
- Explain only what a DevOps engineer needs. No walkthroughs of app code. Keep messages short: the learner is short on time.
- DevOps code (workflows, Terraform, scripts) is the lesson: explain it piece by piece, but tightly.
- Optional teach-it-back at the end of a stage is fine, after the production understanding.
- At the end of every part, append that part to `DEVOPS-NOTES.md` in the fixed format (see "Things to revisit").

Last sessions:
- Session 1, 2026-11-25/26: pace chosen (fast, D-004). Tools installed. Git set up; first commit pushed to the public repo https://github.com/mohit-rajadnya/FrontEndDevopsSetup (all course files public, D-006).
- Session 2, 2026-11-27/28: **stages 0 and 1 done.** The tutor's sweep found the real cost (a console-made web stack in eu-north-1, not Redshift); the learner deleted it. No new budgets (D-010). Stage 1 built the app in `app/` in five parts, each committed and pushed (last commit `6d96cbe`). `DEVOPS-NOTES.md` created. **Next session: the AWS upgrade (below), then stage 2.**

**REMIND THE LEARNER FIRST, at the start of the next session (Sunday 2026-11-29, evening):**
1. ~~Delete the resources that cost money~~ Done on 2026-11-27.
2. ~~The tutor checks every region with read-only commands~~ Done on 2026-11-27: nothing that costs money is left.
3. **Upgrade to the paid plan, with the $20 monthly spend limit. Must be done before Mon 2026-11-30 (D-007).** Before upgrading: the learner runs `aws login`; the tutor reads the exact plan end time (`aws freetier get-account-plan-state --region us-east-1`, field `accountPlanExpirationDate`) and runs the sweep once more (read-only, all regions).

| Stage | Status | Proof seen | Notes |
|---|---|---|---|
| 0 | done (2026-11-27) | partly: the `sts` proof passed and its failure was seen; the budget email proof was skipped (D-010) | Account safety net. Root has MFA and no keys. Daily IAM admin user without MFA (D-008). `aws login` works. Three old `shiptrack-*` budgets include credits and guard money that reaches the card. Clean-up: the eu-north-1 stack (Auto Scaling group, 2 × t3.micro, ALB, 2 Elastic IPs) deleted; a sweep of all 17 regions found nothing left that costs money. Free leftovers: the `shiptrack-tfstate-*` bucket and the `shiptrack-tf-locks` table |
| 1 | done (2026-11-28) | yes: lint, typecheck, 14 tests and build pass on the laptop; `dist/` holds only static files; a broken test gave exit code 1 | The app in `app/` (D-014): Node 24 (D-011), ESLint 10 + TypeScript 6 (D-012), exact versions (D-013). Parts: 1 scaffold, 2 pages and routing, 3 the form, 4 config loading (`/build-info.json` from the build, `/config.json` from the deploy, D-015), 5 tests and the scripts `lint`, `typecheck`, `test`, `build`. Language note given (Next.js with server rendering would add compute to stages 5, 10 and 11). Stage question answered wrongly at first (a forgotten `config.json` shows `local` silently, not an error); explained |
| 2 | in progress (session 3, 2026-11-28) | no | CI on pull request. Versions checked again on 2026-11-28 (`RESEARCH.md` sections 2 and 4). Pieces: 1 Node pin, 2 triggers and permissions, 3 `checks` job, 4 `ci-success` job, 5 proof. **Piece 1 written:** `app/.nvmrc` = `24.22.3`, with fnm on the laptop (D-016); fnm installed and checks pass on 24.22.3. **Pieces 2–4 written** in `.github/workflows/ci.yml` (`defaults` moved into the `checks` job, because `ci-success` has no checkout). **Proof plan:** (a) learner's extra demo: `cache-dependency-path` removed on purpose, so the run goes red at "Set up Node", then restore it and see green; (b) the course proof: a failing test goes red, the fix goes green; then merge. CI steps need `working-directory: app` (D-014). The four scripts from stage 1 are the checks |
| 3 | not started | no | Make CI required. Check the current GitHub plan limits first |
| 4 | not started | no | Terraform basics from the laptop |
| 5 | not started | no | The site module |
| 6 | not started | no | Domain, certificate, DNS. Decide at stage 6: cheap domain from another registrar, or theory (D-002) |
| 7 | not started | no | Keyless AWS login from GitHub. GitHub 2FA must be on before this stage |
| 8 | not started | no | Terraform in the pipeline |
| 9 | not started | no | Version, build once, store the artifact |
| 10 | not started | no | The deploy job |
| 11 | not started | no | Logs, alarms, WAF. WAF for real on `dev` for one or two days, from credits (D-002) |
| 12 | not started | no | Incident drills |
| 13 | not started | no | Upkeep and teardown |

## Drills done
(numbers only)

## Things to revisit
- **Upgrade to the paid plan before Mon 2026-11-30** (D-007). The clean-up and sweep are done; check again just before the upgrade. After the course, close the AWS account.
- **[DEVOPS-NOTES.md](DEVOPS-NOTES.md)**, the learner's reference notes. **Format (set by the learner, 2026-11-28; follow it always):** for each stage and part, only (1) **Worked on**, one line; (2) **Know**, what a DevOps engineer should know, short bullets; (3) **Questions**, the learning questions the learner asked, with one-line answers. Very concise: no app internals, interview lines, index or command lists. Append each part's section when the part finishes. The learner may later want it as an HTML dashboard.
- **Design question for stage 9 or 10 (from 2026-11-28):** should the artifact carry the local default `config.json` at all? Today a forgotten write silently shows `local` (D-015, "Watch out"). The alternative is to remove `config.json` from the artifact, so a forgotten write fails loudly. Decide when the build and deploy jobs are written.
- **Flag costs that credits don't pay for** before the step that causes them (D-007): taxes, a domain registration, anything after the credits run out.
- **Time:** 5 hours a day at the weekend. Realistic finish: Mon 30 Nov or Tue 1 Dec.
- **Credits:** $64 remaining on 2026-11-27, expiring 2027-06-01. The cost that used them (about $1.60 a day) was deleted on 2026-11-27.
- **GitHub:** two-factor authentication is not on yet. The learner will turn it on before stage 7 at the latest.
