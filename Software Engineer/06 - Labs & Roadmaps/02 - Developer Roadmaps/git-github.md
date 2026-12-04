# Git and GitHub

*skill roadmap* · about 40 hours · DevOps, Absolute Beginners

> Learn how to use Git and GitHub in 2026

Source: https://roadmap.algorithmxlr8.io/git-github

Git records the history of your code so you can experiment, undo mistakes and work with other people without overwriting each other. GitHub is the most popular website for hosting Git repositories and collaborating on them.
This roadmap covers everyday Git commands, branching and merging, fixing mistakes, and the GitHub workflow of pull requests, reviews, issues and automation. Practise in a throwaway repository until the commands feel natural.

## 1. Version Control Basics

### Overview *(rec)*

Understand why teams track changes and how Git thinks about them.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

- *article*: [Version control](https://en.wikipedia.org/wiki/Version_control)
- *official*: [Git documentation](https://git-scm.com/doc)

### Why version control

History, backups, collaboration and safe experiments in one tool.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/why-version-control

### Distributed model

Every clone holds the full history, so you can work offline and share freely.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/centralized-vs-distributed-vcs

### Commits as snapshots

Git stores snapshots of your project, not a list of file diffs.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/git-object-model

### Git vs GitHub

Know which part is the tool and which is the hosting platform.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/remote-repository

## 2. Setup

### Overview *(rec)*

Install Git and tell it who you are.

- *official*: [Git downloads](https://git-scm.com/downloads)

### Install Git

Use your package manager or the installer from the official site.

### git config

Set your name and email, default branch and editor.

### SSH keys

Authenticate to GitHub without typing passwords.

### Credential helpers

Store tokens safely when using HTTPS.

### Global gitignore *(opt)*

Ignore editor and OS files on every project.

## 3. Core Workflow

### Overview *(rec)*

The loop you will repeat hundreds of times a week.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/file-lifecycle

- *book*: [Pro Git](https://git-scm.com/book/en/v2)

### git init and clone

Start a new repository or copy an existing one.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/repository

### git add and commit *(rec)*

Stage changes and record them with a clear message.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/staging-area-index

### git status and diff

See what changed and what is staged.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/compare-changes

### git log

Browse history with flags for graph, one line and filters.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/file-history

### .gitignore

Keep build output, secrets and dependencies out of the repository.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/ignored-files

### Good commit messages

Short summary line, then a reason. Small focused commits are easier to review and revert.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/commit-message-standards

### More

#### checkpoint

Checkpoint: Local Git. You can now track a project, review changes and keep a clean commit history.

## 4. Branching

### Overview *(rec)*

Branches let you work on features without touching the main line of code.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/branching-strategy

- *article*: [Branching and merging](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell)

### git branch and switch

Create, list and move between branches.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/feature-branches

### Merging *(rec)*

Combine branches. Learn fast forward and merge commits.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/three-way-merge

### Merge conflicts

Read the markers, choose the right result and finish the merge.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/merge-conflict

### Branch naming

Consistent names like feature or fix with a short description help teams.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/branch-naming-convention

### Deleting branches

Clean up after merges, locally and on the remote.

### git worktree *(opt)*

Check out several branches at once in separate folders.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/worktree

## 5. Remotes

### Overview *(rec)*

Share your work through a hosted repository.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/remote-repository

- *official*: [Git: Working with remotes](https://git-scm.com/book/en/v2/Git-Basics-Working-with-Remotes)

### git remote

Name and manage the places your repository syncs with.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/upstream-repository

### push, fetch and pull

Send commits, download changes and combine them.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/fetch-vs-pull

### Upstream tracking

Link a local branch to its remote branch.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/tracking-branch

### Forks

A personal copy of someone else's repository on GitHub.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/clone-vs-fork

### Pulling safely

Fetch first, look, then merge or rebase deliberately.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/pull-strategies

## 6. GitHub Basics

### Overview *(rec)*

The hosting platform most developers use every day.

- *official*: [GitHub Docs](https://docs.github.com/)

### Repositories

Public and private repos, README files, licences and topics.

### Profile and README

Your public face as a developer. Pin your best work.

### Issues

Track bugs, tasks and ideas with labels, assignees and milestones.

### Projects

Boards and tables to plan work.

### Releases and tags

Mark versions of your software and publish downloads.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/git-tags

### Discussions and wikis

Community Q and A and long form documentation.

## 7. Pull Requests

### Overview *(rec)*

The heart of collaboration on GitHub.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/pull-requests

- *official*: [About pull requests](https://docs.github.com/en/pull-requests)

### Opening a PR

Push a branch, describe the change and ask for review.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/pull-requests

### Code review *(rec)*

Give kind, specific feedback and respond to comments well.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/code-reviews

### Draft PRs

Share work in progress early.

### Review requests and CODEOWNERS

Automatically ask the right people to review.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/review-comments

### Merge strategies

Merge commit, squash and rebase merge each shape history differently.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/squash-merge

### Linking issues

Use keywords in a PR to close issues when it merges.

### More

#### checkpoint

Checkpoint: Team contributor. You can now fork, branch, open a pull request and respond to review.

## 8. Rewriting History

### Overview *(rec)*

Tidy and fix commits, carefully.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/editing-commit-history

- *official*: [Git: Rewriting history](https://git-scm.com/book/en/v2/Git-Tools-Rewriting-History)

### Rebase *(rec)*

Replay your commits on top of another branch for a linear history. Never rebase shared branches.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-rebase

### Interactive rebase

Squash, reword, reorder and drop commits before a PR.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/interactive-rebase

### Amend

Fix the last commit message or add a forgotten file.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/amend-commit

### Cherry pick

Copy a single commit to another branch.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/cherry-pick

### Force with lease

The safer way to push rewritten history.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/safe-force-push

## 9. Undoing Things

### Overview *(rec)*

Everyone makes mistakes. Know the right undo for each.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/recover-lost-commits

### restore and checkout

Discard unstaged changes in a file.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/restore

### reset

Move a branch pointer and optionally change the index and files. Soft, mixed and hard modes differ.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/reset

### revert

Create a new commit that undoes an old one, safe for shared history.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/revert

### reflog

A log of where HEAD has been. It can rescue commits you thought were lost.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/reflog

### git clean

Remove untracked files, with a dry run first.

## 10. Stash and Inspect

### Overview *(rec)*

Park work and dig into history.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/stash-basics

### git stash

Shelve uncommitted changes so you can switch tasks.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/stash-basics

### git blame

See who last changed each line and why.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/line-history

### git bisect

Binary search history to find the commit that introduced a bug.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/bisect

- *official*: [git bisect](https://git-scm.com/docs/git-bisect)

### git show and diff

Look inside any commit or compare any two points.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/compare-commits

### git grep *(opt)*

Fast search across the whole repository and history.

## 11. Workflows

### Overview *(rec)*

Agree on how your team uses branches.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/github-flow

### GitHub Flow

Short lived branches from main merged through pull requests.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/github-flow

### Trunk based development

Small frequent merges to a single main branch with feature flags.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/trunk-based-development

### Git Flow

A heavier model with develop and release branches, now less common.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/git-flow

### Conventional commits

A message format that helps changelogs and versioning.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/commit-message-standards

### Semantic versioning

Tag releases with major, minor and patch numbers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/semantic-versioning

- *article*: [Semantic Versioning](https://semver.org/)

## 12. GitHub Actions

### Overview *(rec)*

Automate tests, builds and deployments on every push.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/github-actions

- *official*: [GitHub Actions](https://docs.github.com/en/actions)

### Workflows

YAML files that react to events such as push and pull request.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-workflow

### CI basics

Run tests and linters automatically and block merges when they fail.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-what-is-ci

### Secrets and variables

Store credentials safely for your workflows.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-secrets

### Matrix builds

Test across versions and operating systems at once.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-matrix-builds

### Deploying

Publish to GitHub Pages, cloud providers or package registries.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/deployment-pipelines

### Reusable workflows *(opt)*

Share pipeline logic between repositories.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-reusable-workflows

## 13. Security and Settings

### Overview *(rec)*

Protect your code and your account.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/repository-permissions

### Branch protection

Require reviews and passing checks before merging.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/branch-protection

### Two factor auth

Turn on 2FA for your account.

### Secret scanning

Detect keys committed by accident. Rotate any that leak.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/secret-scanning

### Dependabot

Get automatic pull requests for outdated and vulnerable dependencies.

### Signed commits

Prove commits come from you with GPG or SSH signing.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/signed-commits

## 14. Open Source

### Overview *(opt)*

Use GitHub to contribute to projects you use.

### Finding good first issues

Labels like good first issue help newcomers start.

### Contribution guides

Read CONTRIBUTING and the code of conduct before opening a PR.

### Licences

Understand MIT, Apache and GPL at a basic level.

### Maintaining a project

Triage issues, write docs and review contributions.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/maintaining-clean-history

### More

#### checkpoint

Checkpoint: Git pro. You can now collaborate in the open, keep history clean and automate checks with Actions.

## FAQ

**Are Git and GitHub the same thing?**

No. Git is the version control tool that runs on your computer. GitHub is a hosting service built around Git. GitLab and Bitbucket are similar services and you can use Git without any of them.

**Should I use the command line or a GUI?**

Learn the command line first because it shows what Git really does and works everywhere. Graphical tools are fine afterwards for reading history and resolving conflicts.

**How long does it take to learn Git?**

Add, commit, push and pull take an afternoon. Branching, rebasing and recovering from mistakes take a few weeks of real project use.

**Will I break something with Git?**

Rarely for good. Git keeps history, so most mistakes can be undone with reflog or a revert. The risky commands are force push and hard reset, so learn them with care.

## Related roadmaps

- [frontend](frontend.md)
- [backend](backend.md)
- [devops](devops.md)

