# Progress

Current stage: 1
Pace: fast (chosen in session 1, 2026-11-25; DECISIONS.md D-004)
Region: S3 in ap-south-1 (Mumbai); CloudFront's helpers and the log bucket in us-east-1 (DECISIONS.md D-003)
Last session: 2026-11-25/26 (session 1) — Pace chosen: fast (D-004). Accounts checked: the free plan ends 2026-11-30, and an EC2 instance and Redshift (or RDS) use about $1.60 of credits a day. Tools installed and checked. Git set up and first commit pushed to the public repo https://github.com/mohit-rajadnya/FrontEndDevopsSetup (all course files public, D-006). Next: stage 0, task 0.1 (read the bill by service), then the cost decision and question 4 (domain and WAF).
Session 2: 2026-11-27. Stage 0, tasks 0.1–0.5. The tutor's sweep found the real cost: a web stack in eu-north-1, not Redshift. The learner deleted it. No new budgets (D-010). Stage 0 done. Next: stage 1, starting with three decisions (Node version, lint and TypeScript, exact versions). Upgrade before Mon 2026-11-30.

**REMIND THE LEARNER FIRST, at the start of the next session (no later than Sun 2026-11-29):**
1. ~~Delete the resources that cost money~~ Done on 2026-11-27.
2. ~~The tutor checks every region with read-only commands~~ Done on 2026-11-27: nothing that costs money is left.
3. **Upgrade to the paid plan, with the $20 monthly spend limit. Must be done before Mon 2026-11-30 (D-007).** Before upgrading, the tutor runs the sweep once more.

Found by the tutor's read-only sweep on 2026-11-27 (all 17 regions): no Redshift (the account was never subscribed to it) and no RDS. The cost is in eu-north-1 (Stockholm), made in the console: Auto Scaling group `Web-ASG` (2 × t3.micro, desired 2), ALB `Web-ALB`, 2 Elastic IPs. Free leftovers: target group, launch template, the `shiptrack-tfstate-*` bucket (two empty state files) and the `shiptrack-tf-locks` DynamoDB table. The learner deleted the Auto Scaling group (with its instances and disks), the ALB and the Elastic IPs on 2026-11-27. A second sweep of all 17 regions found nothing left that costs money.

| Stage | Status | Proof seen | Notes |
|---|---|---|---|
| 0 | done (2026-11-27) | partly: the `sts` proof passed and its failure was seen; the budget email proof was skipped (D-010) | Account safety net. 0.1: no bill on the free plan. 0.2: root has MFA, no access keys. 0.3: IAM admin user, no MFA (D-008). 0.4: `aws login` done; the proof passed, and the failure after `aws logout` was seen. 0.5: three old budgets found (`shiptrack-*`, $1, $5 and $10). All show $0.00 used, although credits paid about $39 this month. The learner found why: they count credits as payment. Then the learner chose no new budgets (D-010). Check question (why no access key in GitHub secrets): answered well (safe: a long-lived key works for anyone who gets it). Teach-it-back done for the $0.00 budgets; the tutor corrected "null means off" to "null means the default, which is true" |
| 1 | in progress | no | The small app, in `app/` (D-014). Decisions: Node 24 (D-011), ESLint 10 + TypeScript 6 (D-012), exact versions (D-013). Part 1a: scaffold done (`create-vite@9.4.0 --eslint`). Part 1b: `.npmrc` and exact versions written; `npm install` done (the lock file holds the exact versions, checked by the tutor). Prediction on `vite@latest`: "old code might not compile". The tutor's first answer used a teaching reason; the learner rejected it (2026-11-28). The production answer: teams scaffold with `@latest`, because it runs once and existing code is protected by `package.json` and the lock file. Pin what runs on every build or deploy. Part 1c: tour of the generated files given. The `config.json` prediction was not answered; the tutor explained it as the production idea "build once, configure at deploy time" (2026-11-28). Next: Part 2, starting with `npm install react-router@8.5.3`. Not committed yet: the stage 0 notes and `app/`. The language note was given when the learner asked about alternatives to Vite: other bundlers change only the build step; Next.js with SSR turns `site.zip` into a container image and adds compute to stages 5, 10 and 11 |
| 2 | not started | no | CI on pull request |
| 3 | not started | no | Make CI required |
| 4 | not started | no | Terraform basics from the laptop |
| 5 | not started | no | The site module |
| 6 | not started | no | Domain, certificate, DNS. Decide at stage 6: cheap domain from another registrar, or theory (D-002) |
| 7 | not started | no | Keyless AWS login from GitHub |
| 8 | not started | no | Terraform in the pipeline |
| 9 | not started | no | Version, build once, store the artifact |
| 10 | not started | no | The deploy job |
| 11 | not started | no | Logs, alarms, WAF. WAF for real on `dev` for one or two days, from credits (D-002) |
| 12 | not started | no | Incident drills |
| 13 | not started | no | Upkeep and teardown |

## Drills done
(numbers only)

## Things to revisit
- **Upgrade to the paid plan before Mon 2026-11-30** (D-007, decided 2026-11-26). Order: close the other services (done 2026-11-27) → tasks 0.2–0.4 (done) → the tutor checks that nothing is left (done 2026-11-27, check again just before the upgrade) → upgrade with the $20 spend limit. Task 0.5: no new budgets (D-010). After the course, close the AWS account.
- **Flag costs that credits don't pay for** before the step that causes them (D-007): taxes, a domain registration, anything after the credits run out.
- **Time:** 3–4 hours in total until Friday (the tutor's reading of the learner's answer), then 5 hours a day on Sat 28 and Sun 29. Realistic finish: Mon 30 Nov or Tue 1 Dec.
- **Credits on 2026-11-25:** $67.09 estimated remaining. About $39 used in November so far: EC2 and Redshift, the learner says. The learner is closing them (2026-11-26). The free plan shows no bill to read.
- **GitHub:** two-factor authentication is not on yet. The learner will turn it on, before stage 7 at the latest. The private email setting is needed before the first commit.
