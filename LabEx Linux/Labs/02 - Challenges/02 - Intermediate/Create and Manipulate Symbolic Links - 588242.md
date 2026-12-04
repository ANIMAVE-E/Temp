# Create and Manipulate Symbolic Links

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Practice Challenges |
| Skills | Filesystem Links, File Creation, File Removal, File Metadata |
| Lab page | [https://labex.io/labs/rhel-create-and-manipulate-symbolic-links-588242](https://labex.io/labs/rhel-create-and-manipulate-symbolic-links-588242) |

> Practice creating and manipulating symbolic links (soft links) in a Linux system, an essential skill for the RHCSA certification exam. Learn to create, modify, and understand the behavior of symbolic links when target files are removed.

## Steps

1. Introduction
2. Create and Manipulate a Symbolic Link *(checked)*
3. Summary

---

## 1. Introduction

In this challenge, you will explore symbolic links (soft links) in a Linux system. You'll create a symbolic link, modify its content, and observe how it behaves when the target file is removed.

### Environment

LabEx uses Red Hat Universal Base Image 9 (UBI9) to simulate the exam environment. It may not be identical to the actual RHCSA exam environment, but it provides a good representation of the tasks you'll encounter.

There are two users in the environment:

- `labex`: A standard user with sudo privileges, password: `labex`.
- `root`: The system administrator, password: `redhat`.

The challenge features real exam questions, along with explanations, requirements, and automated verification scripts to help you confirm task completion. It effectively simulates the knowledge areas covered in the RHCSA exam.

## 2. Create and Manipulate a Symbolic Link

This step involves creating a symbolic link, editing its content, and observing its behavior when the target file is removed.

### Tasks

1. Create a symbolic link named `soft1` in `/home/labex` pointing to `/tmp/hard2`.
2. Edit the content of `soft1`.
3. List the attributes of `soft1`.
4. Remove the target file `hard2`.
5. List the attributes of `soft1` again.

### Requirements

- Perform all operations as the `labex` user.
- Create the symbolic link `soft1` in `/home/labex` directory.
- The target file `hard2` should be in the `/tmp` directory.
- Use `ln -s` to create the symbolic link.
- Use `echo` to add content to the symbolic link.
- Use `ls -l` to list file attributes.
- Use `rm` to remove the target file.

### Example

After creating the symbolic link and editing its content, you might see output similar to this:

```
$ ls -l /home/labex/soft1
lrwxrwxrwx 1 labex labex 10 Aug 28 10:00 /home/labex/soft1 -> /tmp/hard2
```

*This step is checked by the lab.*

## 3. Summary

In this challenge, you learned how to create and manipulate symbolic links in a Linux system. You created a symbolic link, added content to it, observed its attributes, and experienced how it behaves when the target file is removed. This exercise demonstrates the flexibility of symbolic links and their behavior in different scenarios, which is crucial knowledge for system administration and file management in Linux environments.

