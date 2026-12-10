# Research notes

Facts the course depends on, checked on **2026-11-24**.

Versions, prices and limits change. Before you use a fact that is more than about 30 days old, check it again and update its date here.

## How to check again quickly

| Fact | How |
|---|---|
| Latest release of an action | The repository's Releases page |
| Commit SHA of an action tag | `git ls-remote https://github.com/actions/checkout refs/tags/v7.0.1` (no login needed) |
| Latest npm package | `npm view vite version` |
| Terraform | https://releases.hashicorp.com/terraform/ |
| AWS provider | https://registry.terraform.io/providers/hashicorp/aws/latest |
| Node.js release lines | https://github.com/nodejs/Release |
| AWS prices | The service's pricing page (see Sources) |

## 1. Tools

| Tool | Latest | Notes |
|---|---|---|
| Git for Windows | 2.56.1 | |
| AWS CLI v2 | 2.42.2 | `aws login` needs 2.32 or later |
| Terraform | 1.17.2 (2026-11-11) | 1.16.7 is the previous line |
| GitHub CLI | 2.105.0 | |
| fnm | 1.39.0 | winget id `Schniz.fnm` |
| tenv (Terraform version manager) | 4.16.9 | optional |

## 2. GitHub Actions to pin

Checked again on **2026-11-28** for stage 2: `actions/checkout` v7.0.1 and `actions/setup-node` v7.1.0 are still the latest releases, with the same SHAs (`git ls-remote`). `ubuntu-latest` is still Ubuntu 26.04 (runner-images README). The repository's Actions settings, read with `gh api`: Actions on, all actions allowed, `sha_pinning_required: false`, default token permission `read`.

Pin each action to its full commit SHA, and keep the version in a comment:

`uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1`

| Action | Version | Commit SHA | From the release notes |
|---|---|---|---|
| actions/checkout | v7.0.1 | `3d3c42e5aac5ba805825da76410c181273ba90b1` | v6 keeps credentials in a separate file. v7 refuses to check out fork PR code in `pull_request_target` and `workflow_run` |
| actions/setup-node | v7.1.0 | `949feb2413d6458794dcd2491c4babbbce0c15c1` | v6 limits automatic caching to npm. The v7 docs warn about cache poisoning and suggest restore-only caches where it matters |
| actions/cache | v6.1.0 | `55cc8345863c7cc4c66a329aec7e433d2d1c52a9` | |
| actions/upload-artifact | v7.0.2 | `cf430e030ddbb5b0abf93d22962f4752f3646cd9` | v7 can upload one file without zipping it (`archive: false`) |
| actions/download-artifact | v8.0.2 | `9000827ccba6bdab643e8b6fd33ac0654aef8333` | v8 fails on a hash mismatch by default |
| aws-actions/configure-aws-credentials | v6.3.0 | `e1253824e5c10ff9df46874f81ed3ec929e19cfd` | v5: stricter true/false inputs, and `allowed-account-ids`. v6: runs on Node 24 |
| hashicorp/setup-terraform | v4.0.1 | `dfe3c3f87815947d99a8997f908cb6525fc44e9e` | v4 runs on Node 24 |
| actions/dependency-review-action | v5.0.1 | `bbc44d14a204704ccc493733616cd1e93a0321ec` | stage 13 |

All eight tags point straight at commits (lightweight tags), so these SHAs are the ones to use.

**Runner image.** GitHub moved `ubuntu-latest` from Ubuntu 24.04 to 26.04 between 19 October and 19 November 2026. Pin `ubuntu-26.04`. Then the next move cannot change your build without a commit.

## 3. Terraform

- Terraform 1.17.2.
- AWS provider `hashicorp/aws` 6.74.0, published 2026-11-23. A release that is one day old may still get a quick fix. Check again at stage 4.
- GitHub provider `integrations/github` 6.13.0. Needed only if GitHub settings are managed with Terraform.
- **State locking.** The S3 backend locks with a lock file in the bucket (`use_lockfile = true`). The old DynamoDB lock table is deprecated, so the bootstrap does not need one.
- **Lock file platforms.** `.terraform.lock.hcl` records provider checksums. A lock file made only on Windows may not match Linux in CI. `terraform providers lock -platform=windows_amd64 -platform=linux_amd64` records both.

