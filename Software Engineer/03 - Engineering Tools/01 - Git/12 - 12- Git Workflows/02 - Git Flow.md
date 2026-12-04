# Git Flow

*Git › 12: Git Workflows*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-flow

Git Flow is the branching model with develop, release and hotfix branches. It was hugely influential and it fits fewer projects than people assume.

---

## 1. The Branches

![Feature into develop develop into release release into main](../images/git-flow/1785586170195-136335697.png)

| Branch | Holds |
|---|---|
| main | Released code only every commit is a version |
| develop | Integration branch for the next release |
| feature/* | Work in progress branched from develop |
| release/* | A version being stabilised |
| hotfix/* | Urgent fixes branched from main |

---

## 2. The Flow

```bash
git checkout -b feature/login develop
# work
git checkout develop && git merge feature/login

git checkout -b release/2.1 develop
# stabilise
git checkout main && git merge release/2.1
git tag -a v2.1.0
git checkout develop && git merge release/2.1
```

---

## 3. A Real-Life Analogy

A publishing house with a drafts desk, an editing desk and a print room.

Every stage has its own place and its own rules. It is heavy machinery, and it exists because printing the wrong thing is expensive.

---

## 4. Where It Fits

- Software installed by customers, with several supported versions
- Scheduled releases rather than continuous deployment
- Products where a release has to be stabilised over days or weeks

Desktop applications, mobile apps with review queues and on-premise software are the natural fit.

---

## 5. Where It Does Not

A web app deployed twice a day gets develop, release and hotfix branches for a product with exactly one live version. The overhead is real and the benefit is not.

The author of the original post has since said as much, recommending GitHub Flow for continuously delivered software.

---

## 6. The Tooling

```bash
git flow init
git flow feature start login
git flow feature finish login
git flow release start 2.1.0
```

The `git-flow` extension automates the branch and merge commands. It is not required and it removes a lot of the typing.

---

## 7. Merging Back Everywhere

```bash
git checkout main && git merge hotfix/2.1.1
git checkout develop && git merge hotfix/2.1.1
git checkout release/2.2 && git merge hotfix/2.1.1
```

Every hotfix has to reach main, develop and any active release branch. Forgetting one is the most common Git Flow bug and it reintroduces the fixed bug in a later version.

---

