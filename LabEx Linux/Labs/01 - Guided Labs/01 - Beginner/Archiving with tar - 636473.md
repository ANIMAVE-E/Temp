# Archiving with tar

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Archive Operations, Elevated Privileges, Command Pipelines, Directory Listing |
| Lab page | [https://labex.io/labs/archiving-with-tar-636473](https://labex.io/labs/archiving-with-tar-636473) |

> In this lab, you will learn how to use the tar command to bundle files into archives, list archive contents, and extract files, essential skills for Linux system administration.

## Steps

1. Introduction
2. Create a tar Archive *(checked)*
3. List Archive Contents *(checked)*
4. Extract the Archive *(checked)*
5. Summary

---

## 1. Introduction

Welcome to the world of file archiving!

Imagine you are moving to a new house. Instead of carrying every single book, shirt, and plate individually, you pack them into boxes. In Linux, we do something similar with files. We "pack" multiple files and directories into a single file called an **archive**. This makes it much easier to back up data or transfer it between computers.

The tool we use for this task in Linux is called `tar` (short for **T**ape **AR**chive). The name comes from an older era of computing when data was often stored on magnetic tape. Even though most Linux systems no longer use tape for everyday work, the tool survived because its archive format is simple, reliable, and still extremely useful.

In this lab, you will learn three essential skills for handling archives:

1. **Creating**: Packing files into a single archive file.
2. **Listing**: Looking inside the archive to see what it contains.
3. **Extracting**: Unpacking the archive to retrieve your files.

You will practice these skills by archiving the system configuration directory `/etc`, inspecting your work, and then unpacking it safely. Learning `tar` matters because many Linux backups, source releases, and deployment bundles are still distributed as tar archives.

## 2. Create a tar Archive

In this step, you will create a single archive file (often called a "tarball") containing the entire contents of the `/etc` directory. The `/etc` directory is a perfect candidate for practice because it contains many system configuration files.

The `tar` command uses "flags" (options starting with `-`) to tell it what to do. To create an archive, we use two main flags:

- `-c`: **C**reate a new archive.
- `-f`: **F**ilename. This tells `tar` that the very next word is the name of the archive file.

The general syntax is: `tar -cf [archive_name] [what_to_archive]`.

This is an important beginner distinction: an archive is not the same thing as compression. At this stage, `tar` is mainly preserving structure by bundling many paths into one stream. The result is easier to move, inspect, and restore consistently.

Since we are archiving `/etc`, which contains some system files readable only by the administrator, we need to use `sudo` to avoid "Permission denied" errors.

Run the following command to create an archive named `config.tar`:

```bash
sudo tar -cf config.tar /etc
```

You might see a message saying `tar: Removing leading '/' from member names`. **This is normal and a good safety feature.** It means `tar` is changing absolute paths (like `/etc/fstab`) to relative paths (like `etc/fstab`). This prevents the archive from accidentally overwriting your actual system configuration files if you extract it later.

Verify that your "box" has been created using the `ls` command:

```bash
ls -l config.tar
```

You should see `config.tar` listed. The file size indicates that it is packed with data.

*This step is checked by the lab.*

## 3. List Archive Contents

Now that you have your packed box (`config.tar`), you might want to see what is inside without opening it. This is very useful when you download an archive and want to check its contents before extracting everything.

To peek inside, we use the `-t` flag (think of it as "list" or "table of contents"). If you want more details—like file sizes and dates—you can add the `-v` (verbose) flag.

The command syntax becomes: `tar -tvf [archive_name]`.

Run the following command to list the contents of `config.tar`. Since `/etc` contains hundreds of files, we will use the pipe `|` to send the output to `head`, which shows only the first 10 lines:

```bash
tar -tvf config.tar | head
```

The output will look similar to this:

```plaintext
drwxr-xr-x root/root         0 2023-05-02 10:00 etc/
-rw-r--r-- root/root       789 2023-05-02 10:00 etc/fstab
-rw-r--r-- root/root       123 2023-05-02 10:00 etc/hostname
...
```

This confirms that your `config.tar` file successfully contains the structure and files from `/etc`. It is like reading the packing list attached to a shipping box.

Notice that `tar` stores not only filenames but also metadata such as ownership, permissions, and timestamps. That is one reason it is so useful for backups and system administration work.

*This step is checked by the lab.*

## 4. Extract the Archive

The final piece of the puzzle is "unpacking." By default, `tar` extracts files into the current folder you are in. However, this can be messy if the archive contains thousands of files. To keep things tidy, you can specify a different destination folder using the `-C` (Change directory) flag.

This extraction behavior matters operationally. If you unpack an archive carelessly in the wrong place, you can scatter files across an unexpected directory tree. Using `-C` is a simple but important habit for controlled restores.

In this step, you will extract the contents of `config.tar` into the `/tmp` directory. The `/tmp` directory is a safe playground for temporary files.

To unpack, we use the `-x` (e**x**tract) flag.

Run the command below:

```bash
sudo tar -xf config.tar -C /tmp
```

**Why `sudo` again?** Because the files inside the archive belong to the `root` user (since they came from `/etc`), we need administrator privileges to write them with the correct permissions.

In real recovery work, administrators often extract archives into a temporary directory first, inspect the contents, and only then copy specific files into production locations. That lowers the risk of accidental overwrites.

After the command completes, verify that the files have been extracted by listing the contents of `/tmp/etc`:

```bash
ls -d /tmp/etc
ls /tmp/etc | head
```

You should see the `etc` directory and its contents now safely residing inside `/tmp`. You have successfully packed, inspected, and unpacked your files!

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have mastered the basics of the `tar` command, a fundamental tool in Linux.

Here is a quick recap of the flags you learned:

- **`tar -cf`**: **C**reate a new archive **F**ile.
- **`tar -tvf`**: List (**t**) the contents of an archive **v**erbosely.
- **`tar -xf`**: E**x**tract files from an archive.
- **`-C`**: Change the destination directory for extraction.

These three operations—creating, listing, and extracting—cover most of what you'll do with archives. Next, we will learn how to compress them to save disk space!

