# Release Workflow

*Git › 11: Release Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/release-workflow

A release is a sequence of steps that should be the same every time. Writing it down is what stops the fourth release being different from the first.

---

## 1. The Steps

![Freeze test tag build and deploy](../images/release-workflow/1785585819403-781843469.png)

```bash
# 1. freeze
git checkout -b release/2.1 main

# 2. test and fix on the branch

# 3. tag
git tag -a v2.1.0 -m "Release 2.1.0"
git push origin release/2.1 v2.1.0

# 4. CI builds from the tag
# 5. deploy the artifact
```

---

## 2. Build From the Tag

```bash
git checkout v2.1.0
npm ci && npm run build
```

Building from a branch means the artifact corresponds to whatever the branch was at that moment, which nobody can reconstruct later. A tag is reproducible.

---

## 3. A Real-Life Analogy

Printing a document.

At some point you stop editing, check it, and press print. Everything after that is a different document with a different date on it.

---

## 4. Generating the Changelog

```bash
git log v2.0.0..v2.1.0 --oneline --no-merges
git log v2.0.0..v2.1.0 --pretty=format:"- %s (%an)" --no-merges

npx conventional-changelog -p angular -i CHANGELOG.md -s
```

The commits between two tags are the release notes, more or less. Good commit messages make this almost automatic.

---

## 5. Automating It

```yaml
on:
  push:
    tags:
      - 'v*'
jobs:
  release:
    steps:
      - uses: actions/checkout@v4
      - run: npm ci && npm test && npm run build
      - uses: softprops/action-gh-release@v1
```

Pushing the tag becomes the trigger for the whole release. The only manual step is deciding the version.

---

## 6. Have a Checklist

```markdown
- [ ] CI green on the release branch
- [ ] CHANGELOG updated
- [ ] Version bumped in package.json
- [ ] Migrations tested against a copy of production
- [ ] Rollback plan written down
- [ ] Tag pushed
```

The list matters most for the steps you only do every few weeks, which are exactly the ones people forget.

---

## 7. Know How to Undo It

```bash
# redeploy the previous tag
git checkout v2.0.0

# or roll forward
git checkout -b hotfix/2.1.1 v2.1.0
```

Decide the rollback plan before deploying, not during the incident. Whether you can roll back at all often depends on database migrations.

---

