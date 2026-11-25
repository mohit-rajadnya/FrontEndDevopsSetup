# Progress

Current stage: 0
Pace: fast (chosen in session 1, 2026-11-25; DECISIONS.md D-004)
Region: S3 in ap-south-1 (Mumbai); CloudFront's helpers and the log bucket in us-east-1 (DECISIONS.md D-003)
Last session: 2026-11-25 (session 1, still going) — Pace chosen: fast (D-004). Accounts checked: the free plan ends 2026-11-30, and an EC2 instance and Redshift (or RDS) use about $1.60 of credits a day. Tools installed and checked. Git set up (default branch `main`, noreply email, `.gitattributes`, `.gitignore`, `git init`). All course files go public (D-006). Next: first commit, then the GitHub repository, then stage 0.

| Stage | Status | Proof seen | Notes |
|---|---|---|---|
| 0 | not started | no | Account safety net |
| 1 | not started | no | The small app |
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
- **The free plan ends on Mon 2026-11-30** (from the learner's console). The cost decision is on Thu 2026-11-26, at the learner's request. Question 4 (domain and WAF) is confirmed in the same talk.
  - The learner leans towards B: upgrade by Sunday, finish 1–2 days after the 29th, then close the AWS account.
  - A: stay on the free plan; the account closes on the 30th.
  - B: upgrade to the paid plan before the 30th. Permanent. The credits stay until 2027-06-01.
- **Time:** 3–4 hours in total until Friday (the tutor's reading of the learner's answer), then 5 hours a day on Sat 28 and Sun 29. Realistic finish: Mon 30 Nov or Tue 1 Dec.
- **Credits on 2026-11-25:** $67.09 estimated remaining. About $39 used in November so far: EC2 and Redshift, the learner says. Read the bill by service tomorrow.
- **GitHub:** two-factor authentication is not on yet. The learner will turn it on, before stage 7 at the latest. The private email setting is needed before the first commit.
