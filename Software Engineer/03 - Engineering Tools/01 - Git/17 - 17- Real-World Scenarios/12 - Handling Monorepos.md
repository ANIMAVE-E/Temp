# Handling Monorepos

*Git › 17: Real-World Scenarios*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/handling-monorepos

A monorepo works well with the right tooling and becomes miserable without it. The problems are predictable and so are the fixes.

---

## 1. The Three Things You Need

![Ownership rules affected builds and sparse checkout](../images/handling-monorepos/1785586812985-913287942.png)

- Ownership rules, or review becomes meaningless
- Affected-only builds, or CI takes an hour for a typo fix
- Partial clone and sparse checkout, once the repository is large

---

## 2. Ownership

```bash
# CODEOWNERS
/apps/web/       @web-team
/services/api/   @backend-team
/packages/       @platform-team
/infra/          @sre-team
```

Without this, every pull request notifies everyone and nobody feels responsible. CODEOWNERS plus required review from the owner is what keeps quality up at scale.

---

## 3. A Real-Life Analogy

A large office building.

It works because floors have owners, there is a directory, and you do not have to walk the whole building to find anything.

---

## 4. Build Only What Changed

```bash
npx nx affected --target=test --base=origin/main
npx turbo run test --filter=...[origin/main]
bazel test //... --build_tests_only
```

Running the whole suite on every commit stops being viable quickly. These tools work out which projects a change can affect.

---

## 5. Keeping Checkouts Workable

```bash
git clone --filter=blob:none --sparse <url>
git sparse-checkout set apps/web packages/shared
git config core.fsmonitor true
```

Or use `scalar clone`, which applies all of these at once.

---

## 6. Versioning Inside It

```bash
npx changeset
npx lerna version
```

Packages in a monorepo still need versions when published externally. Tools like Changesets track which packages a change affects and bump them accordingly.

---

## 7. Conventions Matter More

```markdown
- Branch naming includes the affected area
- Commit scope names the package: feat(api): ...
- One pull request should not span three teams' code
```

In a small repository, conventions are nice. In a monorepo with fifty contributors, they are the only thing keeping it navigable.

---

