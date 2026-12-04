# Developer Environment Config

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Configuration Files, Terminal File Editing, Environment Variables, Environment Variables, Command Execution |
| Lab page | [https://labex.io/labs/challenge-developer-environment-config-641123](https://labex.io/labs/challenge-developer-environment-config-641123) |

> In this challenge, you will configure a standardized shell environment for development. You must set up persistent environment variables and command aliases that remain active across sessions.

## Steps

1. Introduction
2. Configure Environment Variables *(checked)*
3. Create Deployment Alias *(checked)*
4. Summary

---

## 1. Introduction

You are setting up a fresh workstation on `server-delta` for a new developer. To ensure consistency across the team, specific environment variables and shortcuts need to be pre-configured.

The goal is to ensure these settings are **persistent**—meaning they are available every time the developer logs in or opens a new terminal window.

**Goals:**

1. **Define** a global project environment variable.
2. **Create** a time-saving alias for deployment.
3. **Persist** these settings in the shell configuration file.

## 2. Configure Environment Variables

Standardizing the runtime environment is essential for team consistency. You will modify the user's shell configuration to define global variables that control how applications behave across different sessions.

### Tasks

Edit `~/.zshrc`, add an export statement for `PROJECT_ENV=production`, and reload the shell configuration so the variable is available in the current session.

### Requirements

- The variable `PROJECT_ENV` must be available in the current shell.
- The value must be `production`.
- The setting must exist in `~/.zshrc`.

### Examples

After reloading the shell configuration, `echo $PROJECT_ENV` should print:

```plaintext
production
```

### Hints

<details>
<summary>Hint: Exporting variables</summary>

Add an `export` statement to `~/.zshrc`, then reload that file so the current shell session picks up the new variable.

</details>

*This step is checked by the lab.*

## 3. Create Deployment Alias

Productivity is key to a smooth developer experience. You will create custom shell shortcuts that simplify complex paths and commands, ensuring the team can execute deployments quickly and accurately.

### Tasks

Edit `~/.zshrc` again, add an alias named `deploy` that runs `/home/labex/deploy_script.sh`, and reload the shell configuration.

### Requirements

- The alias `deploy` must be defined in `~/.zshrc`.
- The alias must point to the deploy script.

### Examples

After reloading the configuration, `alias deploy` should show an alias that expands to `/home/labex/deploy_script.sh`.

### Hints

<details>
<summary>Hint: Creating aliases</summary>

Define the alias with the full script path so it works no matter which directory the user is currently in.

</details>

*This step is checked by the lab.*

## 4. Summary

You have standardized the developer environment on `server-delta`.

1. **Environment Variables**: `PROJECT_ENV` is now globally set to `production`, ensuring the application behaves correctly.
2. **Productivity**: The `deploy` alias saves keystrokes and reduces errors.
3. **Persistence**: By using `~/.zshrc`, these settings will survive a system reboot.

This setup provides a professional and efficient foundation for the development team.

