# Upstream Branch

*Git › 5: Branching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/upstream-branch

An upstream branch is the remote branch your local branch is paired with. Setting it is what makes bare `git push` and `git pull` work.

---

## 1. Setting It

![A local branch paired with a remote branch](../images/upstream-branch/1785575213117-506244562.png)

```bash
git push -u origin feature/login        # -u sets the upstream

# afterwards
git push
git pull
```

Without it, every push needs the remote and branch spelled out. With it, Git knows where the branch belongs.

---

## 2. What It Enables

```bash
git status
# Your branch is ahead of 'origin/main' by 2 commits.

git push
git pull
git log @{upstream}..HEAD        # what you have that the remote does not
```

The ahead and behind counts in `git status` come entirely from the upstream. A branch without one shows nothing.

---

## 3. A Real-Life Analogy

A forwarding address on file.

Post goes to the right place without you writing it out each time. Without the address on file, every letter needs the full details.

---

## 4. Setting It Later

```bash
git branch --set-upstream-to=origin/main
git branch -u origin/feature/login

git branch -vv        # show every branch and its upstream
```

`git branch -vv` is how you check. A branch with no upstream shows nothing in brackets.

---

## 5. Setting It Automatically

```bash
git config --global push.autoSetupRemote true        # Git 2.37 and later

# older
git config --global push.default current
```

This makes the first `git push` on a new branch create the remote branch and set the upstream. It removes the most common reason to type `-u`.

---

## 6. A Different Name Upstream

```bash
git push -u origin local-name:remote-name
git branch -u origin/different-name
```

The names do not have to match. This is occasionally useful and mostly a source of confusion, so keep them the same unless there is a reason.

---

## 7. When the Upstream Disappears

```bash
git fetch --prune        # remove refs for branches deleted on the remote

git branch -vv | grep ": gone]"
git branch -vv | grep ": gone]" | awk '{print $1}' | xargs git branch -D
```

After a merged branch is deleted on the host, the local branch still points at a ref that is gone. That last command cleans up every such branch at once.

---

