# SSH Config and Aliases

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Configuration Files, Terminal File Editing, SSH Remote Access |
| Lab page | [https://labex.io/labs/ssh-config-and-aliases-636456](https://labex.io/labs/ssh-config-and-aliases-636456) |

> In this lab, you will learn how to configure the SSH client configuration file to simplify remote connections using aliases, making your workflow more efficient.

## Steps

1. Introduction
2. Create Config File *(checked)*
3. Add Host Alias *(checked)*
4. Add Connection Details *(checked)*
5. Connect with Alias (ssh labserver) *(checked)*
6. Summary

---

## 1. Introduction

**SSH Config** (`~/.ssh/config`) is your server address book.

Instead of typing connection details every time, you can create **Aliases** (Nicknames).

**Example:**

- **Before**: `ssh user@192.168.1.100 -p 2222 ...`
- **After**: `ssh myserver`

In this lab, you will configure an alias for your server.

This matters because SSH usage becomes repetitive quickly in real work. A configuration file turns many scattered connection details into a small, reusable address book.

## 2. Create Config File

Create the SSH config file using `nano`.

```bash
nano ~/.ssh/config
```

If it asks for permission or directory doesn't exist, create it first (usually exists).

Wait for next step to add content.

The `~/.ssh` directory is one of the most important per-user security directories on a Linux system. It often contains private keys, known hosts, and client configuration.

*This step is checked by the lab.*

## 3. Add Host Alias

Define the "Nickname" for the server.

In `nano ~/.ssh/config`, add:

```plaintext
Host labserver
```

This sets the alias `labserver`.

*This step is checked by the lab.*

## 4. Add Connection Details

Add the real connection info under the alias.
**Indent** the lines for readability.

```plaintext
Host labserver
    HostName localhost
    User labuser
```

- **`HostName`**: The real IP/Domain (`localhost`).
- **`User`**: The username (`labuser`).

The alias block lets you separate a human-friendly nickname from the actual technical connection details.

Save and exit (`Ctrl+O`, `Enter`, `Ctrl+X`).

*This step is checked by the lab.*

## 5. Connect with Alias (ssh labserver)

Test your "Speed Dial".

```bash
ssh labserver
```

It should connect as `labuser@localhost` automatically.

As SSH setups grow more complex, config files can also store ports, identity files, and other options, which is why this simple aliasing pattern scales well.

Type `exit` to close.

*This step is checked by the lab.*

## 6. Summary

In this lab, you built your SSH "Address Book".

1. **Config File**: You created `~/.ssh/config`.
2. **Aliases**: You defined a `Host` nickname (`labserver`).
3. **Details**: You saved the `HostName` and `User` under that alias.
4. **Speed Dial**: You connected using just the nickname.

As you work with more servers (AWS, Google Cloud, Company Servers), this file will become your best friend, saving you from remembering dozens of IP addresses and usernames!

