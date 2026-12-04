# Human Approval Before Merging

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-human-approval-before-merging

A coding agent can write and test and review changes. It should not decide alone that they go live. **Human approval before merging** is the gate between an agent's pull request and the main branch. The gate checks that tests pass and that no serious review finding is open. A person must approve the exact latest commit. Sensitive areas such as payments and database changes need the owner's approval. Changes too large to review must be split. The agent can never approve its own work.

![A pull request from the agent passes tests and review. A person approves the latest commit and the owner approves sensitive files. Then it can merge](../images/aad-human-approval-before-merging/overview.png)

*The last yes always comes from a person.*

This lesson covers what the merge gate checks and why approvals go stale. It also covers which files need owners. A Python example then runs a merge gate over four pull requests.

---

## 1. Understanding the Merge Gate

These words describe approval before merging.

- **Merge gate:** The checks a pull request must pass before it can merge.
- **Approver:** The person who says yes to a change.
- **Head commit:** The latest commit on the pull request's branch.
- **Stale approval:** An approval given before newer commits were added.
- **Sensitive path:** A folder such as payments where an owner must approve.
- **Size limit:** The largest change a person can review properly.

> 💡 **Think of It Like This**
> 
> Think of a lock factory in Dindigul sending a new lock design to production. The designer cannot approve his own drawing. The production head signs the exact version that will be made. Any change to the key mechanism also needs the chief engineer's signature.
> 
> If the drawing changes after signing it must be signed again.
> 
> **The production head's signature is the approval and the key mechanism is a sensitive path. A changed drawing means a stale approval.**

---

## 2. A Real Story: Merged Because the Tests Passed

Dindigul in Tamil Nadu is famous for its locks. Its lock makers sell to dealers across the country through online portals.

### 2.1 The Setup

A lock maker in Dindigul ran a dealer portal. Owner Muthukumar Pandian wanted faster updates. Developer Kavya Ramasamy set the agent's pull requests to merge on their own once the tests passed.

### 2.2 What Went Wrong

One change from the agent altered discount rounding in the payments folder. The tests did not cover that path and they passed. It merged at once.

Another time Kavya approved a pull request and the agent then pushed one more commit. That commit merged under the old approval without anyone reading it. Dealer invoices were wrong for three days.

![Agent changes merged when tests passed. Discount rounding changed in payments. A late commit after approval merged too. Then three days of invoices were wrong](../images/aad-human-approval-before-merging/auto-merge.png)

*Green tests are not the same as a person's yes.*

### 2.3 A Real Gate

Kavya replaced auto merge with a merge gate.

> 💡 **Step by Step**
> 
> - Tests had to pass and no high review finding could be open.
> - A person other than the agent had to approve.
> - The approval had to be for the latest commit.
> - Changes in payments or migrations needed the owner's approval.
> - Changes over 400 lines had to be split before review.

---

## 3. What the Gate Checks

Each check closes one gap.

| Check | Why |
|---|---|
| Tests pass | The change works for the cases covered |
| No high findings | Known serious risks are fixed |
| A human approves | Someone accountable has read it |
| Approval is current | The person saw the code that will merge |
| Owner for sensitive paths | Money and data changes get expert eyes |
| Size under a limit | Reviewers can actually read it |

> **Golden Rule**
> 
> Never let an agent approve or merge its own change. The final yes must come from a person who read the latest commit.

---

## 4. Stale Approvals

An approval covers the code that existed when it was given.

![A person approves commit c0e8. The agent then pushes commit c4d2. The gate asks whether the approval is for the latest commit. If not ask again. If so merge](../images/aad-human-approval-before-merging/stale.png)

*New commits need a new look.*

- **Record the commit:** Store which commit each approval covered.
- **Compare at merge:** The approval must match the head commit.
- **Ask again:** Any new commit sends the pull request back for review.

---

## 5. Sensitive Paths and Size

Some changes need more care than others.

- **Owner lists:** Map folders such as payments and migrations to their owners.
- **Owner approval:** A general approval is not enough for those folders.
- **Size limits:** Very large changes get skimmed and not reviewed.
- **Split big work:** Several small pull requests are easier to check than one huge one.

### 5.1 The Same Gate on GitHub

You rarely build this gate from scratch. Code hosts already have it and the job is to switch the right settings on for the main branch. On GitHub these live in branch protection rules or rulesets.

| Gate Check | GitHub Setting |
|---|---|
| Tests pass | Require status checks to pass before merging |
| A human approves | Require a pull request before merging with at least one required approval |
| Approval is current | Dismiss stale pull request approvals when new commits are pushed |
| Owner for sensitive paths | Require review from Code Owners plus a CODEOWNERS file |
| Nobody slips past | Do not allow bypassing the above settings |

A CODEOWNERS file maps paths to the people or teams who must approve changes there. It lives in the repository such as in `.github/CODEOWNERS`.

```text
/payments/    @dealer-portal/payments-owners
/migrations/  @dealer-portal/db-owners
```

GitLab has the same ideas under approval rules and code owners. Two things are left for you. A size limit is usually a small CI check that fails when the diff is too large. And the agent's own account must not be a code owner or an admin who can bypass the rules. The approver's identity must come from the platform and not from anything the agent writes.

