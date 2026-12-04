# Linux Password Changing

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 21 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | User Accounts, User Identity, Elevated Privileges, Text Pattern Searching, File Viewing, Terminal File Editing, Permission Modification |
| Lab page | [https://labex.io/labs/linux-linux-password-changing-271347](https://labex.io/labs/linux-linux-password-changing-271347) |

> In this lab, you will learn how to change Linux passwords using the passwd command, understand the structure of password files, and enforce password policies. This hands-on experience will provide you with practical skills in Linux system administration and security.

## Steps

1. Introduction
2. Understanding the passwd Command *(checked)*
3. Understanding Password Files in Linux *(checked)*
4. Enforcing Password Policies *(checked)*
5. Summary

---

## 1. Introduction

Password management is a critical aspect of maintaining system security in Linux environments. System administrators need to understand how to create and enforce secure password policies to protect user accounts and sensitive data from unauthorized access.

In this lab, you will learn how to use the `passwd` command to change user passwords and implement basic password policies. These fundamental skills are essential for anyone working with Linux systems, particularly in roles that involve user account management and system security.

## 2. Understanding the passwd Command

In Linux systems, the `passwd` command is used to change user passwords. This command allows users to change their own passwords, while system administrators can change passwords for any account on the system.

### Creating a New User

Let's start by creating a new user that we can use for practicing password management. Open your terminal and make sure you are in the default working directory:

```bash
cd ~/project
```

Now, use the `useradd` command to create a new user named `cyberuser`:

```bash
sudo useradd cyberuser
```

This command creates a new user account but does not set a password for it. When you create a user without specifying a password, the account is usually locked by default.

You can verify that the user has been created by using the `id` command:

```bash
id cyberuser
```

You should see output similar to this:

```
uid=1001(cyberuser) gid=1001(cyberuser) groups=1001(cyberuser)
```

### Setting a Password for the New User

Now that we have created a new user, let's set a password for this account using the `passwd` command:

```bash
sudo passwd cyberuser
```

After running this command, you will be prompted to enter a new password twice for confirmation:

```
New password:
Retype new password:
passwd: password updated successfully
```

Enter a password of your choice when prompted. For security purposes, the password you type will not be displayed on the screen.

The `passwd` command updates the password for the specified user account. When executed with sudo privileges, you can change the password for any user on the system.

### Viewing Password Information

To view information about a user's password, including when it was last changed, you can use the `chage -l` command followed by the username:

```bash
sudo chage -l cyberuser
```

This command displays information about the user's password aging and expiration policies. The output will look similar to this:

```
Last password change                                    : Jul 15, 2023
Password expires                                        : never
Password inactive                                       : never
Account expires                                         : never
Minimum number of days between password change          : 0
Maximum number of days between password change          : 99999
Number of days of warning before password expires       : 7
```

This information is useful for understanding the current password policies applied to a user account.

*This step is checked by the lab.*

## 3. Understanding Password Files in Linux

In Linux, password information is stored in several important system files. Understanding these files helps administrators manage user accounts effectively.

### Exploring Password-Related Files

Navigate to your project directory:

```bash
cd ~/project
```

Let's examine the key files that store password and user account information:

1. First, look at the `/etc/passwd` file which contains basic user account information:

```bash
grep cyberuser /etc/passwd
```

You should see output similar to:

```
cyberuser:x:1001:1001::/home/cyberuser:/bin/sh
```

This line contains several fields separated by colons:

- Username: `cyberuser`
- Password placeholder: `x` (actual password is stored in `/etc/shadow`)
- User ID (UID): `1001`
- Group ID (GID): `1001`
- User information field: (empty in this case)
- Home directory: `/home/cyberuser`
- Default shell: `/bin/sh`

2. Now, let's examine the shadow password file which contains encrypted password information:

```bash
sudo grep cyberuser /etc/shadow
```

The output will show the encrypted password and related information:

```
cyberuser:$6$xxxxxxxxxxxxxxxxxxx:19189:0:99999:7:::
```

The fields in this line include:

- Username
- Encrypted password
- Days since Jan 1, 1970 that the password was last changed
- Days before password may be changed
- Days after which password must be changed
- Days before password expiration to warn the user
- Days after password expires until the account is disabled
- Days since Jan 1, 1970 that the account has been disabled
- A reserved field

This information is crucial for understanding how password security is implemented in Linux systems.

*This step is checked by the lab.*

## 4. Enforcing Password Policies

Linux provides several tools to enforce password policies, which help maintain system security by ensuring users select strong passwords. In this step, you will learn how to implement basic password policies.

### Setting Password Expiration

The `chage` command allows administrators to set password expiration policies. Navigate to your project directory:

```bash
cd ~/project
```

Let's set the maximum password age for our `cyberuser` account to 90 days:

```bash
sudo chage -M 90 cyberuser
```

This command sets the maximum number of days that a password remains valid before the user is required to change it.

You can also set a minimum password age, which prevents users from changing their passwords too frequently:

```bash
sudo chage -m 7 cyberuser
```

This command requires the user to wait at least 7 days before changing their password again.

Verify the changes you made:

```bash
sudo chage -l cyberuser
```

You should see the updated password policy information:

```
Last password change                                    : Jul 15, 2023
Password expires                                        : Oct 13, 2023
Password inactive                                       : never
Account expires                                         : never
Minimum number of days between password change          : 7
Maximum number of days between password change          : 90
Number of days of warning before password expires       : 7
```

### Creating a Password Policy Script

Now, let's create a script that will implement more advanced password policies. Create a new file named `cyberpolicy.sh`:

```bash
nano ~/project/cyberpolicy.sh
```

Add the following content to the file:

```bash
#!/bin/bash

## Enforce password complexity
echo "password requisite pam_pwquality.so retry=3 minlen=8 difok=3" | sudo tee -a /etc/pam.d/common-password

## Set password expiration policy for all new users
echo "PASS_MAX_DAYS   90" | sudo tee -a /etc/login.defs
echo "PASS_MIN_DAYS   7" | sudo tee -a /etc/login.defs
echo "PASS_WARN_AGE   7" | sudo tee -a /etc/login.defs

echo "Password policy has been updated successfully."
```

Save the file by pressing `Ctrl+O`, then `Enter`, and exit nano with `Ctrl+X`.

Make the script executable:

```bash
chmod +x ~/project/cyberpolicy.sh
```

This script sets the following password policies:

- Password complexity: Minimum 8 characters, at least 3 different characters from the previous password, with 3 retries allowed
- Password expiration: 90-day maximum password age
- Password change restriction: 7-day minimum password age
- Password warning: 7 days before password expires

In a production environment, you would execute this script to apply these policies. However, for this lab, we'll just examine the content to understand how password policies can be implemented.

*This step is checked by the lab.*

## 5. Summary

In this lab, you have learned essential skills for password management in Linux systems. You have practiced:

1. Creating a new user account using the `useradd` command
2. Setting and changing passwords with the `passwd` command
3. Viewing password information in system files like `/etc/passwd` and `/etc/shadow`
4. Setting password expiration policies using the `chage` command
5. Creating a script to enforce password complexity and expiration policies

These skills are fundamental for system administrators who need to maintain secure systems by implementing proper password management practices. By understanding how to enforce strong password policies, you can significantly enhance the security of Linux systems and protect them from unauthorized access.

As you continue your learning journey, consider exploring more advanced topics such as PAM (Pluggable Authentication Modules) configuration, implementing multi-factor authentication, and automating user account management in enterprise environments.

