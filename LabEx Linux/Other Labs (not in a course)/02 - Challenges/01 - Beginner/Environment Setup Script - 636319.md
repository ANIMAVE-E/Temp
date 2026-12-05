# Environment Setup Script

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Environment Variables, Configuration Files, Directory Navigation, Terminal File Editing, Command Execution, Filesystem Paths |
| Lab page | [https://labex.io/labs/linux-environment-setup-script-636319](https://labex.io/labs/linux-environment-setup-script-636319) |

> In this challenge, you will automate your shell environment setup by configuring persistent environment variables and aliases to streamline your workflow.

## Steps

1. Introduction
2. Define Project Path *(checked)*
3. Create Shortcut *(checked)*
4. Reload Configuration *(checked)*
5. Verify Workflow *(checked)*
6. Summary

---

## 1. Introduction

You are an engineer at a startup. You switch directories constantly.

You need a **Project Shortcut System** to speed up your workflow.

**Your Mission**:

1. **Define** a persistent variable for your project path.
2. **Create** an alias to jump there instantly.
3. **Persist** these changes so they work every time.

## 2. Define Project Path

Establish a "Single Source of Truth" for your project location.

### Tasks

1. **Edit Config**: Open `~/.zshrc`.
2. **Define Variable**: Export `PROJECT_DIR` as `/home/labex/project`.

### Requirements

- Add an `export` line to `~/.zshrc`.
- The variable name must be `PROJECT_DIR`.
- The variable value must be `/home/labex/project`.

### Examples

```bash
export USER_ID=1001
```

### Hints

<details>
<summary>Hint: Persistent Variables</summary>

Add the setting to your shell startup file instead of typing it only in the current terminal session.

</details>

*This step is checked by the lab.*

## 3. Create Shortcut

Now build a tool to get there quickly.

### Tasks

1. **Edit Config**: Open `~/.zshrc` again.
2. **Create Alias**: Create `goto_proj` that runs `cd $PROJECT_DIR`.

### Requirements

- Add an alias definition to `~/.zshrc`.
- The alias name must be `goto_proj`.
- The alias must run `cd $PROJECT_DIR`.

### Examples

```bash
alias ll="ls -l"
```

### Hints

<details>
<summary>Hint: Alias Structure</summary>

An alias maps a short name to a longer command. Reuse the variable you defined in the previous step instead of hard-coding a second path.

</details>

*This step is checked by the lab.*

## 4. Reload Configuration

Apply the changes to your current session.

### Tasks

1. **Reload**: Force the shell to read `~/.zshrc`.

### Requirements

- Reload `~/.zshrc` in the current shell.
- You may use `source ~/.zshrc` or `. ~/.zshrc`.

### Examples

```bash
source ~/.profile
```

### Hints

<details>
<summary>Hint: Reloading the Current Shell</summary>

Use the built-in command that makes the current shell read a configuration file again without opening a new terminal tab.

</details>

*This step is checked by the lab.*

## 5. Verify Workflow

Test your system.

### Tasks

1. **Leave**: Go to `/tmp`.
2. **Jump**: Run `goto_proj`.
3. **Check**: Verify you are in the project folder.

### Requirements

- First move to `/tmp`.
- Then run `goto_proj`.
- After that, run `pwd` and confirm the output is `/home/labex/project`.

### Examples

```bash
cd /tmp
goto_proj
pwd
```

### Hints

<details>
<summary>Hint: End-to-End Check</summary>

Leave the project directory first so you can prove the alias actually changes your location instead of seeming to work by accident.

</details>

*This step is checked by the lab.*

## 6. Summary

Great work! You built a persistent, customized environment.

In this challenge, you:

1. **Defined Variables**: Created `PROJECT_DIR`.
2. **Created Aliases**: Built `goto_proj`.
3. **Managed State**: Used `source` to apply changes.

These techniques are used by senior engineers to manage complex environments.

