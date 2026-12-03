# Secret Scanning

*Security (DevSecOps) › Application Security Testing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-secret-scanning

Siddhant was the only DevOps engineer at a travel booking startup in Jaipur with 22 developers and about 3 lakh monthly users. On a Saturday afternoon a new intern pushed a small demo project to a public GitHub repository. Inside a file called `.env` sat an AWS access key for the IAM user the CI pipeline used to deploy. That user had far more permissions than it needed.

Automated bots scan public GitHub every minute. Within 9 minutes someone had used the key to start 40 large GPU instances across four AWS regions. AWS sent an email about an exposed key, but it landed in a shared inbox nobody checked on weekends. By the time the billing alarm fired on Sunday morning, 11 hours had passed and the bill had grown by about ₹6.2 lakh. Siddhant spent the next week cleaning up and asking one question: how do we catch a secret before it ever leaves a laptop?

![Map of this topic. A black header node reads Secret Scanning and points to six parts. What it is, finding keys in code. Gates that block leaks, pre-commit, push and CI. How scanners match, using patterns, entropy and verification. When a key leaks, rotate first and clean later. Gitleaks and TruffleHog, the two daily tools. Interview questions, what they really ask.](../images/security-devsecops-secret-scanning/1796026220466-499710058.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secret Scanning Is

> 💡 **In one line**
> 
> Secret scanning is the automated search of code, Git history, config files and build logs for credentials such as API keys, passwords, tokens and private keys, so that a leaked secret is blocked or revoked before anyone can misuse it.

A **secret** is anything that proves identity to another system: an AWS access key, a database password, a GitHub token, a Slack webhook URL or a private SSH key. Whoever holds it becomes you as far as that system is concerned.

Secrets end up in repositories for ordinary reasons: a password hardcoded to test quickly, a `.env` file missing from `.gitignore`, a committed Terraform state file. None of this is rare, so scanning has to be automatic rather than a code review checkbox.

> Deleting a secret from the latest commit does not remove it. Git remembers every version of every file.

---

## 2. Why One Leaked Key Costs So Much

- **Git history is permanent:** a key removed in the next commit is still readable with `git log -p`.
- **Public repositories are watched:** bots try valid cloud keys within minutes of a push.
- **Copies spread:** forks, clones and CI caches each hold their own copy.

So the first rule is simple: **once a secret is pushed anywhere shared, treat it as compromised and rotate it**. Cleaning history comes second.

---

## 3. How Scanners Find Secrets

Every scanner mixes a few techniques.

| Technique | How it works | Good at | Weak at |
|---|---|---|---|
| Pattern rules | Regular expressions for known formats, like AWS keys starting with AKIA | Cloud keys, GitHub tokens, Slack webhooks | Custom internal passwords with no fixed shape |
| Entropy checks | Flags long random looking strings that look like keys | Unknown token formats | Noisy on hashes, UUIDs and test data |
| Live verification | Calls the provider API to see if the key still works | Cutting noise, ranking real risk | Needs network access, only for known providers |
| Keyword context | Looks for words like password or secret near a value | Generic config files | Misses secrets with odd variable names |

Gitleaks leans on pattern rules plus entropy. TruffleHog has hundreds of detectors and can verify many of them against the real provider.

---

## 4. Gitleaks: Scanning a Repository

Gitleaks is a single open source binary written in Go. Install it with `brew install gitleaks` on a Mac, or download the release binary on Linux. Recent versions use subcommands named after what they scan: `git` for history and `dir` for plain files.

#### Scan the full history of a repository

```bash
cd ~/code/booking-api
gitleaks git -v --redact .
```

*`git` walks every commit, `-v` prints each finding and `--redact` hides the secret value in the output so it does not end up in your terminal logs.*

On a repository with a leaked AWS key, the output looks like this; your commit IDs and counts will differ.

```plaintext
Finding:     AWS_ACCESS_KEY_ID=REDACTED
Secret:      REDACTED
RuleID:      aws-access-token
Entropy:     3.684184
File:        demo/.env
Line:        3
Commit:      4f1c9a7e2b8d03c51e6a9f20b7d4c8e1a3f5b692
Author:      intern-demo
Date:        2026-11-14T13:02:11Z
Fingerprint: 4f1c9a7e2b8d03c51e6a9f20b7d4c8e1a3f5b692:demo/.env:aws-access-token:3

1:41PM INF 1,284 commits scanned.
1:41PM INF scan completed in 2.31s
1:41PM WRN leaks found: 1
```

Each finding names the rule, file, line and commit. The **fingerprint** is a stable ID for that finding; for a true false positive, such as a fake key in a unit test, add it to a `.gitleaksignore` file.

#### Scan files that are not in Git

```bash
gitleaks dir -v --redact ./deploy
gitleaks git --report-format json --report-path gitleaks-report.json .
```

*`dir` scans a folder as plain files. The second command writes a JSON report that a pipeline can store as an artifact.*

Gitleaks exits with code 1 when it finds leaks, which is what fails a commit hook or CI job.

---

## 5. TruffleHog: Is the Key Still Live?

TruffleHog answers a question Gitleaks does not: does this key still work? For supported detectors it makes a harmless API call to the provider, such as asking AWS which account a key belongs to.

```bash
trufflehog git file://. --results=verified,unknown --fail
trufflehog filesystem ./deploy --results=verified
trufflehog github --org=acme-travel --results=verified
```

*Scan local history, a folder, or every repository in a GitHub organisation. `--results=verified,unknown` hides keys confirmed dead, and `--fail` makes the command exit with code 183 when it finds something.*

A verified AWS key is an incident right now. An unverified one may be dead already or from a system TruffleHog cannot test. Many teams run Gitleaks on every commit because it is fast and offline, and TruffleHog nightly because verification sorts urgent findings from old ones.

> **Note**
> 
> Verification sends the found key to the real provider, so run it only on your own repositories.

---

## 6. Layers That Stop a Leak Early

No single check catches everything, so Siddhant built four gates. The earlier a gate fires, the cheaper the fix.

![Secret scanning layers in order. Top row: laptop hook, gitleaks runs on commit, then push protection, where GitHub rejects the push, highlighted in yellow, then the CI check on every pull request. Bottom row: nightly sweep across all repositories and full history, then alert and rotate, where the owner fixes it fast, shown as the black final outcome.](../images/security-devsecops-secret-scanning/1796026221213-413938383.png)

*Four gates, from the laptop to a nightly sweep. Each one catches what the last one missed.*

#### Gate 1: the pre-commit hook

The `pre-commit` framework runs checks before Git records a commit. Add this file to the repository root, then each developer runs `pre-commit install` once.

```yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.24.0
    hooks:
      - id: gitleaks
```

*.pre-commit-config.yaml. Pin `rev` to a real release tag and update it with `pre-commit autoupdate`.*

```plaintext
Detect hardcoded secrets.................................................Failed
- hook id: gitleaks
- exit code: 1

Finding:     SLACK_WEBHOOK=REDACTED
RuleID:      slack-webhook-url
File:        src/notify.py
Line:        8

WRN leaks found: 1
```

Hooks are cheap but weak: a developer can skip them with `git commit --no-verify` or never install them. So the next gates live on the server side.

#### Gate 2: GitHub push protection

GitHub secret scanning checks pushes for secrets from many partner providers. With **push protection** turned on, a push containing a supported secret is rejected before it lands. The developer can bypass only by giving a reason, and that bypass is logged and alerted. Secret scanning is free on public repositories; private repositories in an organisation need the paid GitHub Secret Protection add on.

#### Gate 3: the CI job

```yaml
name: secret-scan
on:
  pull_request:
  push:
    branches: [main]
permissions:
  contents: read
  pull-requests: read
jobs:
  gitleaks:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - uses: gitleaks/gitleaks-action@v2
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
          GITLEAKS_LICENSE: ${{ secrets.GITLEAKS_LICENSE }}
```

*.github/workflows/secret-scan.yml. `fetch-depth: 0` pulls full history so the scan sees every commit in the pull request. Organisation accounts need a free Gitleaks licence key stored as a secret.*

Make this a required status check on main, so a leaking pull request cannot merge even if every hook was skipped.

#### Gate 4: the nightly sweep

A scheduled TruffleHog job across the whole organisation finds old leaks in repositories nobody touches any more, and catches formats that new detectors now recognise.

---

## 7. When a Secret Has Already Leaked

Speed matters more than tidiness. Never start rewriting history while the key still works.

![Response flow for a leaked secret. Top row: leak found, where the alert names the commit, then revoke the key in minutes, not days, highlighted in yellow, then check what it did in CloudTrail logs. Bottom row: clean the history with git filter-repo, then stop the repeat with a hook and a secrets manager, shown as the black final outcome.](../images/security-devsecops-secret-scanning/1796026222085-995620716.png)

*Revoke first. Every other step can wait an hour; the live key cannot.*

1. **Revoke or rotate** the secret at the provider and update the system that used it.
2. **Check usage** in the provider's logs, CloudTrail for AWS, for the exposure window.
3. **Clean up damage** such as unknown instances, new IAM users or changed security groups.
4. **Remove it from history** with `git filter-repo`, force push, and ask everyone to re-clone.
5. **Prevent the repeat** by moving the secret into a secrets manager and adding the gates from the last section.

```bash
aws iam update-access-key --user-name ci-deploy --access-key-id AKIAIOSFODNN7EXAMPLE --status Inactive
aws iam create-access-key --user-name ci-deploy
aws cloudtrail lookup-events --lookup-attributes AttributeKey=AccessKeyId,AttributeValue=AKIAIOSFODNN7EXAMPLE --max-results 50
```

*Deactivate the leaked key, issue a new one, then list recent API calls made with the old key. The key shown is the AWS documentation example.*

```bash
printf 'AKIAIOSFODNN7EXAMPLE==>REMOVED\n' > replacements.txt
git filter-repo --replace-text replacements.txt
git push --force --all
```

*`git filter-repo` rewrites every commit and swaps the secret text for REMOVED. Do this only after the key is already dead.*

AWS also scans public GitHub for its keys and attaches a quarantine policy to the IAM user when it finds one. That is a safety net, not a plan.

> 💡 **Why rotation comes before cleanup**
> 
> Rewriting history takes time and coordination, and it cannot reach forks or clones that already exist. Revoking the key takes one command and makes every copy useless at once. Rotate first, and the history cleanup becomes housekeeping rather than an emergency.

---

## 8. Siddhant's Setup, Three Months Later

Siddhant rolled out the gates over two weeks. Long lived deploy keys were replaced with GitHub Actions OIDC roles, so no AWS key was left to leak, and other secrets moved to AWS Secrets Manager. Every repository got the pre-commit file and a required Gitleaks check, push protection was switched on, and a nightly TruffleHog job posted verified findings to Slack.

The first nightly sweep found 14 old secrets across 61 repositories, 3 of them still live. All 3 were rotated that afternoon. Three months later a developer tried to commit a Slack webhook URL inside a Python file. The hook stopped the commit in under two seconds, the developer moved the URL to Secrets Manager, and nobody had to write an incident report.

---

## 9. Common Myths

**✅ Pros**

- Reality: a private repository is shared with every employee, contractor and CI tool that can read it.
- Reality: Git history keeps the old value until you rewrite it, so rotation is the real fix.
- Reality: hooks can be skipped, so server side checks in CI and push protection are still needed.
- Reality: scanners miss custom secrets, so keeping secrets out of code is the real goal.

**❌ Cons**

- Myth: our repository is private, so secrets in it are safe.
- Myth: deleting the line in a new commit removes the secret.
- Myth: a pre-commit hook on every laptop is enough protection.
- Myth: if the scanner finds nothing, there are no secrets in the code.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Cleaning history before rotating | The key stays usable from forks and clones for hours | Revoke the key first, then rewrite history |
| Scanning only the latest commit | Old leaks deep in history are never found | Scan full history with fetch-depth: 0 |
| Allowlisting whole folders to silence noise | Real keys in those folders are hidden too | Ignore single fingerprints in .gitleaksignore |
| Printing secrets in CI logs | Logs become a second place the key leaks | Use --redact and masked CI variables |
| Relying only on developer hooks | One --no-verify and the leak gets through | Make the CI scan a required check |

---

## 11. Interview Questions on This Topic

Expect a scenario about a leaked cloud key in most DevSecOps interviews.

| Question | What a strong answer includes |
|---|---|
| A developer pushed an AWS key to GitHub. What do you do? | Revoke first, check CloudTrail, clean resources, rewrite history, then prevent |
| How do secret scanners detect secrets? | Pattern rules, entropy, keyword context and live verification |
| Why is removing the key in a new commit not enough? | Git history, forks and clones keep the old value |
| Where would you put secret scanning in a pipeline? | Pre-commit, push protection, required CI check and scheduled full scans |
| How do you handle false positives? | Ignore exact fingerprints, never whole paths, and review the ignore file |

#### A weak answer and a strong one

> I would delete the key from the code, commit again and push so the key is gone from GitHub.

> I would treat the key as compromised and deactivate it at AWS straight away, then create a new key or better, switch the pipeline to OIDC so no static key is needed. Then I would check CloudTrail for calls made with the old key, remove anything it created and rewrite history with git filter-repo. To prevent a repeat I would add a Gitleaks hook, a required CI scan and push protection.

The strong answer gets the order right and ends with prevention that does not depend on people remembering.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

This takes about 20 minutes and costs nothing.

- **Install:** `brew install gitleaks pre-commit` on a Mac, or download the Gitleaks release binary and run `pip install pre-commit` on Linux.
- **Plant a fake key:** in a throwaway repository, commit a file containing `AKIAIOSFODNN7EXAMPLE`, the official AWS example key that cannot work anywhere.
- **Scan it:** run `gitleaks git -v --redact .` and read the finding. Then delete the line, commit again, and scan once more to see history still holds it.
- **Block it:** add the pre-commit file from section 6, run `pre-commit install`, and watch the next commit with a fake key fail.

#### Key Takeaways

- Secret scanning finds credentials in code, history, config and logs using patterns, entropy and verification.
- Once a secret is pushed anywhere shared, rotate it first; history cleanup comes after.
- Gitleaks is fast and offline for every commit; TruffleHog verifies whether found keys still work.
- Use layered gates: pre-commit hooks, push protection, a required CI check and a nightly organisation scan.
- The best secret to scan for is the one that never exists, so prefer OIDC roles and a secrets manager.
- Next up is **Vulnerability Management**, which turns findings from every scanner into a process for ranking, fixing and tracking risk.
