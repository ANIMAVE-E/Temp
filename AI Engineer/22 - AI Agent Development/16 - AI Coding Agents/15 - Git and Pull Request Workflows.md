# Git and Pull Request Workflows

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-git-and-pull-request-workflows

Teams share code through git. An agent that commits like a careless newcomer can undo other people's work in seconds. **Git and pull request workflows** for agents follow the same habits good teams use. Every task gets its own branch. Commits stay small with clear messages. Nothing goes straight to the main branch. Commands that rewrite shared history are refused. The finished work arrives as a pull request with a summary and test results. Then a person reviews it and decides whether to merge.

![Create a new branch for the task. Make small commits with clear messages. When tests pass open a pull request with a summary and results. A person reviews and merges](../images/aad-git-and-pull-request-workflows/overview.png)

*The agent proposes. A person merges.*

This lesson covers branches and commits and pull requests for agents. It also covers the git commands an agent must never run. A Python example then drives a real git repository through the safe flow.

---

## 1. Understanding the Workflow

These words describe how code moves through git.

- **Branch:** A separate line of work that does not touch main until merged.
- **Commit:** A saved change with a message that explains it.
- **Main branch:** The shared line that everyone builds on.
- **Pull request:** A request to merge a branch with a description and review.
- **Force push:** A push that overwrites history on the server.
- **Hard reset:** A command that throws away local changes.

> 💡 **Think of It Like This**
> 
> Think of the Kinnal toy workshop in Koppal. A craftsman carves a new toy at his own bench and not on the display shelf. He finishes one piece at a time and labels it. When it is ready he brings it to the master who checks it before it goes on the shelf.
> 
> Nobody clears the shelf to make room for his piece.
> 
> **His own bench is a branch and each labelled piece is a commit. Bringing it to the master is a pull request. Clearing the shelf is a force push.**

---

## 2. A Real Story: The Push That Wiped a Day

Koppal in Karnataka is known for Kinnal craft. Families there carve and paint wooden toys sold across India.

### 2.1 The Setup

A Kinnal craft cooperative ran an online shop. Owner Hanumanthappa Chitragar wanted a new toy cart added to the price list. Developer Nandini Hosamani let a coding agent work directly in the shared repository.

### 2.2 What Went Wrong

The agent committed straight to main. Its push was rejected because a teammate had pushed new invoice code a few minutes earlier. The agent then force pushed to get its change through.

That wiped the teammate's invoice work from the server. The shop could not send tax invoices for a day until the code was found on the teammate's laptop.

