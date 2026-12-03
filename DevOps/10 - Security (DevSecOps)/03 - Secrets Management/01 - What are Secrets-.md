# What are Secrets?

*Security (DevSecOps) › Secrets Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-what-are-secrets

Aryan was the first DevOps hire at an edtech startup in Hyderabad with about 60 engineers and 3 lakh students. On a Wednesday night a college friend asked for help with a reporting script, so Aryan pushed an old side project to a public GitHub repository and went to sleep. Inside that repository was a file called `config.py`. Line 4 held an AWS access key for an IAM user called `report-bot`, and that user had `AdministratorAccess`.

The key was public for about 11 hours. By the time Aryan woke up, someone had launched GPU instances in three AWS regions to mine cryptocurrency, AWS had emailed a warning about exposed credentials, and the estimated bill showed close to ₹4.2 lakh. The CTO did not shout. The CTO asked one quiet question: "Which other keys are sitting in our code right now?" Nobody knew. This lesson is about answering that question properly.

![Map of this topic. A black header node reads What are Secrets and points to six parts. What counts as a secret, passwords, keys and tokens. Secret vs config, the one question test. Where secrets leak, git, images, logs and chat. Finding leaks, gitleaks and git log. When a key leaks, Aryan's expensive night. And interview questions, what they really ask.](../images/security-devsecops-what-are-secrets/1796024166696-112522885.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Secret Actually Is

> 💡 **In one line**
> 
> A secret is any value that proves identity or grants access, such as a password, API key, token or private key, so anyone who copies it can act as your application or your team.

A secret is not just "something private". Your salary is private, but it does not let anyone log in anywhere. A secret is private **and** it works as a credential. Show it to a system and the system lets you in.

That is why leaked secrets are so dangerous. An attacker does not need to break anything. They simply log in with a valid key, and to your cloud provider it looks exactly like your own application making normal calls.

> Attackers rarely break in any more. They log in with credentials someone left lying around.

---

## 2. Secret or Configuration? The One Question Test

Applications need many values to run: hosts, ports, regions, feature flags, passwords. Only some of them are secrets. Ask one question: *if this value were posted on a public forum, could someone act as us or read our data?* If yes, it is a secret.

| Value | Secret or config | Why |
|---|---|---|
| Database host name | Config | Knowing the host does not let anyone log in |
| Database password | Secret | Together with the user name it gives full data access |
| AWS region, like ap-south-1 | Config | Public information |
| AWS secret access key | Secret | Signs API calls as your IAM user |
| TLS certificate | Config | Every browser sees it anyway |
| TLS private key | Secret | Lets someone pretend to be your domain |
| Payment gateway key secret | Secret | Can create refunds and read payment data |
| JWT signing key | Secret | Lets someone forge login tokens for any user |

Notice the pairs. A certificate is public but its private key is not. A payment gateway usually gives you a key id and a key secret; the id goes into front end code, the secret never does. Treat config and secrets differently from day one, because they need different storage, access and rotation.

---

## 3. The Common Types of Secrets

| Type | Example | What a leak gives an attacker |
|---|---|---|
| Passwords | PostgreSQL user app_rw | Direct read and write access to the database |
| Cloud access keys | AWS key starting with AKIA | Every permission the IAM user has |
| API keys and tokens | GitHub personal access token | Your repositories, packages and workflows |
| SSH private keys | ~/.ssh/id_ed25519 | Shell access to every server that trusts it |
| Signing keys | JWT or webhook signing secret | Forged tokens or fake webhook calls |
| Encryption keys | Key that encrypts backups | Readable copies of data you thought was safe |
| Connection strings | postgres://user:pass@host/db | A password hiding inside a URL |

Connection strings deserve a special mention. People think of them as config because they look like a URL, but they often carry the password inside. If a value contains a secret, the whole value is a secret.

---

## 4. How a Leaked Key Gets Used

Aryan assumed nobody would notice one small repository. That assumption is wrong. Automated scanners watch public code hosts continuously and pick up new pushes within minutes. GitHub runs its own secret scanning with partners, and attackers run their own bots too.

![Flow of a leaked key in two rows. Top row: a public push with config.py holding an AWS key, then scanner bots that find it within minutes, highlighted in yellow, then the key being tested with sts get-caller-identity. Bottom row: instances launched, GPU machines in many regions, then the bill arriving, Rs 4.2 lakh by morning, shown as the final black node.](../images/security-devsecops-what-are-secrets/1796024170086-825150206.png)

*From push to abuse takes minutes, not days. Speed of response matters more than anything else.*

The first thing an attacker does with an AWS key is check who it belongs to. This call needs no special permission, which is exactly why it is used:

```bash
aws sts get-caller-identity
```

*Returns the account and IAM identity behind whatever key is configured.*

```plaintext
{
    "UserId": "AIDA4EXAMPLE7REPORTBOT",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/report-bot"
}
```

From there the attacker tries expensive or valuable actions: launching instances, listing S3 buckets, reading secrets. Your only real defences are keeping keys out of public places, giving each key the smallest set of permissions, and reacting fast.

---

## 5. Where Secrets Leak

Git is the famous one, but it is far from the only place. Here are the leak paths a DevOps engineer sees most often.

| Leak path | How it happens | Better approach |
|---|---|---|
| Git history | Key committed, then "deleted" in a later commit | Never commit it; if you did, rotate it |
| Docker image layers | COPY .env or ARG PASSWORD in a Dockerfile | Mount secrets at runtime, use .dockerignore |
| CI logs | echo or set -x prints a token | Use masked CI secrets and avoid printing them |
| Chat and tickets | Password pasted in a Slack thread | Share through a secrets manager or one time link |
| Front end bundles | Server key placed in a React env file | Only public keys in browser code |
| Terraform state | Passwords stored in plain text in tfstate | Encrypted remote backend with tight access |
| Crash reports | Whole environment dumped on error | Scrub secrets before sending reports |

> **Note**
> 
> Deleting a secret in a new commit does not remove it. Every older commit, every clone and every fork still has it. Once a secret has been pushed anywhere shared, treat it as leaked.

---

## 6. Finding Secrets Before Attackers Do

Two tools cover most of the work: plain `git log` for quick checks, and a dedicated scanner like **gitleaks** for a full sweep.

#### A quick search through history

```bash
git log --all --oneline -S 'AKIA'
```

*`-S` finds commits that added or removed the string. AWS access key IDs for IAM users start with AKIA.*

```plaintext
7c41e9a add quick report script
```

#### A full scan with gitleaks

```bash
brew install gitleaks
gitleaks git --redact -v .
```

*Scans every commit in the repository. `--redact` hides the secret values in the output, `-v` prints each finding.*

On a Mac scanning Aryan's side project, the output looks like this; your commits and hashes will differ.

```plaintext
Finding:     AWS_ACCESS_KEY_ID = "REDACTED"
Secret:      REDACTED
RuleID:      aws-access-token
Entropy:     3.684184
File:        reports/config.py
Line:        4
Commit:      7c41e9a2d0f3b6c8e15a4f9d2b7e0c3a1f6d8b52
Author:      Aryan
Email:       aryan@example.com
Date:        2026-03-11T18:12:10Z
Fingerprint: 7c41e9a2d0f3b6c8e15a4f9d2b7e0c3a1f6d8b52:reports/config.py:aws-access-token:4

11:05AM INF 1 commits scanned.
11:05AM INF scanned ~2311 bytes (2.31 KB) in 41.2ms
11:05AM WRN leaks found: 1
```

The fields tell you exactly where to look: the file, the line, the commit and who made it. The *RuleID* says what kind of secret matched.

#### Stop the next leak at commit time

Scanning old history is cleanup. Blocking new leaks is prevention. The `pre-commit` framework can run gitleaks on every commit:

```yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.24.2
    hooks:
      - id: gitleaks
```

*Save as `.pre-commit-config.yaml`, then run `pre-commit install` once. Pin a release tag you have checked.*

Add a `.gitignore` as well, so local secret files never get staged by accident:

```plaintext
.env
.env.*
!.env.example
*.pem
*.key
terraform.tfstate*
```

---

## 7. The Life of a Secret

Every secret has a lifecycle. Most leaks happen because one stage was skipped, usually storage or rotation.

![Lifecycle of a secret in two rows. Top row: create, long and random, then store in a secrets manager, highlighted in yellow, then deliver only at runtime. Bottom row: use, never print or log it, then rotate on a schedule, highlighted in yellow, then revoke and audit, who used it and when, shown as the final black node.](../images/security-devsecops-what-are-secrets/1796024172053-92257719.png)

*Storage and rotation are the stages teams skip most often.*

- **Create:** generate it with a tool, for example `openssl rand -base64 32`, never a human chosen word.
- **Store:** keep it in one place built for secrets, such as HashiCorp Vault, AWS Secrets Manager or Azure Key Vault.
- **Deliver:** hand it to the app only when it starts or needs it, never inside the code or the image.
- **Use:** keep it in memory, never print it, never send it in a URL.
- **Rotate:** replace it regularly and whenever someone with access leaves.
- **Revoke and audit:** switch off old values and check access logs to see who used them.

The rest of this module walks through these stages one by one: environment variables, rotation, encryption, Kubernetes Secrets, Vault and AWS Secrets Manager.

---

## 8. Aryan's Incident, Handled Properly

Here is the response Aryan wrote into the team runbook after that night. Order matters: first stop the damage, then investigate, then clean up.

1. **Deactivate the key first:** do not wait to understand everything. A dead key cannot be abused.
2. **Check what it did:** search CloudTrail for every call made with that key ID.
3. **Remove what the attacker created:** terminate unknown instances in every region, not only your usual one.
4. **Issue a new key only if needed:** better still, move the workload to an IAM role with temporary credentials.
5. **Clean the repository:** make it private or rewrite history, knowing that copies may already exist.
6. **Add prevention:** gitleaks in pre-commit and in CI, plus least privilege on every remaining key.

```bash
aws iam update-access-key --user-name report-bot --access-key-id AKIAIOSFODNN7EXAMPLE --status Inactive
aws iam list-access-keys --user-name report-bot
aws cloudtrail lookup-events --lookup-attributes AttributeKey=AccessKeyId,AttributeValue=AKIAIOSFODNN7EXAMPLE --max-results 20
```

*Deactivate the key, confirm its status, then list recent API calls made with it.*

```plaintext
{
    "AccessKeyMetadata": [
        {
            "UserName": "report-bot",
            "AccessKeyId": "AKIAIOSFODNN7EXAMPLE",
            "Status": "Inactive",
            "CreateDate": "2024-08-02T06:41:19+00:00"
        }
    ]
}
```

> 💡 **What changed**
> 
> Six months later a new intern pushed a branch with a database password in a test file. The pre-commit hook blocked it on the intern's laptop, gitleaks in CI would have caught it anyway, and the password had never been valid outside the staging account. The bill for that mistake was zero rupees.

---

## 9. Myths vs Reality

**✅ Pros**

- Reality: public pushes are scanned by bots within minutes, so small repositories are not hidden.
- Reality: a private repository is shared with every collaborator, CI system and laptop that clones it.
- Reality: a secret in git history stays in every clone, so it must be rotated, not just deleted.
- Reality: base64 is an encoding anyone can reverse with one command, not encryption.

**❌ Cons**

- Myth: nobody will find a key in a small personal repo.
- Myth: secrets are fine in code as long as the repo is private.
- Myth: deleting the line in a new commit fixes the leak.
- Myth: base64 encoding a password keeps it safe.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding a password "just for testing" | Test code gets merged and pushed | Read it from the environment or a secrets manager |
| Giving a script admin rights | One leak exposes the whole account | Give each key only the permissions it needs |
| Treating connection strings as config | Passwords hide inside URLs in logs | Store the whole string as a secret |
| Cleaning history but not rotating | Old clones still hold a working key | Rotate first, clean up second |
| Sharing secrets in chat | They stay searchable for years | Share access through the secrets manager |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a secret? | A value that grants access; examples; how it differs from config |
| Where do secrets usually leak? | Git history, image layers, CI logs, chat, state files, front end code |
| You find an AWS key in a public repo. What now? | Deactivate first, check CloudTrail, clean up resources, rotate, prevent |
| Why is deleting the commit not enough? | Clones, forks and caches keep the old value |
| How do you stop leaks early? | Pre-commit scanning, CI scanning, least privilege, short lived credentials |

#### A weak answer and a strong one

> Secrets are passwords. We should not put them in GitHub and should keep them in a .env file.

> A secret is any value that grants access, like a password, cloud key, token or private key, so the test is whether someone could act as us with it. They leak through git history, Docker layers, CI logs and chat. If I found a pushed AWS key I would deactivate it first, check CloudTrail for its calls, remove anything it created, then add gitleaks in pre-commit and CI. Where possible I replace long lived keys with IAM roles.

The strong answer defines the term with a test, lists real leak paths and gives an ordered response. Interviewers listen for "deactivate first" because it shows incident thinking.

---

## 12. Try This Today and Key Takeaways

Spend 20 minutes on this. Everything here is free.

- **Install:** `brew install gitleaks` on a Mac, or download a release binary for Linux or Windows.
- **Scan:** run `gitleaks git --redact -v .` inside two or three of your own repositories and read every finding.
- **Plant a fake:** in a throwaway repo, commit a made up line like `api_token = "x9Fq2LmZ7tKp4RwB8nYc"` and see gitleaks flag it.
- **Prevent:** add the pre-commit config above, run `pre-commit install` and try committing the fake again.

#### Key Takeaways

- A secret is a value that grants access; if it leaked, someone could act as you.
- Config and secrets look alike, so use the one question test and store them differently.
- Secrets leak through git history, image layers, CI logs, chat and state files, not only code.
- When a key leaks, deactivate it first, then investigate, then clean up and prevent.
- Scanning with gitleaks in pre-commit and CI catches most leaks before they ship.
- Next up is **Environment Variables**, which shows how most apps receive secrets at runtime and where that approach still leaks.
