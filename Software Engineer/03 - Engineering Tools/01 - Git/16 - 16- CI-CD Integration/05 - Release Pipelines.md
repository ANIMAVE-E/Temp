# Release Pipelines

*Git › 16: CI/CD Integration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/release-pipelines

A release pipeline turns a tag into a published artifact. The rule that makes it trustworthy is building once.

---

## 1. Triggered by a Tag

![A tag triggering one build that produces the released artifact](../images/release-pipelines/1785586506893-379753726.png)

```yaml
on:
  push:
    tags: ['v*']

jobs:
  release:
    steps:
      - uses: actions/checkout@v4
      - run: npm ci && npm test && npm run build
      - uses: softprops/action-gh-release@v1
        with:
          files: dist/*
```

---

## 2. Build Once

```bash
# build once, tagged with the version
docker build -t app:v2.1.0 .
docker push registry/app:v2.1.0

# then deploy that exact image everywhere
```

Rebuilding for each environment means staging and production are running different binaries. Whatever you tested is not what you shipped.

---

## 3. A Real-Life Analogy

Printing one run and shipping from it.

Every copy is identical. Printing separately for each shop introduces differences nobody checked for.

---

## 4. Version From the Tag

```bash
VERSION=${GITHUB_REF#refs/tags/v}
npm version "$VERSION" --no-git-tag-version
docker build -t "app:$VERSION" .
```

Deriving the version from the tag means there is one source of truth and no chance of the tag and the artifact disagreeing.

---

## 5. Release Notes

```bash
gh release create v2.1.0 --generate-notes
git log v2.0.0..v2.1.0 --pretty="- %s" --no-merges > notes.md
gh release create v2.1.0 --notes-file notes.md dist/*
```

---

## 6. Provenance

```yaml
- uses: actions/attest-build-provenance@v1
  with:
    subject-path: dist/*
```

An attestation records which workflow, which commit and which runner produced the artifact. It is becoming expected for anything published publicly.

---

## 7. Fail Loudly

```yaml
- run: npm test
- run: npm audit --audit-level=high
- run: ./verify-artifact.sh
```

A release pipeline that publishes a broken build is worse than one that fails. Put every check before the publish step, not after.

---

