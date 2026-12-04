# Git in Polyrepos

*Git › 18: System Design + Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-in-polyrepos

Separate repositories keep each one small and fast. The cost is that anything spanning them becomes a project.

---

## 1. What You Gain

![A repository per service with clear ownership and fast CI](../images/git-in-polyrepos/1785586812986-368247720.png)

- Fast clones and fast CI, because each repository is small
- Ownership is obvious from the repository name
- Access control per project, which matters in regulated settings
- Independent release cycles with no coordination

---

## 2. The Cost

```bash
# change a shared library
# 1. release library 3.0.0
# 2. pull request in service-a
# 3. pull request in service-b
# 4. pull request in service-c
# each needs review, CI and a deploy
```

A rename that takes one commit in a monorepo takes a week here. That is the whole trade.

---

## 3. A Real-Life Analogy

Departments in separate buildings.

Each runs efficiently on its own. Anything requiring three departments needs scheduling, and some things simply never happen because of it.

---

## 4. Versioning Is Load Bearing

```bash
"@company/shared": "^3.1.0"
```

Consumers depend on published versions, so semantic versioning has to be taken seriously. Breaking something in a patch release breaks other teams with no warning.

---

## 5. Finding Everything

```bash
gh search code "@company/shared" --owner company
gh search prs "shared 3.0.0" --owner company
```

Answering who uses this function is a search across repositories rather than a grep. It is one of the quieter costs.

---

## 6. Keeping Them Consistent

```bash
gh repo create new-service --template company/service-template

# or a tool that syncs shared files across repositories
```

Twenty repositories drift apart. A template plus something that propagates shared CI configuration is what keeps them from becoming twenty different projects.

---

## 7. Choosing

| Favour | When |
|---|---|
| Monorepo | Parts change together one org shared tooling |
| Polyrepo | Independent teams separate release cycles external contributors |

Many organisations run both: a monorepo for the product and separate repositories for open source libraries and infrastructure.

---

