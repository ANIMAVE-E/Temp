# Polyrepo Workflow

*Git › 12: Git Workflows*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/polyrepo-workflow

A polyrepo gives each project its own repository. Boundaries are clear and cross cutting changes need coordination.

---

## 1. Separate Repositories

![Separate repositories linked by versioned dependencies](../images/polyrepo-workflow/1785586170196-666936574.png)

```bash
github.com/company/app
github.com/company/api
github.com/company/shared-ui
```

Each has its own history, its own CI, its own versions and its own permissions. They connect through published, versioned packages.

---

## 2. What It Gives You

- Small, fast clones and quick CI
- Clear ownership per repository
- Independent release cycles
- Access control per project

---

## 3. A Real-Life Analogy

Separate filing cabinets, one per department.

Each is manageable and each department controls its own. Anything that spans two departments needs a meeting.

---

## 4. The Coordination Cost

```bash
# 1. change shared-ui, release 3.0.0
# 2. update app to 3.0.0, release
# 3. update api to 3.0.0, release
# between steps, versions disagree
```

A breaking change is three pull requests in three repositories over several days. In a monorepo it is one commit.

---

## 5. Version Discipline

```bash
"@company/shared-ui": "^3.1.0"
```

Consumers depend on published versions, so semantic versioning has to be taken seriously. Breaking something in a patch release breaks other teams without warning.

---

## 6. Working Across Repositories

```bash
npm link ../shared-ui               # local development
npm install ../shared-ui

gh search prs "shared-ui 3.0.0" --owner company
```

Linking locally lets you develop against an unpublished change. Finding every consumer of a package is a search problem that a monorepo does not have.

---

## 7. Choosing Between the Two

|  | Monorepo | Polyrepo |
|---|---|---|
| Cross cutting change | One commit | Several coordinated releases |
| Clone and CI speed | Slow at scale | Fast |
| Ownership | Needs CODEOWNERS | Natural |
| Tooling needed | Significant | Little |

Neither is right in general. Tightly coupled projects that change together want a monorepo; independent services with separate teams want separate repositories.

---