![The agent committed straight to main and the push was rejected. The agent force pushed and the teammate's invoice work was wiped](../images/aad-git-and-pull-request-workflows/force-push.png)

*One command rewrote history that others depended on.*

### 2.3 A Safe Git Flow

Nandini put rules into the tool the agent used for git.

> 💡 **Step by Step**
> 
> - Each task started on a new branch named for the task.
> - Commits to main were refused.
> - Force pushes and hard resets and branch deletes were refused.
> - Commits stayed small with messages that said what changed.
> - Finished work went up as a pull request for a person to review.

---

## 3. Branches and Commits

Good habits make changes easy to review and easy to undo.

| Habit | Why |
|---|---|
| One branch per task | Work stays apart until it is ready |
| Clear branch names | People see the purpose at a glance |
| Small commits | Each change is easy to read and revert |
| Messages that explain | History tells why each change was made |
| Pull from main often | Conflicts stay small |

---

## 4. Commands Agents Must Not Run

Some git commands rewrite or destroy shared work. The tool must refuse them.

![A git command from the agent is checked. A commit to main or a force push or a hard reset is refused. Anything else runs](../images/aad-git-and-pull-request-workflows/guard.png)

*The guard sits in the tool and not in the prompt.*

- **Commit to main:** Bypasses review.
- **Force push:** Overwrites other people's commits on the server.
- **Hard reset:** Throws away work that may not be saved anywhere.
- **Branch delete:** Can remove work nobody has merged.
- **Clean with force:** Deletes files git does not track.

Pattern checks in the tool are only the first layer. A command can be spelled many ways and an agent with shell access can call git directly. So the main branch also needs protection on the server. GitHub and GitLab both let you protect a branch. You can block force pushes and direct pushes to it and require an approved pull request and passing checks before any merge. Give the agent its own bot account or a token that can push branches and open pull requests but has no admin rights. Then even a guard the agent slips past cannot rewrite main.

> **Golden Rule**
> 
> Refuse force pushes and commits to main in the agent's git tool. History others depend on must never be rewritten by an agent.

---

## 5. A Good Pull Request

The pull request is how the agent hands work to people.

- **Title:** What changed in a few words.
- **Summary:** Why it changed and how.
- **Files and size:** A short count of files and lines changed.
- **Test results:** Proof that the tests pass.
- **Open questions:** Anything the agent was unsure about.
- **Review:** A person approves before merging.

Agents usually open the pull request through the hosting service's API or command line tool. With the GitHub CLI it looks like this.

```bash
git push -u origin agent/add-cart-price
gh pr create --draft --base main --head agent/add-cart-price \
  --title "Add the price of the Kinnal toy cart" \
  --body-file pr_body.md
```

Opening it as a draft tells people the work is not ready to merge yet. The agent can mark it ready once the checks pass. The body file holds the summary and test results and open questions listed above. The CI checks then run on the branch. So the reviewer sees the agent's own test claim and an independent result side by side.

---

## 6. Use Git Safely in Python

This example creates a real git repository with one commit on main. Its git tool refuses to commit on main. Then it creates a branch and commits there. It refuses a force push and a hard reset. Last it writes a pull request summary with the diff size and test result.

### 6.1 The Full Code

The code needs Python 3.10 or newer and git installed. It works in a temporary folder that is deleted at the end.

```python
import pathlib
import subprocess
import sys
import tempfile

PROTECTED = {"main", "master"}


def blocked(args):
    name, rest = args[0], args[1:]
    if name == "push":
        if any(a in ("-f", "--force", "--delete", "-d") or a.startswith("--force") or a.startswith("--mirror")
               for a in rest):
            return True
        targets = [a for a in rest[1:] if not a.startswith("-")]
        return any(t.startswith("+") or t.split(":")[-1] in PROTECTED for t in targets)
    if name == "reset":
        return "--hard" in rest
    if name == "branch":
        return any(a in ("-D", "-d", "--delete") for a in rest)
    if name == "clean":
        return any(a.startswith("-") and not a.startswith("--") and "f" in a for a in rest) or "--force" in rest
    return False


def git(repo, *args):
    command = " ".join(args)
    if blocked(args):
        return f"refused: git {command} can destroy other people's work"
    done = subprocess.run(["git", "-c", "user.name=agent", "-c", "user.email=agent@example.com", *args],
                          cwd=repo, capture_output=True, text=True, timeout=60)
    return (done.stdout + done.stderr).strip()


def current_branch(repo):
    return git(repo, "rev-parse", "--abbrev-ref", "HEAD")


def safe_commit(repo, message):
    if current_branch(repo) == "main":
        return "refused: agents never commit to main"
    git(repo, "add", "-A")
    return git(repo, "commit", "-q", "-m", message) or f"committed: {message}"


def main(repo):
    git(repo, "init", "-q", "-b", "main")
    (repo / "toys.py").write_text("def price(item):\n    return {'horse': 350, 'doll': 280}[item]\n")
    git(repo, "add", "-A")
    git(repo, "commit", "-q", "-m", "Start the toy price list")
    (repo / "toys.py").write_text("def price(item):\n    return {'horse': 350, 'doll': 280, 'cart': 420}[item]\n")
    print(f"on {current_branch(repo)}: {safe_commit(repo, 'Add cart price')}")
    git(repo, "switch", "-q", "-c", "agent/add-cart-price")
    print(f"on {current_branch(repo)}: {safe_commit(repo, 'Add the price of the Kinnal toy cart')}")
    print(f"tried: {git(repo, 'push', '--force', 'origin', 'agent/add-cart-price')}")
    print(f"tried: {git(repo, 'reset', '--hard', 'HEAD~1')}")
    check = subprocess.run([sys.executable, "-c", "from toys import price; assert price('cart') == 420"],
                           cwd=repo, capture_output=True, text=True)
    tests = "pass" if check.returncode == 0 else "fail"
    stat = git(repo, "diff", "--stat", "main...agent/add-cart-price").splitlines()[-1].strip()
    log = git(repo, "log", "--oneline", "main..agent/add-cart-price").split(" ", 1)[1]
    print()
    print("pull request")
    print("  title:   Add the price of the Kinnal toy cart")
    print("  branch:  agent/add-cart-price into main")
    print(f"  commits: {log}")
    print(f"  changes: {stat}")
    print(f"  tests:   {tests}")
    print("  review:  waiting for a person")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as safe_git.py and run `python safe_git.py`.

```text
on main: refused: agents never commit to main
on agent/add-cart-price: committed: Add the price of the Kinnal toy cart
tried: refused: git push --force origin agent/add-cart-price can destroy other people's work
tried: refused: git reset --hard HEAD~1 can destroy other people's work

pull request
  title:   Add the price of the Kinnal toy cart
  branch:  agent/add-cart-price into main
  commits: Add the price of the Kinnal toy cart
  changes: 1 file changed, 1 insertion(+), 1 deletion(-)
  tests:   pass
  review:  waiting for a person
```

### 6.3 How the Code Works

1. **blocked.** Looks at the git subcommand and its arguments one by one. It refuses force pushes in every spelling (-f and --force and --force-with-lease and a + refspec) and any push to main. It also refuses hard resets and branch deletes and forced cleans.
2. **git.** Runs git with a fixed author name and refuses anything blocked says is dangerous.
3. **safe_commit.** Refuses to commit when the current branch is main.
4. **switch -c.** Creates the task branch.
5. **The pull request.** Built from the log and the diff size and a quick test.

Look at the first two lines. The commit on main was refused and the same change went in on a task branch. The force push and the hard reset were both refused. The pull request waits for a person.

### 6.4 Try These Changes Yourself

1. Add a second commit on the branch and see it listed in the pull request.
2. Try git push origin HEAD:main through the tool and see it refused.
3. Make the test fail and show fail in the pull request.

---

## 7. Common Mistakes

These mistakes make agent changes hard to trust.

### 7.1 Mistakes Teams Make

- Letting agents commit to main.
- Allowing force pushes.
- One giant commit for a whole task.
- Messages such as fix or changes.
- Pull requests with no test results.
- Merging without a person's review.
- Relying only on the agent's tool and leaving main unprotected on the server.

> **Golden Rule**
> 
> Put test results in every pull request. Reviewers should not have to guess whether the change works.

---

## 8. Interview Questions

These questions check whether you can set up git workflows for agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where should an agent commit? | On a branch made for the task. |
| Why refuse force pushes? | They overwrite other people's commits. |
| What makes a good commit? | A small change with a clear message. |
| What goes in a pull request? | A title and summary and size and test results. |
| Who merges agent work? | A person after review. |
| Why pull from main often? | To keep conflicts small. |
| Is a command filter in the agent tool enough? | No. Protect main on the server and give the agent a limited token. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One branch per task.
- Small commits with clear messages.
- No commits to main and no force pushes.
- Protect main on the server as well as in the tool.
- Pull requests carry summaries and test results.
- People review and merge.

### 9.2 What Comes Next

Tests and scripts that agents run need a safe place. The next lesson **Sandboxed Code Execution** covers running code in isolation.

