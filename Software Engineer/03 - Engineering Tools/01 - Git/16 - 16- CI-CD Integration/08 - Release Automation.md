# Release Automation

*Git › 16: CI/CD Integration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/release-automation

Release automation derives the version, the changelog and the tag from your commits. It removes the arguing and the forgetting.

---

## 1. Commits Drive Everything

![Conventional commits producing a version changelog and tag](../images/release-automation/1785586506894-821184920.png)

```bash
fix: handle empty cart          # patch, 2.1.0 -> 2.1.1
feat: add bulk export           # minor, 2.1.1 -> 2.2.0
feat!: change the date format   # major, 2.2.0 -> 3.0.0
```

The commit type decides the version bump. That only works if the whole team writes messages in the format, which is what commitlint enforces.

---

## 2. semantic-release

```yaml
on:
  push:
    branches: [main]

jobs:
  release:
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }
      - run: npx semantic-release
```

It works out the version, writes the changelog, creates the tag, publishes the package and opens the GitHub release. Merging to main is the only manual step.

---

## 3. A Real-Life Analogy

Minutes generated from the agenda.

If the agenda items were written properly, the minutes write themselves. The discipline is at the input, not the output.

---

## 4. Release Please

```yaml
- uses: googleapis/release-please-action@v4
  with:
    release-type: node
```

This opens a pull request containing the version bump and the changelog rather than releasing immediately. Merging that pull request is the release, which keeps a human in the loop.

---

## 5. Enforce the Format

```bash
npm install --save-dev @commitlint/cli @commitlint/config-conventional
npx husky add .husky/commit-msg 'npx commitlint --edit $1'
```

Automation that reads commit messages is only as good as the messages. Half the team following the convention is worse than none of them.

---

## 6. Full History Required

```yaml
- uses: actions/checkout@v4
  with:
    fetch-depth: 0
```

These tools need to see the commits since the last tag. With the default shallow checkout they will compute the wrong version, usually silently.

---

## 7. Where It Fits

- Libraries and packages, where consumers depend on correct versioning
- Services deployed continuously from main
- Anywhere the release process is currently a document nobody follows

For a product on a fixed release train with manual QA, a tag and a changelog written by a person is often the better fit.

---

