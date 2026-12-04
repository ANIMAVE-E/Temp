# Linux Patch Applying

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Comparison, File Viewing, Text Stream Editing, Terminal File Editing, File Copying |
| Lab page | [https://labex.io/labs/linux-linux-patch-applying-271351](https://labex.io/labs/linux-linux-patch-applying-271351) |

> In this lab, you will learn how to apply patches in Linux environments using Docker. You'll understand patch file structure, apply existing patches, and even create your own patches. This hands-on experience will enhance your skills in software maintenance and version control.

## Steps

1. Introduction
2. Understanding Patch Files *(checked)*
3. Applying a Patch *(checked)*
4. Creating Your Own Patch *(checked)*
5. Summary

---

## 1. Introduction

Welcome to the Linux Patch Applying lab! In this lab, you will learn how to work with patches in Linux. Patches are files that contain a list of differences between files, which are used to update code, fix bugs, and apply security updates to software systems.

By the end of this lab, you will understand what patch files are, how to examine their contents, and how to apply them to update files. These skills are fundamental for system administration and software development in Linux environments.

## 2. Understanding Patch Files

Patch files (often with a `.diff` or `.patch` extension) contain the differences between files. They are used to apply changes to files without replacing the entire file. Let's examine the patch files in our project.

First, navigate to the project directory and list the contents of the patches directory:

```bash
cd ~/project
ls -l patches/
```

You should see at least one patch file in the output. Let's examine the content of the patch files to understand what they do:

```bash
cat patches/patch_selected.diff
```

This is a simple text file, but actual patch files typically show differences between files in a specific format. Let's look at a more typical patch file:

```bash
cat patches/fix_sample.diff
```

The output shows a typical patch file format:

- Lines starting with `---` indicate the original file
- Lines starting with `+++` indicate the new file
- Lines starting with `-` indicate content being removed
- Lines starting with `+` indicate content being added

This particular patch will replace the third line of the `sample.txt` file.

Now, let's look at the current content of the file that will be patched:

```bash
cat sample.txt
```

You can see the file contains three lines, and according to the patch, the third line will be modified.

*This step is checked by the lab.*

## 3. Applying a Patch

Now that we understand what the patch does, let's apply it to our file. The `patch` command is used to apply patches in Linux. The basic syntax is:

```
patch [options] [originalfile [patchfile]]
```

Common options include:

- `-p<num>`: Strip the smallest prefix containing `<num>` leading slashes from filenames
- `-b`: Create a backup of the original file
- `-R`: Reverse the patch (remove changes instead of applying them)

Let's apply the patch to our `sample.txt` file:

```bash
cd ~/project
patch -p0 < patches/fix_sample.diff
```

The `-p0` option tells the patch command not to strip any part of the file path mentioned in the patch file.

Let's check if the patch was applied successfully by examining the content of the file:

```bash
cat sample.txt
```

You should see that the third line has been changed from "The third line needs to be fixed." to "This is the corrected third line."

If you need to revert the changes, you can use the `-R` option:

```bash
patch -p0 -R < patches/fix_sample.diff
```

Then check the file again to see that the change has been reverted:

```bash
cat sample.txt
```

Now, apply the patch again so we can proceed with the lab:

```bash
patch -p0 < patches/fix_sample.diff
```

*This step is checked by the lab.*

## 4. Creating Your Own Patch

Now let's learn how to create our own patch. We'll make changes to a file and generate a diff file that can be used to apply those changes to other copies of the file.

First, create a new text file:

```bash
cd ~/project
cat > new_file.txt << 'EOF'
This is line one.
This is line two.
This is line three.
EOF
```

Now, create a copy of this file that we'll modify:

```bash
cp new_file.txt new_file_modified.txt
```

Edit the modified file to make some changes:

```bash
nano new_file_modified.txt
```

Change the second line to "This is the MODIFIED line two." and save the file by pressing Ctrl+O, Enter, then Ctrl+X.

Now, create a patch file that represents the differences between these two files:

```bash
diff -u new_file.txt new_file_modified.txt > patches/my_patch.diff
```

Let's examine the patch we've created:

```bash
cat patches/my_patch.diff
```

You should see a diff output showing the changes you made to the file.

Now, let's revert the modified file back to its original state and then apply our patch to test it:

```bash
cp new_file.txt new_file_modified.txt
patch new_file_modified.txt < patches/my_patch.diff
```

Verify that the patch was applied:

```bash
cat new_file_modified.txt
```

You should see that the second line was changed to "This is the MODIFIED line two."

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned the fundamentals of working with patches in Linux:

1. You examined patch files and understood their format
2. You applied a patch to modify a file
3. You created your own patch by modifying a file and generating a diff

These skills are valuable for software development, system administration, and contributing to open-source projects. Patches allow teams to share specific changes to code without exchanging entire files, making collaboration more efficient.

The `patch` and `diff` commands are powerful tools in the Linux ecosystem that enable version control, code management, and efficient updates to software systems.

