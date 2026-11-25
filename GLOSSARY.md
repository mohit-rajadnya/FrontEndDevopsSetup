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
| Budget | A rule in AWS Budgets that emails you when spending reaches an amount you choose | 0 |
| Region | A group of AWS data centres in one area. This course keeps S3 in `ap-south-1` (Mumbai), and the parts CloudFront needs in `us-east-1` (DECISIONS.md D-003) | 0 |
| Line endings (LF, CRLF) | The invisible characters at the end of each line of text. Linux uses LF; Windows uses CRLF. If they differ between your laptop and CI, the same file looks different to tools | setup |
| `.gitattributes` | A file in the repository that tells Git how to treat files, for example "always LF". It wins over each person's own Git settings | setup |
| `.gitignore` | A file that lists what Git must never track, such as installed packages, build output and secrets | setup |
| Noreply email | An address GitHub gives you (`ID+username@users.noreply.github.com`) to put in your commits, so your real email stays private | setup |
| Terraform | A tool that creates and changes cloud resources from text files. You describe what should exist; Terraform works out the steps | 4 |
| Terraform state | Terraform's record of what it has created: which real resource belongs to which part of your code. It can contain secrets, so it never goes into Git | 4 |
| Vite | A build tool for web front-ends. While you code, it runs the app on your laptop and updates the page when you save. For a release, it turns the source code into plain static files in `dist/` | 1 |
| Static files | Files a server sends exactly as they are: HTML, CSS, JavaScript and images. No program runs on the server to make them, so a storage bucket can serve them | 1 |
| Edge location | A CloudFront site in a city, for example Mumbai. It keeps copies of your files close to the people who ask for them | 5 |
| Provider (Terraform) | Terraform's connection to one cloud account in one region. A second provider with a name (an alias) lets one project use two regions | 4 |
| Data localization | A rule that some data must be stored inside one country. For example, India's central bank (RBI) requires payment data to be stored only in India | — |
