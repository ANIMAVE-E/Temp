# Squash Merge

*Git › 6: Merging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/squash-merge

A squash merge brings a branch's changes into main as one commit, discarding the branch's own history.

---

## 1. One Commit No Parent Link

![A branch of many commits arriving as a single commit](../images/squash-merge/1785575616895-352144327.png)

```bash
git checkout main
git merge --squash feature/login
git commit -m "Add login flow"
```

Note the separate commit step. `--squash` stages the changes and stops, so you write the message yourself.

---

## 2. Main Stays Linear

```bash
git log --oneline --graph main
# * 7f3e9d1 Add login flow
# * 2b8c4a6 Fix the export encoding
# * 8b1e4f6 Update the deployment docs
```

One line per feature and no branch structure at all. For a team where every branch is one unit of work, this reads extremely well.

---

## 3. A Real-Life Analogy

Minutes of a meeting rather than the transcript.

What was decided is recorded. The forty minutes of discussion that got there is not, and usually nobody misses it.

---

## 4. The Branch Is Not Marked as Merged

```bash
git branch --merged main        # the squashed branch does not appear
git branch -d feature/login      # error: not fully merged
git branch -D feature/login      # force delete
```

The squash commit has no link to the branch's commits, so Git cannot tell they are included. This is the most common surprise with squash merging.

---

## 5. Do Not Reuse the Branch

```bash
# after a squash merge, do not do this
git checkout feature/login
git merge main                    # every old commit comes back as a conflict
```

Merging main back into a squashed branch reintroduces the original commits alongside the squashed version. Delete the branch and make a new one.

---

## 6. Losing Real Structure

A branch containing a refactor and a feature squashes into one commit that cannot be reverted separately. Bisect also lands on a large commit instead of a small one.

Squash when the branch is one idea. Merge normally when it is several.

---

## 7. Write a Real Message

```bash
git commit -m "Add password reset flow" -m "
Adds the request endpoint, the email template and the token
table. Tokens expire after 30 minutes.

Closes #142"
```

The squash commit is the only record left of the whole branch. Accepting the host's default message, which is just a list of the squashed subjects, wastes that.

---