**Checked again on 2026-12-01 for stage 4** (registry API, HashiCorp checkpoint API, changelogs, provider docs at tag v6.74.0):
- Terraform 1.17.2 (released 2026-11-11) and `hashicorp/aws` 6.74.0 (2026-11-23) are still the latest. The laptop has Terraform 1.17.2 and AWS CLI 2.42.2.
- **`aws login` with Terraform:** the S3 backend supports it from Terraform 1.15 (Terraform changelog: "backend/s3: Support authentication via `aws login`", #37976). The provider: issue #45316 ("Support AWS CLI v2.32.0+ 'aws login' credentials") was closed as completed on 2025-12-05. A blog names provider 6.23.0 as the first version with support; the provider changelog has no line for it. Open issue #45817: profiles that chain roles with `source_profile` work in the CLI but fail in Terraform. Our `default` profile uses `login_session` directly, so it is not affected. **Confirmed on 2026-12-02:** the first `terraform plan` in `infra/bootstrap` (Terraform 1.17.2, provider 6.74.0) ran with the `aws login` session of `mohit-admin`, with no workaround.
- **2026-12-07:** Terraform 1.17.3 is out (seen in `terraform version`'s update notice). Every folder stays on 1.17.2 for now; upgrading is stage 13 upkeep.
- **Provider 6.x has a `region` argument on every resource** ("Defaults to the Region set in the provider configuration"). For the us-east-1 parts (stages 6 and 11), this can replace the second, aliased provider. Decide then.
  - **Checked 2026-12-09 for stage 6** (provider docs at tag v6.74.0): `aws_acm_certificate` and `aws_acm_certificate_validation` both have `region`. The validation's default `create` timeout is 75m. In `viewer_certificate`, the ACM certificate "must be in US-EAST-1"; `ssl_support_method` is `vip`, `sni-only` or `static-ip`, and `vip` "may incur extra charges"; `minimum_protocol_version` defaults to `TLSv1` and only applies with our own certificate. Used in stage 6 (D-027).
  - A data source that reads a resource with pending changes is read during apply, not during plan. So `aws_iam_policy_document.site` (it reads the distribution's ARN) makes the bucket policy show as "updated in-place" whenever the distribution changes, though the policy text stays the same (seen in stage 6's `dev` plan).
- **`aws_s3_bucket`** (since 6.23.0): sends tags in the create request and uses the S3 Control tagging APIs (`s3:TagResource`, `s3:UntagResource`, `s3:ListTagsForResource`) when allowed, and falls back to the old bucket tagging APIs otherwise. New argument `bucket_namespace`: `global` (default) or `account-regional`.
- **SSE-C blocked by default:** since April 2026, S3 blocks uploads with customer-provided keys (SSE-C) on new buckets. `aws_s3_bucket_server_side_encryption_configuration` has `blocked_encryption_types` (`SSE-C` or `NONE`) to manage it.
- **Versioning:** the provider docs repeat AWS's advice to wait 15 minutes after first turning versioning on before writing objects. The state move (part 4) happens after the merge and apply, so it waits naturally.
- **Account regional namespace** (S3 user guide, "Namespaces for general purpose buckets"; launched 2026-03-12): names end with `-<12-digit account ID>-<region>-an`, and only that account can create them. "Creating buckets in your account regional namespace is a security best practice." In the global namespace, "after you delete a bucket ... another AWS account in the same partition can use the same bucket name ... and can therefore potentially receive requests intended for the deleted bucket." The suffix counts towards the 63 characters; in `ap-south-1` it is 27 characters, which leaves 36 for the prefix. Not available in Middle East (Bahrain) and (UAE).

## 4. Node.js

Checked again on **2026-11-28** (https://nodejs.org/dist/index.json): 24.22.3 (2026-11-10, a security release, npm 11.19.1) is still the newest 24.x. It is pinned in `app/.nvmrc` (D-016). fnm 1.39.0 is still the latest, and it works in Git Bash on Windows since 1.34 (fnm issue #390).

| Line | Status on 2026-11-24 | Latest | End of life |
|---|---|---|---|
| 26 "Lithium" | Active LTS since 2026-10-28 | 26.13.1 | 2029-04-30 |
| 24 "Krypton" | Maintenance LTS since 2026-10-20 | 24.22.3 | 2028-04-30 |
| 22 "Jod" | Maintenance LTS | 22.23.5 | 2027-04-30 |

- From Node 27 (April 2027) there is one major release a year, and every release becomes LTS. Node 26 is the last release under the old odd/even model.
- The laptop has 24.19.0. It works with every library in section 5, but it is behind on security fixes.

## 5. App libraries (stage 1)

What `npm create vite@latest` (create-vite 9.3.4) gives for the `react-ts` template today:

- Vite 8, `@vitejs/plugin-react` 6, React 19.3 and TypeScript 7.0, the new native compiler.
- **oxlint** as the linter. No ESLint.
- No test setup.
- `build` runs `tsc -b && vite build`.

| Package | Latest | Notes |
|---|---|---|
| vite | 8.3.8 | Node ^20.19 or >=22.12 |
| react, react-dom | 19.3.1 | |
| react-router | 8.5.2 | v8 shipped 2026-06-17. Use the `react-router` package; `react-router-dom` is gone. Needs Node >=22.22 and React >=19.2.7 |
| typescript | 7.0.2 | Native compiler. **No programmatic API until 7.1**, so tools that need the API, such as typescript-eslint, do not work with it |
| typescript (6.x) | 6.0.3 | The newest line that typescript-eslint supports |
| typescript-eslint | 8.74.0 | Requires `typescript >=4.8.4 <6.1.0` |
| eslint | 10.15.0 | |
| oxlint | template asks for `^1.90.0` | |
| vitest | 5.1.1 | Node ^22.12, ^24 or >=26 |
| jsdom | 31.0.1 | Node ^22.22.2, ^24.15 or >=26 |
| @testing-library/react | 16.3.3 | |
| @testing-library/user-event | 14.6.13 | |
| @testing-library/jest-dom | 8.0.0 | Now made for Vitest 5 (requires `vitest >=5 <6`) |

**Re-checked 2026-11-27 with `npm view`** (for the learner's choice of ESLint and TypeScript 6, D-012):
- create-vite 9.4.0 has a `--eslint` flag ("use ESLint instead of Oxlint, only for React templates"). With `--template react-ts --eslint` it gives `typescript ~6.0.3`, `eslint ^10.15.0`, `@eslint/js ^10.0.1`, `typescript-eslint ^8.73.0`, `eslint-plugin-react-hooks ^7.1.1`, `eslint-plugin-react-refresh ^0.5.8`, `globals ^17.14.0`, `vite ^8.4.0`, `@vitejs/plugin-react ^6.3.0`, `@types/node ^26.6.6`.
- Latest: vite 8.4.0, react-router 8.5.3, vitest 5.1.2, typescript-eslint 8.74.0, @types/react 19.3.3, @types/react-dom 19.3.0. `@types/node` for Node 24: 24.19.4.
- Peer ranges: typescript-eslint 8.74.0 needs `eslint ^8.57 || ^9 || ^10` and `typescript >=4.8.4 <6.1.0`. eslint-plugin-react-hooks 7.1.1 and eslint-plugin-react-refresh 0.5.8 accept ESLint 10. ESLint 10 and @eslint/js 10 need Node `^20.19.0 || ^22.13.0 || >=24`.
| prettier | 3.10.1 | |
| @playwright/test | 1.65.1 | Only if a smoke test uses a real browser |

## 6. AWS prices (us-east-1, list prices in USD)

| Service | Price | Source |
|---|---|---|
| CloudFront, always free each month | 1 TB out, 10 million HTTP and HTTPS requests, 2 million CloudFront Functions runs | CloudFront pay-as-you-go page |
| CloudFront above that | HTTPS: $0.0100 per 10,000 requests. Data: $0.085 per GB (North America and Europe) | same |
| CloudFront invalidations | First 1,000 paths a month free, then $0.005 a path | same |
| CloudFront Functions | $0.10 per million runs | same |
| CloudFront price classes | Price Class 100: US, Mexico, Canada, Europe, Israel, Türkiye. Price Class 200 adds Asia (including India), the Middle East and Africa. "All" adds South America and Australia. Inside the free allowance the bill is the same (checked 2026-11-25) | same |
| CloudFront access logs to S3 | No delivery charge. You pay for S3 storage. Parquet output costs extra | same |
| S3 to CloudFront transfer | Free | same |
| ACM certificates for CloudFront | Free. Public certificates, exportable ones included: "No additional charge" (checked again 2026-12-09) | same, and the ACM pricing page |
| CloudFront custom certificates | `sni-only`: free. `vip` (dedicated IP addresses): "may incur extra charges" (provider docs, 2026-12-09) | provider docs |
| WAF | $5 per web ACL a month and $1 per rule or rule group a month, both charged by the hour. $0.60 per million requests | WAF pricing page |
| Route 53 hosted zone | $0.50 a month (first 25 zones). Not prorated: charged when the zone is created and on the first day of each month. Free if deleted within 12 hours, but its queries still bill (checked again 2026-12-09) | Route 53 pricing page |
| Route 53 queries | $0.40 per million (first billion a month). Alias queries to CloudFront are free (checked again 2026-12-09) | same |
| Domains (after the July 2026 price change) | A year: `.click` $3, `.link` $5, `.com` $16, `.org` $16, `.net` $17, `.dev` $17, `.xyz` $19, `.cloud` $26, `.site` $28, `.online` $28 | Two price trackers that agree (the AWS price list PDF could not be read here). Checked again 2026-12-07 with the official API (`aws route53domains list-prices --tld <tld> --region us-east-1`): `.click` $3, `.link` $5, `.com` $16, renewal the same |
| Domain refunds | None: "Domain name registrations and renewals are not refundable" | Route 53 developer guide |
| AWS Budgets | Watching budgets and alerts is free. Action-enabled budgets: the first two are free, then $0.10 a day each | Budgets pricing page |
| CloudWatch, always free each month | 10 custom metrics and alarms. 5 GB of log ingestion and 5 GB of log storage (checked 2026-11-25) | AWS Free Tier page and CloudWatch pricing page |
| S3 Standard in Mumbai (`ap-south-1`) | Storage: $0.025 per GB-month (first 50 TB). PUT, COPY, POST and LIST: $0.005 per 1,000. GET and all other requests: $0.004 per 10,000 (checked 2026-12-01) | AWS Price List API (`aws pricing get-products --service-code AmazonS3`, location "Asia Pacific (Mumbai)") |
| SNS email notifications | First 1,000 email deliveries a month free, then $2.00 per 100,000 (checked 2026-12-07) | SNS FAQ |
| Not checked yet | Alarms above the free 10: about $0.10 each a month | Check at stage 11 |

**This course with no domain and no WAF:** about $0–1 a month. Storage is a few MB. Traffic stays inside the free allowances. Four alarms fit inside the free ten.

**Our WAF design** (core rule set, known bad inputs, IP reputation list, one rate rule): $5 + 4 × $1 = about $9 a month for each environment that has it on. One day on `dev` costs about $0.30.

**A domain for the first year:** `.com` $16 + 12 × $0.50 for the zone = about $22. `.click` $3 + $6 = about $9. The zone is paid from credits; the registration (and any tax) goes on the card.

**Free subdomain services** (checked 2026-12-07): is-a.dev allows NS records only when its supported record types are not enough, only after you have had an is-a.dev subdomain for 30 days, and case by case. So it can't delegate a Route 53 zone for this course.

**More domain facts** (checked 2026-12-07 for stage 6):
- Route 53's cheapest endings, from the price API: `.click` $3, `.link` $5, then `.fyi`, `.eu`, `.in` and `.me.uk` at $8. Renewal costs the same.
- Privacy protection (contact details hidden in WHOIS): supported for `.click`, not for `.in` (Route 53's TLD pages).
- `.click` reputation: Spamhaus has listed it among the most abused endings since 2016 (fourth worst in 2016; 127,430 abuse-linked domains in Q2 2023). Some company networks and mail filters block it. Fine for a course site.
- Free options:
  - eu.org is free and delegates, but approval takes weeks to months by forum reports, with some still waiting after years.
  - DigitalPlat (`dpdns.org`, `qzz.io`) is free and delegation-only, but its `us.kg` namespace was suspended for abuse, which takes every name under it down.
- `frontend-devops.click` was available (`check-domain-availability`).
- Under $1, outside AWS:
  - Numeric `.xyz` names of 6 to 9 digits (the registry's "1.111B class") cost $0.99 a year, renewal included (gen.xyz pricing page). Registrars set their own price, so check the cart.
  - First-year promos on `.xyz`, `.site` and `.online` cost $0.75–$1, but renew at $10–40.
  - Generic endings carry an ICANN fee of $0.20 a year. Some registrars include it in the price; others add it at checkout.
  - Sources: [gen.xyz pricing](https://gen.xyz/pricing), [tldmon .xyz guide](https://tldmon.com/guides/cheapest-xyz-domain-registrars), [Porkbun cost calculator](https://porkbun.com/about/domain-cost-calculator/xyz), [LowEndBox](https://lowendbox.com/blog/looking-for-a-cheap-domain-and-dont-care-about-the-tld).
- Namecheap's cart (2026-12-08): a 9-digit `.xyz` for $0.85, renewal $0.85 a year, labelled "PREMIUM" (the registry's price tier), with free privacy.
- Registry lookups for `.xyz`: RDAP at `https://rdap.centralnic.com/xyz/domain/<name>`. It shows the status, dates, registrar and name servers; contact data is redacted.
- The `.xyz` registry's own servers (`y.nic.xyz` and others) answer with the delegation, cache-free: `nslookup -type=NS <name> y.nic.xyz`. On 2026-12-09 they gave Namecheap's `dns1/dns2.registrar-servers.com` with TTL 3600 (1 hour); Namecheap's servers give TTL 1800. So after a name server change, resolvers may keep the old answer for up to about an hour.
- No source says AISPL (India) accounts can't register domains. Some new accounts hit a verification hold; the fix is a free Billing support case ("Domain Registration Issue").
- Sources:
  - Route 53 docs: [.click](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/click.html), [TLDs without privacy protection](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/privacy-protection-tld-support.html), [registering a domain](https://github.com/awsdocs/amazon-route53-docs/blob/master/doc_source/domain-register.md)
  - [Spamhaus TLD statistics](https://spamhaus.org/statistics/tlds)
  - [eu.org approval thread](https://forum.infinityfree.com/t/time-taken-to-get-eu-org-domain-approval/92362)
  - [DigitalPlat FreeDomain README](https://raw.githubusercontent.com/DigitalPlatDev/FreeDomain/main/README.md)
  - [re:Post: registration blocked on a new account](https://repost.aws/questions/QU6OG4FK23Rjice3FEteu-jg/cannot-register-domain-in-route-53-support-case-unanswered-for-7-days-on-a-new-account)

## 7. AWS account facts

- **Account plans** (for accounts created after 15 July 2025):
  - Free plan: $100 credits at sign-up and up to $100 more for small tasks. It lasts 6 months or until the credits are used. No charges. Some services are not available. The account closes at the end unless upgraded (90 days to upgrade).
    - When it ends (checked 2026-11-25): "your account closes automatically, and you lose access to your resources and data." AWS keeps the content for 90 days, then permanently deletes the account and all its resources. Upgrading within those 90 days keeps the account.
    - After an upgrade (Free Tier FAQ, checked 2026-11-25): "your remaining Free Tier credits will automatically apply to future AWS bills until they expire. Free Tier credits expire 12 months after you create your account." Other FAQ answers say 6 months; the learner's console shows 12 months. "You will be automatically charged for any usage beyond the credit balance or when you access a service where credits don't apply." Spend limit (FAQ Paid plan Q2, checked 2026-11-26): "When you upgrade to a Paid plan, you can set a monthly spend limit for your project starting at $20." Notifications at 50%, 75% and 90%. "If your project reaches its spend limit, AWS will pause your project and stop its resources until the next month, unless you increase the spend limit." Optional "early cost controls" can stop new launches or pause idle or expensive resources. The FAQ does not say whether credits or taxes count towards the limit, or what it costs.
    - The upgrade cannot be undone: "No, you cannot downgrade your Paid plan to the Free plan."
    - Sign-up: "A payment method isn't required to sign up for most new customers." So a free-plan account may have no card on file.
    - Credits never pay for (Promotional Credit Terms, last updated 2026-09-24, re-read 2026-12-07): Amazon Mechanical Turk, AWS Managed Services, some Support plans, AWS Marketplace, Professional Services, Training and Certification, Route 53 domain registration or transfer, cryptocurrency mining, upfront fees for Savings Plans and Reserved Instances, and "any other Services as may be designated by your AWS contracting entity". WAF, CloudFront, CloudWatch, SNS, ACM and Route 53 hosted zones and queries are not named, so credits pay for them.
    - Taxes: "Promotional Credit will not be applied against any sales, use, gross receipts, or similar transaction-based taxes." Check whether the learner's bills show tax (GST in India).
    - Not found: whether AWS warns by email before the free plan ends.
    - **Eligibility** (Free Tier FAQ, checked 2026-12-01): "The Free plan and Free Tier credits are available only to new AWS customers." And: "if you have an existing AWS account or have previously had one, you will be ineligible for the Free plan or Free Tier credits." So a second account for the same person should expect the paid plan and no credits. The FAQ doesn't say how AWS checks this.
    - The FAQ's wording on 2026-12-01 for the end of the plan: "AWS suspends your account and any associated projects"; the data is kept for 90 days; upgrading reopens the account; after 90 days AWS "will permanently erase your AWS account and all its content."
  - Paid plan: all services.
  - Joining AWS Organizations upgrades a free-plan account to paid automatically.
  - **Read from this account on 2026-11-29** (`aws freetier get-account-plan-state --region us-east-1`): plan `FREE` and `ACTIVE`, credits $63.5972, `accountPlanExpirationDate` 2026-12-01T18:29:13Z, which is Tue 1 Dec, 11:59 pm India time. That is later than the 2026-11-30 assumed earlier.
  - **Read again on 2026-12-01, after the upgrade:** `PAID` and `ACTIVE`, credits $63.597195. The response has no `accountPlanExpirationDate` any more. `aws budgets describe-budgets` showed only the three old `shiptrack-*` budgets, so the upgrade added no budget.
  - **Upgrading as the IAM admin:** the console blocked `mohit-admin`, although `aws iam simulate-principal-policy` says `freetier:UpgradeAccountPlan` is allowed. The probable cause is the account setting "IAM user and role access to Billing information": it is off by default, only root can turn it on, and until then no IAM identity can use the Billing console. The learner did not share the exact message, so this is not confirmed.
  - **Redshift on the free plan:** Redshift and Redshift Serverless calls return `OptInRequired` or `SubscriptionRequiredException` ("needs a subscription for the service") in every region, so no Redshift resource can exist.
- **What the free plan supports** (checked 2026-11-25): S3, CloudFront (but not Lambda@Edge), WAF (but not Shield), Route 53 (domain registration is not mentioned), ACM (but not exportable certificates), IAM, CloudWatch and CloudWatch Logs, SNS, Budgets and CloudTrail. Multi-Region and cross-Region features are not supported. Free-plan accounts "only have Always Free offerings active"; other usage is paid from credits. Credits cannot pay for a domain.
- **`aws login`.** The AWS CLI can use your console sign-in to get short-term credentials. No access keys. The CLI refreshes them for up to 12 hours. An IAM user needs the managed policy `SignInLocalDevelopmentAccess`. They are cached in `~/.aws/login/cache`. Switching accounts (CLI docs, checked 2026-12-01): if a profile's `login_session` doesn't match the new sign-in, the CLI asks you to confirm the switch ("Do you want to overwrite it ...? (y/n)"). With several console sessions open, you pick one in the browser. `--profile <name>` signs in to a named profile, or creates it. `aws logout` deletes the cached credentials (`--all` for every login profile).
- **Account IDs** (AWS Account Management reference, "View AWS account identifiers", checked 2026-12-01): "While account IDs, like any identifying information, should be used and shared carefully, they are not considered secret, sensitive, or confidential information." This repo holds the ID since D-021.
- **`aws login` after the upgrade (seen 2026-12-01):** the `default` profile's `login_session` named the root user (`arn:aws:iam::<account>:root`). Root had run `aws login` during the upgrade, and that replaced the admin session. The session had already expired. Before any Terraform run, check `aws sts get-caller-identity` shows `:user/mohit-admin`.
- **IAM Identity Center and AWS Organizations** are on AWS's list of services not supported on the free plan, "unless you Activate advanced AWS features". On the paid plan, Identity Center needs Organizations for AWS account access.
- **Budgets include credits by default** (`IncludeCredit` and `IncludeRefund` are true by default). While credits pay the bill, such a budget sees about $0 and never alerts. Untick credits to watch real usage.
- **Budget email recipients must verify** (seen 2026-11-27 in a banner on the Budgets console page): "Email recipients added on or after September 30, 2026 must verify their address before receiving budget notifications. Recipients added before that date are unaffected." So task 0.5's proof needs one extra step: click the verification link in the email AWS sends. The CLI (2.42.2) shows budgets with either the older `CostTypes` and `CostFilters` fields, or the newer `FilterExpression` field. `BillingViewArn` holds the account ID, so leave it out of any output that is pasted.
- **CloudFront flat-rate plans** (Free $0, Pro $15, Business $200, Premium $1,000 a month, since November 2025; checked again 2026-12-07). They bundle WAF, DDoS protection, DNS and more, with no overage charges: above the allowance, delivery "might be adjusted" instead of billed.
  - Free plan: 1 million requests and 100 GB a month; a WAF web ACL with up to 5 rules; always-on DDoS protection; the Route 53 hosted zone fee and DNS queries; CloudFront Functions; OAC to a private S3 bucket; 5 cache behaviours; one distribution and one apex domain per plan; 3 free plans per account.
  - Since the upgrade (D-007) this account can subscribe ("Free Tier accounts cannot use CloudFront Flat-Rate Plans"). Since September 2026 there is an API: PricingPlanManager, the CLI, and CloudFormation `AWS::PricingPlanManager::Subscription`. No Terraform resource was found.
  - Still not used in this course, because on the Free plan:
    - custom cache and response headers policies need the Business plan (our CSP needs a custom policy);
    - access logs and WAF logs need the Pro plan or higher (stage 11 needs logs);
    - the web ACL must stay attached, and a subscribed distribution can't be deleted until the plan is cancelled (teardown gets an extra step).

  They make a good stage 11 discussion: a cost choice a real small team might make.
- **CloudFront access logs.** "Standard logging (legacy)" needs ACLs on the log bucket ("Don't choose an Amazon S3 bucket with S3 Object Ownership set to bucket owner enforced"). "Standard logging (v2)" does not. Use v2, so every bucket keeps ACLs disabled.
- **Region rules for CloudFront.** These must be in us-east-1, whatever the main region: the ACM certificate that CloudFront uses, the WAF web ACL with scope `CLOUDFRONT`, CloudWatch alarms on CloudFront metrics (and the SNS topic they notify, in the same region as the alarm), and the standard logging v2 delivery source. This is why `COURSE.md` uses one region.
  - v2 logs can go to an S3 bucket in another region ("cross Region delivery"), but the API calls must be made in us-east-1 (checked 2026-11-25).
  - A CloudWatch alarm notifies an SNS topic in its own region. Cross-region alerting needs an extra hop (EventBridge or Lambda).
  - CloudTrail records changes to global services (IAM, CloudFront, Route 53) in us-east-1.
  - Mumbai is `ap-south-1`. `ap-south-2` is Hyderabad, an opt-in region that must be switched on first.

## 8. GitHub plan limits and behaviour

First checked on 2026-11-24. Checked again for stage 3 on **2026-11-29** (the block below). Check again before stage 7, as `CLAUDE.md` asks.

**Stage 3 re-check, 2026-11-29** (GitHub Docs: about rulesets, available rules, managing a merge queue, troubleshooting required status checks; REST pages for rules, Actions permissions and repositories):
- **Rulesets:** available in public repositories on GitHub Free (docs wording, via search). The rulesets API answers `[]` for this repo, not an upgrade error.
- **Merge queue:** "available in any public repository owned by an organization, or in private repositories owned by organizations using GitHub Enterprise Cloud." Not for a repo owned by a personal account, so stage 3 uses "require branches to be up to date" instead.
- **Required checks:** a check passes when it is `success`, `skipped` or `neutral`. A job skipped by `if:` reports success. A workflow skipped by a path, branch or commit-message filter leaves its checks "Pending" ("Waiting for status to be reported"), and the merge stays blocked. Checks from `workflow_dispatch` runs never count. A rule can pin a check to one app with `integration_id`; then a status with the same name from anyone else does not count. GitHub Actions' app id is `15368` (read from this repo's check runs).
- **Admins:** classic branch protection: "By default, the restrictions of a branch protection rule don't apply to people with admin permissions to the repository." Rulesets: only the bypass list bypasses (2026-11-24 check; today's pages did not restate it; the stage 3 proof confirms it).
- **REST shapes:** `POST /repos/{owner}/{repo}/rulesets`, later `PUT .../rulesets/{id}`. Fields: `name`, `target` (`branch`, `tag`, `push`), `enforcement` (`active`, `disabled`; `evaluate` is Enterprise only), `bypass_actors`, `conditions.ref_name.include` (`~DEFAULT_BRANCH`, `~ALL`), `rules`. `pull_request` requires all five of `required_approving_review_count` (0–10), `dismiss_stale_reviews_on_push`, `require_code_owner_review`, `require_last_push_approval`, `required_review_thread_resolution`; `allowed_merge_methods` (`merge`, `squash`, `rebase`) is optional. `required_status_checks` requires `strict_required_status_checks_policy` and `required_status_checks` (`context`, optional `integration_id`). Block force pushes is `non_fast_forward`; restrict deletions is `deletion`.
- `PUT /repos/{owner}/{repo}/actions/permissions`: `enabled` (required), `allowed_actions` (`all`, `local_only`, `selected`), `sha_pinning_required`. When it is on, every action must be pinned to a full commit SHA, GitHub's own included. Reusable workflows can still use a tag.
- `PUT /repos/{owner}/{repo}/actions/permissions/fork-pr-contributor-approval`: `approval_policy` is `first_time_contributors_new_to_github`, `first_time_contributors` or `all_external_contributors`.
- `PATCH /repos/{owner}/{repo}`: `allow_squash_merge`, `allow_merge_commit`, `allow_rebase_merge` (default true); `allow_auto_merge`, `delete_branch_on_merge`, `allow_update_branch` (default false). `squash_merge_commit_title` (`PR_TITLE`, `COMMIT_OR_PR_TITLE`) is required when `squash_merge_commit_message` (`PR_BODY`, `COMMIT_MESSAGES`, `BLANK`) is set. `use_squash_pr_title_as_default` is closing down.
- **This repo on 2026-11-29:** no ruleset and no classic protection. All three merge methods on, auto-delete off, `allow_update_branch` off, `sha_pinning_required: false`, fork PR approval `first_time_contributors`, default token `read`. The `gh` login has the scopes `repo`, `workflow`, `read:org` and `gist`.

- **Rulesets** are available in public repositories on GitHub Free. Repository admins are not exempt unless they are on the ruleset's bypass list.
- **Environments** on GitHub Free work in public repositories only.
  - Up to 6 required reviewers. One approval is enough.
  - "Prevent self-review" is optional. Leave it off when you are the only reviewer.
  - Wait timers and deployment branch and tag rules are available.
  - **By default, administrators can bypass environment protection rules.** Turn that off for `prod`, or the approval proves nothing.
- **Actions minutes.** Standard GitHub-hosted runners are free in public repositories. Larger runners are billed.
- **OIDC subject claim (important for stage 7).** Repositories created after 15 July 2026 get an *immutable* subject that includes numeric IDs.
  - GitHub's documented example: `repo:octo-org@123456/octo-repo@456789:ref:refs/heads/main`.
  - By the same pattern, a job in the `prod` environment should get `repo:OWNER@OWNER_ID/REPO@REPO_ID:environment:prod`, and a pull request `repo:OWNER@OWNER_ID/REPO@REPO_ID:pull_request`. GitHub does not show these two exactly, so confirm them at stage 7:
    - `gh api repos/OWNER/REPO/actions/oidc/customization/sub` shows `use_immutable_subject`;
    - `gh api repos/OWNER/REPO --jq '.id, .owner.id'` gives the two IDs;
    - a refused login shows the real subject in CloudTrail, in the `AssumeRoleWithWebIdentity` event.
  - Most tutorials show the old `repo:OWNER/REPO:...` form. It will not match a new repository.
- **OIDC audience for AWS:** `sts.amazonaws.com`. `configure-aws-credentials` sets it.
- **Pull requests from forks (checked 2026-11-29, GitHub docs: "Events that trigger workflows" and "Managing GitHub Actions settings for a repository"):**
  - "With the exception of `GITHUB_TOKEN`, secrets are not passed to the runner when a workflow is triggered from a forked repository."
  - "The `GITHUB_TOKEN` has read-only permissions in pull requests from forked repositories."
  - "By default, all first-time contributors require approval to run workflows." The setting is in Settings → Actions → General. Its options: first-time contributors who are new to GitHub; first-time contributors; all external contributors. With either first-time option, anyone who has had one commit or pull request merged no longer needs approval.
  - **Not stated anywhere in the docs we read:** whether a fork's `pull_request` run can request an OIDC token (`id-token: write`). The OIDC pages don't mention forks. The workflow-syntax page says fork runs have "any write permissions" changed to read only, but `id-token` has only `write` or `none`. Treat it as unverified. See `TUTOR-NOTES.md`, stage 7.

## 9. Still to check, at the stage that needs it

| Stage | Question |
|---|---|
| ~~4~~ | ~~S3 Standard price~~ Answered 2026-12-01: $0.025 per GB-month in Mumbai (section 6) |
| ~~4~~ | ~~Does Terraform read an `aws login` profile?~~ Answered 2026-12-01: yes, the S3 backend from Terraform 1.15 and the provider since December 2025 (section 3). Confirmed by a real plan on 2026-12-02. If it fails, the CLI docs' workaround is a second profile with `credential_process = aws configure export-credentials --profile <name> --format process` |
| ~~5~~ | ~~Can `prevent_destroy` take a variable in Terraform 1.17?~~ Answered 2026-12-07: no. Terraform 1.17.2 says "Variables not allowed" (tested with `terraform_data`). The site module uses two copies of the bucket resource, switched by `count` |
| ~~6~~ | ~~Which TLS security policy is the current recommended one?~~ Answered 2026-12-09 (CloudFront developer guide, "Supported protocols and ciphers between viewers and CloudFront"): the policies are SSLv3, TLSv1, TLSv1_2016, TLSv1.1_2016, TLSv1.2_2018, TLSv1.2_2019, TLSv1.2_2021, TLSv1.2_2025 and TLSv1.3_2025. Every TLSv1.2_* policy allows TLS 1.2 and 1.3. TLSv1.2_2025 is TLSv1.2_2021 without the ChaCha20 ciphers and the SHA-224 signature schemes. TLSv1.3_2025 allows TLS 1.3 only. The page recommends none. Chosen: TLSv1.2_2021 (D-027) |
| 7 | The exact immutable subject for `environment` and `pull_request` (section 8). Is `thumbprint_list` still optional on the OIDC provider in the AWS provider? |
| 9 | S3 conditional writes (`If-None-Match`), and a bucket policy that enforces them, so an artifact can never be overwritten. GitHub tag rules and "immutable releases" |
| 11 | CloudWatch alarm and SNS prices. The minimum limit and time windows of a WAF rate-based rule |
| 13 | Secret scanning and push protection defaults for public repositories |

## Sources

- Versions: each action's GitHub releases, the npm registry, `git ls-remote` (all on 2026-11-24)
- Terraform: https://releases.hashicorp.com/terraform/ and https://registry.terraform.io/providers/hashicorp/aws/latest
- S3 backend: https://developer.hashicorp.com/terraform/language/backend/s3
- Stage 4 checks (2026-12-01): https://registry.terraform.io/v1/providers/hashicorp/aws, https://checkpoint-api.hashicorp.com/v1/check/terraform, Terraform's CHANGELOG on the v1.15 branch, https://github.com/hashicorp/terraform-provider-aws/issues/45316 and /issues/45817, the provider docs at tag v6.74.0 (`website/docs/r/s3_bucket*.html.markdown`)
- S3 bucket namespaces: https://docs.aws.amazon.com/AmazonS3/latest/userguide/gpbucketnamespaces.html and https://aws.amazon.com/about-aws/whats-new/2026/03/amazon-s3-account-regional-namespaces
- Account IDs: https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-identifiers.html
- Node.js: https://github.com/nodejs/Release and https://nodejs.org/en/blog/announcements/evolving-the-nodejs-release-schedule
- TypeScript 7: https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/
- React Router 8: https://reactrouter.com/8.0.0/changelog
- Ubuntu 26 runner: https://github.blog/changelog/2026-09-17-ubuntu-26-generally-available-and-latest-migration
- CloudFront pay-as-you-go: https://aws.amazon.com/cloudfront/pricing/pay-as-you-go/
- CloudFront flat-rate plans: https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/flat-rate-pricing-plan.html and https://docs.aws.amazon.com/PricingPlanManager/latest/UserGuide/plans.html
- CloudFront logging: https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/standard-logging.html and https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/standard-logging-legacy-s3.html
- WAF: https://aws.amazon.com/waf/pricing/
- Route 53: https://aws.amazon.com/route53/pricing/ and https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/domain-register.html
- CloudFront TLS policies (2026-12-09): https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/secure-connections-supported-viewer-protocols-ciphers.html
- ACM pricing (2026-12-09): https://aws.amazon.com/certificate-manager/pricing/
- Provider docs at tag v6.74.0 (2026-12-09): `website/docs/r/acm_certificate.html.markdown`, `acm_certificate_validation.html.markdown` and `cloudfront_distribution.html.markdown` in https://github.com/hashicorp/terraform-provider-aws
- Domain prices (third party): https://costgoat.com/pricing/route-53-domains (updated 2026-10-20) and https://dev.classmethod.jp/en/articles/route53-tld-pricing-change-2026/
- AWS Budgets: https://aws.amazon.com/aws-cost-management/aws-budgets/pricing/ and https://docs.aws.amazon.com/aws-cost-management/latest/APIReference/API_budgets_CostTypes.html
- AWS account plans: https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/free-tier-plans.html and https://aws.amazon.com/free/free-tier-faqs/
- AWS Promotional Credit Terms: https://aws.amazon.com/awscredits/
- Free plan services: https://docs.aws.amazon.com/accounts/latest/reference/supported-services-sign-up-new.html and https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/tracking-free-tier-usage.html
- CloudWatch pricing: https://aws.amazon.com/cloudwatch/pricing/
- CloudFront flat-rate plans API (September 2026): https://aws.amazon.com/about-aws/whats-new/2026/09/cloudfront-flat-rate-pricing-plans-api/
- SNS email pricing: https://aws.amazon.com/sns/faqs/
- is-a.dev NS rules: https://docs.is-a.dev/faq/
- `aws login`: https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sign-in.html
- GitHub rulesets: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets and .../managing-rulesets/available-rules-for-rulesets
- GitHub required checks and merge queue (2026-11-29): https://docs.github.com/en/pull-requests/how-tos/merge-and-close-pull-requests/troubleshooting-required-status-checks and https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue
- GitHub REST (2026-11-29): https://docs.github.com/en/rest/repos/rules, https://docs.github.com/en/rest/actions/permissions and https://docs.github.com/en/rest/repos/repos#update-a-repository
- GitHub environments: https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments
- GitHub OIDC: https://docs.github.com/en/actions/reference/security/oidc, https://github.blog/changelog/2026-04-23-immutable-subject-claims-for-github-actions-oidc-tokens, https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws and https://docs.github.com/en/rest/actions/oidc
- GitHub Actions billing: https://docs.github.com/en/billing/concepts/product-billing/github-actions
