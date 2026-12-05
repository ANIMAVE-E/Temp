# Configure SSH Key Authentication

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | CompTIA Linux+ Certification Training Labs |
| Skills | SSH Remote Access, User Accounts, File Viewing, User Identity |
| Lab page | [https://labex.io/labs/comptia-configure-ssh-public-key-authentication-in-linux-590855](https://labex.io/labs/comptia-configure-ssh-public-key-authentication-in-linux-590855) |

> In this lab, you will learn how to configure and use SSH public key authentication to securely connect to a remote Linux server. You will generate an RSA key pair using ssh-keygen, copy the public key to the server with ssh-copy-id, and test the passwordless login to enhance security.

## Steps

1. Introduction
2. Create a Demonstration User and Generate an RSA Key Pair *(checked)* *(locked)*
3. Copy the Public Key to the Server using ssh-copy-id *(checked)* *(locked)*
4. Test the SSH Login with Public Key Authentication *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to configure and use SSH public key authentication to securely connect to a remote Linux server. This method enhances security and convenience by replacing traditional password-based logins with a cryptographic key pair. You will create a private key, which remains secret on your local machine, and a public key, which is placed on the server to authorize your access.

The process involves three main steps. First, you will use the `ssh-keygen` command to generate a new RSA key pair for a demonstration user, adding an extra layer of security with a passphrase. Next, you will securely copy the public key to the remote server's authorized keys file using the `ssh-copy-id` utility. Finally, you will test the configuration by logging into the server via SSH, which will now use your key pair for authentication instead of a password.

## 2. Create a Demonstration User and Generate an RSA Key Pair

*Locked on the site. Needs LabEx Pro.*

## 3. Copy the Public Key to the Server using ssh-copy-id

*Locked on the site. Needs LabEx Pro.*

## 4. Test the SSH Login with Public Key Authentication

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

