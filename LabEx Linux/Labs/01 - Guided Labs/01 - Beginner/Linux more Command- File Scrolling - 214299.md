# Linux more Command: File Scrolling

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | File Viewing, Directory Listing, Filesystem Paths, Text Pattern Searching |
| Lab page | [https://labex.io/labs/linux-linux-more-command-file-scrolling-214299](https://labex.io/labs/linux-linux-more-command-file-scrolling-214299) |

> Learn the Linux more command for efficient text file viewing. This tutorial covers basic usage, starting from specific lines, customizing display, and searching within files. Enhance your command-line skills for navigating and exploring large text files in Linux.

## Steps

1. Introduction
2. Locating the Weather Data File *(checked)*
3. Basic Usage of the more Command *(checked)*
4. Starting from a Specific Line *(checked)*
5. Customizing the Display *(checked)*
6. Searching for Specific Data *(checked)*
7. Summary

---

## 1. Introduction

In this lab, we will explore the `more` command in Linux, a useful tool for viewing and navigating large text files. As a system administrator or data analyst, you'll often encounter large log files or datasets that are impractical to view all at once. The `more` command allows you to scroll through these files efficiently, making it an essential skill in your Linux toolkit.

You are a junior data analyst at a weather research station. Your task is to examine a large dataset containing historical weather information for the past year. The file is too big to view all at once, so you'll use the `more` command to navigate through it effectively.

## 2. Locating the Weather Data File

First, let's locate our weather data file. It should be in your project directory.

1. Open your terminal. By default, you should be in the `/home/labex/project` directory. If you're unsure, you can always check your current directory using the `pwd` command.

2. List the contents of the directory:

   ```bash
   ls
   ```

   You should see a file named `weather_data.txt` among the listed files.

If you don't see the `weather_data.txt` file, don't worry. It's possible that you might be in a different directory. In that case, try changing to the project directory:

```bash
cd /home/labex/project
```

Then list the contents again using `ls`.

*This step is checked by the lab.*

## 3. Basic Usage of the more Command

Now that we've located our file, let's use the `more` command to view its contents.

1. Enter the following command:

   ```bash
   more weather_data.txt
   ```

2. You should now see the first page of the weather data file. The file is displayed one screen at a time.

3. To navigate through the file:
   - Press the `Space` bar to move to the next page.
   - Press `Enter` to move down one line.
   - Press `b` to go back one page.
   - Press `q` to quit and return to the command prompt.

Take some time to practice these navigation commands. Remember, in large files, using `Space` to move by pages is usually more efficient than moving line by line with `Enter`.

If you accidentally exit the `more` view, don't worry! You can always reopen the file by running the `more weather_data.txt` command again.

*This step is checked by the lab.*

## 4. Starting from a Specific Line

Sometimes, you might want to start viewing the file from a specific line number. This is particularly useful when you're returning to a specific part of a large file.

1. Let's start viewing from line 100 of our weather data file. Use the `more` command with the `+` option followed by the line number:

   ```bash
   more +100 weather_data.txt
   ```

2. The file will now open starting from line 100.

3. You can verify you're at line 100 by pressing `=` while viewing the file. This will display the current line number at the bottom of the screen.

4. Navigate through the file using the `Space` bar and exit using `q` as before.

If you see an error message or unexpected behavior, double-check that you've typed the command correctly. The `+` should be immediately followed by the number, with no space in between.

*This step is checked by the lab.*

## 5. Customizing the Display

The `more` command allows you to customize how many lines are displayed at once. This can be helpful when you're trying to view the file in smaller chunks.

1. Let's display only 10 lines at a time. Use the `more` command with the `-` option followed by the number of lines:

   ```bash
   more -10 weather_data.txt
   ```

2. You should now see only 10 lines of the file at a time.

3. Press `Enter` to advance one line at a time, or `Space` to move to the next 10-line block.

4. As before, you can use `b` to go back and `q` to quit.

If you find 10 lines too few or too many, feel free to experiment with different numbers. For example, you could try `more -5 weather_data.txt` or `more -15 weather_data.txt`.

*This step is checked by the lab.*

## 6. Searching for Specific Data

As a data analyst, you often need to find specific information quickly. The `more` command allows you to search for patterns within the file.

1. Let's say you want to find data for a specific date, like "2023-07-15". Use the following command:

   ```bash
   more +/"2023-07-15" weather_data.txt
   ```

   Note: The `+/` before the search term tells `more` to jump to the first matching area for this pattern. Depending on your terminal and pager behavior, you may see one or more context lines before the exact match.

2. The file will open near the first occurrence of "2023-07-15", often with a little surrounding context.

3. To find the next occurrence of the same pattern, you can:

   - Type `/` and press `Enter` (this repeats the last search)
   - Or type `/2023-08-15` and press `Enter` (this explicitly searches for the pattern again)

4. If the pattern isn't found, you'll see a message "Pattern not found" at the bottom of the screen.

Remember, the search is case-sensitive. If you're not finding what you expect, check your capitalization.

*This step is checked by the lab.*

## 7. Summary

In this lab, you've learned how to use the `more` command to efficiently navigate large text files. You've explored its basic usage, how to start from specific lines, customize the display, and search for patterns within a file. These skills are crucial for working with large datasets or log files in Linux environments.

Additional `more` command options not covered in this lab include:

- `-d`: Displays helpful prompts
- `-f`: Counts logical lines instead of screen lines
- `-p`: Clears the screen before displaying the page
- `-c`: Repaints the screen instead of scrolling
- `-s`: Squeezes multiple blank lines into one
- `-u`: Suppresses underlining

