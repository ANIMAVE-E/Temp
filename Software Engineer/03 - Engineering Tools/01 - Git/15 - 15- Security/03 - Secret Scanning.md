# Secret Scanning

*Git › 15: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/secret-scanning

Credentials get committed constantly. Scanning catches them, and the earlier in the chain it happens the cheaper the fix.

---

## 1. Where to Scan

![A scanner deciding whether a commit contains a credential](../images/secret-scanning/1785586505945-487262687.png)

| Point | Cost of a hit |
|---|---|
| Pre-commit hook | Nothing fix before it exists |
| Pre-receive hook | Small the push is rejected |
| CI on the pull request | Moderate already in a branch |
| Host scanning after push | High rotate the credential |

---

## 2. Tools

```bash
brew install gitleaks
gitleaks detect --source .
gitleaks protect --staged

pip install detect-secrets
detect-secrets scan > .secrets.baseline
```

`gitleaks protect --staged` in a pre-commit hook is the highest value place to put one of these.

---

## 3. A Real-Life Analogy

A bag check at the door.

Catching it on the way in is trivial. Catching it after it has been photocopied and distributed is a different problem entirely.

---

## 4. As a Hook

```bash
# .githooks/pre-commit
#!/bin/sh
gitleaks protect --staged --redact --verbose || {
    echo "Possible secret in the staged changes" >&2
    exit 1
}
```

```bash
git config core.hooksPath .githooks
```

---

## 5. Host Scanning

```bash
# GitHub: Settings > Code security > Secret scanning
# push protection blocks the push outright
```

GitHub and GitLab both detect known credential formats and can notify the provider, who will often revoke the key automatically. Push protection is the setting worth turning on.

---

## 6. False Positives

```bash
# .gitleaksignore
abc1234:src/test/fixtures.js:generic-api-key:12
```

Test fixtures and example keys will trip any scanner. Allowlist them precisely rather than turning off the rule, or the next real one gets through too.

---

## 7. Do Not Commit Them at All

```bash
# .gitignore
.env
*.pem
*.key
credentials.json

git config --global core.excludesfile ~/.gitignore_global
```

Scanning is the safety net. Environment variables and a secrets manager are the actual answer, and a global gitignore protects every repository at once.

---

