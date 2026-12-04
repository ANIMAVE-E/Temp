# Commit Message Standards

*Git › 4: Commits*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/commit-message-standards

A commit message is written once and read many times, usually by someone trying to understand why a line exists.

---

## 1. The Standard Shape

![A summary line a blank line a body and a footer](../images/commit-message-standards/1785575212681-557729979.png)

```bash
Fix redirect loop on expired sessions

The session middleware cleared the cookie before the redirect,
so the login page saw no session and redirected back. Clearing
after the response is written breaks the loop.

Fixes #2291
```

A short summary, a blank line, then the reasoning. Git tooling relies on that blank line to separate the two.

---

## 2. The Summary Line

- Under about 50 characters, so it is not truncated in a log
- Imperative mood, as in Fix rather than Fixed or Fixes
- No full stop at the end
- Capitalised first word

The imperative reads oddly at first. The convention comes from Git itself, whose generated messages say Merge branch and Revert commit.

---

## 3. A Real-Life Analogy

The subject line of an email.

Someone scanning fifty of them decides from that line alone whether to open yours. The body is where the detail belongs.

---

## 4. Conventional Commits

```bash
feat(auth): add password reset flow
fix(api): handle null response from payment provider
docs: update deployment guide
refactor(db): extract connection pooling
chore(deps): bump express to 4.19.2
test(auth): cover expired token path
```

| Type | Means |
|---|---|
| feat | A new feature |
| fix | A bug fix |
| docs | Documentation only |
| refactor | No behaviour change |
| chore | Build tooling or dependencies |
| test | Tests only |

The format is machine readable, which lets tools generate a changelog and pick the next version number automatically.

---

## 5. Explain Why Not What

```bash
# weak
Update timeout to 30s

# useful
Raise the upload timeout to 30s

The image processing service takes up to 25s on large files.
The previous 10s limit was failing about 3 percent of uploads.
```

The diff shows the number changed. Only the message can tell the next person why 30 and not 10, which is what they will need in six months.

---

## 6. Breaking Changes

```bash
feat(api)!: return ISO timestamps instead of epoch

BREAKING CHANGE: every timestamp field now returns an ISO 8601
string. Clients parsing integers must be updated.
```

The exclamation mark and the footer are both recognised by release tooling and will bump the major version.

---

## 7. Enforcing It

```bash
npm install --save-dev @commitlint/cli @commitlint/config-conventional

# .commitlintrc.json
{ "extends": ["@commitlint/config-conventional"] }
```

A commit-msg hook rejects a message that does not match. Agreeing a convention and not enforcing it means half the history follows it, which is worse than no convention at all.

---

