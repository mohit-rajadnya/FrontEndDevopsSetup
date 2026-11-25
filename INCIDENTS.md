# Incident drills: tutor only

**Learner: stop reading here. This file holds the answers to the drills.**

## How to run a drill

- Run a drill only after the stage listed under "Needs" is done.
- One drill at a time, on `dev` only. Never weaken `prod`.
- Inject the fault as a pull request with an ordinary title, or as a script in `drills/`. The learner merges or runs it without reading it. You do not run it yourself.
- Give the learner only the ticket text. Answer their questions the way a colleague on call would: share what a person could observe, not the cause.
- Give hints only when asked, in three levels: where to look, what to compare, the cause.
- Restoring service comes before finding the cause. Praise a fast rollback.
- Finish with the five-line note described in `COURSE.md`. Then have the learner build the prevention and remove the fault from the code.
- Record the drill in `PROGRESS.md` by number only.
- Pick the order yourself. Do not run them in the order written here.

## 1. Blank page after a release

- **Needs:** stage 10.
- **Inject:** a pull request titled "Tidy deploy script". It deletes all old files from the site bucket before uploading, and uploads `index.html` with `max-age=3600`. Ask the learner to open the site, release a version with a visible change, and open the site again in the same browser.
- **Ticket:** "Since today's release some users see a blank page. A hard refresh fixes it. Other users are fine."
- **Cause:** browsers and CloudFront hold an old `index.html` that points at hashed files that no longer exist.
- **Good path:** the browser network tab shows a 403 on an old asset name. `curl -I` shows the cache header and `age` on `index.html`.
- **Fix:** no cache on `index.html`, invalidate it, redeploy.
- **Prevention:** correct upload order, keep old hashed files for a few days, and a smoke test that fetches every asset named in `index.html`.

## 2. Bookmarked pages fail

- **Needs:** stage 8.
- **Inject:** a pull request titled "Remove unused CloudFront function" that removes the page-route function from the default behaviour.
- **Ticket:** "The home page works. Links that go straight to /form show an XML Access Denied page."
- **Cause:** nothing rewrites `/form` to `/index.html`. S3 has no object named `form`, and without list permission S3 answers 403, not 404.
- **Good path:** `curl` the path and compare it with `/index.html`. Read the plan of the last infrastructure change.
- **Fix:** revert through a pull request.
- **Prevention:** the smoke test requests one deep link. Discuss why the "turn every 403 into the home page" shortcut would have hidden drill 11.

## 3. Stuck state lock

- **Needs:** stage 8.
- **Inject:** a script that starts a harmless `terraform apply` on `dev` in the background and kills the process before it finishes.
- **Ticket:** "The infrastructure pipeline fails on dev with 'Error acquiring the state lock'."
- **Cause:** an apply died and left its lock behind.
- **Good path:** read the lock details: who, when, which operation. Confirm that no apply is running anywhere. Only then run `terraform force-unlock`. Run `plan` afterwards to see whether the state still matches reality.
- **Fix:** unlock, plan, apply.
- **Prevention:** never cancel an apply. One apply per environment at a time. Discuss when a forced unlock can corrupt state.

## 4. Nobody changed anything

- **Needs:** stage 11.
- **Inject:** a script that suspends versioning on the `dev` site bucket with the AWS CLI.
- **Ticket:** "The weekly security report flags the dev site bucket: versioning is suspended. Nobody remembers changing anything."
- **Cause:** a change made outside Terraform. This is drift.
- **Good path:** `terraform plan` shows the difference. CloudTrail event history shows who made the call and when.
- **Fix:** apply to restore the setting.
- **Prevention:** the nightly drift check from stage 13, and fewer identities with write access outside the pipeline.

## 5. Works on the laptop, empty when deployed

- **Needs:** stage 10.
- **Inject:** a feature pull request titled "Add status widget" that fetches data from a public API on another origin. The tests mock the call, so CI passes.
- **Ticket:** "The new widget on the status page is empty on dev. CI is green and it works on the developer's laptop."
- **Cause:** the Content-Security-Policy blocks the call. The local dev server sends no such header.
- **Good path:** the browser console shows the policy violation.
- **Fix:** decide whether that origin is acceptable. If it is, add it to the policy in Terraform through a pull request. Never remove the policy.
- **Prevention:** a smoke test in a real browser. Discuss that a feature can need an infrastructure change, and who should notice that.

