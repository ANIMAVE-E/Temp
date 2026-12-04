# Persistent Configuration

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Configuration Files, Terminal File Editing, Terminal Sessions, Command Execution, Command Lookup |
| Lab page | [https://labex.io/labs/linux-persistent-configuration-636069](https://labex.io/labs/linux-persistent-configuration-636069) |

> In this lab, you will learn how to make shell configuration changes persistent by modifying the ~/.zshrc and ~/.bashrc files. You will create custom aliases that remain available even after you close and reopen your terminal.

## Steps

1. Introduction
2. Edit Zsh Config (.zshrc) *(checked)*
3. Reload Config (source) *(checked)*
4. Switch to Bash *(checked)*
5. Edit Bash Config (.bashrc) *(checked)*
6. Summary

---

## 1. Introduction

In previous labs, configs disappeared when the terminal closed. This is like a hotel room—it resets.

To make changes stick, we write them into a specific configuration file.

This is an important operating habit. Temporary changes are good for experimentation, but long-term shell behavior usually belongs in startup files that the shell reads when sessions begin.

Different shells use different files:

- **Zsh** (LabEx default): `~/.zshrc`.
- **Bash**: `~/.bashrc`.

This difference matters because "the shell" is not one single universal program. Each shell has its own conventions, startup rules, and configuration files.

In this lab, you will:

- Modify **Zsh** config.
- Switch to **Bash**.
- Modify **Bash** config.

## 2. Edit Zsh Config (.zshrc)

The default LabEx shell is **Zsh**. Its config file is `~/.zshrc`.

1. Open `~/.zshrc`:

```bash
nano ~/.zshrc
```

2. Scroll to the bottom and add:

```bash
alias hellozsh='echo Hello from Zsh'
```

3. Save and exit (`Ctrl + O` -> `Enter` -> `Ctrl + X`).

You wrote the config, but the shell hasn't read it yet.

Editing a configuration file changes the file on disk, but it does not instantly change the behavior of the running shell. The shell must read that file again before the new settings take effect.

*This step is checked by the lab.*

## 3. Reload Config (source)

Force the shell to reload its config file using `source`.

The `source` command tells the current shell to read commands from a file and execute them in the current session rather than in a new child process.

1. Reload:

```bash
source ~/.zshrc
```

2. Test your new alias:

```bash
hellozsh
```

Output:

```plaintext
Hello from Zsh
```

This alias is now persistent for Zsh.

*This step is checked by the lab.*

## 4. Switch to Bash

Now, try specific shell isolation.

1. Switch to **Bash**:

```bash
bash
```

2. Try running the Zsh alias:

```bash
hellozsh
```

Output: `command not found`.

It fails because Bash only looks at `~/.bashrc`.

This is a good reminder that shell customizations are often shell-specific. A setting you create for one shell does not automatically become universal.

*This step is checked by the lab.*

## 5. Edit Bash Config (.bashrc)

Let's configure Bash.

1. Open `.bashrc`:

```bash
nano ~/.bashrc
```

2. Add this alias at the bottom:

```bash
alias hellobash='echo Hello from Bash'
```

3. Save and exit.

4. Reload Bash config:

```bash
source ~/.bashrc
```

5. Test it:

```bash
hellobash
```

Output: `Hello from Bash`.

6. Exit Bash to return to Zsh:

```bash
exit
```

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned how to personalize your Linux environment permanently:

- **Shell Specifics**: Different shells (Zsh, Bash) use different configuration files (`.zshrc`, `.bashrc`).
- **Persistence**: Changes made in a terminal session are temporary unless saved to these files.
- **Source**: Using `source` allows you to apply changes immediately without restarting the terminal.

You now understand how to customize your environment, no matter which shell you are using!

