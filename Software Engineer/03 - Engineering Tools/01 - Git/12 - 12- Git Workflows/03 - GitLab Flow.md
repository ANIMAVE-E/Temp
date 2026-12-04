# GitLab Flow

*Git › 12: Git Workflows*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/gitlab-flow

GitLab Flow sits between the other two. One main branch plus branches that represent environments.

---

## 1. Environment Branches

![Changes flowing from main through pre-production to production](../images/gitlab-flow/1785586170195-535124588.png)

```bash
main             # everything merged, deployed to staging
pre-production   # promoted from main
production       # promoted from pre-production
```

Code only ever moves downstream. A change reaches production by being merged from pre-production, never by being pushed directly.

---

## 2. Promotion Not Deployment

```bash
git checkout pre-production
git merge main
git push

git checkout production
git merge pre-production
git push
```

Each merge triggers a deploy to that environment. The branch is a record of exactly what is running there, which is the main benefit.

---

## 3. A Real-Life Analogy

Stages of approval for a document.

Draft, reviewed, approved. It only moves in one direction, and at any moment you can see which version each stage holds.

---

## 4. Where It Fits

- Several environments that need to hold different versions
- Deployments that need approval rather than happening on merge
- Regulated environments where you must show what is live

---

## 5. Release Branches Instead

```bash
git checkout -b 2-1-stable main
git cherry-pick abc1234        # backport a fix
```

For versioned software, GitLab Flow uses stable branches per version rather than environment branches. Fixes go to main first, then get cherry-picked back.

Fixing main first is the rule. It stops a fix existing only on an old branch.

---

## 6. Upstream First

```bash
# always: main -> pre-production -> production
# never:  a fix committed straight to production
```

A hotfix committed directly to the production branch is missing from main and will be undone by the next promotion. Every change enters through main.

---

## 7. Compared to the Others

|  | Branches | Suits |
|---|---|---|
| GitHub Flow | main plus features | Continuous deployment |
| GitLab Flow | main plus environments | Staged promotion |
| Git Flow | main develop release hotfix | Versioned releases |

---

