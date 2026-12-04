# Basic Directory Traversal

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Navigation, Directory Listing, File Viewing, Permission Modes, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-basic-directory-traversal-596215](https://labex.io/labs/linux-basic-directory-traversal-596215) |

> In this challenge, you'll act as a junior sysadmin to find a critical configuration flag hidden in a directory structure, mastering basic Linux navigation commands like `ls`, `cd`, and `cat`.

## Steps

1. Introduction
2. Directory Traversal Challenge (Advanced Version) *(checked)*
3. Directory Traversal Challenge (Beginner Version) *(checked)*
4. Summary

---

## 1. Introduction

You are a junior System Administrator at a fast-growing tech company. A senior engineer has left an urgent note: a critical configuration `flag` for a legacy service was accidentally hidden during a server cleanup. The service is now failing, and you're the one on call to fix it.

Your mission is to navigate the server's filesystem, locate this cleverly hidden `flag.txt` file, and retrieve its content. The flag has been placed in a secret location with restricted permissions, requiring you to understand Linux file permissions and privilege escalation.

This challenge will test your ability to use Linux commands to traverse directories, discover hidden files, analyze permissions, and overcome access restrictions—a crucial skill set for system administrators dealing with secure environments. Let's get that service back online!

## 2. Directory Traversal Challenge (Advanced Version)

Navigate the server's filesystem to locate a cleverly hidden flag file. This challenge tests your understanding of Linux permissions, hidden files, and directory traversal techniques. No hints provided - use your system administration skills to overcome permission barriers and locate the flag.

### Your Mission

**Find and display the content of the hidden flag file on your terminal.**

The flag will be in the format: `FLAG{...}`

If you're finding this challenge too difficult, don't worry! You can always skip to the next step for a beginner-friendly version with detailed guidance.

*This step is checked by the lab.*

## 3. Directory Traversal Challenge (Beginner Version)

Your task is to find the cleverly hidden `flag.txt` file and display its contents. The flag is protected by Linux permissions and hidden in a secret location. You'll need to understand file permissions and hidden directories to succeed.

#### Tasks

1. Explore the contents of the `/opt` directory to find the backups folder.
2. Discover the hidden directory and overcome permission barriers.
3. Locate and display the content of the `flag.txt` file.

#### Requirements

- You must use the `ls` command to list directory contents (try `ls -la` for hidden files).
- You must use the `cd` command to change directories.
- You must use the `cat` command to read files.
- You may need to understand and work with Linux file permissions.
- The final flag must be displayed in the terminal.

#### Hints

- Start by exploring `/opt` directory: `ls /opt`
- Look for a `backups` directory and explore its contents
- Use `ls -la` to see hidden files and directories (those starting with `.`)
- Pay attention to file permissions - you might need special privileges
- The `sudo` command might be useful for accessing restricted areas
- Remember that directories with `drwx------` permissions can only be accessed by their owner

*This step is checked by the lab.*

## 4. Summary

Congratulations! You've successfully overcome the permission barriers and located the cleverly hidden flag. Your understanding of Linux file permissions and directory traversal has paid off!

In this challenge, you practiced advanced Linux system administration skills including:

- **Hidden file discovery**: Using `ls -la` to reveal files and directories starting with `.`
- **Permission analysis**: Understanding file ownership and access permissions (`drwx------`)
- **Privilege escalation**: Using `sudo` to access restricted resources
- **Directory traversal**: Navigating complex directory structures
- **Problem-solving**: Overcoming access restrictions through multiple approaches

This challenge demonstrates real-world scenarios where system administrators must navigate permission-protected file systems and use appropriate privileges to access sensitive information. Mastering these concepts is crucial for effective system management and security practices.