---

## 6. Build a Merge Gate in Python

This example checks four pull requests against a merge gate. One passes. One touches payments without the owner. One has an approval for an older commit. One is huge and has a high finding and only the agent's approval. Then the owner approves the payments change and it passes.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
SENSITIVE = {"payments/": "owner", "migrations/": "owner"}
MAX_LINES = 400
PULL_REQUESTS = [
    {"id": 41, "files": ["catalog/locks.py"], "lines": 38, "tests": True, "high_findings": 0,
     "head": "a1f3", "approvals": [{"by": "kavya", "role": "developer", "at": "a1f3"}]},
    {"id": 42, "files": ["payments/discount.py"], "lines": 12, "tests": True, "high_findings": 0,
     "head": "b7c9", "approvals": [{"by": "kavya", "role": "developer", "at": "b7c9"}]},
    {"id": 43, "files": ["catalog/search.py"], "lines": 55, "tests": True, "high_findings": 0,
     "head": "c4d2", "approvals": [{"by": "kavya", "role": "developer", "at": "c0e8"}]},
    {"id": 44, "files": ["catalog/import.py", "catalog/export.py"], "lines": 910, "tests": True, "high_findings": 1,
     "head": "d9a6", "approvals": [{"by": "coding-agent", "role": "agent", "at": "d9a6"}]},
]


def merge_gate(pr):
    reasons = []
    if not pr["tests"]:
        reasons.append("tests fail")
    if pr["high_findings"]:
        reasons.append(f"{pr['high_findings']} high review finding open")
    human = [a for a in pr["approvals"] if a["role"] != "agent"]
    if not human:
        reasons.append("no human approval")
    current = [a for a in human if a["at"] == pr["head"]]
    if human and not current:
        reasons.append("approval is for an older commit")
    for prefix, role in SENSITIVE.items():
        if any(f.startswith(prefix) for f in pr["files"]) and not any(a["role"] == role for a in current):
            reasons.append(f"{prefix} needs {role} approval")
    if pr["lines"] > MAX_LINES:
        reasons.append(f"{pr['lines']} lines is too big to review so split it")
    return ("merge allowed", []) if not reasons else ("blocked", reasons)


for pr in PULL_REQUESTS:
    verdict, reasons = merge_gate(pr)
    print(f"PR {pr['id']}  {verdict:<13} {'; '.join(reasons)}".rstrip())
pr = PULL_REQUESTS[1]
pr["approvals"].append({"by": "muthukumar", "role": "owner", "at": pr["head"]})
print(f"PR 42 after the owner approves -> {merge_gate(pr)[0]}")
```

### 6.2 What You Will See

Save the file as merge_gate.py and run `python merge_gate.py`.

```text
PR 41  merge allowed
PR 42  blocked       payments/ needs owner approval
PR 43  blocked       approval is for an older commit
PR 44  blocked       1 high review finding open; no human approval; 910 lines is too big to review so split it
PR 42 after the owner approves -> merge allowed
```

### 6.3 How the Code Works

1. **SENSITIVE.** Folders that need an owner's approval.
2. **PULL_REQUESTS.** Four requests with files and size and checks and approvals.
3. **human.** Approvals that did not come from the agent.
4. **current.** Human approvals that match the head commit.
5. **merge_gate.** Returns merge allowed or blocked with every reason.

Look at the four lines. Only PR 41 could merge at first. PR 43 had a real approval but for an older commit. PR 44 failed three ways including an approval from the agent itself. PR 42 passed once the owner approved. In this example each approval carries a role field. In a real gate the role must come from the code host's records of who clicked approve. If the agent could write its own role it could simply call itself a developer.

### 6.4 Try These Changes Yourself

1. Add a new commit to PR 41 and see its approval go stale.
2. Add migrations to the files of PR 41 and run the gate.
3. Lower the size limit to 50 lines.

---

## 7. Common Mistakes

These mistakes turn approval into a formality.

### 7.1 Mistakes Teams Make

- Auto merging when tests pass.
- Letting the agent approve itself.
- Keeping approvals after new commits.
- Treating every folder the same.
- Approving huge changes nobody can read.
- Merging with serious findings open.
- Giving the agent's account rights to bypass branch protection.

> **Golden Rule**
> 
> Tie every approval to a commit. When the code changes the approval must be given again.

---

## 8. Interview Questions

These questions check whether you can design a merge gate.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not auto merge on green tests? | Tests miss things a person would catch. |
| Who may approve an agent's change? | A person and never the agent. |
| What is a stale approval? | One given before newer commits were added. |
| What is a sensitive path? | A folder such as payments that needs its owner's approval. |
| Why limit change size? | Huge changes cannot be reviewed properly. |
| What does the gate return? | Allowed or blocked with every reason. |
| How do you make GitHub drop a stale approval? | Turn on dismiss stale pull request approvals when new commits are pushed. |
| What does a CODEOWNERS file do? | It names who must approve changes to each path. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Agents propose and people approve.
- Approvals must cover the latest commit.
- Sensitive paths need their owners.
- Big changes must be split.
- Tests and findings are checked first.

### 9.2 What Comes Next

Every piece of a coding agent is now in place. The last lesson of this module **Building a Coding Agent** joins them together.

