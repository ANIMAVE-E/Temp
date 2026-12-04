# Branching Strategy

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/branching-strategy

A branching strategy is an agreement about where work happens and how it reaches production. Teams argue about this more than almost anything else in Git.

---

## 1. The Choice

![Team size and release cadence pointing at a strategy](../images/branching-strategy/1785575213115-935359005.png)

| Strategy | Suits |
|---|---|
| Trunk based | Continuous deployment strong test coverage |
| GitHub Flow | Web apps shipping several times a day |
| Git Flow | Versioned software with scheduled releases |
| GitLab Flow | Several environments to promote through |

---

## 2. What Actually Decides It

- How often you deploy, since a daily release makes long branches painful
- Whether you support old versions, which requires release branches
- How much you trust your tests, since that decides how short branches can be
- Team size, because more people means more parallel branches

Nobody picks a strategy in the abstract. It falls out of how the team already ships.

---

## 3. A Real-Life Analogy

Traffic rules for a road.

A quiet lane needs almost none. A six lane junction needs signals, lanes and right of way. Applying the junction's rules to the lane just slows everyone down.

---

## 4. The Common Failure

Adopting Git Flow for a web app that deploys twice a day. You get develop, release and hotfix branches for a product that has exactly one live version.

The overhead is real and the benefit is not. Start with the simplest thing and add structure when something actually hurts.

---

## 5. What Every Strategy Agrees On

```bash
# main is always deployable
# work happens on a branch
# changes reach main through review
git checkout -b feature/thing main
git push -u origin feature/thing
```

The differences are about what sits between a branch and production. The basic loop is the same everywhere.

---

## 6. Write It Down

```bash
# CONTRIBUTING.md
# Branch from main. Name it type/ticket-description.
# Squash merge into main. Delete the branch after.
# Tag main for a release. Never commit to main directly.
```

An unwritten strategy becomes four different strategies within a month. One page in the repository settles most of the arguments before they start.

---

## 7. Enforce What Matters

```bash
# branch protection on main
# - require a pull request
# - require CI to pass
# - require one approval
# - no force push
```

Rules that rely on everyone remembering are followed for about two weeks. The few that really matter belong in branch protection, where the host enforces them.

---

