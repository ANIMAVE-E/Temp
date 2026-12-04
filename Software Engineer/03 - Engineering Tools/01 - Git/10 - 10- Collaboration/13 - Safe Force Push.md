# Safe Force Push

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/safe-force-push

`--force-with-lease` is a force push that first checks nobody else has pushed. There is almost no reason to use plain `--force`.

---

## 1. The Check

![The push proceeding only if the remote is where you last saw it](../images/safe-force-push/1785585819401-707137099.png)

```bash
git push --force-with-lease
# ! [rejected] feature (stale info)
# error: failed to push some refs
```

It compares the remote branch against your remote tracking ref. If they differ, someone pushed since your last fetch and the push is refused.

---

## 2. Why It Matters

```bash
# you rebase, meanwhile a colleague pushes a commit
git push --force               # their commit is gone
git push --force-with-lease    # rejected, their commit is safe
```

This is the exact case where a force push destroys work. The lease turns it into an error message.

---

## 3. A Real-Life Analogy

Checking whether anyone edited the document since you downloaded it.

If nothing changed, upload your version. If it did, stop and look, because overwriting would delete their work.

---

## 4. Fetch Defeats It

```bash
git fetch                       # updates the tracking ref
git push --force-with-lease     # now it agrees, and pushes
```

Fetching makes your tracking ref match the remote, so the lease sees no difference. Do not fetch and immediately force push without looking at what arrived.

---

## 5. force-if-includes

```bash
git push --force-with-lease --force-if-includes
```

Added in Git 2.30. It also checks that your branch actually contains what you fetched, which closes the gap above.

---

## 6. Being Explicit

```bash
git push --force-with-lease=feature/login:abc1234
```

This asserts the remote is at exactly that hash. In a script, being explicit is better than relying on whatever the tracking ref happens to hold.

---

## 7. Make It the Default

```bash
git config --global alias.pushf 'push --force-with-lease'

# in CI, where there is no tracking ref
git push --force-with-lease=branch:$EXPECTED_SHA
```

An alias means the safe version is the one your fingers type. In automation, pass the expected hash explicitly since the lease has nothing to compare against otherwise.

---

