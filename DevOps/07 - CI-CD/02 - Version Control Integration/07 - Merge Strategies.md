# Merge Strategies

*CI/CD › Version Control Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-merge-strategies

Aarav was an SRE at a stock broking app in Mumbai with about 3 lakh traders active on a normal day. At 9:15 AM, when the market opened, a new release of the order router went live. By 9:20 the error dashboard showed 4% of limit orders being rejected by the exchange gateway. Every minute meant angry traders and calls to the support desk.

The cause was one pull request merged the evening before. Finding it took ten minutes. Undoing it took another hour. The repository allowed every merge button GitHub offers, and this pull request had been merged with *rebase and merge*, which placed all 23 of its commits directly on `main`. They included messages like `wip` and `fix test again`, and nine of them did not even compile, so `git bisect` was useless. Aarav had to revert 23 commits in the right order while the market was open. The full fix took 70 minutes.

The bug was ordinary. What made it expensive was how the code had been merged. This lesson is about choosing that on purpose.

![Map of this topic. A black header node, Merge Strategies, points to six parts. Four ways to merge, from fast forward to squash. Real git output, with graphs side by side. Revert and bisect, Aarav's market open incident. Repository settings on GitHub and GitLab. CI and merge queues, testing what lands. And interview questions, what they really ask.](../images/ci-cd-merge-strategies/1796034481920-883024242.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Merge Strategy Actually Is

> 💡 **In one line**
> 
> A merge strategy is the method used to bring an approved pull request's commits into the target branch, usually a merge commit, a squash or a rebase, and it decides what main's history looks like, how easily a change can be reverted and which exact commit CI tested.

When you click the green merge button, Git can join the two lines of work in several ways. The code that ends up on `main` is the same in every case. What differs is the **history**: how many commits appear, whether there is a merge commit and whether the commit IDs are the ones you tested.

History sounds like a cosmetic concern until something breaks. Then it is the map you use to find the bad change, revert it and explain what happened. The previous topic covered pull requests. This one is about the last click on them.

> Pick the merge strategy for the day something goes wrong, not for the day everything works.

---

## 2. The Four Ways Git Can Combine Work

- **Fast forward:** if `main` has not moved since the branch started, Git just moves the `main` pointer forward. No new commit is created.
- **Merge commit:** Git creates a new commit with two parents, one from `main` and one from the branch. Every branch commit is kept. `git merge --no-ff` forces this even when a fast forward was possible.
- **Squash:** all the branch's changes become one brand new commit on `main`. The individual branch commits are not kept on main.
- **Rebase:** each branch commit is replayed on top of the latest `main`, getting a new ID, and then `main` fast forwards. History is a straight line with every commit kept.

![Three outcomes for the same pull request. A black node, PR 318 with three commits, model, wip and fix, splits into three. Merge commit keeps the three commits plus a merge commit, and undoing it needs git revert -m 1 once. Squash, highlighted in yellow, creates one new commit on main, and undoing it is a single git revert of one commit, also yellow. Rebase replays the three commits, and undoing it means reverting every commit, shown in grey.](../images/ci-cd-merge-strategies/1796034482656-15460655.png)

*Same code on main in all three cases. Very different work when you need to undo it.*

---

## 3. Seeing Each One in Git

The best way to understand the difference is to run it. The outputs below are from a small test repository on a laptop with a recent Git version; your commit IDs will differ. The branch `feature/limit-orders` has three commits, and `main` moved on with one commit called *Bump pydantic*.

#### Merge commit

```bash
git switch main
git merge --no-ff -m "Merge pull request #318 from feature/limit-orders" feature/limit-orders
git log --oneline --graph -6
```

```plaintext
*   f121c4c Merge pull request #318 from feature/limit-orders
|\  
| * 9be832b Fix test
| * 55b479e wip
| * 188bc9a Add limit order model
* | fc021d7 Bump pydantic
|/  
* ce7326c Add retry on exchange timeout
```

Everything is kept, including `wip`, and the merge commit groups the pull request together.

#### Squash

```bash
git switch main
git merge --squash feature/limit-orders
git commit -m "Add limit orders (#318)"
git log --oneline --graph -3
```

*`--squash` stages the combined changes but does not commit, so you write one clean message yourself.*

```plaintext
Automatic merge went well; stopped before committing as requested
Squash commit -- not updating HEAD
* 06a02ff Add limit orders (#318)
* fc021d7 Bump pydantic
* ce7326c Add retry on exchange timeout
```

#### Rebase

```bash
git switch feature/limit-orders
git rebase main
git switch main
git merge --ff-only feature/limit-orders
git log --oneline --graph -5
```

```plaintext
Updating fc021d7..b74a505
Fast-forward
 l | 3 +++
 1 file changed, 3 insertions(+)
 create mode 100644 l
* b74a505 Fix test
* d0d0272 wip
* 6f34104 Add limit order model
* fc021d7 Bump pydantic
* ce7326c Add retry on exchange timeout
```

A straight line, but every small commit, good or bad, is now on `main`. This is exactly what happened to Aarav's 23 commits.

---

## 4. Comparing the Strategies

|  | Merge commit | Squash | Rebase |
|---|---|---|---|
| Commits on main per PR | All of them plus one merge | Exactly one | All of them |
| History shape | Branches and joins | Straight line | Straight line |
| Undo the whole PR | `git revert -m 1 <merge>` | `git revert <commit>` | Revert each commit |
| `git bisect` | Works if every commit builds | Works well, one commit per PR | Breaks on commits that do not build |
| Small commit details | Kept | Kept only in the PR on GitHub | Kept |
| Best for | Release and hotfix merges in Git Flow | Most feature pull requests | Teams with disciplined, clean commits |

Squash is the most common default for product teams because it gives one commit per pull request. Merge commits make sense when you want to keep a branch's history as a unit, such as merging a release branch back. Rebase is a good fit only when every commit is tidy and builds on its own.

---

## 5. Setting the Strategy on GitHub and GitLab

A strategy that relies on everyone clicking the right button will fail. Turn off the buttons you do not want. On GitHub this is under Settings, General, Pull Requests, or through the API.

```bash
gh api -X PATCH repos/tradekaro/order-router \
  -F allow_squash_merge=true \
  -F allow_merge_commit=false \
  -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE \
  -f squash_merge_commit_message=PR_BODY \
  -F delete_branch_on_merge=true

gh api repos/tradekaro/order-router --jq '"squash=\(.allow_squash_merge) merge=\(.allow_merge_commit) rebase=\(.allow_rebase_merge)"'
```

*`-F` sends typed values such as booleans and `-f` sends strings. The squash commit takes the pull request title and description.*

```plaintext
squash=true merge=false rebase=false
```

Developers can still merge from the terminal, and only the allowed method will work.

```bash
gh pr merge 318 --squash --delete-branch
```

On GitLab, open Settings, Merge requests. **Merge method** offers *Merge commit*, *Merge commit with semi-linear history* and *Fast-forward merge*. **Squash commits when merging** can be set to Do not allow, Allow, Encourage or Require. On GitHub, a branch protection rule or ruleset can also *require linear history*, which blocks merge commits on that branch.

---

## 6. What Merge Strategy Means for CI

Here is a detail many people miss. With squash or rebase, the commit that lands on `main` is brand new. CI never ran on that exact commit ID. GitHub's `pull_request` event tests a temporary merge of the branch with `main`, but if `main` moved after that run, the code that lands is a combination nobody tested.

Two fixes exist. The simple one is to require branches to be up to date before merging, which forces a rebase and a fresh CI run. That works for small teams but becomes a queue of developers rebasing over and over. The better one for busy repositories is a **merge queue**.

![Merge queue flow in two rows. Top row: a pull request is approved with green checks, it enters the merge queue and waits its turn, highlighted in yellow, then GitHub builds a temporary branch of the latest main plus the pull request. Bottom row: the required checks run on the merge_group event, in yellow, and the change lands on main, exactly what was tested, shown in black.](../images/ci-cd-merge-strategies/1796034483311-64710371.png)

*A merge queue tests each pull request on top of everything ahead of it before it lands.*

For GitHub's merge queue to work, your workflow must also run on the `merge_group` event, or the queue waits forever for checks that never start.

```yaml
name: checks

on:
  pull_request:
    branches:
      - main
  merge_group:

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-go@v6
        with:
          go-version: "1.25"
      - run: go vet ./...
      - run: go test ./...
```

*The same job name, `test`, is the required check for both pull requests and the queue.*

> **Note**
> 
> Merge queues are turned on through a branch protection rule or ruleset for main. GitLab offers a similar feature called merge trains. Availability depends on your plan, so check it for private repositories.

---

## 7. Aarav's Incident, Replayed Properly

After the market open incident, Aarav changed three settings and wrote one runbook. Two months later a different bad change shipped, and this is how it went.

1. **9:17 AM:** alerts show rejected orders rising after the 9:15 deploy.
2. **Find the change:** `git log --oneline v4.12.0..v4.13.0` lists six commits, one per pull request, each with a clear title.
3. **Revert one commit:** `git revert --no-edit 06a02ff` on a branch, a fast pull request, and the queue lands it.
4. **Deploy:** the pipeline tags `v4.13.1` and ships it.
5. **9:23 AM:** rejections back to normal. Six minutes in total.

If the team had kept merge commits instead, the revert would need the `-m 1` flag, which tells Git to keep the first parent, `main`, and undo everything the branch brought in. Without it, Git refuses.

```bash
git revert --no-edit f121c4c
git revert -m 1 --no-edit f121c4c
```

```plaintext
error: commit f121c4c8962c14342b194153e016bfd1ad1a0c2f is a merge but no -m option was given.
fatal: revert failed
[main 8d8d0e5] Revert "Merge pull request #318 from feature/limit-orders"
 1 file changed, 3 deletions(-)
 delete mode 100644 l
```

> 💡 **What changed**
> 
> The code review process, the tests and the people were the same. The difference was that each pull request now reached main as one tested commit with a clear title. Finding, reverting and redeploying a bad change became a six minute job instead of a seventy minute one.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: all three strategies put the same code on main; they differ in history and undo effort.
- Reality: squash keeps the detailed commits inside the pull request page.
- Reality: one consistent strategy matters more than which one you choose.
- Reality: a merge queue tests the exact result before it lands.

**❌ Cons**

- Myth: squash merging loses code from the branch.
- Myth: squash merging throws away all the detailed history forever.
- Myth: letting developers pick any button gives the team flexibility.
- Myth: a green check on the pull request means main will be green after merging.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Allowing all three merge buttons | History mixes styles and reverts become guesswork | Allow one method in repository settings |
| Rebase merging messy commits | Broken `wip` commits on main ruin bisect | Squash, or clean up commits before merging |
| Running `git revert` on a merge commit without `-m 1` | Git refuses, and panic grows during an incident | Use `git revert -m 1 <merge>` |
| Squashing several unrelated changes in one PR | One revert removes a good change with the bad | One focused change per pull request |
| Turning on a merge queue without `merge_group` | Pull requests sit in the queue forever | Add `merge_group` to the workflow triggers |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it shows whether you have handled a real rollback.

| Question | What a strong answer includes |
|---|---|
| Merge commit vs squash vs rebase? | Commits kept, history shape, revert effort, bisect behaviour |
| Which would you choose for a product team? | Usually squash for features, merge commits for release merges, enforced in settings |
| How do you revert a merged PR? | Revert the squash commit, or `git revert -m 1` for a merge commit |
| Why can main break after a green PR? | Main moved after the run; fix with up to date rule or merge queue |
| What is a merge queue? | Tests each PR on top of latest main and earlier queued PRs before landing |

#### A weak answer and a strong one

> Squash is better because it keeps the history clean.

> All three put the same code on main, so I choose for rollback. We squash feature pull requests, so each one is a single commit with the PR title, and a revert is one command. We disabled the other buttons and use a merge queue, because a green PR can still break main if main moved. In one incident, rebase merged commits took us 70 minutes to revert. After squash it took six.

The strong answer gives a reason, names the settings and connects the choice to a measured result.

---

## 11. Try This Today

Compare all three strategies in about 20 minutes, on your laptop or in a free GitHub repository.

- **Set up:** create a repository with one commit on main, then a branch with three commits including one called `wip`.
- **Move main:** add one more commit on main so a fast forward is not possible.
- **Merge three ways:** create branches `t-merge`, `t-squash` and `t-rebase` from main and use the commands from section 3 on each.
- **Compare:** run `git log --oneline --graph` on each and write down what you see.
- **Undo:** revert the change on each branch and note which needed `-m 1` and which needed several reverts.

---

## 12. Key Takeaways

- Merge commit, squash and rebase put the same code on main but leave very different histories.
- Squash gives one commit per pull request, which makes reverts and bisect simple.
- Reverting a merge commit needs `git revert -m 1`.
- Enforce one method in repository settings instead of trusting the button choice.
- A merge queue, triggered by `merge_group`, makes sure what lands on main is what was tested.
- Next up is **Webhooks**, which explains how a push or merge on the git host actually notifies your CI system to start a pipeline.
