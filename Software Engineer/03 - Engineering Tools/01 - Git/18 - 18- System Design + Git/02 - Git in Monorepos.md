# Git in Monorepos

*Git › 18: System Design + Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-in-monorepos

A monorepo puts everything in one place. It solves coordination and creates a scaling problem, and both are worth understanding before choosing.

---

## 1. What You Gain

![One repository giving atomic changes and one dependency set](../images/git-in-monorepos/1785586812986-534794980.png)

- One commit can change a library and every consumer
- One version of every dependency, so no diamond conflicts
- Refactoring across the whole codebase is possible
- One place for tooling, CI configuration and standards

---

## 2. The Atomic Change

```bash
git commit -m "Rename User.email to User.emailAddress"
# packages/types, services/api and apps/web, all in one commit
```

In separate repositories this is three pull requests over several days with a window where things disagree. That window is where bugs live.

---

## 3. A Real-Life Analogy

One office rather than several buildings.

Any conversation can happen immediately. The building has to be big, and finding people needs a directory.

---

## 4. What It Costs

```bash
git clone <url>        # minutes, not seconds
git status              # slow on a large working tree
# CI must decide what to build
```

Git operations scale with tree size and object count. Above a certain point you need partial clone, sparse checkout and a build system that understands dependencies.

---

## 5. The Tooling You Need

```bash
scalar clone <url>                          # Git side
npx nx affected --target=test               # build side
# CODEOWNERS                                  # review side
```

A monorepo without affected-only builds means every commit runs every test. That is what makes people hate them.

---

## 6. Ownership Is Not Optional

```bash
# CODEOWNERS
/apps/web/       @web-team
/services/api/   @backend-team
/packages/       @platform-team
```

Without boundaries, a monorepo becomes a codebase with no owners. The directory structure has to mean something.

---

## 7. Who Uses One

Google, Meta and Microsoft all run enormous monorepos, with custom tooling to make Git or its equivalent cope. That tooling is now largely available: Scalar, partial clone, Nx, Turborepo and Bazel.

The honest summary is that a monorepo is a good default for a codebase whose parts change together, and it needs investment once it grows.

---

