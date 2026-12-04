# Git Workflow Setup

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Repository Initialization, Ignore Rules, Branch Creation, Branch Switching, Staging Changes, Commit Creation, File Creation |
| Lab page | [https://labex.io/labs/git-workflow-setup-641155](https://labex.io/labs/git-workflow-setup-641155) |

> In this challenge, you will establish a professional version control workflow for your operations toolkit. You will initialize a repository, configure ignore rules, and manage development branches.

## Steps

1. Introduction
2. Initialize and Configure Repository *(checked)*
3. Summary

---

## 1. Introduction

Welcome to **Project: Automated Ops Toolkit Development**.

As a member of the newly formed "Platform Efficiency" team, your mission is to eliminate repetitive manual tasks. You will build a comprehensive suite of automation scripts, managed professionally using version control and scheduled for maximum reliability.

Your mission is divided into four phases:

1. **Git Workflow Setup**: Establish the version control foundation.
2. **System Health Monitor Script**: Build a diagnostic tool for server metrics.
3. **Advanced Log Processor**: Create a data transformation tool using text processing engines.
4. **Ops Automation Scheduling**: Automate the execution of your toolkit.

#### Phase 1: Git Workflow Setup

Before writing any code, you must set up your workspace. A professional SRE manages scripts like production software.

**Goals:**

1. **Initialize** a Git repository for the `ops-toolkit`.
2. **Expose** the project structure while hiding temporary files.
3. **Implement** a branching strategy by creating a `develop` branch.
4. **Commit** the baseline documentation.

## 2. Initialize and Configure Repository

Your first step is to establish a solid version control foundation. You will turn your project directory into a Git repository, configure ignore rules to keep it clean, and establish a development branch for your work.

### Tasks

Initialize a Git repository in `/home/labex/ops-toolkit`, create a `.gitignore` file for temporary files and log directories, switch to a `develop` branch, and commit the baseline files.

### Requirements

- Git repository must be initialized in `/home/labex/ops-toolkit`.
- `.gitignore` must contain `*.tmp` and `logs/`.
- Current branch must be `develop`.
- The `develop` branch must have one commit.

### Examples

After this step, `git branch --show-current` should print `develop`, and `git log --oneline` should show a commit with the message `Initial baseline`.

### Hints

<details>
<summary>Hint: Git Commands</summary>

This step needs four parts: initialize the repository, create `.gitignore`, create and switch branches, and commit the two baseline files.

</details>

*This step is checked by the lab.*

## 3. Summary

Phase 1 complete! You have:

1. Established a version-controlled workspace.
2. Implemented a security-conscious `.gitignore` policy.
3. Initiated a standard branching workflow for future development.

