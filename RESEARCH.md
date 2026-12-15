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
| aws-actions/configure-aws-credentials | v6.3.2 (checked 2026-12-12) | `dc15517bef6b1d2dbba9c6871a971c61ecfbc08e` | v5: stricter true/false inputs, and `allowed-account-ids`. v6: runs on Node 24. v6.3.1 (2026-11-25): a proxy fix. v6.3.2 (2026-11-30): "explicitly disabling using existing creds works now". Lightweight tag; `v6` points at the same commit. v6.3.0 was `e1253824e5c10ff9df46874f81ed3ec929e19cfd` |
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
  - **Seen 2026-12-12:** the apply of that saved plan said `5 added, 1 changed`, not 2. During the apply, Terraform plans each resource again with the values it now knows. An update that turns out to change nothing becomes a no-op and is skipped and not counted (Terraform core allows "update → no-op" at apply time).
  - **ACM certificate lifetime and renewal (checked 2026-12-12, ACM user guide):** "ACM public certificates are valid for 198 days." `dev`'s certificate was issued 2026-12-10 and expires 2027-06-26. For 198-day certificates, ACM checks "at 45 days prior to expiration" (about 2027-05-12) that every validation CNAME is "present and accessible via public DNS" and that the certificate "is currently in use by an AWS service". Then it renews by itself. Older 395-day certificates renew 60 days before expiry. Background: CA/Browser Forum ballot SC-081 (adopted 2025) cuts the maximum lifetime of public TLS certificates from 398 days to 47 days, in steps from March 2026 to March 2029 (the page gives only the start and end points).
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
| Cost Explorer API | $0.01 per request (primary billing view); a custom billing view costs $0.01 per source. Hourly granularity is opt-in: about $0.01 per 1,000 usage records a month (checked 2026-12-14) | Cost Explorer pricing page |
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
    - Taxes: "Promotional Credit will not be applied against any sales, use, gross receipts, or similar transaction-based taxes." Check whether the learner's bills show tax (GST in India). Read on 2026-12-14: no tax line in November or in 1–13 December (see "Cost check on 2026-12-14" below).
    - Not found: whether AWS warns by email before the free plan ends.
    - **Eligibility** (Free Tier FAQ, checked 2026-12-01): "The Free plan and Free Tier credits are available only to new AWS customers." And: "if you have an existing AWS account or have previously had one, you will be ineligible for the Free plan or Free Tier credits." So a second account for the same person should expect the paid plan and no credits. The FAQ doesn't say how AWS checks this.
    - The FAQ's wording on 2026-12-01 for the end of the plan: "AWS suspends your account and any associated projects"; the data is kept for 90 days; upgrading reopens the account; after 90 days AWS "will permanently erase your AWS account and all its content."
  - Paid plan: all services.
  - Joining AWS Organizations upgrades a free-plan account to paid automatically.
  - **Read from this account on 2026-11-29** (`aws freetier get-account-plan-state --region us-east-1`): plan `FREE` and `ACTIVE`, credits $63.5972, `accountPlanExpirationDate` 2026-12-01T18:29:13Z, which is Tue 1 Dec, 11:59 pm India time. That is later than the 2026-11-30 assumed earlier.
  - **Read again on 2026-12-01, after the upgrade:** `PAID` and `ACTIVE`, credits $63.597195. The response has no `accountPlanExpirationDate` any more. `aws budgets describe-budgets` showed only the three old `shiptrack-*` budgets, so the upgrade added no budget.
  - **Cost check on 2026-12-14** (the learner asked before choosing how to run the rest of the course):
    - Credits $63.09256 (`PAID`, `ACTIVE`): $0.50 used since 2026-12-01.
    - The three `shiptrack-*` budgets: actual $0 (no money reached the card), December forecast $1.768 (a projection only).
    - Cost Explorer, grouped by service and record type (two calls, $0.02):
      - November (final): usage $42.88, all from the eu-north-1 stack deleted on 2026-11-27 (EC2 $16.08, VPC $12.36, load balancer $11.76, EC2-Other $2.69, S3 $0.0002). Credits paid all of it.
      - 1–13 December: usage $0.5075 (Route 53 $0.5035 for the zone and queries, S3 $0.002, AWS Payment Cryptography $0.002). Credits paid all of it. CloudFront: $0, inside the free allowance.
      - No `Tax` record type in either month. November was still the free plan; December is the first paid-plan month, so its final bill (early January) is the real answer on GST.
    - The Payment Cryptography cost comes from **AWS Resource Explorer**:
      - The indexes: us-east-1 (since 2026-11-06), eu-north-1, ap-south-1 (2026-12-09) and ap-northeast-1 (2026-12-12). The last two were made by AWS itself: CloudTrail shows `CreateIndex` by `AWSServiceRoleForResourceExplorer/onboarding`, invoked by `resource-explorer-2.amazonaws.com`.
      - Its indexer calls Payment Cryptography `ListKeys` and `ListAliases` a few times a day in regions where that service exists. Each call costs about $0.0002 (10 calls = $0.002 from 9 to 14 December), so about 1–2 cents a month.
      - Kept on: it costs nothing else. All four indexes are `LOCAL`, with no aggregator. The views in us-east-1 and ap-south-1 are not set as the default. So a search covers one region at a time (a second view for stage 13's search by tag).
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

First checked on 2026-11-24. Checked again for stage 3 on **2026-11-29**, and for stage 7 on **2026-12-12** (the two blocks below).

**Stage 7 re-check, 2026-12-12.** Sources: GitHub Docs (OIDC reference, manage environments, deployments and environments), the immutable-subject changelog, `gh api`, the AWS IAM user guide (OIDC providers, roles for OIDC, condition keys), the Route 53 guide (record set conditions), the Terraform S3 backend page, and the AWS service authorization reference (`servicereference.us-east-1.amazonaws.com/v1/<service>/<service>.json`).
- **This repository's subject**, from `gh api repos/mohit-rajadnya/FrontEndDevopsSetup/actions/oidc/customization/sub`: `use_immutable_subject: true`, prefix `repo:mohit-rajadnya@72739396/FrontEndDevopsSetup@1472735240`. The repository was made on 2026-11-26.
  - GitHub's docs show the immutable form only for branches (`repo:octo-org@123456/octo-repo@456789:ref:refs/heads/main`). We assume the classic suffixes `:environment:<name>` and `:pull_request` follow the prefix. The proof run confirms it.
  - The docs: `@` is the separator "because `@` cannot appear in GitHub usernames or repository names".
  - The subject is `pull_request` "only if the job doesn't reference an environment". A pull request job that names an environment gets `environment:<name>`.
- **Environments on GitHub Free:** public repositories only, and so are required reviewers, wait timers and deployment branch and tag rules.
  - Up to 6 reviewers, and one approval is enough. "Prevent self-review": "users who initiate a deployment cannot approve the deployment job, even if they are a required reviewer".
  - "By default, administrators can bypass the protection rules". The setting is "Allow administrators to bypass configured protection rules".
- **"Protected branches only" ignores rulesets.** The docs: "Only branches with branch protection rules enabled can deploy ... If no branch protection rules are defined for any branch in the repository, then all branches can deploy." Rulesets are not mentioned, and this repository uses only a ruleset (D-020). So our environments name `main` explicitly.
  - Custom rules use Ruby `File.fnmatch`, and a wildcard doesn't match `/`.
- **Environment secrets and variables:** a job "must follow any protection rules for the environment before running or accessing the environment's secrets". Every job that names an environment creates a deployment object. The docs mention no way to skip that.
- **Forks and OIDC:** still not mentioned. The OIDC page only says that, without `id-token: write`, "the OIDC JWT ID token cannot be requested".
- **AWS and GitHub OIDC:**
  - "Each IAM OIDC identity provider must use a unique URL" in an account.
  - For GitHub, AWS uses "our library of trusted root certificate authorities (CAs)". It falls back to the thumbprints only if it can't get the TLS certificate.
  - IAM checks that a GitHub trust policy has a `token.actions.githubusercontent.com:sub` condition whose value "is not solely a wildcard". Without it, creating the role fails.
  - **Read from this account (2026-12-12):**
    - The provider already exists: made 2026-08-26, no tags, `ClientIDList` `sts.amazonaws.com`, one thumbprint.
    - It is used by the role `github-actions-shiptrack`: `StringLike` `sub` = `repo:Manas-Rajadnya@195550427/shiptrack@1321421485:*`, which is another GitHub account's repository, any branch or pull request. The role has `AmazonEC2ReadOnlyAccess` and was last used 2026-08-26 (eu-north-1).
- **GitHub claims as condition keys:** AWS's condition-key page maps GitHub claims to `token.actions.githubusercontent.com:<claim>`: `actor`, `actor_id`, `job_workflow_ref`, `repository`, `repository_id`, `repository_owner_id`, `workflow`, `ref`, `environment` and `enterprise_id`. Its sample trust policy checks `ref = refs/heads/main`. It warns that policies relying "solely on mutable name-based claims (such as `repository` or `actor`)" could match unintended identities.
  - That page was read only partly (it is long). IAM Access Analyzer confirms the `ref` key: for a subject without a branch it warns `SPECIFIC_GITHUB_REPO_AND_BRANCH_RECOMMENDED` ("specify it in a token.actions.githubusercontent.com:ref condition key").
  - It also always adds a `CONFIRM_AUDIENCE_CLAIM_TYPE` suggestion: `aud` is single-valued, so don't use a `ForAnyValue`/`ForAllValues` qualifier. We don't.
- **Tags in IAM conditions** (service reference): CloudFront `distribution` and `function` accept `aws:ResourceTag`; `origin-access-control`, `response-headers-policy` and `cache-policy` don't. ACM `certificate` accepts it. Route 53 `hostedzone` doesn't. `CreateDistribution`, `RequestCertificate` and `ListHostedZones` take no resource (`*`). S3's `TagResource` and `ListTagsForResource` act on the `bucket`.
- **Route 53 record conditions:** `route53:ChangeResourceRecordSetsNormalizedRecordNames`, `...RecordTypes` and `...Actions`, all multi-valued.
  - Normalized names are lowercase, have no trailing dot, and escape characters other than a–z, 0–9, `-`, `_` and `.` as `\` plus a 3-digit octal code.
  - Types are uppercase. Actions are `CREATE`, `UPSERT` or `DELETE`.
  - The docs' examples use `ForAllValues:StringEquals`. `ForAllValues` is true when the key is missing, so we add a `Null` check.
- **Terraform S3 backend permissions:**
  - `s3:ListBucket` on the bucket ("At a minimum, this must be able to list the path where the state is stored").
  - `s3:GetObject` and `s3:PutObject` on the state key. "`s3:DeleteObject` is not required on the state file".
  - With `use_lockfile`: `s3:GetObject`, `s3:PutObject` and `s3:DeleteObject` on `<key>.tflock`.
  - Nothing on the page about read-only use or `-lock=false`.
- **AWS provider 6.74.0:**
  - `data "aws_iam_openid_connect_provider"` takes `arn` or `url` and returns `client_id_list`, `thumbprint_list` and `tags`.
  - `aws_iam_role_policies_exclusive` and `aws_iam_role_policy_attachments_exclusive` exist. An empty list removes everything that isn't listed. Reconciliation happens only when `apply` runs.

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
| ~~6~~ | ~~How to prove "TLS 1.1 refused" from this laptop~~ Answered 2026-12-12. Git for Windows' curl (8.21.0) and Windows' curl (8.13.0) both use **Schannel**, not OpenSSL. With `--tlsv1.1 --tls-max 1.1` both fail with `SEC_E_UNSUPPORTED_FUNCTION (0x80090302)`, which doesn't say who refused. Git's `openssl` (3.5.7) shows it clearly: `s_client -tls1_1 -cipher 'DEFAULT@SECLEVEL=0'` (OpenSSL 3 won't offer TLS 1.1 above security level 0) gets the server's `tlsv1 alert protocol version` (alert 70); `-tls1_2` connects with `CN=dev.163259874.xyz`, `Verification: OK`. **Also seen:** after our certificate went on, the same distribution's `*.cloudfront.net` name refused TLS 1.1 too. AWS's docs (ViewerCertificate API) say only that a distribution using just the default certificate gets `TLSv1`; neither page covers a distribution with both names. Not verified why |
| ~~6~~ | ~~Which TLS security policy is the current recommended one?~~ Answered 2026-12-09 (CloudFront developer guide, "Supported protocols and ciphers between viewers and CloudFront"): the policies are SSLv3, TLSv1, TLSv1_2016, TLSv1.1_2016, TLSv1.2_2018, TLSv1.2_2019, TLSv1.2_2021, TLSv1.2_2025 and TLSv1.3_2025. Every TLSv1.2_* policy allows TLS 1.2 and 1.3. TLSv1.2_2025 is TLSv1.2_2021 without the ChaCha20 ciphers and the SHA-224 signature schemes. TLSv1.3_2025 allows TLS 1.3 only. The page recommends none. Chosen: TLSv1.2_2021 (D-027) |
| 7 | The exact immutable subject for `environment` and `pull_request` (section 8): partly answered 2026-12-12. The prefix comes from `gh api`; the suffixes are confirmed by the first proof run. ~~Is `thumbprint_list` still optional?~~ Not needed: the provider already exists, and `infra/bootstrap` reads it with a data source. For GitHub, AWS uses its trusted CA library and not the thumbprint (section 8) |
| ~~9~~ | ~~S3 conditional writes (`If-None-Match`), and a bucket policy that enforces them. GitHub tag rules~~ Answered 2026-12-14 (section 10) |
| ~~11~~ | ~~CloudWatch alarm and SNS prices. The minimum limit and time windows of a WAF rate-based rule~~ Answered 2026-12-14 (section 10); SNS email prices not re-read |
| ~~13~~ | ~~Secret scanning and push protection defaults for public repositories~~ Answered 2026-12-14: both on for this repository already (section 10) |

## 10. Checked 2026-12-14 for stages 8 to 13

- **Versions.** `actions/setup-node` **v7.2.0** came out 2026-12-02 (`8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce`). The workflows stay on v7.1.0 on purpose: Dependabot's first pull request then shows the update flow (course-only, D-041). The other pins in section 2 are still the latest. **Terraform 1.17.3** is out (`terraform version` said so on 2026-12-14); every folder still pins 1.17.2. Read its changelog and bump all pins in one pull request.
- **S3 conditional writes** (S3 user guide, "conditional writes" and "enforce conditional writes"; CLI `put-object`):
  - Condition key `s3:if-none-match`. To refuse uploads without the header: Deny `s3:PutObject` when `Null s3:if-none-match = true` and `Bool s3:ObjectCreationOperation = true` (the second key exempts the multipart steps that can't carry the header).
  - An upload with `If-None-Match: *` to a key that exists fails with **412 Precondition Failed** (`PreconditionFailed`); a write racing another gets 409 `ConditionalRequestConflict`. In a versioned bucket only the current version counts: a delete marker counts as "not there".
  - `aws s3api put-object --if-none-match "*"` works; the high-level `aws s3 cp` has no such option. With the rule on, CopyObject into the prefix fails (403 without the header).
  - Checked with the IAM policy simulator against the rendered bucket policy: without the header, explicit deny; with it, allowed.
- **CloudFront standard logging (v2)** (CloudFront guide, "standard logging"; CloudWatch Logs, "logs to S3" and "vended logs permissions"):
  - Three objects made through CloudWatch Logs **in us-east-1**: delivery source (`ACCESS_LOGS`), delivery destination (the bucket), delivery. The bucket can be in any region.
  - Delivery to S3 costs nothing; storage is normal S3. Formats: json, plain, w3c, raw, parquet (parquet costs extra). The format can't be changed after the destination is made.
  - Bucket policy: allow `delivery.logs.amazonaws.com` to `s3:PutObject` on `AWSLogs/<account>/*` with `s3:x-amz-acl = bucket-owner-full-control`, `aws:SourceAccount` and `aws:SourceArn` (the delivery source). If the statement is missing and the caller may edit the policy, AWS adds it.
  - Files land under `AWSLogs/<account>/CloudFront/`. Bucket names may use only `[\w-]`. SSE-S3 needs no setup.
- **Prices** (us-east-1 list prices, read 2026-12-14):
  - **WAF**, until 2027-01-31: $5 per web ACL a month and $1 per rule or rule group a month, both prorated hourly; $0.60 per million requests; 1,500 WCUs included. No free tier. **From 2027-02-01:** $0.01 an hour per protected resource (about $7.30 a month), $0.60 per million requests, up to 2,500 WCUs; the AWS non-premium managed groups (core rule set, IP reputation, known bad inputs) are included.
  - **CloudWatch alarms:** $0.10 per standard alarm metric a month; 10 alarm metrics always free (standard alarms that list their metrics, which metric math alarms do). The pricing page doesn't name CloudFront's default metrics; the CloudFront guide treats only the "additional metrics" as paid.
  - **SNS email:** not re-read; a handful of alarm emails is negligible.
- **WAF rate-based rules** (WAF guide, "rate-based rule high-level settings" and "caveats"): lowest limit 10; windows 60, 120, 300 or 600 seconds (default 300). WAF checks the rate about every 10 seconds (provider docs); blocking starts, and stops, usually within 30 seconds. The provider recommends separate `aws_wafv2_web_acl_rule` resources because inline `rule` blocks have known limits; this course keeps them inline (the firewall is on for a day or two only).
- **SNS email subscriptions in Terraform** (provider docs 6.74.0): the subscription waits for a click on AWS's confirmation email. Terraform can't delete an unconfirmed one; deleting the topic removes it.
- **Dependabot** (GitHub docs, options reference): `cooldown` works for `github-actions` and `terraform` (`default-days` only) and for `npm` (also the semver keys). 1 to 90 days. A default cooldown of 3 days applies to version updates even when unset; never to security updates. `schedule` takes `interval`, `day`, `time`, `timezone`. Dependabot's supported-ecosystems table listed Terraform only up to 1.15.x (read through a summary; recheck before adding Terraform).
- **GitHub security settings of this repository** (`gh api`, 2026-12-14): secret scanning on, push protection on, non-provider patterns off, validity checks off; Dependabot alerts off (`vulnerability-alerts` 404); automated security fixes off. Rulesets: `protect-main` only. Provider 6.13.0: `vulnerability_alerts` on `github_repository` is deprecated, so the course uses `github_repository_vulnerability_alerts`; `advanced_security` can't be set on a public repository.
- **Checks the tutor ran on the written code (2026-12-14), all read-only:** `terraform fmt` and `validate` in all five folders; plans: `infra/bootstrap` 17 to add, 1 to change; `infra/github` 7 to add; a scratch copy of `dev` (placeholder address, WAF on) 14 to add, 3 to change. Access Analyzer: no errors; a warning on `plan`'s trust (a `pull_request` subject has no branch; expected, the role is read-only). 20 policy simulations, all as designed. The workflows were reviewed by hand; `actionlint` was not run (the downloaded binary was blocked on this laptop).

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
- Stages 8 to 13 (2026-12-14): https://docs.aws.amazon.com/AmazonS3/latest/userguide/conditional-writes.html, https://docs.aws.amazon.com/AmazonS3/latest/userguide/conditional-writes-enforce.html, https://docs.aws.amazon.com/cli/latest/reference/s3api/put-object.html, https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/AWS-logs-infrastructure-V2-S3.html, https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/AWS-vended-logs-permissions-V2.html, https://aws.amazon.com/cloudwatch/pricing/, https://docs.aws.amazon.com/waf/latest/developerguide/waf-rule-statement-type-rate-based-high-level-settings.html, https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference, the provider docs at tags v6.74.0 (AWS) and v6.13.0 (GitHub)
- Route 53: https://aws.amazon.com/route53/pricing/ and https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/domain-register.html
- CloudFront TLS policies (2026-12-09, read again 2026-12-12): https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/secure-connections-supported-viewer-protocols-ciphers.html and https://docs.aws.amazon.com/cloudfront/latest/APIReference/API_ViewerCertificate.html
- ACM pricing (2026-12-09): https://aws.amazon.com/certificate-manager/pricing/
- ACM lifetime and renewal (2026-12-12): https://docs.aws.amazon.com/acm/latest/userguide/acm-certificate-characteristics.html and https://docs.aws.amazon.com/acm/latest/userguide/dns-renewal-validation.html
- Certificate lifetime limits (2026-12-12): https://cabforum.org/2025/04/11/ballot-sc081v3-introduce-schedule-of-reducing-validity-and-data-reuse-periods/
- Provider docs at tag v6.74.0 (2026-12-09): `website/docs/r/acm_certificate.html.markdown`, `acm_certificate_validation.html.markdown` and `cloudfront_distribution.html.markdown` in https://github.com/hashicorp/terraform-provider-aws
- Domain prices (third party): https://costgoat.com/pricing/route-53-domains (updated 2026-10-20) and https://dev.classmethod.jp/en/articles/route53-tld-pricing-change-2026/
- AWS Budgets: https://aws.amazon.com/aws-cost-management/aws-budgets/pricing/ and https://docs.aws.amazon.com/aws-cost-management/latest/APIReference/API_budgets_CostTypes.html
- Cost Explorer pricing (2026-12-14): https://aws.amazon.com/aws-cost-management/aws-cost-explorer/pricing/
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
- Stage 7 (2026-12-12), GitHub: https://docs.github.com/en/actions/reference/security/oidc, https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments, https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments, https://blog.github.com/changelog/2026-04-23-immutable-subject-claims-for-github-actions-oidc-tokens/
- Stage 7 (2026-12-12), AWS: https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_create_oidc.html, https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_create_for-idp_oidc.html, https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_iam-condition-keys.html, https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/specifying-rrset-conditions.html, https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/security.html, and the service authorization reference JSON for `cloudfront`, `acm`, `route53` and `s3`
- Stage 7 (2026-12-12), Terraform: https://developer.hashicorp.com/terraform/language/backend/s3, and the provider docs at tag v6.74.0 (`website/docs/d/iam_openid_connect_provider.html.markdown`, `website/docs/r/iam_role_policies_exclusive.html.markdown`, `website/docs/r/iam_role_policy_attachments_exclusive.html.markdown`)
