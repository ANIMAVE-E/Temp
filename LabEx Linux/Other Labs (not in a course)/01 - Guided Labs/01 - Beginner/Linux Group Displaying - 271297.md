# Linux Group Displaying

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Group Membership, User Identity, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-linux-group-displaying-271297](https://labex.io/labs/linux-linux-group-displaying-271297) |

> In this lab, you will learn how to understand group memberships in Linux and how to create a new group. This hands-on experience will provide you with practical skills for managing user access and permissions within a Linux environment using Docker.

## Steps

1. Introduction
2. Understanding Group Memberships *(checked)*
3. Creating a New Group *(checked)*
4. Summary

---

## 1. Introduction

In Linux operating systems, users are organized into groups to facilitate permissions management and access control. Understanding how groups work is essential for system administration and security. This lab will guide you through the process of viewing group information and creating new groups in Linux.

Throughout this lab, you will learn how to use the `groups` command to display group memberships for users and how to create new groups using the `groupadd` command. These skills are fundamental for managing user access and permissions in Linux environments.

## 2. Understanding Group Memberships

In Linux, every user belongs to one or more groups. These groups help manage permissions and access to files and directories. In this step, you will learn how to view group memberships for yourself and other users.

### Checking Your Current Working Directory

First, let's make sure you are in the correct working directory:

```bash
cd ~/project
```

### Viewing Your Group Memberships

To see which groups your current user account belongs to, you can use the `groups` command without any arguments:

```bash
groups
```

This command will display a list of all groups that your user account is a member of. The output will look similar to this:

```plaintext
labex sudo ssl-cert public
```

In this example, the user `labex` is a member of the groups `labex`, `sudo`, `ssl-cert`, and `public`.

### Viewing Group Memberships for Other Users

To view the groups that another user belongs to, you can specify the username as an argument to the `groups` command:

```bash
groups username
```

For example, to see which groups the `root` user belongs to, you would run:

```bash
groups root
```

This will display an output similar to:

```plaintext
root : root
```

This shows that the `root` user is only a member of the `root` group.

### Why Group Membership Matters

Group membership determines what files and directories a user can access. When you set permissions for a file or directory, you can specify different access levels for the owner, the group, and others.

For instance, if a file has read permissions for a specific group, all users who are members of that group can read the file, even if they are not the owner.

Please make sure you have run both the `groups` and `groups root` commands at least once to proceed to the next step.

*This step is checked by the lab.*

## 3. Creating a New Group

Now that you understand how to view group information, let's learn how to create a new group. Creating groups allows you to organize users and manage permissions more effectively.

### Understanding Group Creation

In Linux, only users with administrative privileges (sudo access) can create new groups. The `groupadd` command is used to create a new group in the system.

### Creating the Group

Let's create a new group called `seaturtles`:

```bash
sudo groupadd seaturtles
```

When you run this command, you won't see any output if it succeeds. This is normal for many Linux commands that complete successfully.

### Verifying the Group Creation

To verify that the group has been created successfully, you can use the `getent` command, which retrieves entries from administrative databases:

```bash
getent group | grep seaturtles
```

If the group was created successfully, you should see an output similar to:

```plaintext
seaturtles:x:1002:
```

In this output:

- `seaturtles` is the name of the group
- `x` indicates that the group password is stored in the shadow file
- `1002` is the Group ID (GID)
- The last field (empty in this case) would list any users who are members of this group

### Group Management Applications

Creating groups is useful for:

- Organizing users with similar roles
- Setting up shared directories with specific access permissions
- Managing system resources and access control
- Simplifying user management in multi-user environments

Now that you've created a new group, you have the foundation for managing group-based permissions in Linux.

*This step is checked by the lab.*

## 4. Summary

In this lab, you learned essential skills for managing user groups in Linux. You now understand how to:

1. View the groups that your current user account belongs to using the `groups` command
2. Check group memberships for other users by specifying a username with the `groups` command
3. Create a new group using the `sudo groupadd` command
4. Verify the existence of a group using the `getent group` command

These skills are fundamental for Linux system administration, particularly for managing permissions and access control. Groups allow you to organize users with similar roles or requirements and simplify the process of setting permissions for files and directories.

As you continue your Linux journey, you might explore additional group management commands such as `usermod` to add users to groups, `groupmod` to modify group properties, and `groupdel` to remove groups. Understanding the relationship between users, groups, and file permissions is crucial for maintaining a secure and well-organized Linux environment.

