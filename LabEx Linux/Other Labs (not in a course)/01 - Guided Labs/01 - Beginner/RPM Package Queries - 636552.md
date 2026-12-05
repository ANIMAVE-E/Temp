# RPM Package Queries

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Package Inspection, Filesystem Paths, Command Lookup, Directory Navigation |
| Lab page | [https://labex.io/labs/rpm-package-queries-636552](https://labex.io/labs/rpm-package-queries-636552) |

> In this lab, you will learn how to use the RPM Package Manager to query package information, list files, and verify package ownership on a Linux system. You will practice these commands using the `rpm` utility.

## Steps

1. Introduction
2. Check Installation Status *(checked)*
3. List Installed Files *(checked)*
4. Identify File Ownership *(checked)*
5. Inspect an Uninstalled File *(checked)*
6. Summary

---

## 1. Introduction

Installing software is just one part of package management. Often, you need to answer questions like: "Is this program installed?", "Where did this file come from?", or "What files does this package install?".

The `rpm` command is the low-level tool for managing software on Red Hat-based systems such as RHEL, CentOS, and Fedora.

Just as `dpkg` underlies `apt` on Debian-based systems, `rpm` underlies higher-level tools such as `dnf`. Understanding it gives you a clearer view of how package information is stored and queried.

In this lab, you will learn to **query** the RPM database to:

1. **Check** if a package is installed.
2. **List** all files installed by a package.
3. **Identify** which package owns a specific file.
4. **Inspect** an uninstalled `.rpm` file.

## 2. Check Installation Status

The most common task is simply checking if a package is present. We use the `-q` (**Query**) flag.

This step is really about learning that package management is backed by a database, not by scanning the filesystem every time. `rpm` can answer package questions quickly because it tracks installed software as structured records.

We have pre-installed `dos2unix` for you. Let's verify it.

Run the query command:

```bash
rpm -q dos2unix
```

You should see the full package name, e.g., `dos2unix-7.4.2...`.

Now, try querying a package that is **not** installed, like `firefox`:

```bash
rpm -q firefox
```

The system will confirm: `package firefox is not installed`.

*This step is checked by the lab.*

## 3. List Installed Files

To see exactly *what* a package installed (executables, documentation, config files), combine the query flag with the list flag: `-ql` (**Query List**).

This matters because a package is more than one executable. It may include binaries, man pages, configuration files, libraries, and metadata spread across many directories. Package queries help you understand that full footprint.

List the files installed by `dos2unix`:

```bash
rpm -ql dos2unix
```

You will see paths like:

- `/usr/bin/dos2unix` (The program itself)
- `/usr/share/man/...` (Manual pages)

This is useful when you know a package is installed but don't know where the configuration file is located.

*This step is checked by the lab.*

## 4. Identify File Ownership

Sometimes you find a file on your system and wonder, "Which package put this here?". You can find out using the `-qf` (**Query File**) flags.

That ownership lookup is one of the most practical RPM skills. It lets you move from a file back to the package that manages it, which is essential when troubleshooting, auditing, or deciding what can be removed safely.

Let's find out which package owns the command `/usr/bin/dos2unix`.

Run:

```bash
rpm -qf /usr/bin/dos2unix
```

The system will reply with the package name: `dos2unix-...`.

**Tip**: You must provide the *full absolute path* to the file. If you don't know the full path, you can combine commands:

```bash
rpm -qf $(which dos2unix)
```

*This step is checked by the lab.*

## 5. Inspect an Uninstalled File

What if you have a standalone `.rpm` file downloaded from the internet, and you want to check what it is *before* installing it?

This is also a trust and review habit. Good administrators inspect unfamiliar packages before installing them so they understand what software they are bringing onto a system and whether it matches expectations.

We use the `-p` (**Package file**) flag combined with `-qi` (**Query Info**).

The setup script downloaded the sample RPM file to `/home/labex/project`. Move to that directory before inspecting the package file.

Run:

```bash
cd /home/labex/project
```

Now inspect the metadata for the `zsh-*.rpm` file in that directory.

Run:

```bash
rpm -qip zsh-*.rpm
```

You will see details like:

- **Name**: `zsh`
- **Summary**: `A powerful interactive shell`
- **Description**: Detailed info about the software.

To see what files it *would* install, use `-qlp` (**Query List Package**):

```bash
rpm -qlp zsh-*.rpm
```

This lets you audit a package safely without making any changes to your system.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned to query the RPM database. You can now:

- **`rpm -q <name>`**: Check if a package is installed.
- **`rpm -ql <name>`**: List all files owned by a package.
- **`rpm -qf <file>`**: Find which package owns a specific file.
- **`rpm -qip <file.rpm>`**: Inspect metadata of an uninstalled package file.

These commands give you complete visibility into the software installed on your Red Hat Enterprise Linux system.

