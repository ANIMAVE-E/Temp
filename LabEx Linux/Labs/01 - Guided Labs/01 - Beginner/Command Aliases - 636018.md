# Command Aliases

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Execution, Directory Listing, Command Lookup |
| Lab page | [https://labex.io/labs/command-aliases-636018](https://labex.io/labs/command-aliases-636018) |

> In this lab, you will learn how to create and manage command aliases in Linux. You will create a shortcut for a complex command, verify it, and then remove it.

## Steps

1. Introduction
2. Create an Alias *(checked)*
3. Use the Alias *(checked)*
4. Remove an Alias *(checked)*
5. Summary

---

## 1. Introduction

Do you have a nickname? We use nicknames because they are shorter and faster to say.

In Linux, we can give nicknames to our commands. This feature is called **Aliases**.

Aliases are part of shell customization culture. They do not create new programs; they tell the shell to expand one short command into another longer command before execution.

Instead of typing a 50-character command every time, you can create a 2-letter alias that does the exact same thing.

In this lab, you will learn how to create your own custom command shortcuts.

## 2. Create an Alias

Let's find a command that needs a nickname.

Expert users often run `ls -lah` instead of plain `ls`.

- `-l`: Details.
- `-a`: Hidden files.
- `-h`: Readable sizes.

Let's create an alias called `ll` (short for "long list") that runs this for us.

This is useful because shells are highly personal working environments. Many professionals gradually build small shortcuts around the commands they use constantly.

Use the formula `alias nickname='real command'`:

```bash
alias ll='ls -lah'
```

**Note**: No spaces around the `=` sign.

Check if it exists:

```bash
alias
```

Look for `ll='ls -lah'`.

*This step is checked by the lab.*

## 3. Use the Alias

Now, use your superpower.

Instead of typing `ls -lah`, simply type:

```bash
ll
```

You should see a detailed list of files.

Linux saw `ll`, knew it meant `ls -lah`, and executed it.

In other words, the shell performed a substitution step before running the command. That is why aliases are convenient, but also why they only exist inside the shell session where they were defined unless you make them persistent later.

**Note**: This alias is temporary. It will disappear when you close this terminal window.

That temporary behavior is important. It keeps your current session flexible for experimentation, while longer-term customizations usually belong in shell configuration files.

*This step is checked by the lab.*

## 4. Remove an Alias

To delete an alias, we use `unalias`.

Run this to delete your shortcut:

```bash
unalias ll
```

Try to run `ll` again:

```bash
ll
```

You should see `command not found`. This means Linux has successfully forgotten the alias.

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned how to create your own command shortcuts using **Aliases**:

- **`alias name='command'`**: create a new nickname.
- **`unalias name`**: delete a nickname.

Aliases are a simple way to customize your Linux environment to work the way *you* work. If you find yourself typing something often, make an alias for it!

