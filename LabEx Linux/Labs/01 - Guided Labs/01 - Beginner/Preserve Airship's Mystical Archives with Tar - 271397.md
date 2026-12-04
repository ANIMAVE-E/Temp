# Preserve Airship's Mystical Archives with Tar

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Archive Operations, Directory Creation, File Creation, Data Compression, Text Pattern Searching, File Removal |
| Lab page | [https://labex.io/labs/linux-preserve-airship-s-mystical-archives-with-tar-271397](https://labex.io/labs/linux-preserve-airship-s-mystical-archives-with-tar-271397) |

> In this lab, you'll learn how to use the tar command to create, view, and extract archives. You'll practice creating a directory structure, archiving it with tar, viewing the archive's contents, and extracting specific files. This lab focuses on practical Docker skills.

## Steps

1. Introduction
2. Creating a Directory Structure for Archiving *(checked)*
3. Creating an Archive with tar *(checked)*
4. Viewing the Contents of an Archive *(checked)*
5. Extracting Files from an Archive *(checked)*
6. Summary

---

## 1. Introduction

The `tar` command in Linux is a powerful utility used for archiving files and directories. This tool allows users to bundle multiple files and directories into a single archive file, making data storage, transfer, and backup more efficient. In this lab, you will learn how to use the `tar` command to create archives, view their contents, and extract files from them. These skills are essential for system administrators, developers, and any Linux user who needs to manage data efficiently.

## 2. Creating a Directory Structure for Archiving

Before we can create an archive, we need some files and directories to work with. In this step, you will create a directory structure with various files that will later be archived.

First, let's navigate to the default working directory:

```bash
cd ~/project
```

Now, let's create a directory called `document_library` with three subdirectories: `reports`, `specifications`, and `references`:

```bash
mkdir -p ~/project/document_library/{reports,specifications,references}
```

The `mkdir` command creates directories, and the `-p` option allows us to create parent directories if they don't exist. The curly braces `{}` are used to create multiple subdirectories at once.

Next, let's create some example files in each of these directories:

```bash
touch ~/project/document_library/reports/{quarterly,annual,monthly}.txt
touch ~/project/document_library/specifications/{product,service,system}.txt
touch ~/project/document_library/references/{guide,manual,handbook}.txt
```

The `touch` command creates empty files. In this case, we're creating three text files in each subdirectory.

Let's verify that our directory structure was created correctly by using the `ls` command with the `-R` option to recursively list the contents of the directories:

```bash
ls -R ~/project/document_library
```

You should see output similar to this:

```
/home/labex/project/document_library:
references  reports  specifications

/home/labex/project/document_library/references:
guide.txt  handbook.txt  manual.txt

/home/labex/project/document_library/reports:
annual.txt  monthly.txt  quarterly.txt

/home/labex/project/document_library/specifications:
product.txt  service.txt  system.txt
```

This shows that we've successfully created our directory structure with the example files. In the next step, we'll learn how to create an archive of these files using the `tar` command.

*This step is checked by the lab.*

## 3. Creating an Archive with tar

Now that we have our directory structure set up, let's use the `tar` command to create an archive of the entire `document_library` directory. The `tar` command is versatile and has many options, but we'll focus on the most common ones for now.

The basic syntax for creating an archive with `tar` is:

```
tar [options] [archive-name] [files or directories to archive]
```

Common options include:

- `-c`: Create a new archive
- `-z`: Compress the archive using gzip
- `-v`: Verbose mode (show progress)
- `-f`: Specify the filename of the archive
- `-C`: Change to the specified directory before performing operations

Let's create a compressed archive of our `document_library` directory:

```bash
tar -czvf ~/project/documents_archive.tar.gz -C ~/project document_library
```

In this command:

- `-c` tells tar to create a new archive
- `-z` tells tar to compress the archive using gzip
- `-v` enables verbose mode, showing the files being processed
- `-f ~/project/documents_archive.tar.gz` specifies the name of the archive file
- `-C ~/project` tells tar to change to the `~/project` directory before archiving
- `document_library` is the directory we want to archive

You should see output listing all the files being added to the archive. This indicates that the archive is being created successfully.

To verify that the archive was created, let's check its existence and size:

```bash
ls -lh ~/project/documents_archive.tar.gz
```

The output should show something like:

```
-rw-r--r-- 1 labex labex 237 Sep 22 10:00 /home/labex/project/documents_archive.tar.gz
```

The `-lh` options with `ls` show detailed information including human-readable file sizes. The actual file size may vary but should be relatively small since our example files are empty.

Congratulations! You've successfully created a compressed archive of your directory structure. In the next step, we'll explore how to view the contents of this archive without extracting it.

*This step is checked by the lab.*

## 4. Viewing the Contents of an Archive

Before extracting an archive, it's often useful to view its contents to ensure it contains the expected files or to locate specific files. The `tar` command provides options to list the contents of an archive without extracting it.

To list the contents of the archive we created, use the following command:

```bash
tar -tvf ~/project/documents_archive.tar.gz
```

In this command:

- `-t` tells tar to list the contents of the archive
- `-v` enables verbose mode, showing detailed information
- `-f ~/project/documents_archive.tar.gz` specifies the archive file to examine

You should see output similar to this:

```
drwxr-xr-x labex/labex     0 2023-09-22 10:00 document_library/
drwxr-xr-x labex/labex     0 2023-09-22 10:00 document_library/references/
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/references/guide.txt
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/references/handbook.txt
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/references/manual.txt
drwxr-xr-x labex/labex     0 2023-09-22 10:00 document_library/reports/
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/reports/annual.txt
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/reports/monthly.txt
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/reports/quarterly.txt
drwxr-xr-x labex/labex     0 2023-09-22 10:00 document_library/specifications/
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/specifications/product.txt
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/specifications/service.txt
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/specifications/system.txt
```

This output shows the permissions, owner, size, modification date, and path of each file and directory in the archive.

If you want to search for specific files in the archive, you can pipe the output to `grep`. For example, to find all files with "annual" in their name:

```bash
tar -tvf ~/project/documents_archive.tar.gz | grep annual
```

This should display:

```
-rw-r--r-- labex/labex     0 2023-09-22 10:00 document_library/reports/annual.txt
```

Viewing the contents of an archive is useful when you need to verify what's inside before extracting, especially when dealing with large archives or when you're only interested in specific files. In the next step, we'll learn how to extract files from our archive.

*This step is checked by the lab.*

## 5. Extracting Files from an Archive

Now that we know how to create archives and view their contents, let's learn how to extract files from an archive. This is useful when you need to restore files from a backup or when you receive an archive from someone else.

To demonstrate this, let's first simulate a scenario where our original directory structure is lost. We'll remove the `document_library` directory:

```bash
rm -rf ~/project/document_library
```

The `rm` command removes files and directories, and the `-rf` options tell it to operate recursively and force removal without prompting for confirmation. Be careful when using this command in real-world scenarios, as it permanently deletes files.

Let's verify that the directory is gone:

```bash
ls -la ~/project
```

You should not see `document_library` in the listing, but you should still see your `documents_archive.tar.gz` file.

Now, let's extract the archive to restore our files. The basic syntax for extracting with `tar` is:

```
tar [options] [archive-name]
```

Common extraction options include:

- `-x`: Extract files from an archive
- `-z`: Decompress using gzip
- `-v`: Verbose mode (show progress)
- `-f`: Specify the filename of the archive
- `-C`: Change to the specified directory before extracting

Let's extract our archive:

```bash
tar -xzvf ~/project/documents_archive.tar.gz -C ~/project
```

In this command:

- `-x` tells tar to extract files
- `-z` tells tar to decompress the gzipped archive
- `-v` enables verbose mode, showing the files being extracted
- `-f ~/project/documents_archive.tar.gz` specifies the archive file
- `-C ~/project` tells tar to extract the files to the `~/project` directory

You should see output listing all the files being extracted, similar to what you saw when creating the archive.

Let's verify that our directory structure has been restored:

```bash
ls -R ~/project/document_library
```

You should see the same directory structure and files that we originally created:

```
/home/labex/project/document_library:
references  reports  specifications

/home/labex/project/document_library/references:
guide.txt  handbook.txt  manual.txt

/home/labex/project/document_library/reports:
annual.txt  monthly.txt  quarterly.txt

/home/labex/project/document_library/specifications:
product.txt  service.txt  system.txt
```

If you only want to extract specific files from an archive, you can specify their paths after the archive name. For example, to extract only the reports directory:

```bash
mkdir -p ~/project/extracted_reports
tar -xzvf ~/project/documents_archive.tar.gz -C ~/project/extracted_reports document_library/reports
```

This will extract only the `reports` directory and its contents to the `extracted_reports` directory.

Congratulations! You've successfully learned how to extract files from an archive using the `tar` command. This skill is essential for restoring backups, installing software from source, and many other Linux operations.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have learned how to use the `tar` command in Linux to manage file archives. You have practiced several essential skills:

1. Creating a directory structure with files to prepare for archiving
2. Creating a compressed archive using the `tar` command with the `-czvf` options
3. Viewing the contents of an archive without extracting it using the `-tvf` options
4. Extracting files from an archive to restore data using the `-xzvf` options

These skills are fundamental for many Linux operations, including backup and restore procedures, software installation, and file management. The `tar` command is a powerful tool in the Linux environment, and understanding how to use it effectively will help you manage your data efficiently.

Remember the key options for the `tar` command:

- `-c`: Create a new archive
- `-x`: Extract files from an archive
- `-t`: List the contents of an archive
- `-z`: Use gzip compression
- `-v`: Verbose mode (show progress)
- `-f`: Specify the filename of the archive
- `-C`: Change to the specified directory before performing operations

Now you can confidently use the `tar` command to create backups, share files, and restore data in your Linux environment.

