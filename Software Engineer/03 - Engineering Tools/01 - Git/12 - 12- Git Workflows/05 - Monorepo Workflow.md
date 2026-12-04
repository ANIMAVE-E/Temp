# Monorepo Workflow

*Git › 12: Git Workflows*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/monorepo-workflow

A monorepo keeps several projects in one repository. One commit can change the library and every consumer of it at the same time.

---

## 1. One Repository Many Projects

![One repository holding several projects changed by one commit](../images/monorepo-workflow/1785586170196-551230949.png)

```bash
app/
api/
packages/shared-ui/
packages/shared-types/
```

A breaking change to `shared-types` and the fixes in `app` and `api` are one commit. There is no window where they disagree.

---

## 2. What It Gives You

- Atomic changes across project boundaries
- One version of every dependency
- Easy refactoring across the whole codebase
- One place for tooling and CI configuration

---

## 3. A Real-Life Analogy

One filing cabinet for the whole office.

Anything can be cross referenced against anything. The cabinet gets very large, and finding things needs a proper index.

---

## 4. What It Costs

```bash
git clone <url>        # slow, if the repository is large
git status              # slow, if the working tree is large
```

Git operations scale with the size of the tree. Above a certain point you need sparse checkout, partial clone and the filesystem monitor.

```bash
git config core.fsmonitor true
git config core.untrackedCache true
```

---

## 5. Only Build What Changed

```bash
git diff --name-only origin/main | cut -d/ -f1 | sort -u

npx nx affected --target=test
npx turbo run build --filter=...[origin/main]
```

Running every test on every commit does not scale. Tools like Nx, Turborepo and Bazel work out which projects a change affects.

---

## 6. Ownership

```bash
# CODEOWNERS
/app/           @web-team
/api/           @backend-team
/packages/      @platform-team
```

Without ownership rules, everyone is a reviewer for everything and nobody reviews anything. CODEOWNERS is what keeps review meaningful at scale.

---

## 7. Working on Part of It

```bash
git clone --filter=blob:none <url>
git sparse-checkout init --cone
git sparse-checkout set app packages/shared-ui
```

You get the full history and only the directories you named on disk. On a very large monorepo this is the difference between a usable checkout and an unusable one.

---

