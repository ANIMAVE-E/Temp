# Linux tail Command: File End Display

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | File Viewing, Log Viewing, Output Redirection |
| Lab page | [https://labex.io/labs/linux-linux-tail-command-file-end-display-214303](https://labex.io/labs/linux-linux-tail-command-file-end-display-214303) |

> Learn the Linux tail command for viewing and monitoring the end of text files. This tutorial covers basic usage, customizing line output, viewing from specific lines, real-time file monitoring, and combining options for advanced usage. Enhance your command-line skills for efficient log file analysis and text file management in Linux.

## Steps

1. Introduction
2. Understanding the Basics of tail *(checked)*
3. Customizing the Number of Lines *(checked)*
4. Viewing Content from a Specific Line *(checked)*
5. Monitoring File Changes in Real-Time *(checked)*
6. Combining Options for Advanced Usage *(checked)*
7. Summary

---

## 1. Introduction

In this tutorial, we'll explore the `tail` command in Linux, a powerful utility designed to display the last lines of a text file. We'll focus on a practical scenario of monitoring system log files, a common task for system administrators. By the end of this tutorial, you'll understand how to use `tail` to view file contents, customize output, and monitor real-time changes. This hands-on experience will provide valuable skills for troubleshooting and system monitoring.

## 2. Understanding the Basics of tail

The `tail` command is a go-to tool for viewing the end of a file. It's particularly useful for checking recent entries in log files or quickly glancing at the latest changes in a document.

Let's start by examining a sample log file. We'll use a file called `system.log` in the `/home/labex/project` directory.

Input:

```bash
tail /home/labex/project/system.log
```

Type this command in your terminal and press Enter. Don't worry if you're not familiar with the terminal - it's just a text-based interface where you can type commands.

This command will display the last 10 lines of the `system.log` file. The output might look similar to this:

```
2024-03-15 09:23:45 [INFO] User 'john_doe' logged in successfully
2024-03-15 09:24:12 [WARNING] Disk usage on /dev/sda1 reached 80%
2024-03-15 09:25:03 [ERROR] Failed to connect to database server
2024-03-15 09:25:30 [INFO] Backup process started
2024-03-15 09:26:17 [INFO] Network interface eth0 went down
2024-03-15 09:26:45 [INFO] Network interface eth0 is up
2024-03-15 09:27:22 [WARNING] High CPU usage detected: 92%
2024-03-15 09:28:01 [INFO] Scheduled system update initiated
2024-03-15 09:28:39 [ERROR] Unable to reach email server
2024-03-15 09:29:10 [INFO] Firewall rules updated successfully
```

Let's break down what you're seeing:

- Each line represents a log entry.
- The first part of each line is a timestamp (date and time).
- The text in square brackets (like [INFO], [WARNING], or [ERROR]) indicates the severity level of the log entry.
- The rest of the line is the actual log message.

By default, `tail` shows the last 10 lines of the file. This behavior is particularly useful for quickly checking recent log entries or file modifications without having to open and scroll through the entire file.

*This step is checked by the lab.*

## 3. Customizing the Number of Lines

Sometimes, you might need to view more or fewer lines than the default 10. The `-n` option (short for "number") allows you to specify exactly how many lines you want to see.

Let's view the last 5 lines of our log file:

Input:

```bash
tail -n 5 /home/labex/project/system.log
```

Type this command in your terminal and press Enter. The `-n 5` part tells `tail` to show only the last 5 lines instead of the default 10.

This command will output something like:

```
2024-03-15 09:27:22 [WARNING] High CPU usage detected: 92%
2024-03-15 09:28:01 [INFO] Scheduled system update initiated
2024-03-15 09:28:39 [ERROR] Unable to reach email server
2024-03-15 09:29:10 [INFO] Firewall rules updated successfully
2024-03-15 09:29:45 [INFO] User 'jane_smith' logged out
```

As you can see, we now have a more focused view of the most recent log entries. This can be particularly useful when you're looking for the latest events without being overwhelmed by too much information.

You can replace 5 with any number you like. For example, `tail -n 20` would show the last 20 lines, while `tail -n 1` would show only the very last line of the file.

*This step is checked by the lab.*

## 4. Viewing Content from a Specific Line

While `tail` is typically used to view the end of a file, you can also use it to display content starting from a specific line number. This is done by using a plus sign (`+`) before the line number.

Let's view the content of our log file starting from the 50th line:

Input:

```bash
tail -n +50 /home/labex/project/system.log
```

Type this command in your terminal and press Enter. The `-n +50` tells `tail` to start displaying content from the 50th line onwards.

This command will display all lines from the 50th line to the end of the file. The output might be quite long, depending on the size of your log file. Here's a sample of what you might see:

```
2024-03-15 08:45:12 [INFO] Backup process completed successfully
2024-03-15 08:46:03 [WARNING] Low memory warning: Available memory below 15%
2024-03-15 08:47:30 [INFO] System update check initiated
...
(more lines)
...
2024-03-15 09:29:10 [INFO] Firewall rules updated successfully
2024-03-15 09:29:45 [INFO] User 'jane_smith' logged out
```

This feature is particularly useful when you need to view a large portion of a file, starting from a specific point. It can help you investigate issues that might have started at a particular time or after a certain event in your logs.

Note: If you specify a number larger than the total number of lines in the file, `tail` will simply show you the entire file content.

*This step is checked by the lab.*

## 5. Monitoring File Changes in Real-Time

One of the most powerful features of `tail` is its ability to monitor files in real-time. This is particularly useful for watching log files as they're being written to. We use the `-f` option (which stands for "follow") to achieve this.

Let's monitor our log file in real-time:

Input:

```bash
tail -f /home/labex/project/system.log
```

Type this command in your terminal and press Enter. After running this command, you'll see the last 10 lines of the file, followed by any new lines that are added to the file in real-time.

To simulate new log entries being added, **open a new terminal window** and run the following command:

```bash
echo "$(date) [INFO] New log entry for testing" >> /home/labex/project/system.log
```

You should see the new entry appear in the terminal where `tail -f` is running. This real-time monitoring is invaluable for system administrators who need to track system events as they happen.

To exit the `tail -f` command, press `Ctrl+C` in the terminal where it's running. This keyboard shortcut sends an interrupt signal to the current process, stopping the `tail` command.

*This step is checked by the lab.*

## 6. Combining Options for Advanced Usage

The `tail` command becomes even more powerful when you combine different options. Let's combine the `-n` option with the `-f` option to monitor the last 3 lines of our log file in real-time.

Input:

```bash
tail -n 3 -f /home/labex/project/system.log
```

Type this command in your terminal and press Enter. This command will display the last 3 lines of the file and then continue to show any new lines added to the file. This can be useful when you want to focus on the very latest entries in a rapidly changing log file.

To test this, open another terminal window and add a new log entry:

```bash
echo "$(date) [WARNING] Unusual network activity detected" >> /home/labex/project/system.log
```

You should see this new entry appear in the terminal where `tail -n 3 -f` is running, along with the two previous entries.

Remember to use `Ctrl+C` to exit the `tail` command when you're done monitoring.

Tip: The order of options doesn't matter in this case. `tail -f -n 3` would work the same way.

*This step is checked by the lab.*

## 7. Summary

In this tutorial, we explored the versatile `tail` command in Linux, focusing on its application in monitoring log files. We learned how to:

1. View the last lines of a file using the basic `tail` command
2. Customize the number of lines displayed using the `-n` option
3. View content starting from a specific line using `tail -n +N`
4. Monitor file changes in real-time with the `-f` option
5. Combine options for more advanced usage

These skills are fundamental for system administration, debugging, and monitoring tasks. As you become more comfortable with `tail`, you'll find it an indispensable tool in your Linux toolkit.

