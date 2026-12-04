# Organizing Files and Directories

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | Directory Creation, File Copying, File Moving and Renaming, File Removal, Directory Navigation |
| Lab page | [https://labex.io/labs/linux-organizing-files-and-directories-387877](https://labex.io/labs/linux-organizing-files-and-directories-387877) |

> Practice essential Linux file management skills in this hands-on challenge. You'll use cp, mv, and rm commands to organize a project structure, move files, and clean up unnecessary directories.

## Steps

1. Introduction
2. File and Directory Management *(checked)*
3. Summary

---

## 1. Introduction

Welcome to the Linux File Operations Challenge! In this exercise, you'll apply your skills to organize a small project by creating directories with `mkdir` and then using `cp`, `mv`, and `rm` to arrange the files. Imagine you're a system administrator organizing files for a small software project. Your task is to build the target structure and clean up the unused content efficiently in a Linux environment.

## 2. File and Directory Management

### Tasks

1. Organize a given set of files and directories into a structured project layout.
2. Use `cp`, `mv`, and `rm` commands to achieve the desired structure.

### Requirements

- Start in the `~/project` directory.
- Use `mkdir` to create the required directories, then use `cp`, `mv`, and `rm` for the file operations.
- You may use `ls`, `pwd`, and `cd` to navigate and verify your progress.
- All commands must be executed in the terminal.
- Create a `src` and a `config` directory to organize the files.
- Rename `data.json` to `config.json` when you place it in the `config` directory.
- Copy `temp/draft_readme.md` to the project root and rename the copied file to `README.md`.

### Initial Structure

Your `~/project` directory initially contains the following:

```
project/
├── old_stuff/
│   ├── deprecated_script.sh
│   └── outdated_notes.txt
├── temp/
│   ├── draft_readme.md
│   └── config_backup.json
├── app.js
├── styles.css
└── data.json
```

### Target Structure

Your goal is to achieve the following structure:

```
project/
├── src/
│   ├── app.js
│   └── styles.css
├── config/
│   └── config.json
└── README.md
```

Remember, your task is to create the required directories with `mkdir`, then achieve the target structure using `cp`, `mv`, and `rm`. This includes renaming `data.json` to `config.json` when moving it into `config/`, and copying `temp/draft_readme.md` to the project root as `README.md`. Use `ls` and `pwd` to check your progress as needed.

*This step is checked by the lab.*

## 3. Summary

In this challenge, you practiced using three essential Linux commands: `cp` for copying files, `mv` for moving files and directories, and `rm` for removing files and directories. You reorganized a project structure, demonstrating how these commands are used in real-world scenarios. By manipulating files and directories to achieve a specific layout, you've enhanced your skills in file system operations. These abilities are crucial for managing projects, organizing files, and maintaining clean directory structures in Linux environments.

