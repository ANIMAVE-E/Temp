# Environment Branches

*Git › 16: CI/CD Integration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/environment-branches

An environment branch holds exactly what is deployed to that environment. Merging into it is the deployment.

---

## 1. A Branch per Environment

![Changes promoted from main through staging to production](../images/environment-branches/1785586506894-445620279.png)

```bash
main          # deployed to dev automatically
staging       # merge from main to deploy to staging
production    # merge from staging to deploy to production
```

Code only moves downstream. Looking at the production branch tells you exactly what is running.

---

## 2. Promoting

```bash
git checkout staging
git merge main --ff-only
git push

git checkout production
git merge staging --ff-only
git push
```

`--ff-only` is important. It refuses if the branches have diverged, which they should not, and catches a commit made directly to an environment branch.

---

## 3. A Real-Life Analogy

Three shelves labelled draft, reviewed and published.

A document moves along the shelves in order. Anyone can look at a shelf and see exactly what is at that stage.

---

## 4. Never Commit Directly

```bash
# wrong
git checkout production && git commit -m "quick fix"
```

A commit that exists only on the production branch is missing from main and will be wiped out by the next promotion. Every change enters through main.

> **Protect the branches**
> 
> Branch protection with pull requests required stops this happening in the first place.

---

## 5. Hotfixes

```bash
git checkout -b hotfix/x main
# fix, merge to main
git checkout staging && git merge main
git checkout production && git merge staging
```

Even under pressure, the fix goes to main first and is promoted quickly. It is one extra command and it keeps the model intact.

---

## 6. Against Tags

|  | Environment branches | Tags plus a deploy tool |
|---|---|---|
| What is deployed | Read the branch | Read the deploy record |
| Deploying | Merge | Run a pipeline |
| Rollback | Reset the branch | Redeploy an old tag |
| Fits | GitLab Flow GitOps | Most hosted CI |

---

## 7. Where They Fit Best

GitOps tools like Argo CD and Flux watch a branch and reconcile the cluster to it. There, an environment branch is not a convention but the actual mechanism.

```bash
# Argo CD watches the production branch of the config repository
```

---

