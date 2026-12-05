# The Joker's Trick

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | Quick Start with Linux |
| Skills | User Accounts, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-the-joker-s-trick-270247](https://labex.io/labs/linux-the-joker-s-trick-270247) |

> In this challenge, you will try to manage the user account in the Linux platform, such as creating new user accounts, modifying the user account management, and deleting a user account.

## Steps

1. Introduction
2. Creating User Accounts *(checked)*
3. Managing User Passwords *(checked)*
4. Modifying User Accounts *(checked)*
5. Deleting User Accounts *(checked)*
6. Summary

---

## 1. Introduction

In this challenge, you will apply your knowledge of Linux user account management. You'll create new user accounts, modify existing ones, and delete users. This challenge will test your understanding of the concepts learned in the "User Account Management" lab.

### Achievements

You'll demonstrate your ability to use:

- `useradd` - to create new users
- `passwd` - to change user passwords
- `usermod` - to modify user accounts
- `userdel` - to delete user accounts

## 2. Creating User Accounts

In this step, you'll create several user accounts with different specifications.

### Tasks

Complete the following tasks in order:

1. Create a user named `joker`.
2. Create a user named `batman` with a home directory at `/home/gotham`.

### Requirements

- Use the `useradd` command for all user creations.
- Ensure both users have home directories created during account creation.
- `batman` has a different home directory than the default.

### Example

After completing these tasks, you can verify the user information like this:

```bash
grep -w joker /etc/passwd
grep -w batman /etc/passwd
```

Sample output:

```plaintext
joker:x:5001:5001::/home/joker:/bin/sh
batman:x:5002:5002::/home/gotham:/bin/sh
```

*This step is checked by the lab.*

## 3. Managing User Passwords

In this step, you'll set and change passwords for users.

### Tasks

Complete the following tasks:

1. Set a password for the `joker` user.
2. Set a password for the `batman` user.

### Requirements

- Use the `passwd` command for all password operations.
- For this challenge, use simple passwords like `password123`.

### Example

After setting the passwords, you can check the password status:

```bash
sudo passwd -S joker
sudo passwd -S batman
```

Sample output:

```plaintext
joker P 01/19/2024 0 99999 7 -1
batman P 01/19/2024 0 99999 7 -1
```

In this output, `P` means the account has a usable password.

*This step is checked by the lab.*

## 4. Modifying User Accounts

In this step, you'll modify existing user accounts.

### Tasks

Complete the following tasks:

1. Change the `joker` user's home directory to `/home/arkham`.
2. Change the `batman` user's shell to `/bin/bash`.

### Requirements

- Use the `usermod` command for all modifications.

### Example

After making these changes, you can verify them:

```bash
grep -w joker /etc/passwd
grep -w batman /etc/passwd
```

Sample output:

```plaintext
joker:x:5001:5001::/home/arkham:/bin/sh
batman:x:5002:5002::/home/gotham:/bin/bash
```

*This step is checked by the lab.*

## 5. Deleting User Accounts

In this final step, you'll delete user accounts.

### Tasks

Complete the following tasks:

1. Delete the `joker` user without removing their home directory.
2. Delete the `batman` user and their home directory `/home/gotham`.

### Requirements

- Use the `userdel` command for all deletions.

### Example

After deleting these users, you can verify:

```bash
grep -w joker /etc/passwd
grep -w batman /etc/passwd
ls -ld /home/gotham
```

The two `grep` commands should return no results. For `ls -ld /home/gotham`, a "No such file or directory" message confirms the directory was removed.

*This step is checked by the lab.*

## 6. Summary

Congratulations! You've completed the "Joker's Trick" user account management challenge. You've demonstrated your ability to:

1. Create user accounts with various specifications
2. Set and change user passwords
3. Modify user account properties
4. Delete user accounts with and without removing home directories

These skills are fundamental for Linux system administration. Keep practicing and exploring to become a Linux user management expert!