## 6. Dev says it is prod

- **Needs:** stage 10.
- **Inject:** a pull request titled "Simplify deploy inputs". It makes the deploy job fall back to the `prod` values in `config.json` whatever environment is chosen, and weakens the smoke test to check only for HTTP 200.
- **Ticket:** "The dev status page says environment: prod."
- **Cause:** the config is picked by a default, not by the input.
- **Good path:** fetch `/config.json` directly. Read the deploy job's log for the step that writes it.
- **Fix:** correct the mapping and redeploy.
- **Prevention:** the smoke test checks environment and version. The job fails when an environment has no config. It never falls back. Discuss what this bug does in a real product, where `dev` would write to production data.

## 7. Tagged but not deployable

- **Needs:** stage 9.
- **Inject:** a pull request that quietly breaks the artifact upload, for example a wrong prefix. Then ask the learner to cut a release.
- **Ticket:** "Release 0.4.0 was tagged an hour ago. The deploy job says the artifact cannot be found."
- **Cause:** the tag is pushed before the build, and the build failed afterwards.
- **Good path:** look at the release run, not the deploy run. List the artifact bucket.
- **Fix:** fix the pipeline and release 0.4.1. Do not delete or move the 0.4.0 tag.
- **Prevention:** the deploy job checks for the artifact first and says clearly what is missing. Discuss tagging before the build versus after it.

## 8. Login refused

- **Needs:** stage 7.
- **Inject:** a pull request titled "Rename environment to development" that changes the environment name in the workflow only.
- **Ticket:** "Deploys to dev fail at the AWS login step: not authorized to perform sts:AssumeRoleWithWebIdentity."
- **Cause:** the token's `sub` claim now names an environment that the role's trust policy does not list.
- **Good path:** read the trust policy condition and compare it with the `sub` value the job's environment produces. CloudTrail shows the refused call.
- **Fix:** revert the name, or change the trust policy through Terraform.
- **Prevention:** discuss why the trust must be exact and never a wildcard, especially in a public repository.

## 9. Slower and more expensive

- **Needs:** stage 11.
- **Inject:** a Terraform pull request titled "Use one cache policy everywhere" that points the asset behaviour at a no-cache policy. Then give the learner a small script that requests the assets a few hundred times.
- **Ticket:** "Pages feel slower since Tuesday and requests to the site bucket have jumped. Traffic is flat."
- **Cause:** nothing is cached at the edge, so every request goes to S3.
- **Good path:** every asset response says `x-cache: Miss`. The cache hit rate metric dropped at the time of the change.
- **Fix:** restore the cache policy.
- **Prevention:** an alarm on cache hit rate, or a smoke test that expects a hit on the second request.

## 10. Bad release, clock running

- **Needs:** stage 10.
- **Inject:** a feature pull request with a bug the tests do not cover: submitting the form throws an error. Have the learner release it.
- **Ticket:** "The form crashes for everyone since the last release. You have ten minutes before this is escalated."
- **Cause:** a code bug in the new version.
- **Good path:** redeploy the previous version first and confirm it. Only then find the bug.
- **Fix:** roll back, add the missing test, fix forward as a new version.
- **Prevention:** a test for the submit path. Discuss rollback versus fix-forward, and why old artifacts are kept.

## 11. Home page gone

- **Needs:** stage 10.
- **Inject:** a script that deletes `index.html` from the `dev` site bucket.
- **Ticket:** "The dev home page shows Access Denied. Nothing was released today."
- **Cause:** the object was deleted. With versioning on, a delete marker now hides it.
- **Good path:** there is no recent deploy. Listing object versions shows the delete marker.
- **Fix:** the fastest fix is to redeploy the current version. Removing the delete marker also works.
- **Prevention:** only the deploy role can write to the bucket. Discuss that CloudTrail does not record object-level calls unless data events are turned on, and what that costs.

## After the drills

Ask the learner to list, for each drill, the alarm or check that would have caught it before a user did. Compare the list with what stage 11 built.
