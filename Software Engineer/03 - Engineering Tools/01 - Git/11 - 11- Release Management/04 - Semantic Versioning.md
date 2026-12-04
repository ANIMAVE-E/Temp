# Semantic Versioning

*Git › 11: Release Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/semantic-versioning

Semantic versioning gives a version number a meaning. Three parts, and each one answers a different question about upgrading.

---

## 1. Major Minor Patch

![The three parts of a semantic version](../images/semantic-versioning/1785585819402-11008547.png)

| Part | Increment when |
|---|---|
| MAJOR | You made an incompatible change |
| MINOR | You added functionality compatibly |
| PATCH | You fixed a bug compatibly |

```bash
2.4.1 -> 2.4.2        # bug fix
2.4.1 -> 2.5.0        # new feature
2.4.1 -> 3.0.0        # breaking change
```

---

## 2. What It Tells a Consumer

A patch upgrade should be safe. A minor upgrade should be safe. A major upgrade needs reading the release notes.

That contract is the entire value. Version numbers that do not follow it are just increasing integers.

---

## 3. A Real-Life Analogy

Editions of a textbook.

A reprint fixes typos and the page numbers still match. A new edition renumbers the chapters, and everyone's lecture notes have to be updated.

---

## 4. Pre-release and Build Metadata

```bash
2.1.0-alpha.1
2.1.0-beta.2
2.1.0-rc.1
2.1.0+20260801.abc1234
```

Anything after a hyphen is a pre-release and sorts before the plain version. Anything after a plus is build metadata and is ignored when comparing.

---

## 5. Zero Major

```bash
0.5.2 -> 0.6.0        # may break anything
```

Version 0.x.y means the API is not stable and anything can change. Publishing 1.0.0 is a commitment, which is why so many projects stay on 0.x.

---

## 6. Deriving It From Commits

```bash
feat: add bulk export           # minor
fix: handle empty cart          # patch
feat!: change the date format   # major
```

```bash
npx semantic-release
```

Conventional commit messages let a tool decide the next version and generate the changelog. That removes the argument about whether something is minor or major.

---

## 7. Version Ranges

```bash
"express": "^4.18.0"        # 4.x.x, minor and patch
"express": "~4.18.0"        # 4.18.x, patch only
"express": "4.18.2"         # exactly this
```

These ranges only mean anything if the library follows the rules. Pin exactly for anything you cannot afford to have change under you.

---

