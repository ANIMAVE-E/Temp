# GitHub Flow

*Git › 12: Git Workflows*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/github-flow

GitHub Flow is the simplest workflow that still has review. One long lived branch and short branches off it.

---

## 1. The Whole Thing

![Branch from main open a pull request review merge and deploy](../images/github-flow/1785586170193-798368889.png)

```bash
git checkout main && git pull
git checkout -b add-password-reset
# work, commit
git push -u origin add-password-reset
# pull request, review, merge, deploy
```

There is no develop branch, no release branch and no version branches. Everything that is merged into main is deployed.

---

## 2. main Is Always Deployable

This is the rule the whole workflow rests on. Anything merged has passed CI and review, so main can be deployed at any moment without checking.

If main is sometimes broken, the workflow does not work and you need either better tests or a different model.

---

## 3. A Real-Life Analogy

A restaurant kitchen with one pass.

A dish is either being prepared or it has gone out. There is no holding area, which only works because nothing leaves the kitchen until it is right.

---

## 4. Where It Fits

- Web applications deployed several times a day
- Services where only one version is live
- Teams with good automated tests

It does not fit software where several versions are supported at once, because there is nowhere to make a fix for an old version.

---

## 5. Deploy Before or After Merging

```bash
# GitHub's own variant: deploy the branch, then merge if it is fine
# more common: merge, then deploy main
```

Deploying the branch first means main only ever contains code that has run in production. It needs infrastructure that can run any branch, which most teams do not have.

---

## 6. Keep Branches Short

```bash
git log --oneline main..HEAD | wc -l
```

A branch open for a week is against the spirit of it. Feature flags are how you merge incomplete work without shipping it.

---

## 7. What You Need in Place

```bash
# branch protection on main
# required status checks
# automatic deployment on merge
```

The simplicity comes from automation. Without CI and automatic deploys, this is just working on main with extra steps.

---

