# Filesystem Cleanup Task

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Glob Patterns, File Moving and Renaming, Directory Navigation, Directory Creation, File Copying, File Removal |
| Lab page | [https://labex.io/labs/linux-filesystem-cleanup-task-636310](https://labex.io/labs/linux-filesystem-cleanup-task-636310) |

> In this challenge, you act as a Junior SysAdmin tasked with organizing a cluttered workspace. You will create directories, backup data, sort files by type, and remove temporary data to restore order to the filesystem.

## Steps

1. Introduction
2. Create Directory Structure *(checked)*
3. Backup Critical Data *(checked)*
4. Organize Images *(checked)*
5. Organize Documents *(checked)*
6. Clean Up Junk *(checked)*
7. Summary

---

## 1. Introduction

Welcome to your first week as a Junior System Administrator.

Your team lead has assigned you a high-priority ticket. The directory `~/project/workspace` is a chaotic mess of mixed file types.

Your mission is to restore order. You must organize files, backup critical data, and remove junk.

In this challenge, you will:

1. **Create a directory structure** to categorize files.
2. **Secure critical data** by creating a backup.
3. **Sort files** into their respective folders.
4. **Clean up** unnecessary temporary files.

Get ready to tidy up!

## 2. Create Directory Structure

Your first task is to set up the organization structure. The workspace is currently a flat list of files. We need containers to categorize them.

### Tasks

1. **Navigate Workspace**: Change your current directory to `~/project/workspace`.
2. **Create Directories**: Create three directories named `images`, `docs`, and `backups`.

### Requirements

- Work inside `~/project/workspace`.
- Create the three directories `images`, `docs`, and `backups` directly under `~/project/workspace`.

### Examples

To create directories:

```bash
mkdir new_folder
mkdir folder1 folder2
```

### Hints

<details>
<summary>Hint: Making Directories</summary>

You can create several directories with one `mkdir` command by listing multiple names after it.

</details>

*This step is checked by the lab.*

## 3. Backup Critical Data

Before moving files, safety first. The file `readme.txt` contains critical information. We cannot lose it.

### Tasks

1. **Backup File**: Create a copy of `readme.txt`.
2. **Store Backup**: Place the copy into the `backups` directory.

### Requirements

- Copy `readme.txt` into `~/project/workspace/backups/readme.txt`.
- Do not rename the backup file.
- Do not move or delete the original `readme.txt` yet.

### Examples

To copy a file to a folder:

```bash
cp file.txt archive/
```

### Hints

<details>
<summary>Hint: Copy Command</summary>

This step is a backup, not a move. The original file should still remain in the workspace root after you finish.

</details>

*This step is checked by the lab.*

## 4. Organize Images

The Design Team creates visual assets. They need their files in one place.

### Tasks

1. **Identify Images**: Locate files ending with `.jpg`.
2. **Relocate Assets**: Move all these image files into the `images` directory.

### Requirements

- Use one wildcard pattern to move all `.jpg` files from the workspace root into `images/`.
- After the move, `logo.jpg`, `banner.jpg`, and `profile.jpg` must be inside `images/`.
- Do not leave any `.jpg` files in `~/project/workspace`.

### Examples

To move all MP3 files:

```bash
mv *.mp3 music/
```

### Hints

<details>
<summary>Hint: Wildcards</summary>

Use a pattern so the shell expands all JPEG filenames for you instead of typing each one manually.

</details>

*This step is checked by the lab.*

## 5. Organize Documents

The Documentation Team also needs their files sorted.

### Tasks

1. **Identify Documents**: Locate files ending with `.txt`.
2. **Relocate Documents**: Move them into the `docs` directory.

### Requirements

- Use one wildcard pattern to move `readme.txt`, `notes.txt`, and `todo.txt` into `docs/`.
- After the move, those three files must be inside `~/project/workspace/docs`.
- Do not leave any `.txt` files in `~/project/workspace`.

### Examples

To move all Python scripts:

```bash
mv *.py src/
```

### Hints

<details>
<summary>Hint: Selection</summary>

This step targets every text file in the workspace root, including the original `readme.txt`. The backup copy should stay untouched inside `backups/`.

</details>

*This step is checked by the lab.*

## 6. Clean Up Junk

Great job organizing! Now, remove the leftover trash. You should see `.tmp` files—temporary cache files that are no longer needed.

### Tasks

1. **Identify Junk**: Locate files ending with `.tmp`.
2. **Delete Junk**: Remove these files using the `rm` command.

### Requirements

- Delete `cache.tmp`, `session.tmp`, and `error.tmp` from `~/project/workspace`.
- Do not delete `images`, `docs`, `backups`, or any non-`.tmp` file.

### Examples

To remove log files:

```bash
rm *.log
```

### Hints

<details>
<summary>Hint: Deleting Files</summary>

Focus only on temporary files in the current workspace root. A wildcard can help you avoid listing each filename separately.

</details>

*This step is checked by the lab.*

## 7. Summary

Congratulations! You have successfully restored order.

In this challenge, you demonstrated essential skills:

1. **Organization**: Using `mkdir` to create structure.
2. **Safety**: Using `cp` to backup data.
3. **Categorization**: Using `mv` and wildcards to sort files.
4. **Hygiene**: Using `rm` to clear junk.

A clean filesystem is the mark of a professional System Administrator. Well done!

