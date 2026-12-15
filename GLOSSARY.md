# Glossary

Words used in this course, in plain English.

The tutor adds a word the first time it explains it. After each stage, try to rewrite the new words in your own words. If you cannot, ask. That word needs another explanation.

| Term | Meaning | Stage |
|---|---|---|
| Root user | The first sign-in of an AWS account, made with the sign-up email. It can do everything, even close the account. Use it only for a few account tasks | 0 |
| MFA | Multi-factor authentication. A second proof of who you are, such as a code from a phone app, on top of the password | 0 |
| IAM | Identity and Access Management. The AWS service that decides who can do what | 0 |
| IAM user | A named sign-in inside one AWS account, with its own permissions | 0 |
| Access key | A long-lived key pair for the AWS CLI or for code. It works until someone deletes it. This course never creates one | 0 |
| ARN | Amazon Resource Name: the full, unique name of anything in AWS, for example `arn:aws:iam::<account>:user/mohit-admin` | 0 |
| `aws login` | A CLI command that reuses your console sign-in to get short-lived credentials (refreshed for up to 12 hours). It replaces stored access keys | 0 |
| Authentication | Proving who you are, for example signing in | 0 |
| Authorization | Deciding what you are allowed to do, once AWS knows who you are. In AWS, IAM policies decide it | 0 |
| Budget | A rule in AWS Budgets that emails you when spending reaches an amount you choose | 0 |
| Credits (AWS) | Money AWS gives you, which pays for usage before anything reaches your card. They expire on a set date. They never pay tax or a domain registration | 0 |
| Free plan, paid plan (AWS) | The two plans of an AWS account created since July 2025. Free plan: credits pay for usage, nothing reaches your card, some services are blocked, and it ends after 6 months or when the credits run out. Paid plan: every service; credits still pay first, and your card pays the rest. You can't go back from paid to free | 0 |
| Budget period | The time a budget counts over: a day, a month, a quarter, a year, or custom dates. At the start of each period the count goes back to $0 | 0 |
| Auto Scaling group | An AWS rule that keeps a set number of EC2 instances running. If one stops or is terminated, it starts a new one | 0 |
| Desired state | What you say should exist. A tool compares it with what really exists and fixes the difference. Auto Scaling groups and Terraform both work this way | 0 |
| Elastic IP | A fixed public IPv4 address you rent from AWS. AWS charges for every public IPv4 address by the hour, even when it is not in use | 0 |
| Region | A group of AWS data centres in one area. This course keeps S3 in `ap-south-1` (Mumbai), and the parts CloudFront needs in `us-east-1` (DECISIONS.md D-003) | 0 |
| Line endings (LF, CRLF) | The invisible characters at the end of each line of text. Linux uses LF; Windows uses CRLF. If they differ between your laptop and CI, the same file looks different to tools | setup |
| `.gitattributes` | A file in the repository that tells Git how to treat files, for example "always LF". It wins over each person's own Git settings | setup |
| `.gitignore` | A file that lists what Git must never track, such as installed packages, build output and secrets | setup |
| Noreply email | An address GitHub gives you (`ID+username@users.noreply.github.com`) to put in your commits, so your real email stays private | setup |
| Terraform | A tool that creates and changes resources (in AWS, GitHub and many other platforms) from text files. You describe what should exist; Terraform works out the steps | 3 |
| Terraform state | Terraform's record of what it manages: which real resource belongs to which part of your code. Terraform only knows what is in its state. It can contain secrets, so it never goes into Git | 3 |
| Vite | A build tool for web front-ends. While you code, it runs the app on your laptop and updates the page when you save. For a release, it turns the source code into plain static files in `dist/`. It removes TypeScript types without checking them; `tsc` does the checking. `create-vite` is a separate small tool that only creates a new project, once | 1 |
| Dev server | A small web server on your laptop (Vite's runs at `http://localhost:5173`) that shows the app while you code. Only for development; real visitors never use it | 1 |
| Server-side rendering (SSR) | A server builds the HTML for each visitor, on every request, so a program must run all the time. The opposite of a static site, where the HTML is built once, at build time, and a bucket can serve it. Next.js is the best-known React framework that does it | 1 |
| Artifact | The finished output of one build, stored so it can be deployed later. In this course: `site.zip` for one version (stage 9) | 1 |
| Build once, deploy many | Build each version one time, then deploy that same artifact to dev, then prod. Never rebuild for prod | 1 |
| Promote | Move an artifact that passed in one environment, unchanged, to the next one (dev → prod) | 1 |
| Runtime configuration | Settings an app reads when it starts, not when it is built, so one build works in every environment. Here: `config.json`, written by the deploy job | 1 |
| Smoke test | A quick check right after a deploy: does the site answer, and does it report the expected version and environment? If not, the deploy has failed | 1 |
| Content type | A response header (for example `Content-Type: application/json`) that says what kind of data the body holds. Servers set it from the file extension | 1 |
| Bundle | The few large files a build tool makes by joining many small source files and removing what is not needed. The browser downloads a few files instead of hundreds | 1 |
| Static files | Files a server sends exactly as they are: HTML, CSS, JavaScript and images. No program runs on the server to make them, so a storage bucket can serve them | 1 |
| CI (continuous integration) | Every change is checked automatically (install, lint, types, tests, build) on a clean machine before it is merged | 2 |
| Version manager | A tool, such as fnm or nvm, that installs several Node versions side by side and switches to the one a project's pin file asks for | 2 |
| `.nvmrc` | A one-line file that names the Node version for a project. fnm, nvm and GitHub's setup-node all read it | 2 |
| Workflow (GitHub Actions) | A YAML file in `.github/workflows/` that says when to run (its triggers) and what to run (its jobs) | 2 |
| Job | A list of steps that runs on one fresh machine. Jobs run in parallel unless one `needs` another | 2 |
| Runner | The machine that runs a job. A GitHub-hosted runner is a fresh virtual machine, destroyed when the job ends | 2 |
| Concurrency group | A name for workflow runs. Only one run with that name can be in progress at a time | 2 |
| Squash merge | Merging a pull request as one new commit on `main`, made from all of its commits. A merge commit keeps them all instead | 2 |
| Edge location | A CloudFront site in a city, for example Mumbai. It keeps copies of your files close to the people who ask for them | 5 |
| Provider (Terraform) | A plugin that lets Terraform manage one platform, such as GitHub or AWS. Its settings say which account to use (and, for AWS, which region). A second AWS provider with a name (an alias) lets one project use two regions | 3 |
| Ruleset (GitHub) | A named set of rules for branches or tags, for example "changes to `main` only by pull request, and `ci-success` must pass". Admins must follow it too, unless they are on its bypass list | 3 |
| Required status check | A check, such as `ci-success`, that must pass before a pull request can merge. It can be tied to one app, so a status with the same name from anywhere else does not count | 3 |
| Bypass list | The people, roles or apps allowed to skip a ruleset. Ours is empty | 3 |
| Merge queue | GitHub tests each pull request combined with `main` and the pull requests ahead of it, and merges only when that passes. Only for repositories owned by an organization | 3 |
| CODEOWNERS | A file that names who must review changes to which paths, for example the platform team for `infra/` | 3 |
| Settings as code | Keeping a system's settings in files in Git and applying them with a tool, instead of clicking. Changes get review, a preview and history | 3 |
| Drift | A difference between what the code says and what really exists, usually because someone changed it by hand. `terraform plan` shows it | 3 |
| Version constraint (Terraform) | The versions of Terraform or of a provider a folder accepts. `"6.13.0"` means exactly that version; `"~> 6.13"` means any 6.x from 6.13 | 3 |
| Lock file (`.terraform.lock.hcl`) | Records the exact provider versions and their checksums, so every machine downloads the same, untampered plugin. Commit it | 3 |
| `terraform init` | Prepares a folder: downloads the providers into `.terraform/` and writes the lock file. Changes nothing outside the folder | 3 |
| `terraform plan` | A dry run. Compares the code with the state and the real resources, and lists the exact creates (`+`), changes (`~`), destroys (`-`) and imports. Changes nothing. It does not check whether the platform will accept a change | 3 |
| `terraform apply` | Makes the changes a plan lists, after you type `yes`. With a saved plan (`plan -out=file`, then `apply file`) it does exactly what was reviewed | 3 |
| HCL | The language of `.tf` files: blocks with a type and names, holding `key = value` lines. All `.tf` files in one folder are read together | 3 |
| Resource (Terraform) | A `resource "type" "name"` block: one real thing that Terraform creates and manages. Other blocks refer to it as `type.name.attribute` | 3 |
| Data source | A `data` block: reads something that already exists, without managing it (for example the current AWS account ID) | 3 |
| Module | A folder of `.tf` files that is used like a function, with inputs (variables) and outputs. Stage 5's site module is one | 3 |
| Output (Terraform) | An `output` block: a value Terraform prints after `apply`, and that other code can read | 3 |
| Replace (`-/+`) | In a plan: Terraform must destroy the resource and create a new one, because a setting can't be changed in place. For a bucket or a database it can mean data loss, so stop and read | 3 |
| SHA pinning (actions) | Writing `uses: owner/action@<full commit SHA>` instead of a tag like `@v7`. A tag can be moved to different code; a commit SHA can't. GitHub can require it for every action | 3 |
| Supply-chain attack | An attack through something you depend on (an action, a package) rather than your own code. Example: in March 2025 the tags of `tj-actions/changed-files` were moved to code that printed CI secrets into logs | 3 |
| Fork pull request | A pull request from someone's copy (fork) of the repo. Its workflows run code that person wrote, so GitHub can hold them until a maintainer approves | 3 |
| Root module | The folder you run Terraform in. All its `.tf` files are read together, and it has its own state. Ours: `infra/github/` | 3 |
| Import block | Tells Terraform that a resource already exists, so it adds it to the state instead of creating a new one. The plan shows the import before anything happens | 3 |
| `prevent_destroy` | A `lifecycle` setting: any plan that would destroy this resource fails. It does not help if the whole resource block is deleted | 3 |
| `git revert` | Undoes a commit by adding a new commit that reverses it. History is not rewritten, so it is safe on shared branches like `main` | 3 |
| Rule insights | GitHub's log of every ruleset check in a repository: who pushed or merged what, and whether it passed, failed or bypassed the rules. Settings → Rules → Insights | 3 |
| Break-glass access | An emergency way around a safety rule, for a small named group, logged and reviewed afterwards. For a ruleset, it is a bypass entry | 3 |
| Bootstrap (Terraform) | The small first Terraform folder that creates what every other folder needs before it can run: here, the state bucket (and the artifact bucket). It is run by hand, once, because nothing exists yet to run it | 4 |
| Local value (`locals`) | A named value inside one Terraform folder, like a constant: `local.project`. Write a fact once, use it everywhere | 4 |
| Default tags | Tags set once in the AWS provider block. Terraform adds them to every resource that provider creates | 4 |
| `allowed_account_ids` | An AWS provider setting: Terraform stops with an error if the credentials belong to any other account. It checks the account, not the person: root in the same account passes | 4 |
| Account regional namespace (S3) | Bucket names that end with `-<account ID>-<region>-an`. Only that account can ever create them. Ordinary bucket names are shared by all AWS accounts worldwide | 4 |
| ACL (S3) | Access control list: S3's oldest permission system, a list on the bucket and on each object saying who may read or write it. A *public* ACL names "everyone" or "any AWS account". AWS recommends keeping ACLs off | 4 |
| Object Ownership: `BucketOwnerEnforced` | A bucket setting that turns ACLs off: S3 ignores them, refuses new ones, and the bucket owner owns every object. Access is then decided by policies alone | 4 |
| Block Public Access (S3) | Four switches on a bucket (or a whole account). Two stop *public* ACLs, two stop bucket policies that grant public access. In Terraform each one defaults to `false`, so write all four | 4 |
| Bucket policy | A JSON document attached to one bucket that says who may do what to it and its objects. With ACLs off, it's the one place that decides access to the bucket | 4 |
| Explicit deny | A `Deny` statement in any policy. It beats every `Allow` everywhere, for everyone in the account, admins included | 4 |
| `depends_on` | Tells Terraform to finish one resource before another, when no reference between them shows that order | 4 |
| Policy evaluation (AWS) | How AWS decides a request: (1) any matching `Deny` → refused, and nothing overrides it; (2) else any matching `Allow` → allowed; (3) else → refused. A `Deny` never grants anything | 4 |
| Noncurrent version | An older copy of a file that versioning keeps after the file is overwritten or deleted | 4 |
| Delete marker | What a delete leaves in a versioned bucket: it hides the file, but the old copies stay. Remove the marker and the file is back | 4 |
| Lifecycle rule (S3) | A rule S3 runs by itself, about once a day: delete files or old copies after some days, or move them to cheaper storage. A bucket has one list of rules | 4 |
| Refresh (`-refresh-only`) | Terraform re-reading the real resources. A normal plan refreshes but doesn't save what it read. `terraform plan -refresh-only` lists every difference between the state and reality; `terraform apply -refresh-only` saves reality into the state and changes nothing in AWS | 4 |
| Backend (Terraform) | Where a folder keeps its state. The default is a local file; the `s3` backend keeps it as an object in a bucket. Set in a `backend` block, which can't use variables or locals | 4 |
| Remote state | State kept in shared storage (here, the S3 state bucket) instead of on one laptop. A teammate, CI and you all read and write the same copy | 4 |
| State migration | Moving a state from one backend to another: `terraform init -migrate-state` copies it, then empties the old local file | 4 |
| State lock (`.tflock`) | A small file Terraform creates next to the state while it runs (`use_lockfile = true`). A second run finds it and stops. Not the same as the provider lock file `.terraform.lock.hcl` | 4 |
| Bucket squatting | Someone else creates a bucket with a name you use or used, for example after you delete yours. Anything that still sends data to that name then sends it to them | 4 |
| `-detailed-exitcode` | A `terraform plan` flag. Exit code 0 means no changes, 2 means changes, 1 means an error. Scripts use it to decide what to do next | 4 |
| `count` | A meta-argument: how many copies of a resource to create. `count = 0` creates none, which makes a resource optional | 5 |
| `force_destroy` | An `aws_s3_bucket` setting: a destroy first deletes every object and every old version in the bucket. Without it, S3 refuses to delete a bucket that isn't empty | 5 |
| Origin access control (OAC) | CloudFront signs its requests to S3, and the bucket policy lets in only that one distribution. The bucket stays private | 5 |
| Cache behaviour | A CloudFront rule for a path pattern (such as `/assets/*`): which cache policy, function and headers apply there. The default behaviour covers every other path | 5 |
| Cache policy | Decides how long CloudFront keeps a file and what makes two requests "the same" (the cache key). AWS-managed ones exist, such as `CachingOptimized` and `CachingDisabled` | 5 |
| CloudFront Function | A few lines of JavaScript that CloudFront runs at the edge on each request or response. Ours rewrites page routes to `/index.html` | 5 |
| Response headers policy | Headers CloudFront adds to every response, such as the security headers. No code runs | 5 |
| HSTS | `Strict-Transport-Security`: tells the browser to use only HTTPS for this site for a set time | 5 |
| CSP | `Content-Security-Policy`: tells the browser which sources may load scripts, styles and other content. A strict one blocks injected scripts | 5 |
| `Cache-Control` | A response header that tells browsers and CloudFront how long to keep a file. `max-age=31536000, immutable`: keep it a year, never re-check (for hashed file names). `no-cache`: check for a newer version every time (for `index.html`) | 5 |
| POP (point of presence) | Another name for an edge location. The `X-Amz-Cf-Pop` header names the one that answered, for example `BOM78` (Mumbai) | 5 |
| `x-cache` | A CloudFront response header: `Hit from cloudfront` means the edge answered from its cache; `Miss` means it fetched from the origin | 5 |
| Price class | Which groups of edge locations a distribution uses. Class 100 is the cheapest, with no edge in India; class 200 adds Asia, the Middle East and Africa | 5 |
| Registry | The organisation that runs one ending, such as `.xyz`, and keeps the master list of its names | 6 |
| Registrar | A company that sells domain names, such as Namecheap or Route 53. A genuine one is ICANN-accredited | 6 |
| TLD (top-level domain) | The ending of a domain name: `.com`, `.xyz`, `.in` | 6 |
| Hosted zone | Route 53's container for one domain's DNS records. $0.50 a month | 6 |
| NS record (name server record) | Says which DNS servers answer for a name. Setting them at the registrar, or in a parent zone, hands that name over to those servers: this is delegation | 6 |
| WHOIS privacy | Hides the owner's name, address and phone number from public domain lookups. Free at most registrars | 6 |
| RDAP | The modern (JSON) form of WHOIS: ask the registry who sells a name, when it expires and which name servers it uses | 6 |
| Resolver | The DNS server that looks names up for you and caches the answers: your ISP's, or a public one such as `1.1.1.1` | 6 |
| TTL (time to live) | How long, in seconds, a resolver may keep a DNS answer before asking again. The `.xyz` registry gives 3600 (1 hour) for our name servers, so a change there shows everywhere within about an hour | 6 |
| SOA record (start of authority) | The first record in every zone. It names the zone's main name server, so it shows which DNS service is really answering for a domain | 6 |
| Zone apex | The domain itself, with nothing in front: `163259874.xyz`. `dev.163259874.xyz` is a subdomain | 6 |
| Computed attribute | A value the platform decides when it creates a resource, such as a zone's ID and name servers. The plan shows it as `(known after apply)`; after the apply it is in the state. The provider docs list them under "Attribute Reference" | 6 |
| TLS certificate | A file that proves a server may use a name, signed by an authority that browsers trust. Without one for our name, browsers refuse HTTPS to it | 6 |
| ACM (AWS Certificate Manager) | The AWS service that issues and renews TLS certificates. Public ones are free. CloudFront uses only certificates from us-east-1 | 6 |
| DNS validation | How ACM checks that we control a name: it asks for a CNAME record with a random name and value, and looks it up. It looks again before every renewal, so the record stays | 6 |
| CNAME record | A DNS record that says "this name is another name; ask about that one". Not allowed on the apex | 6 |
| A and AAAA records | DNS records that give a name's IPv4 address (A) or IPv6 address (AAAA) | 6 |
| Alias record | Route 53's own record that points a name at an AWS resource, such as a CloudFront distribution. It answers with the target's current addresses, works on the apex, and queries for it are free | 6 |
| SNI (Server Name Indication) | The browser sends the site's name at the start of the TLS handshake, so one IP address can serve many certificates. CloudFront's `sni-only` is free | 6 |
| Security policy (CloudFront) | A named set of TLS versions and ciphers that CloudFront accepts from browsers, such as `TLSv1.2_2021` | 6 |
| TLS alert | The message a server sends when it refuses a TLS connection. Alert 70, `protocol version`, means "I don't accept that TLS version" | 6 |
| No-op (Terraform) | A planned update that turns out to change nothing once every value is known. Terraform skips it during the apply and doesn't count it | 6 |
| Negative test | A test that expects a failure, such as TLS 1.1 being refused. It must fail for the reason it claims, not because the test tool itself refused | 6 |
| Managed renewal (ACM) | ACM renews a certificate by itself. For today's 198-day certificates it starts 45 days before expiry, and only while the validation CNAME resolves in public DNS and the certificate is in use | 6 |
| OIDC (OpenID Connect) | A standard way for one system to prove an identity to another with a signed token. GitHub signs a token for a workflow job; AWS checks the signature | 7 |
| OIDC provider (in IAM) | The entry in an AWS account that says "trust tokens signed by this issuer", here `token.actions.githubusercontent.com`. An account can have one per issuer URL | 7 |
| Assume a role | Swap a proof of identity for short-lived credentials of an IAM role. From GitHub the call is `sts:AssumeRoleWithWebIdentity`, with the OIDC token as the proof | 7 |
| Trust policy | The policy on a role that says who may assume it. The permission policy, a separate one, says what the role may do | 7 |
| Claim | One fact inside a token, such as `sub`, `aud` or `ref`. A trust policy's conditions can check claims | 7 |
| Subject (`sub`) | The claim that names the repository and the kind of job, for example `repo:...:environment:prod` or `repo:...:pull_request` | 7 |
| Audience (`aud`) | The claim that says who the token is for. For AWS it is `sts.amazonaws.com` | 7 |
| Immutable subject | GitHub's subject format with numeric IDs (`owner@id/repo@id`), the default for repositories made after 15 July 2026. A deleted repository's name can be taken again; its ID can't | 7 |
| GitHub environment | A named deploy target in a repository, such as `dev` or `prod`, with its own rules: which branches may deploy to it, and who must approve | 7 |
| Least privilege | Give each identity only the permissions its job needs, on only the resources it needs | 7 |
| Explicit deny | A `Deny` statement. It always beats any `Allow`. A request that no statement allows is refused too (an implicit deny) | 7 |
| ABAC (attribute-based access control) | Permissions decided by tags, for example "never touch anything tagged `environment = prod`" | 7 |
| IAM Access Analyzer policy check | An AWS check that reads a policy and reports errors, security warnings and suggestions, before you use it | 7 |
| IAM policy simulator | An AWS tool that answers "would this policy allow this action on this resource?" without doing anything | 7 |
| Required reviewer | A person (or team) who must approve a job before it may enter a GitHub environment. One approval is enough | 7 |
| Deployment branch rule | An environment's list of branch (or tag) name patterns that may deploy to it. Any other branch is refused before the job starts | 7 |
| Cost Explorer | AWS's cost report: spending by service, region, day or month, with credits and tax shown as their own lines. The console is the usual way in; each API call costs $0.01 | 7 |
| Resource Explorer | An AWS service that indexes the resources in an account so you can search them, for example by tag. Free itself, but its indexer's calls can be billed by the services it reads | 7 |
| Service-linked role | A role that an AWS service creates and uses itself, to act in your account for you. Its name starts with `AWSServiceRoleFor` | 7 |
| Data localization | A rule that some data must be stored inside one country. For example, India's central bank (RBI) requires payment data to be stored only in India | — |
| Saved plan (plan file) | `terraform plan -out=tfplan` writes the plan to a file; `terraform apply tfplan` applies exactly that, nothing else. The file holds every value in clear text | 8 |
| Reusable workflow | A workflow other workflows call like a function (`on: workflow_call`, `uses: ./.github/workflows/x.yml`), with inputs and outputs. Here: `build.yml` and `deploy.yml` | 9 |
| Semantic version | `MAJOR.MINOR.PATCH`, like 1.4.2: major = breaking change, minor = new feature, patch = fix | 9 |
| Release tag | A git tag such as `v1.0.0` that names the commit a version was built from. A tag ruleset stops it being moved or deleted | 9 |
| Conditional write (`If-None-Match: *`) | An S3 upload that succeeds only if the key doesn't exist yet; otherwise 412 Precondition Failed. Makes "write once" safe even when two jobs race | 9 |
| Write once (immutable artifact) | A stored version is never replaced: the same version always means the same bytes, so a rollback is exact | 9 |
| `git describe` | Names a commit after the nearest tag: `v1.0.1-3-g1a2b3c4` = 3 commits after v1.0.1, at commit 1a2b3c4 | 9 |
| Rollback | Going back to the last good version by deploying its artifact again. Here: `deploy.yml` with `releases/<old version>` | 10 |
| Invalidation (CloudFront) | Telling CloudFront to drop cached copies before they expire. Not needed when HTML isn't cached and other files get new names per build | 10 |
| `immutable` (`Cache-Control`) | "This file will never change at this URL": browsers don't even re-check it. Safe only for files whose names change when their content does | 10 |
| Access log | One line per request: time, client IP, path, status, bytes, user agent. Answers "what did this user get?" | 11 |
| Standard logging (v2) | CloudFront's access logs, delivered by CloudWatch Logs to S3, CloudWatch Logs or Firehose. Set up with a delivery source, a delivery destination and a delivery | 11 |
| CloudWatch alarm | A rule that watches a metric and changes state (OK, ALARM) when it crosses a threshold, then runs actions such as "send to this SNS topic" | 11 |
| Metric math | A formula over metrics inside an alarm, like `IF(requests >= 20, error_rate, 0)` | 11 |
| SNS topic and subscription | A message channel (topic) and a destination that receives every message (subscription), here an email address that must confirm first | 11 |
| SSM Parameter Store | AWS's key-value store for settings, like `/frontend-devops/alarm-email`. Terraform and the CLI read it | 11 |
| Synthetic check | A scripted request made on a schedule from outside, as a user would, to catch an outage when nobody is looking. Here: `smoke.yml` every 6 hours | 11 |
| WAF (web application firewall) and web ACL | AWS WAF inspects each request before CloudFront serves it. A web ACL is its list of rules plus a default action | 11 |
| Rate-based rule | A WAF rule that counts requests per IP address over a window (60 to 600 seconds) and blocks an address that goes over the limit | 11 |
| Managed rule group | A set of WAF rules written and kept up to date by AWS or a vendor, such as `AWSManagedRulesCommonRuleSet` | 11 |
| Dependabot | GitHub's bot that opens pull requests to update dependencies: routine version updates (`dependabot.yml`) and security updates (alerts with a fix) | 13 |
| Cooldown (Dependabot) | Days Dependabot waits after a release before proposing it, so a broken or hijacked release is usually pulled first | 13 |
| Dependency review | A pull request check that lists the dependencies the change adds or updates, and fails on known vulnerabilities | 13 |
| Secret scanning and push protection | GitHub searches the code for keys and tokens; push protection refuses a push that contains one | 13 |
| Drift detection | Running a plan on a schedule to find changes made outside Terraform (for example in the console) | 13 |
| Teardown | Deleting a whole environment, then proving nothing is left. Possible only when everything is in code | 13 |
| Resource Groups Tagging API | An AWS API that finds resources by tag in one region (`aws resourcegroupstaggingapi get-resources`). Used to prove a teardown left nothing | 13 |
