# SHA Hash

*Git › 1: Git Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/sha-hash

Every object in Git is named by a hash of its contents. That single decision gives Git most of its useful properties.

---

## 1. The Name Comes From the Content

![A hash derived from content changing whenever the content does](../images/sha-hash/1785572667962-820155719.png)

```bash
echo "hello" | git hash-object --stdin
ce013625030ba8dba906f756967f9e9ca394464a
```

Run that on any machine and you get the same forty characters. The name is calculated rather than assigned.

---

## 2. What It Guarantees

- Identical content is stored once, because it has one name.
- Any change to content changes the name, so corruption is detectable.
- A commit hash covers its tree and its parents, so it identifies the entire history leading to it.

That third point is the important one. Two people with the same commit hash have provably identical history, with no server needed to confirm it.

---

## 3. A Real-Life Analogy

A fingerprint rather than a name badge.

A badge is assigned and can be swapped. A fingerprint is derived from the person, so it cannot be given to somebody else and it changes if the person does.

---

## 4. Short Hashes

```bash
git log --oneline
a3f9c2d Fix login timeout

git show a3f9c2d      # the short form works
git rev-parse a3f9c2d # expand it to the full hash
```

Git accepts any unambiguous prefix, usually seven characters. On a very large repository it will ask for more when a prefix matches two objects.

---

## 5. Why History Rewriting Changes Every Hash

A commit's hash includes its parent's hash. Change any commit and every commit after it gets a new hash, because their parent changed.

```bash
git rebase -i HEAD~5
# every one of those five commits now has a different hash
```

This is why rewriting pushed history causes problems. Everyone else's clone still has the old hashes and the two histories no longer connect.

---

## 6. Referring to Commits

```bash
git show a3f9c2d           # by hash
git show HEAD~2            # by position
git show main              # by branch
git show v1.2.0            # by tag
git show :/"login timeout" # by searching the message
```

All of these resolve to a hash. The hash is the real identity and everything else is a convenient way of naming it.

---

## 7. SHA-1 and SHA-256

Git has used SHA-1 since the beginning. SHA-1 is now known to be vulnerable to deliberate collisions, which caused understandable concern.

Git added collision detection that rejects the known attack, and newer versions support SHA-256 repositories. Migration is slow because every tool and every hosting service has to support it.

For everyday use this changes nothing. It is worth knowing about because it comes up in security discussions.

---

