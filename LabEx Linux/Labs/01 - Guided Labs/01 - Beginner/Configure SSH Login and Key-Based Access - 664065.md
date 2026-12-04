# Configure SSH Login and Key-Based Access

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | SSH Remote Access, Permission Modification, Service Control, Network Connection Inspection, User Accounts, File Creation, Directory Creation, File Copying, File Ownership, Terminal File Editing |
| Lab page | [https://labex.io/labs/configure-ssh-login-and-key-based-access-664065](https://labex.io/labs/configure-ssh-login-and-key-based-access-664065) |

> Practice SSH key generation, authorized_keys setup, known_hosts verification, and client configuration for a temporary user.

## Steps

1. Introduction
2. Inspect the SSH Service and Target User *(checked)* *(locked)*
3. Generate a Lab SSH Key Pair *(checked)* *(locked)*
4. Install the Public Key for the Target User *(checked)* *(locked)*
5. Test Key-Based Login with known_hosts *(checked)* *(locked)*
6. Create an SSH Client Config Alias *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

SSH is the normal remote administration path for Linux servers. RHCSA-style work expects you to understand both sides of key-based access: the client key pair and the remote user's `authorized_keys` file.

In this lab, you will configure key-based SSH access from the `labex` user to a temporary local user named `rhcsassh` over `localhost`. You will generate a lab-only key pair, install the public key for the temporary user, record the server host key in a dedicated `known_hosts` file, and create an SSH client config alias. You will not edit `/etc/ssh/sshd_config`, restart SSH, or modify the `labex` account's real SSH keys.

## 2. Inspect the SSH Service and Target User

*Locked on the site. Needs LabEx Pro.*

## 3. Generate a Lab SSH Key Pair

*Locked on the site. Needs LabEx Pro.*

## 4. Install the Public Key for the Target User

*Locked on the site. Needs LabEx Pro.*

## 5. Test Key-Based Login with known_hosts

*Locked on the site. Needs LabEx Pro.*

## 6. Create an SSH Client Config Alias

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

