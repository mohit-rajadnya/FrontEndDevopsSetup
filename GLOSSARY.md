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
| Budget period | The time a budget counts over: a day, a month, a quarter, a year, or custom dates. At the start of each period the count goes back to $0 | 0 |
| Auto Scaling group | An AWS rule that keeps a set number of EC2 instances running. If one stops or is terminated, it starts a new one | 0 |
| Desired state | What you say should exist. A tool compares it with what really exists and fixes the difference. Auto Scaling groups and Terraform both work this way | 0 |
| Elastic IP | A fixed public IPv4 address you rent from AWS. AWS charges for every public IPv4 address by the hour, even when it is not in use | 0 |
| Region | A group of AWS data centres in one area. This course keeps S3 in `ap-south-1` (Mumbai), and the parts CloudFront needs in `us-east-1` (DECISIONS.md D-003) | 0 |
| Line endings (LF, CRLF) | The invisible characters at the end of each line of text. Linux uses LF; Windows uses CRLF. If they differ between your laptop and CI, the same file looks different to tools | setup |
| `.gitattributes` | A file in the repository that tells Git how to treat files, for example "always LF". It wins over each person's own Git settings | setup |
| `.gitignore` | A file that lists what Git must never track, such as installed packages, build output and secrets | setup |
| Noreply email | An address GitHub gives you (`ID+username@users.noreply.github.com`) to put in your commits, so your real email stays private | setup |
| Terraform | A tool that creates and changes cloud resources from text files. You describe what should exist; Terraform works out the steps | 4 |
| Terraform state | Terraform's record of what it has created: which real resource belongs to which part of your code. It can contain secrets, so it never goes into Git | 4 |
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
| Edge location | A CloudFront site in a city, for example Mumbai. It keeps copies of your files close to the people who ask for them | 5 |
| Provider (Terraform) | Terraform's connection to one cloud account in one region. A second provider with a name (an alias) lets one project use two regions | 4 |
| Data localization | A rule that some data must be stored inside one country. For example, India's central bank (RBI) requires payment data to be stored only in India | — |
