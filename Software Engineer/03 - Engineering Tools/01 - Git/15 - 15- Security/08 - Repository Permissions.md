# Repository Permissions

*Git › 15: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/repository-permissions

Permissions decide who can do what. Most repositories are set up once and never reviewed, which is how everyone ends up an admin.

---

## 1. The Usual Levels

![Permission levels from read up to admin](../images/repository-permissions/1785586505946-890110042.png)

| Level | Can |
|---|---|
| Read | Clone and open issues |
| Triage | Manage issues and pull requests |
| Write | Push branches merge pull requests |
| Maintain | Manage settings not sensitive ones |
| Admin | Everything including deleting the repository |

---

## 2. Grant Through Teams

```bash
# team: backend  -> write on api, read on app
# team: platform -> maintain on everything
```

Per person permissions become unmanageable and are never revoked when someone changes role. Teams make access follow the org chart.

---

## 3. A Real-Life Analogy

Building access cards.

Most people need the front door and their own floor. Handing out master keys because it is quicker is exactly how buildings end up insecure.

---

## 4. Write Is Not Enough on Its Own

```bash
# branch protection on main:
# - require a pull request
# - require review
# - block force push
```

Write access plus branch protection is the normal state for a developer. Protection is what makes broad write access safe.

---

## 5. Limit Admins

Admin can delete the repository, change protection rules and read secrets. Two or three people is usually right, whatever the size of the team.

```bash
gh api repos/:owner/:repo/collaborators --jq '.[] | select(.permissions.admin) | .login'
```

---

## 6. Machine Accounts

```bash
# deploy key: read-only, one repository
# GitHub App: scoped permissions, short lived tokens
# personal access token: avoid for automation
```

A personal token in CI stops working when that person leaves and carries all their access. A deploy key or an app is scoped to exactly what the job needs.

---

## 7. Review It

```bash
gh api repos/:owner/:repo/collaborators --jq '.[].login'
gh api orgs/:org/teams --jq '.[].slug'
```

Access granted for one project three years ago is still there. A quarterly review takes twenty minutes and usually removes a surprising number of people.

---

