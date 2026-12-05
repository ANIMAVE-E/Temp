# Linux Directory Creating

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Creation, Directory Navigation, Filesystem Paths, Permission Modification |
| Lab page | [https://labex.io/labs/linux-linux-directory-creating-271331](https://labex.io/labs/linux-linux-directory-creating-271331) |

> In this lab, you will learn how to create directories in Linux using the command line. You'll explore creating basic directories, multiple directories simultaneously, and nested directory structures. This hands-on experience will enhance your Linux and Docker skills.

## Steps

1. Introduction
2. Create a Basic Directory *(checked)*
3. Create Multiple Directories at Once *(checked)*
4. Create Nested Directory Structures *(checked)*
5. Summary

---

## 1. Introduction

In this lab, we will learn how to create and organize directories in Linux. Directory structure is essential for efficient data organization in any computer system. We will use the `mkdir` command, which is a fundamental Linux command for creating directories. By the end of this lab, you will understand how to create single directories, nested directories, and complex directory structures all using simple Linux commands.

## 2. Create a Basic Directory

In this step, we will learn how to create a simple directory using the `mkdir` command in Linux.

### Understanding the `mkdir` Command

The `mkdir` command is used to create directories (folders) in Linux. The name `mkdir` stands for "make directory." This command is essential for organizing files and data in a Linux system.

### Creating Your First Directory

Let's create a directory named `marine_biology` inside the `project` directory:

1. First, make sure you are in the right location. Open your terminal and check your current directory:

```bash
pwd
```

You should see the output showing your current location:

```
/home/labex/project
```

2. Now, create the `marine_biology` directory using the `mkdir` command:

```bash
mkdir marine_biology
```

3. Verify that the directory was created successfully by listing the contents of the current directory:

```bash
ls
```

You should see `marine_biology` in the output:

```
marine_biology
```

Congratulations! You have just created your first directory using the `mkdir` command. This directory will serve as the main folder for organizing research data.

*This step is checked by the lab.*

## 3. Create Multiple Directories at Once

In this step, we will learn how to create multiple directories in a single command. This is useful when you need to set up several related directories at once.

### Using `mkdir` with Multiple Directory Names

The `mkdir` command can create multiple directories by listing their names separated by spaces:

```bash
mkdir directory1 directory2 directory3
```

Let's create three directories inside our `marine_biology` directory:

1. Navigate to the `marine_biology` directory:

```bash
cd marine_biology
```

2. Create three directories for different research areas:

```bash
mkdir coral_reefs fish_population deep_sea_discovery
```

3. Verify that the directories were created by listing the contents:

```bash
ls
```

You should see all three directories listed:

```
coral_reefs  deep_sea_discovery  fish_population
```

4. Return to the project directory:

```bash
cd ..
```

Now you have created multiple directories at once, which will help organize different areas of research data.

*This step is checked by the lab.*

## 4. Create Nested Directory Structures

In this step, we will learn how to create nested directory structures in a single command using the `-p` option with `mkdir`.

### Understanding the `-p` Option

The `-p` option (which stands for "parents") allows `mkdir` to create parent directories as needed. This is useful when you want to create a deep directory structure without having to create each level manually.

### Using Brace Expansion for Multiple Directories

Linux bash also supports brace expansion (`{}`), which allows you to create multiple directories with similar paths in a single command.

Let's create a nested directory structure for the `coral_reefs` research area:

1. Use the `-p` option with brace expansion to create three subdirectories inside `coral_reefs`:

```bash
mkdir -p marine_biology/coral_reefs/{images,reports,mapping_data}
```

2. Verify the directory structure:

```bash
ls marine_biology/coral_reefs/
```

You should see the three new directories:

```
images  mapping_data  reports
```

3. For even more complex structures, you can nest the brace expansions:

```bash
mkdir -p marine_biology/fish_population/{tropical,deep_water}/{surveys,samples}
```

4. Verify this more complex structure:

```bash
ls marine_biology/fish_population/
```

You should see:

```
deep_water  tropical
```

5. Check one level deeper:

```bash
ls marine_biology/fish_population/tropical/
```

You should see:

```
samples  surveys
```

The `-p` option combined with brace expansion makes it easy to create complex directory structures with a single command, saving you time and effort when organizing large data sets.

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned several important concepts about creating and organizing directories in Linux:

1. Using the `mkdir` command to create a basic directory
2. Creating multiple directories at once by specifying multiple names
3. Using the `-p` option to create parent directories as needed
4. Using brace expansion (`{}`) to create complex directory structures in a single command

These directory management skills are fundamental for organizing files efficiently in a Linux system. Proper directory structure helps maintain organized data storage, improves accessibility, and makes file navigation more intuitive.

The techniques you learned in this lab can be applied to various scenarios, from organizing personal projects to managing large-scale data repositories in professional environments. As you continue working with Linux, these directory management skills will prove to be essential tools in your technical toolkit.

