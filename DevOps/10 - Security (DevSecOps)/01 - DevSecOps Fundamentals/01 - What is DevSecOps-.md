# What is DevSecOps?

*Security (DevSecOps) › DevSecOps Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-what-is-devsecops

Rudra was one of three DevOps engineers at a digital lending startup in Gurugram. The team shipped about 40 deploys a week, and everyone was proud of that speed. Security lived somewhere else: an outside firm ran a penetration test once a quarter and sent a PDF. The last PDF listed 63 findings. It reached the developers three weeks before a big release, and the release slipped by a month while people fixed issues in code they had written months earlier.

Then came a Saturday that nobody forgot. A developer had pasted an AWS access key into `config/settings.py` to test something quickly and pushed it to a repository that was public by mistake. Automated bots scan GitHub for keys all day. Within hours someone had launched 24 GPU instances in a region the company never used, mining cryptocurrency. By Monday morning, 38 hours later, the bill showed ₹11.4 lakh of charges nobody had approved.

The quarterly pen test would not have caught this in time. Rudra's manager asked a simple question in the postmortem: why does security happen once a quarter when code ships 40 times a week? The answer to that question is DevSecOps.

![Map of this topic. A black header node reads What is DevSecOps and points to six parts. The core idea, built in, not bolted on. A real pipeline with gitleaks, Semgrep and Trivy. Why the old way breaks, gates at the end. Rudra's leaked key, 11.4 lakh rupees in 38 hours. Checks at every stage, plan to operate. Interview questions, what they really ask.](../images/security-devsecops-what-is-devsecops/1796024261949-427769821.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What DevSecOps Actually Is

> 💡 **In one line**
> 
> DevSecOps is the practice of building security into every stage of the software delivery process, from planning to production, through automated checks and shared ownership, so that security moves at the same speed as development and operations.

Three ideas sit underneath that definition.

- **Shift left:** find problems as early as possible, ideally on the developer's laptop or in the pull request, where a fix takes minutes instead of weeks.
- **Automate:** security checks run in the pipeline on every change, the same way unit tests do. Humans review what the tools cannot judge.
- **Shared responsibility:** developers, operations and security all own security. The security team becomes a coach and a tool builder, not only a gate at the end.

DevSecOps is not a product you buy or a job title alone. It is a way of working, supported by tools. Frameworks like the NIST Secure Software Development Framework (SP 800-218) and OWASP guidance describe the same practices in more formal language.

---

## 2. Why the Old Way Breaks

In the traditional model, security reviews happened once, near the end, just before release. That worked when teams shipped twice a year. It breaks when they ship daily.

|  | Security at the end | DevSecOps |
|---|---|---|
| When checks run | Once a quarter or before a big release | On every commit and pull request |
| Who finds issues | A separate security team or outside firm | Automated tools first, then people |
| Feedback time | Weeks to months | Minutes |
| Cost to fix | High, the code is old and others depend on it | Low, the author still has the context |
| Effect on speed | Releases wait at the security gate | Most checks run in parallel with tests |
| Secrets in code | Found in a later audit, if ever | Blocked before the commit leaves the laptop |

The point is not that pen tests are bad. Rudra's company still runs one. The point is that a test once a quarter cannot be the only safety net for 520 deploys a quarter.

> If a check only runs once a quarter, every change in between ships unchecked.

---

## 3. Security Checks at Every Stage

DevSecOps places a small, fast check at each stage of delivery instead of one big check at the end.

![Security checks across the delivery pipeline in two rows and a final step. First row, left to right: Plan, with threat modelling. Code, with a pre-commit secrets scan, highlighted in yellow. Build, with SAST and dependency scanning, highlighted in yellow. Second row: Test, with DAST on staging. Release, with image scanning and signing. Deploy, with IaC scanning and policies. Below that, in black, Operate, with runtime alerts and patching.](../images/security-devsecops-what-is-devsecops/1796024262661-217386661.png)

*Each stage gets its own small check. The earliest ones, in yellow, catch the most for the least effort.*

| Check | What it finds | Common open source tools |
|---|---|---|
| Secrets scanning | Keys, tokens and passwords in code or history | gitleaks, TruffleHog |
| SAST (static analysis) | Risky code patterns like SQL injection | Semgrep, CodeQL |
| SCA (dependency scanning) | Libraries with known CVEs | Trivy, OWASP Dependency-Check, Dependabot |
| IaC scanning | Open security groups, public buckets in Terraform or Kubernetes YAML | Checkov, Trivy |
| Container image scanning | Vulnerable OS packages in images | Trivy, Grype |
| DAST (dynamic testing) | Problems visible only in a running app | ZAP |

Each of these gets its own topic later in this course. For now, notice that most of them run in seconds to a few minutes, which is why they can sit inside a normal pipeline.

---

## 4. Catching Secrets Before They Leave the Laptop

Rudra started with secrets, because that was the incident that hurt. gitleaks scans files and git history for patterns like AWS keys, GitHub tokens and private keys.

```bash
brew install gitleaks pre-commit
gitleaks git --redact --verbose
```

*Scan the whole history of the current repository. --redact hides the secret value in the output.*

```plaintext
Finding:     aws_access_key_id = "REDACTED"
Secret:      REDACTED
RuleID:      aws-access-token
Entropy:     3.684184
File:        config/settings.py
Line:        14
Commit:      4f1a9c2e7b0d
Author:      Kabir
Date:        2026-11-21T10:42:17Z

INF 214 commits scanned.
WRN leaks found: 1
```

*Trimmed output from gitleaks 8.x on a laptop. Your findings will differ.*

Scanning after the fact is good. Blocking before the commit is better. The `pre-commit` framework runs gitleaks on every `git commit`.

```yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.21.2
    hooks:
      - id: gitleaks
```

*Save as .pre-commit-config.yaml in the repository root, then run pre-commit install once.*

> **Note**
> 
> Deleting a leaked key from the latest commit does not remove it from git history. Treat any key that was ever pushed as compromised: deactivate it and rotate it first, then clean up.

---

## 5. A Real DevSecOps Pipeline

A local hook can be skipped with `git commit --no-verify`, so the same checks must also run in CI where nobody can skip them. Here is the GitHub Actions workflow Rudra added to the loan API repository.

```yaml
name: devsecops
on:
  pull_request:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  scan:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - name: Secrets scan
        run: docker run --rm -v "$PWD:/repo" zricethezav/gitleaks:v8.21.2 git /repo --redact --verbose
      - name: SAST
        run: docker run --rm -v "$PWD:/src" -w /src semgrep/semgrep semgrep scan --config p/default --error
      - name: Dependencies and IaC
        run: docker run --rm -v "$PWD:/src" aquasec/trivy:0.57.0 fs --scanners vuln,misconfig --severity HIGH,CRITICAL --exit-code 1 /src
      - name: Build image
        run: docker build -t loan-api:${{ github.sha }} .
      - name: Image scan
        run: docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:0.57.0 image --severity HIGH,CRITICAL --exit-code 1 loan-api:${{ github.sha }}
  deploy:
    needs: scan
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-24.04
    permissions:
      id-token: write
      contents: read
    steps:
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-deploy
          aws-region: ap-south-1
      - run: aws sts get-caller-identity
```

*.github/workflows/devsecops.yml*

- **fetch-depth: 0:** checks out full history, so gitleaks scans old commits too, not just the latest one.
- **--error and --exit-code 1:** make Semgrep and Trivy fail the job when they find something, which blocks the merge.
- **--severity HIGH,CRITICAL:** starts with the findings that matter most, so the team is not buried on day one.
- **permissions:** the workflow token is read only by default; only the deploy job gets `id-token: write`.
- **OIDC role:** the deploy job gets short lived AWS credentials from an IAM role, so there is no long lived access key stored anywhere to leak.

When a pull request added an old library, the dependency step failed with output like this.

```plaintext
requirements.txt (pip)
Total: 1 (HIGH: 0, CRITICAL: 1)

Library  Vulnerability   Severity  Installed  Fixed  Title
PyYAML   CVE-2020-14343  CRITICAL  5.3.1      5.4    PyYAML: incomplete fix for CVE-2020-1747
```

*Simplified from Trivy's table output on the runner.*

---

## 6. The Culture Part Nobody Can Install

Tools alone do not make DevSecOps. Teams that succeed also change how people work.

- **Security champions:** one developer per team who gets extra training and is the first person others ask.
- **Fix where you find:** the developer who opened the pull request fixes the finding, while the context is fresh.
- **Tune the noise:** false positives get suppressed with a reason, or developers stop trusting the tools.
- **Blameless reviews:** Rudra's postmortem asked how the system allowed the leak, not who made the mistake.
- **Measure:** track mean time to fix critical findings and how many reach production.

---

## 7. Rudra's Incident, Replayed Properly

Here is what the response looked like once the guardrails existed, and what they would have prevented.

1. **Contain first:** deactivate the key with `aws iam update-access-key --status Inactive`, then delete it and create a fresh one only if still needed.
2. **Clean up:** terminate unknown instances in every region and check AWS CloudTrail for what the key did.
3. **Block locally:** pre-commit with gitleaks on every laptop stops the commit before it exists.
4. **Block on push:** GitHub secret scanning with push protection rejects known token formats at `git push`.
5. **Block in CI:** the gitleaks job fails any pull request that still contains a secret.
6. **Remove the target:** CI uses an OIDC role, so the most powerful key no longer exists at all.

![Layers that stop a leaked secret, in two rows and a final step. First row, left to right: a developer commits a file with a key, then the pre-commit hook, highlighted in yellow, uses gitleaks to block it locally. If the hook is skipped, the second row takes over: push protection, where GitHub rejects the push, then the CI secrets job fails the pull request. Below that, in black, the OIDC role in CI means no long lived key exists to leak.](../images/security-devsecops-what-is-devsecops/1796024263463-994157629.png)

*Four layers, each cheap. A secret has to get past all of them to cause harm.*

> 💡 **What changed**
> 
> Two months later a new developer tried to commit a database password. The pre-commit hook stopped it in under a second, with a clear message on the screen. No incident, no bill, no PDF three weeks before a release. That is DevSecOps working quietly.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Turning on every rule on day one | Hundreds of findings, developers ignore them all | Start with HIGH and CRITICAL, then widen |
| Running scans but never failing the build | Reports pile up and nobody reads them | Fail the pipeline on the findings you care about |
| Deleting a leaked key from code only | It stays in git history and keeps working | Deactivate and rotate first, then clean history |
| Long lived cloud keys in CI secrets | One leak gives attackers full access | Use OIDC roles with short lived credentials |
| Treating DevSecOps as a tool purchase | Tools run, but nobody owns the fixes | Add champions, ownership and simple metrics |
| Relying only on local hooks | git commit --no-verify skips them | Repeat the same checks in CI |

---

## 9. Common Myths

**✅ Pros**

- Reality: fast automated checks in parallel with tests usually add only a few minutes to a pipeline.
- Reality: security stays a shared job, and the security team builds guardrails and coaches.
- Reality: small teams gain the most, because one incident can cost more than a year of tooling.
- Reality: pen tests still matter; DevSecOps covers the hundreds of changes between them.

**❌ Cons**

- Myth: DevSecOps slows delivery down.
- Myth: DevSecOps means developers now do the security team's whole job.
- Myth: only large banks and enterprises need DevSecOps.
- Myth: with DevSecOps you no longer need penetration tests.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is DevSecOps? | Security built into every stage, automated checks, shared ownership |
| What does shift left mean? | Finding issues early, in the IDE, commit or pull request, where fixes are cheap |
| Which checks would you add to a pipeline first? | Secrets scanning, dependency scanning, SAST, image scanning, with clear fail rules |
| SAST vs DAST? | SAST reads source code without running it; DAST attacks the running app |
| How do you stop secrets leaking from CI? | OIDC roles with short lived credentials, secrets scanning, least privilege tokens |

#### A weak answer and a strong one

> DevSecOps is DevOps with security tools added to it.

> DevSecOps builds security into every stage of delivery instead of one review at the end. In practice that means fast automated checks, like gitleaks for secrets, Semgrep for code and Trivy for dependencies and images, that fail the pipeline on serious findings, plus shared ownership so the developer who opens the pull request fixes the issue. In my last team we also moved CI to OIDC roles, so no long lived AWS key existed to leak.

The strong answer explains the idea, names real checks, says how they block bad changes and ends with a concrete change the candidate made.

---

## 11. Try This Today

Everything here is free and runs on your laptop with Docker in about 20 minutes.

```bash
mkdir devsecops-lab && cd devsecops-lab || exit
printf 'PyYAML==5.3.1\nrequests==2.32.4\n' > requirements.txt
docker run --rm -v "$PWD:/src" aquasec/trivy:0.57.0 fs --scanners vuln /src
```

- **Step 1:** run the commands above and find CVE-2020-14343 for PyYAML 5.3.1 in the output.
- **Step 2:** change the pin to `PyYAML==6.0.2`, scan again and confirm the finding is gone.
- **Step 3:** install gitleaks and run `gitleaks git --redact` on one of your own repositories.
- **Step 4:** add the pre-commit config from section 4 to a personal repo, run `pre-commit install` and make a test commit.

---

## 12. Key Takeaways

- DevSecOps builds security into every stage of delivery through automation and shared ownership.
- Shift left: the earlier a problem is found, the cheaper and faster it is to fix.
- Start with secrets scanning, dependency scanning, SAST and image scanning, and fail the build on serious findings.
- Repeat local checks in CI, because local hooks can be skipped.
- Replace long lived cloud keys in pipelines with OIDC roles and short lived credentials.
- Next up is **DevSecOps vs DevOps**, which compares the two side by side and shows exactly what changes in a team's daily work.
