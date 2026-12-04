# File Ownership and Group Ownership

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Ownership, Elevated Privileges, File Creation, Directory Navigation, File Metadata, Group Membership |
| Lab page | [https://labex.io/labs/file-ownership-and-group-ownership-636078](https://labex.io/labs/file-ownership-and-group-ownership-636078) |

> In this lab, you will learn how to manage file ownership and group ownership in Linux. You will create a file, inspect its permissions, and practice changing its owner and group using chown and chgrp.

## Steps

1. Introduction
2. Create Test File *(checked)*
3. Check Ownership (ls -l) *(checked)*
4. Change Owner (chown) *(checked)*
5. Change Group (chgrp) *(checked)*
6. Summary

---

## 1. Introduction

In Linux, every file belongs to someone. This is two-layered:

1. **User Owner**: The specific person (e.g., Creator).
2. **Group Owner**: A team sharing access (e.g., Marketing Team).

In this lab, you will check ownership and transfer it to others.

This ownership model is one of the main building blocks of Linux security. Before the system can decide whether someone may read, modify, or execute a file, it first needs to know whose file it is and which group it belongs to.

## 2. Create Test File

Create a file `test_owner.txt`. Linux automatically assigns you as the owner.

```bash
cd ~/project
touch test_owner.txt
```

Verify it exists:

```bash
ls
```

*This step is checked by the lab.*

## 3. Check Ownership (ls -l)

Use `ls -l` (long listing) to see the ownership "ID tag".

```bash
ls -l test_owner.txt
```

Output:

```plaintext
-rw-rw-r-- 1 labex labex 0 Nov 20 10:00 test_owner.txt
```

Look at the third and fourth columns:

1. First `labex`: **User Owner** (You).
2. Second `labex`: **Group Owner**.

You made it, so you own it.

That default behavior is typical: newly created files usually belong to the user who created them and to that user's current primary group.

*This step is checked by the lab.*

## 4. Change Owner (chown)

Let's transfer ownership to `root` (the system administrator) using `chown`.

This requires `sudo`.

```bash
sudo chown root test_owner.txt
```

Check the label:

```bash
ls -l test_owner.txt
```

Output:

```plaintext
-rw-rw-r-- 1 root labex ...
```

The first name changed to **`root`**. The group is still `labex`.

This is a good example of Linux separating user ownership from group ownership. They often change together, but they do not have to.

*This step is checked by the lab.*

## 5. Change Group (chgrp)

Now change the group owner using `chgrp`.

Let's give the group ownership to `root` too.

```bash
sudo chgrp root test_owner.txt
```

Verify:

```bash
ls -l test_owner.txt
```

Output:

```plaintext
-rw-rw-r-- 1 root root ...
```

The file now belongs entirely to `root`. You have given it away completely!

In practice, ownership changes are common in administration tasks, especially when preparing shared directories, assigning service files to system accounts, or correcting access problems.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned how to manage property rights in Linux. You learned:

- **Everything has an owner**: Every file has a User Owner and a Group Owner.
- **ls -l**: The command to see these ownership labels.
- **chown**: The command to change the **User** owner.
- **chgrp**: The command to change the **Group** owner.

Just like in real life, you can only give away what belongs to you, but sometimes you need special permission (`sudo`) to transfer important items!

