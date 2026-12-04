# Linux User Removing

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | User Accounts, Text Pattern Searching, Group Membership, File Metadata, Elevated Privileges, File Removal |
| Lab page | [https://labex.io/labs/linux-linux-user-removing-271425](https://labex.io/labs/linux-linux-user-removing-271425) |

> In this lab, we will simulate a scenario at a futuristic robot factory where you will take on the role of a robot maintenance technician. Your task is to remove user accounts from the Linux system using the userdel command. The factory is undergoing a security update and part of the process involves removing unnecessary user accounts to reduce the potential attack surface.

## Steps

1. Introduction
2. Understanding Linux User Accounts *(checked)*
3. Exploring User Account Details *(checked)*
4. Removing User Accounts *(checked)*
5. Using the -r Option for Complete User Removal *(checked)*
6. Summary

---

## 1. Introduction

In this lab, you will learn how to manage user accounts in a Linux system by focusing on the removal of users. Managing user accounts is a fundamental skill for Linux system administrators. By learning how to properly remove user accounts, you can maintain a secure system by ensuring that only necessary users have access to the system resources.

We will explore how to verify existing user accounts and then safely remove them using the `userdel` command. This skill is essential for maintaining system security and effectively managing user access in Linux environments.

## 2. Understanding Linux User Accounts

Before removing a user account, it is important to understand how user accounts are managed in Linux and how to verify their existence. In Linux, user account information is stored in the `/etc/passwd` file.

Let's first explore how to view the existing users in a Linux system:

1. Open a terminal by clicking on the terminal icon in your Linux desktop.

2. To view all the users on the system, run the following command:

   ```bash
   cat /etc/passwd
   ```

   This command displays the contents of the `/etc/passwd` file, which contains information about all user accounts on the system. Each line represents a user account, with fields separated by colons.

   The output will look something like this:

   ```
   root:x:0:0:root:/root:/bin/bash
   daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
   bin:x:2:2:bin:/bin:/usr/sbin/nologin
   sys:x:3:3:sys:/dev:/usr/sbin/nologin
   ...
   labex:x:1000:1000::/home/labex:/bin/zsh
   ```

3. Now, let's create a test user account that we will later remove. Run the following command to create a new user named `test`:

   ```bash
   sudo adduser test
   ```

   You will be prompted to enter a password and some other information. You must enter and confirm a password. For the other information (Full Name, Room Number, etc.), since this is a test user, you can press Enter to accept the default values.

4. Now, let's verify that the `test` user has been created by searching for it in the `/etc/passwd` file:

   ```bash
   cat /etc/passwd | grep 'test'
   ```

   The output should show the details of the test user, confirming that it was successfully created.

*This step is checked by the lab.*

## 3. Exploring User Account Details

Now that we have created a test user, let's explore more about user accounts in Linux and understand what information is stored about each user.

1. The `/etc/passwd` file contains seven fields for each user, separated by colons:
   - Username: The user's login name
   - Password: An 'x' indicates the encrypted password is stored in `/etc/shadow`
   - UID: User ID number
   - GID: Primary Group ID number
   - Comment: User information (often the full name)
   - Home Directory: The path to the user's home directory
   - Shell: The path to the user's default shell

2. Let's examine the details of our test user by running:

   ```bash
   grep 'test' /etc/passwd
   ```

   You will see output similar to:

   ```
   test:x:1001:1001:,,,:/home/test:/bin/bash
   ```

3. Each user in Linux typically has a home directory. Let's check if the home directory for the test user exists:

   ```bash
   ls -la /home/
   ```

   You should see a directory named `test` in the output, which is the home directory of our test user.

4. You can also check the groups that the test user belongs to:

   ```bash
   groups test
   ```

   The output will show the groups that the test user is a member of.

Understanding these user account details is important because when removing a user, you need to decide whether to keep or remove the user's files and other resources.

*This step is checked by the lab.*

## 4. Removing User Accounts

Now that we understand user accounts in Linux, let's learn how to safely remove a user account. Linux provides the `userdel` command for this purpose.

1. The basic syntax of the `userdel` command is:

   ```bash
   sudo userdel username
   ```

   This removes the user account but leaves the user's home directory and mail spool intact.

2. Let's remove our test user by executing:

   ```bash
   sudo userdel test
   ```

   This command doesn't produce any output if the operation is successful.

3. Now, let's verify that the user account has been removed by checking if the test user still exists in the `/etc/passwd` file:

   ```bash
   grep 'test' /etc/passwd
   ```

   If the user has been successfully removed, the command will not return any output, indicating that the test user no longer exists in the system.

4. However, the user's home directory still exists. Verify this by running:

   ```bash
   ls -la /home/
   ```

   You will notice that the `test` directory still exists in the `/home` directory. The `userdel` command only removes the user account, not the user's home directory by default.

It's important to note that simply removing a user account doesn't delete the user's files and directories. In the next step, we'll learn how to completely remove a user account along with their home directory and mail spool.

*This step is checked by the lab.*

## 5. Using the -r Option for Complete User Removal

In the previous step, we removed the user account but left the user's home directory intact. In many cases, you may want to completely remove the user, including their home directory and mail spool. The `userdel` command provides the `-r` option for this purpose.

1. First, let's create another test user:

   ```bash
   sudo adduser testuser
   ```

   You will be prompted to enter and confirm a password. For the other information, you can press Enter to accept the default values.

2. Let's create a test file in the user's home directory:

   ```bash
   sudo -u testuser touch /home/testuser/testfile.txt
   ```

   This creates an empty file named `testfile.txt` in the testuser's home directory.

3. Now, let's remove the testuser completely, including their home directory, using the `-r` option:

   ```bash
   sudo userdel -r testuser
   ```

   The `-r` option tells `userdel` to remove the user's home directory and mail spool.

4. Let's verify that the user account has been removed:

   ```bash
   grep 'testuser' /etc/passwd
   ```

   If the user has been successfully removed, the command will not return any output.

5. Now, let's check if the user's home directory has been removed:

   ```bash
   ls -la /home/
   ```

   You should notice that the `testuser` directory is no longer present in the `/home` directory, confirming that the `-r` option successfully removed both the user account and the home directory.

Remember, the `-r` option is powerful and permanently deletes all files and directories owned by the user. Always be careful when using this option, especially on production systems, to avoid accidental data loss.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have learned essential skills for managing user accounts in Linux systems:

1. You explored user account information in Linux, understanding how user details are stored in the `/etc/passwd` file.

2. You created test user accounts using the `adduser` command.

3. You learned how to verify the existence of a user account by checking the `/etc/passwd` file.

4. You removed a user account using the `userdel` command, while leaving the user's home directory intact.

5. You used the `-r` option with `userdel` to completely remove a user account, including their home directory.

These user management skills are crucial for maintaining system security and effectively managing access to resources in Linux environments. By properly managing user accounts, you can ensure that only authorized users have access to your system and its resources.

Remember to always be cautious when removing user accounts, especially when using the `-r` option, as it permanently deletes all files and directories owned by the user.

