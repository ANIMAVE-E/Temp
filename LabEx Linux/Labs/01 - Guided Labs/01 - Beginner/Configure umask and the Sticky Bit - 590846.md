# Configure umask and the Sticky Bit

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | CompTIA Linux+ Certification Training Labs |
| Skills | Permission Modification, Default Permissions, File Metadata, Special Permissions, Group Membership, Directory Creation, Permission Modes, File Creation |
| Lab page | [https://labex.io/labs/linux-manage-special-permissions-and-umask-in-linux-590846](https://labex.io/labs/linux-manage-special-permissions-and-umask-in-linux-590846) |

> In this lab, you will learn to manage special permissions and the umask setting in Linux to secure a collaborative workspace. You will control default file permissions, use the sticky bit to protect files in a shared directory, and verify the settings to ensure security and proper collaboration.

## Steps

1. Introduction
2. Prepare the Environment and Access the Directory *(checked)* *(locked)*
3. Restrict Default File Permissions with `umask 027` *(checked)* *(locked)*
4. Create a File and Verify the New `umask` Permissions *(checked)* *(locked)*
5. Set the Sticky Bit on a Directory with `chmod 1771` *(checked)* *(locked)*
6. Verify the Sticky Bit Permission with `ls -l` *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to manage special permissions and the `umask` setting in a Linux environment to secure a collaborative workspace. You will explore how to control the default permissions assigned to newly created files and how to use special permission bits, such as the sticky bit, to protect files within a shared directory from being deleted by other users.

You will begin by preparing a simulated shared environment, which involves creating a new user group and a directory, then assigning appropriate ownership and permissions. You will then modify the `umask` value to enforce stricter default permissions and verify its effect by creating a new file. Finally, you will set the sticky bit on the shared directory and confirm its application, ensuring that only file owners can delete their own files within that shared space.

## 2. Prepare the Environment and Access the Directory

*Locked on the site. Needs LabEx Pro.*

## 3. Restrict Default File Permissions with `umask 027`

*Locked on the site. Needs LabEx Pro.*

## 4. Create a File and Verify the New `umask` Permissions

*Locked on the site. Needs LabEx Pro.*

## 5. Set the Sticky Bit on a Directory with `chmod 1771`

*Locked on the site. Needs LabEx Pro.*

## 6. Verify the Sticky Bit Permission with `ls -l`

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

