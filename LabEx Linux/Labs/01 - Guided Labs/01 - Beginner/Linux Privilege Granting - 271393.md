# Linux Privilege Granting

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Group Membership, User Accounts, Terminal File Editing, Log Viewing |
| Lab page | [https://labex.io/labs/linux-linux-privilege-granting-271393](https://labex.io/labs/linux-linux-privilege-granting-271393) |

> In this lab, you will learn how to manage user privileges in Linux using sudo. You'll explore user management basics, configure sudo access with the sudoers file, and understand sudo logs and security considerations within a Docker environment.

## Steps

1. Introduction
2. Understanding User Management and sudo Basics *(checked)*
3. Limiting sudo Access with the sudoers File *(checked)*
4. Understanding sudo Logs and Security Considerations *(checked)*
5. Summary

---

## 1. Introduction

In Linux systems, managing user permissions and access control is a fundamental aspect of system administration and security. The `sudo` command, short for "superuser do," allows authorized users to execute commands with elevated privileges, typically those of the superuser or root account.

This lab will guide you through the process of granting and restricting privileges to users in a Linux environment. You will learn how to add users to the sudo group, enabling them to perform administrative tasks, and how to limit their permissions to specific commands. These skills are essential for maintaining secure systems where access to sensitive operations needs to be carefully controlled.

## 2. Understanding User Management and sudo Basics

In this step, you will learn about user management in Linux and the basics of the `sudo` command. You will create a new user and understand how to grant them administrative privileges.

### What is sudo?

The `sudo` command allows authorized users to execute commands with the security privileges of another user, typically the superuser (root). This provides a way to perform administrative tasks without logging in as the root user, which is considered a security best practice.

### Creating a New User

Let's start by creating a new user account. Open your terminal and execute the following command:

```bash
sudo adduser trusted_advisor
```

You will be prompted to enter a password and some optional information for the new user. For this lab, you can set a simple password like `password123` and leave the other fields blank by pressing Enter.

The output should look similar to this:

```
Adding user `trusted_advisor' ...
Adding new group `trusted_advisor' (1001) ...
Adding new user `trusted_advisor' (1001) with group `trusted_advisor' ...
Creating home directory `/home/trusted_advisor' ...
Copying files from `/etc/skel' ...
New password:
Retype new password:
passwd: password updated successfully
Changing the user information for trusted_advisor
Enter the new value, or press ENTER for the default
 Full Name []:
 Room Number []:
 Work Phone []:
 Home Phone []:
 Other []:
Is the information correct? [Y/n] Y
```

### Checking User Information

To verify that the user was created successfully, you can examine the contents of the `/etc/passwd` file:

```bash
grep trusted_advisor /etc/passwd
```

This should display a line containing the user information.

### Granting sudo Privileges

To grant a user sudo privileges, you need to add them to the sudo group. In Ubuntu, members of the sudo group are allowed to use the sudo command. Execute the following command:

```bash
sudo usermod -aG sudo trusted_advisor
```

This command adds (`-a`) the user `trusted_advisor` to the sudo group (`-G sudo`). The user will now be able to execute commands with administrative privileges.

### Verifying sudo Access

To verify that the new user has sudo access, you can switch to that user account and try to list the contents of the `/root` directory, which is normally accessible only to the root user:

```bash
su - trusted_advisor
```

When prompted, enter the password you set for this user. Then execute:

```bash
sudo ls /root
```

You will be prompted for the password again (first-time sudo usage). After entering it, you should see the contents of the `/root` directory, which confirms that the user has sudo privileges.

Finally, exit the trusted_advisor user session to return to your original user:

```bash
exit
```

*This step is checked by the lab.*

## 3. Limiting sudo Access with the sudoers File

In this step, you will learn how to restrict a user's sudo privileges to specific commands using the sudoers file. This implements the principle of least privilege, which states that users should only have the minimum privileges necessary to perform their tasks.

### Understanding the sudoers File

The `/etc/sudoers` file controls who can use the sudo command and what commands they can run. This file should never be edited directly with a regular text editor, as syntax errors could lock you out of the system. Instead, always use the `visudo` command, which checks for syntax errors before saving.

### Removing Broad Group Access

Sudo permissions from matching rules are combined. Adding a command-specific rule does not cancel the full access granted by the `sudo` group. From your original `labex` session, remove that broad access first:

```bash
sudo deluser trusted_advisor sudo
```

Use a new `su - trusted_advisor` session when testing so it receives the updated group membership.

### Editing the sudoers File

To edit the sudoers file safely, use the `visudo` command:

```bash
sudo EDITOR=vim visudo
```

This explicitly opens Vim, so the editing and save keys below match the editor. Press `G` to go to the last line, then `o` to open a new line in insert mode.

### Understanding sudoers Syntax

The basic syntax for a sudo entry in the sudoers file is:

```
user_or_group    host=(run_as_user:run_as_group)    NOPASSWD: commands
```

Where:

- `user_or_group`: The user or group this rule applies to
- `host`: The hostname where this rule applies (usually ALL)
- `run_as_user`: The user that commands will be executed as (`root` for root only, or `ALL` for any user)
- `run_as_group`: The group that commands will be executed as (can be omitted)
- `NOPASSWD`: Optional tag that allows commands to be run without entering a password
- `commands`: The specific commands that can be executed with sudo

### Adding Restricted sudo Access

Scroll to the end of the file and add the following line to grant `trusted_advisor` permissions to run only the `cp` and `mv` commands without password:

```
trusted_advisor ALL=(ALL) NOPASSWD: /bin/cp, /bin/mv
```

Also add this separate line to enable a dedicated sudo log in this container, which does not provide `/var/log/auth.log`:

```text
Defaults logfile="/var/log/sudo.log"
```

Press `Esc`, type `:wq`, and press `Enter` to save and exit Vim. If `visudo` reports a syntax error, press `e` to re-edit and correct it. To abandon changes in Vim, press `Esc`, type `:q!`, and press `Enter`.

This is a command-matching exercise only: unrestricted root access to `cp` or `mv` can overwrite sensitive files and is not a safe production restriction.

### Testing the Restricted sudo Access

Now let's test if the restricted sudo access works as expected. First, return to the lab workspace and create a test file:

```bash
cd /home/labex/project
echo "This is a test file" > important_file.txt
```

Now, switch to the trusted_advisor user:

```bash
su - trusted_advisor
```

Enter the password when prompted.

Try copying the file to the root directory, which should be allowed:

```bash
sudo cp /home/labex/project/important_file.txt /root/
```

This should succeed without asking for a password.

Now, try to run a command that is not in the allowed list, such as `cat`:

```bash
sudo -n cat /root/important_file.txt
```

The command must fail because `cat` is not permitted. `-n` prevents a password prompt; the denial may say that a password is required or that the command is not allowed. It must not print the file contents.

Exit the restricted user session before checking the copy, because `ls` is also outside its allowed commands:

```bash
exit
```

As `labex`, verify that the file was copied:

```bash
sudo ls /root/
```

You should see `important_file.txt` in the output.

### Removing the Test File

To clean up, remove the test file:

```bash
sudo rm /home/labex/project/important_file.txt /root/important_file.txt
```

*This step is checked by the lab.*

## 4. Understanding sudo Logs and Security Considerations

In this step, you will learn about sudo logging and security best practices. Monitoring sudo usage is important for security and audit purposes.

### sudo Logging

When users execute commands with sudo, these actions are logged. This provides an audit trail that can be useful for security monitoring and troubleshooting.

Ubuntu installations with a system logging service often use `/var/log/auth.log`. This container uses the dedicated log configured in Step 2 instead. As `labex`, examine recent sudo activities:

```bash
sudo tail -n 10 /var/log/sudo.log
```

This command displays the last 10 sudo-related log entries. The output should include timestamps, usernames, and the commands that were executed with sudo.

### Security Best Practices for sudo

Here are some best practices for managing sudo privileges:

- **Principle of Least Privilege**: Users should only have the minimum privileges necessary to perform their tasks.

- **Use Specific Commands**: Instead of granting full sudo access, specify exactly which commands a user can run.

- **Set Password Requirements**: For sensitive operations, ensure that users must enter their password when using sudo.

- **Regular Auditing**: Periodically review sudo logs and the sudoers file to ensure proper configuration.

- **Remove Unnecessary Access**: When users no longer need elevated privileges, promptly remove them from the sudo group.

### Removing sudo Access

In Step 2, you already removed `trusted_advisor` from the `sudo` group. To revoke the remaining command-specific access, remove its rule as well:

```bash
sudo EDITOR=vim visudo
```

Press `Esc`, type `/^trusted_advisor`, and press `Enter` to find the rule. Press `dd` to delete the entire line:

```text
trusted_advisor ALL=(ALL) NOPASSWD: /bin/cp, /bin/mv
```

Keep the `Defaults logfile` line. Type `:wq` and press `Enter` to save and exit. Check the group membership:

```bash
groups trusted_advisor
```

The output should not include `sudo`.

### Testing Revoked sudo Access

Let's verify that the user can no longer execute commands with sudo:

```bash
su - trusted_advisor
```

Enter the password when prompted.

Try to run a command with sudo:

```bash
sudo -n ls /root
```

You should now see `trusted_advisor is not in the sudoers file`. The command must fail.

Exit the trusted_advisor user session:

```bash
exit
```

### Adding Back sudo Access

For the purpose of this lab, let's add the user back to the sudo group:

```bash
sudo usermod -aG sudo trusted_advisor
```

Verify that the user is now in the sudo group again:

```bash
groups trusted_advisor
```

The output should now include "sudo" in the list of groups.

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned essential Linux user management and privilege control techniques. You gained hands-on experience with the following concepts and operations:

1. **Creating Users**: You learned how to create new user accounts using the `adduser` command.

2. **Granting sudo Privileges**: You discovered how to give users administrative capabilities by adding them to the sudo group.

3. **Restricting sudo Access**: You practiced implementing the principle of least privilege by limiting a user's sudo access to specific commands using the sudoers file.

4. **sudo Logging and Monitoring**: You explored how sudo activities are logged and the importance of monitoring these logs for security purposes.

5. **Managing sudo Access**: You learned how to add and remove sudo privileges from users as needed.

These skills are fundamental for Linux system administration and security. By properly managing user privileges, you can maintain a secure system where users have access to the resources they need without compromising system integrity or security.

