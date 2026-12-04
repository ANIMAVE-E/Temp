# Branch Protection

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/branch-protection

Branch protection is a rule on the host that rejects pushes not meeting conditions you set. It is the only part of a workflow that cannot be skipped by someone in a hurry.

---

## 1. The Server Decides

![A push to main checked against the protection rules](../images/branch-protection/1785575213417-405920239.png)

```bash
git push origin main
# remote: error: GH006: Protected branch update failed
# remote: error: Required status check "ci/tests" is expected.
```

Git itself has no concept of a protected branch. GitHub, GitLab and Bitbucket implement it in the receiving hook, which is why it cannot be worked around locally.

---

## 2. What You Can Require

| Rule | Prevents |
|---|---|
| Pull request required | Direct commits to main |
| Approvals required | Merging your own work unreviewed |
| Status checks must pass | Merging a broken build |
| Branch must be up to date | Merging against a stale base |
| No force push | Rewriting shared history |
| No deletion | Removing the branch entirely |
| Signed commits | Unverifiable authorship |

---

## 3. A Real-Life Analogy

A door that needs two keycards.

Asking people to always sign in works until someone is late. A door that will not open without both cards works regardless of how anyone feels about it.

---

## 4. The Minimum Worth Having

- Require a pull request, so nothing lands unseen
- Require CI to pass, so main always builds
- Block force pushes, so history is never rewritten under people

Three rules cover most of the damage. Adding more only helps once these are in place and being followed.

---

## 5. Include Administrators

```bash
# GitHub: "Do not allow bypassing the above settings"
```

By default admins can push straight through. Rules that the most senior people ignore are rules the rest of the team learns to ask for exceptions to.

---

## 6. Protecting Tags Too

```bash
# GitHub: Settings > Tags > protected tag pattern
v*
```

An unprotected release tag can be moved to point at different code, silently changing what a version means. Protect the tag pattern you release from.

---

## 7. Leave a Way Through

```bash
# allow a named team or app to bypass, for release automation
```

A release bot that cannot push a version bump will block every release. Grant a narrow, named exception rather than leaving the branch open.

Every bypass should be attributable to something specific, not to a general admin override.

---

