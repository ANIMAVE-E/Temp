# Ops Config Management

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Staging Changes, Commit Creation, File Creation, Terminal File Editing, Commit Messages, Branch Switching, Directory Navigation, Directory Creation, Repository Initialization, Repository Structure, Branch Creation, References, Ignore Rules, Status Inspection, Working Tree, File Viewing |
| Lab page | [https://labex.io/labs/ops-config-management-636723](https://labex.io/labs/ops-config-management-636723) |

> In this challenge, you will act as a DevOps Engineer to manage server configurations using Git. You will practice initializing repositories, branching, ignoring files, and managing version history.

## Steps

1. Introduction
2. Initialize the Project Workspace *(checked)*
3. Establish Baseline Configuration *(checked)*
4. Create an Isolated Feature Branch *(checked)*
5. Configure Ignore Rules *(checked)*
6. Implement and Save Changes *(checked)*
7. Verify Branch Isolation *(checked)*
8. Summary

---

## 1. Introduction

You have just joined the DevOps team at a fast-growing tech startup. Your infrastructure is growing, and the team needs to manage server configuration files safely.

Your Team Lead has assigned you a mission: **Set up a version-controlled workspace for the main web server.**

You need to demonstrate that you can:

1. **Initialize** a project workspace.
2. **Establish** a baseline configuration.
3. **Isolate** new work using branches.
4. **Ignore** clutter using `.gitignore`.
5. **Verify** that your experiments don't break the production code.

This challenge validates your ability to use the "Time Machine" (Git) effectively in a real-world scenario.

## 2. Initialize the Project Workspace

Your first task is to set up the laboratory for your configuration files.

### Tasks

1. Navigate to the `~/project` directory.
2. Create a directory named `server_configs`.
3. Turn this directory into a Git repository.

### Requirements

- The directory `~/project/server_configs` must exist.
- The directory must contain a `.git` hidden folder (proof of initialization).

### Examples

After this step, listing `~/project/server_configs` with `ls -a` should show a hidden `.git` directory.

### Hints

<details>
<summary>View Commands</summary>

- `mkdir folder_name`: Create a directory.
- `cd folder_name`: Enter the directory.
- `git init`: Initialize the repository.

</details>

*This step is checked by the lab.*

## 3. Establish Baseline Configuration

Now that the repository is ready, we need to save the current production state. This is our "safe point."

### Tasks

1. Inside `server_configs`, create a file named `nginx.conf`.
2. Add the following content to `nginx.conf` (representing a standard HTTP server):

```nginx
server {
    listen 80;
    server_name example.com;
}
```

3. Commit this file to the repository with the message "Initial config".

### Requirements

- File `nginx.conf` exists with the exact content shown above.
- The file is committed to the Git history (use `git status` or `git log` to check).

### Examples

After the commit, `git log --oneline` should include `Initial config`, and `nginx.conf` should still contain `listen 80;`.

### Hints

<details>
<summary>View Commands</summary>

- Create file: `echo "..." > nginx.conf` or use a text editor like `vim` or `nano`.
- Stage file: `git add nginx.conf`
- Commit file: `git commit -m "Initial config"`

</details>

*This step is checked by the lab.*

## 4. Create an Isolated Feature Branch

We need to implement SSL support (secure HTTPS), but checking this code into the main branch immediately is risky. We should do this work in a parallel timeline.

### Tasks

1. Create a new branch named `secure_mode`.
2. Switch to the `secure_mode` branch.

### Requirements

- A branch named `secure_mode` must exist.
- You must be currently checked out on `secure_mode` (the active branch).

### Examples

Running `git branch` should show both the original branch and `secure_mode`, with `secure_mode` marked as the active branch.

### Hints

<details>
<summary>View Commands</summary>

- Create branch: `git branch secure_mode`
- Switch branch: `git checkout secure_mode`
- Shortcut (create & switch): `git checkout -b secure_mode`

</details>

*This step is checked by the lab.*

## 5. Configure Ignore Rules

While testing the server, the system generates temporary log files. We want to keep `debug.log` locally for analysis, but we **never** want to commit it to the shared repository history.

### Tasks

1. Make sure you are still on the `secure_mode` branch.
2. Create a dummy log file named `debug.log`.
3. Create a `.gitignore` file.
4. Configure `.gitignore` to ignore all files ending in `.log`.
5. Commit the `.gitignore` file to the repository.

### Requirements

- `debug.log` exists in the directory.
- `.gitignore` contains the pattern `*.log`.
- `.gitignore` is committed.
- `debug.log` is **NOT** tracked by Git (check with `git status` or `git check-ignore`).

### Examples

After this step, `git status` should not list `debug.log` as an untracked file, while `.gitignore` should be part of the repository history.

### Hints

<details>
<summary>View Commands</summary>

- Create file: `touch debug.log`
- Edit ignore rules: `echo "*.log" > .gitignore`
- Stage and commit: `git add .gitignore` then `git commit -m "Add ignore rules"`

</details>

*This step is checked by the lab.*

## 6. Implement and Save Changes

The environment is set up. Now, let's implement the feature. You will update the server configuration to use SSL (port 443).

### Tasks

1. Update `nginx.conf`: change `listen 80;` to `listen 443;`.
2. Commit the change to the `secure_mode` branch with the message "Enable SSL".

### Requirements

- `nginx.conf` contains `listen 443;`.
- The change is committed to the current branch (`secure_mode`).

### Examples

On `secure_mode`, `nginx.conf` should show `listen 443;`, and `git log --oneline` should include a commit with the message `Enable SSL`.

### Hints

<details>
<summary>View Commands</summary>

- Edit: Use `nano nginx.conf` and manually change `80` to `443`.
- Stage: `git add nginx.conf`
- Commit: `git commit -m "Enable SSL"`

</details>

*This step is checked by the lab.*

## 7. Verify Branch Isolation

The final step is to prove that your changes are isolated. The production team (on the `master` branch) should not experience any disruptions from your work in progress.

### Tasks

1. Switch back to the `master` (or `main`) branch.
2. Verify that `nginx.conf` has reverted to the original version (`listen 80;`).
3. Verify that `.gitignore` is gone (since it only exists in `secure_mode`).

### Requirements

- Active branch is `master` (or `main`).
- `nginx.conf` matches the production baseline (`listen 80;`).

### Examples

After switching back, the active branch should be `master` or `main`, `nginx.conf` should again show `listen 80;`, and `.gitignore` should no longer be present in that branch.

### Hints

<details>
<summary>View Commands</summary>

- Switch back: `git checkout master`
- Check content: `cat nginx.conf`

</details>

*This step is checked by the lab.*

## 8. Summary

Congratulations! You have successfully simulated a secure DevOps workflow.

In this challenge, you demonstrated:

1. **Repository Management**: Creating a clean workspace.
2. **Config Control**: Establishing a baseline for server settings.
3. **Safety**: Using branches (`secure_mode`) to isolate risky changes.
4. **Hygiene**: Using `.gitignore` to keep logs out of the repository.
5. **Verification**: Proving that your work didn't break the production branch.

These are essential skills for any professional developer or DevOps engineer.

