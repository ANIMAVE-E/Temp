# Copying and Moving Files

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Listing, File Copying, File Moving and Renaming |
| Lab page | [https://labex.io/labs/copying-and-moving-files-635987](https://labex.io/labs/copying-and-moving-files-635987) |

> In this lab, you will learn how to manipulate file locations and duplicate data in Linux. You will master the essential commands for copying and moving files and directories, which are fundamental skills for file management.

## Steps

1. Introduction
2. Copy Files *(checked)*
3. Copy Directories *(checked)*
4. Rename Files *(checked)*
5. Move Files *(checked)*
6. Summary

---

## 1. Introduction

Imagine you have a document. Sometimes you want to make a copy to share. Other times, you want to move it to a filing cabinet or simply rename it.

In Linux, we do this with two powerful commands:

- `cp`: Copy.
- `mv`: Move (and Rename).

In this lab, you will learn how to duplicate files, clone entire directories, and organize your workspace.

These operations may sound basic, but they are at the heart of real system work. Administrators constantly copy backups, move logs, rename configuration files, and reorganize project directories. File management is not a side skill in Linux; it is daily work.

## 2. Copy Files

Let's start by backing up a file. You have a file named `file1.txt`. You want to make a copy before making changes.

We use the `cp` command (short for **copy**). The logic is simple: `cp <source> <destination>`.

That source-to-destination pattern appears in many Unix-style tools. Understanding which argument is the original and which is the target will help you read a lot of commands correctly later.

First, check what we have:

```bash
ls
```

You see `file1.txt`. Now, let's make a copy named `file1.bak` (bak is short for backup):

```bash
cp file1.txt file1.bak
```

Now list the files again:

```bash
ls
```

You now have two identical files. If you edit one, the other remains unchanged.

That distinction is operationally important. Copying creates a second independent item. After the copy, the two paths refer to separate files, even if their contents start out the same.

*This step is checked by the lab.*

## 3. Copy Directories

Copying a single file is easy. But what if you need to copy a whole folder (directory)?

We have a folder named `project_alpha`. Let's copy it to `project_beta`.

If you try `cp project_alpha project_beta`, Linux will give you an error because it doesn't know how to handle the contents inside essentially saying "This is a folder, not a file!".

To fix this, we use the `-r` flag (Recursive). This tells `cp` to copy the folder **and** everything inside it.

The word **recursive** appears frequently in Linux. It means the command should apply not only to the current directory, but also to the directories nested inside it. Whenever you see recursive behavior, pause and think about scope, because recursion can affect much more data than a single-file operation.

```bash
cp -r project_alpha project_beta
```

Now check the list:

```bash
ls -F
```

You will see `project_beta/`. You have successfully cloned the entire directory structure.

*This step is checked by the lab.*

## 4. Rename Files

In Linux, **Renaming** and **Moving** are essentially the same operation.

Think about it: whether you move a file to a new folder or just change its name in the current folder, you are simply changing its "address" or "label".

We use the `mv` command (short for **move**) for both.

This surprises many beginners at first, but it reflects how filesystems work. Renaming a file in the same directory and moving it to a different location are both changes to the file's path entry. Linux uses one command because the underlying idea is closely related.

Let's rename `file1.bak` to `file1.old`.

```bash
mv file1.bak file1.old
```

Check the result:

```bash
ls
```

`file1.bak` is gone, replaced by `file1.old`. The content is the same; only the name changed.

*This step is checked by the lab.*

## 5. Move Files

Now let's move a file into a different directory.

We want to clean up our workspace. Let's move `file1.old` into the `project_alpha` folder.

```bash
mv file1.old project_alpha/
```

We tell `mv`: "Take `file1.old` and put it inside `project_alpha/`".

Let's verify.

First, is it gone from the current directory?

```bash
ls
```

Second, is it in the new place?

```bash
ls project_alpha
```

**Note**: Unlike `cp`, `mv` does not leave a copy behind. It moves the original item. `mv` can also move directories without needing any special flags like `-r`.

That is why it helps to think carefully before using `mv`. When you move something, you are changing where the original object lives, not creating a safety copy.

*This step is checked by the lab.*

## 6. Summary

You are now managing your files like a pro.

- **`cp file new_file`**: Copy a file.
- **`cp -r dir new_dir`**: Copy a directory (Recursive).
- **`mv old new`**: Rename a file.
- **`mv file dir/`**: Move a file into a folder.

Remember: `cp` duplicates, `mv` relocates (or renames).

In the next lab, you will learn the final piece of the puzzle: how to delete things safely.

