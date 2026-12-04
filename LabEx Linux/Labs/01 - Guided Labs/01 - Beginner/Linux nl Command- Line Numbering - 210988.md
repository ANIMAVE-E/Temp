# Linux nl Command: Line Numbering

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | File Viewing, Text Counting |
| Lab page | [https://labex.io/labs/linux-linux-nl-command-line-numbering-210988](https://labex.io/labs/linux-linux-nl-command-line-numbering-210988) |

> This tutorial provides an overview of the nl command in Linux, focusing on its functionality for numbering lines in text files.

## Steps

1. Introduction
2. Understanding the Basic nl Command *(checked)*
3. Numbering All Lines, Including Blank Lines *(checked)*
4. Customizing Number Format *(checked)*
5. Numbering Specific Line Types *(checked)*
6. Combining Options for Complex Numbering *(checked)*
7. Summary

---

## 1. Introduction

This tutorial explores the `nl` command in Linux, which is used for numbering lines in text files. We'll learn how to use this command in various scenarios, making it easier to reference specific lines in documents. This skill is particularly useful for programmers, system administrators, and anyone who works with text files regularly.

Imagine you're a junior software developer working on your first big project. Your team lead has asked you to review a configuration file and discuss specific sections. Using the `nl` command will help you easily reference and discuss particular lines in the file, making your collaboration more efficient.

## 2. Understanding the Basic nl Command

In this step, you'll examine a sample configuration file using the `nl` command.

First, navigate to the project directory. Type the following command and press Enter:

```bash
cd /home/labex/project
```

This command changes your current directory to `/home/labex/project`, where our sample files are located.

Now, use the `nl` command to view the contents of `config.txt` with line numbers. Type:

```bash
nl config.txt | tee nl-basic.txt
```

You should see output similar to this:

```
     1  # Server Configuration
     2  port=8080
     3  max_connections=100
     4
     5  # Database Settings
     6  db_host=localhost
     7  db_port=5432
     8  db_name=myapp
     ...
```

Let's break down what's happening here:

- The `nl` command has added line numbers to the left of each line in the file.
- Notice that the numbers are right-aligned in a 6-character wide column.
- The blank line (line 4 in the original file) is not numbered by default.
- The `tee` command displays the output and saves it in `nl-basic.txt`.

This numbering makes it easy to refer to specific lines when discussing the file with your colleagues. For example, you could say, "Let's look at line 2 to check the port number."

If you don't see this output or encounter an error, make sure you're in the correct directory (`/home/labex/project`) and that the `config.txt` file exists. You can check this by using the `ls` command to list the files in the current directory.

*This step is checked by the lab.*

## 3. Numbering All Lines, Including Blank Lines

In this step, you'll number all lines, including blank ones. This can be useful when you need to reference empty lines or when working with files where blank lines are significant. Let's use the `-b a` option to achieve this.

Run the following command:

```bash
nl -b a config.txt | tee nl-all-lines.txt
```

You should now see output like this:

```
     1  # Server Configuration
     2  port=8080
     3  max_connections=100
     4
     5  # Database Settings
     6  db_host=localhost
     7  db_port=5432
     8  db_name=myapp
     ...
```

Let's understand what's happening:

- The `-b` option controls the line numbering for the body of the file.
- The `a` argument stands for "all" and tells `nl` to number all lines, including blank ones.
- Notice that line 4, which was blank and unnumbered before, now has a number.
- `tee` displays the output and saves it in `nl-all-lines.txt`.

This can be particularly useful when you need to reference empty lines in your discussions or when working with files where blank lines have significance (like in some programming languages or configuration files).

If you're not seeing the blank line numbered, double-check that you've included the `-b a` option in your command.

*This step is checked by the lab.*

## 4. Customizing Number Format

In this step, you'll customize how line numbers are displayed. This can be useful for improving readability or for preparing output for further processing. Let's try right-aligning the numbers and adding leading zeros.

Use the `-n rz` option:

```bash
nl -n rz config.txt | tee nl-zero-padded.txt
```

Your output should look like this:

```
000001  # Server Configuration
000002  port=8080
000003  max_connections=100

000004  # Database Settings
000005  db_host=localhost
000006  db_port=5432
000007  db_name=myapp

000008  ## Logging Configuration
000009  log_level=info
000010  log_file=/var/log/myapp.log

000011  # Security Settings
000012  enable_ssl=true
000013  ssl_cert_path=/etc/ssl/certs/myapp.crt

000014  ## Performance Tuning
000015  cache_size=1024
000016  thread_pool=20

000017  # Miscellaneous
000018  debug_mode=false
```

Let's break down the `-n rz` option:

- `-n` is used to specify the numbering format.
- `r` means right-aligned (which is actually the default).
- `z` means adding leading zeros.
- `tee` displays the output and saves it in `nl-zero-padded.txt`.

This format can be particularly useful when you need to sort or process the output further using other commands, as the fixed-width format ensures consistent alignment.

If your output doesn't match this, make sure you've typed the command correctly, including the `-n rz` option.

*This step is checked by the lab.*

## 5. Numbering Specific Line Types

In this step, you'll use `nl` to number only specific types of lines. This can be extremely useful when working with complex files where you want to focus on certain lines. Let's number only the non-empty lines that don't start with a '#' character (which are often used for comments in configuration files).

Use the following command:

```bash
nl -b p'^[^#]' config.txt | tee nl-settings-only.txt
```

You should see output like this:

```
       # Server Configuration
     1  port=8080
     2  max_connections=100

       # Database Settings
     3  db_host=localhost
     4  db_port=5432
     5  db_name=myapp

       ## Logging Configuration
     6  log_level=info
     7  log_file=/var/log/myapp.log

       # Security Settings
     8  enable_ssl=true
     9  ssl_cert_path=/etc/ssl/certs/myapp.crt

       ## Performance Tuning
    10  cache_size=1024
    11  thread_pool=20

       # Miscellaneous
    12  debug_mode=false
```

Let's break down this complex command:

- `-b p` tells `nl` to number only the lines that match a specific pattern.
- `'^[^#]'` is a regular expression pattern:
  - `^` means "start of the line"
  - `[^#]` means "any character that is not #"
  - So together, this matches any line that doesn't start with #
- `tee` displays the output and saves it in `nl-settings-only.txt`.

This command is useful when you want to focus on active configuration lines and ignore comments. It's particularly helpful in large configuration files where you want to quickly identify and reference the actual settings.

If you're not seeing the expected output, double-check that you've typed the command exactly as shown, including the single quotes around the pattern.

*This step is checked by the lab.*

## 6. Combining Options for Complex Numbering

In this step, you'll combine several `nl` options to create a more complex numbering scheme. You'll number all lines, use a custom format, and set the number width.

Run the following command:

```bash
nl -b a -n rz -s ': ' -w 3 config.txt | tee nl-combined.txt
```

This command does the following:

- `-b a`: Number all lines, including blank ones
- `-n rz`: Right-align numbers with leading zeros
- `-s ': '`: Use ': ' as the separator between the number and the line content
- `-w 3`: Set the width of the number field to 3 characters

You should see output similar to this:

```
001: # Server Configuration
002: port=8080
003: max_connections=100
004:
005: # Database Settings
006: db_host=localhost
007: db_port=5432
008: db_name=myapp
009:
010: ## Logging Configuration
011: log_level=info
012: log_file=/var/log/myapp.log
013:
014: # Security Settings
015: enable_ssl=true
016: ssl_cert_path=/etc/ssl/certs/myapp.crt
017:
018: ## Performance Tuning
019: cache_size=1024
020: thread_pool=20
021:
022: # Miscellaneous
023: debug_mode=false
```

Let's break down what's happening:

- All lines are numbered, including blank lines.
- Numbers are right-aligned with leading zeros.
- The separator between the number and the line content is ': '.
- The width of the number field is set to 3 characters.
- The displayed output is saved in `nl-combined.txt`.

This complex numbering scheme can be very useful when working with structured configuration files or documents with distinct sections. It allows you to reference lines within sections easily.

If your output doesn't match this exactly, carefully review the command you entered, paying special attention to the spaces and special characters.

*This step is checked by the lab.*

## 7. Summary

In this tutorial, we explored the `nl` command and its various options for numbering lines in text files. We learned how to:

1. Use the basic `nl` command to add line numbers to a file
2. Number all lines, including blank ones, using the `-b a` option
3. Customize the number format with the `-n rz` option
4. Number specific line types using pattern matching
5. Combine multiple options for complex numbering schemes

These skills will help you navigate and reference lines in configuration files, source code, or any text files you work with in your development projects.

Additional `nl` command options not covered in this tutorial include:

- `-v NUM`: Start numbering at NUM instead of 1
- `-i NUM`: Increment numbers by NUM instead of 1
- `-l NUM`: Group NUM lines together and only number the first line of each group
- `-f a`: Number all header lines (lines before the first body line)

These options provide even more flexibility when working with the `nl` command.

