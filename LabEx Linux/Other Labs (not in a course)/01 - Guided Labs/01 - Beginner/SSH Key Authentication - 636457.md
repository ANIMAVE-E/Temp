# SSH Key Authentication

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | SSH Remote Access, File Viewing |
| Lab page | [https://labex.io/labs/ssh-key-authentication-636457](https://labex.io/labs/ssh-key-authentication-636457) |

> In this lab, you will learn how to generate SSH keys and configure passwordless authentication for secure server access.

## Steps

1. Introduction
2. Generate SSH Key Pair (ssh-keygen) *(checked)*
3. View Public Key *(checked)*
4. Install Key on Server (ssh-copy-id) *(checked)*
5. Test Passwordless Login *(checked)*
6. Summary

---

## 1. Introduction

**SSH Keys** are more secure and convenient than passwords.

Think of them as a physical Key and Lock.

- **Private Key (Key)**: Kept secret on your computer.
- **Public Key (Lock)**: Installed on the server.

Once the "Lock" is on the server, your "Key" opens it automatically (Passwordless Login).

In this lab, you will generate keys and set up passwordless authentication.

Key-based authentication is preferred in many professional environments because it is both more secure and more automation-friendly than typing passwords repeatedly.

## 2. Generate SSH Key Pair (ssh-keygen)

Create your "Key" and "Lock" pair.

```bash
ssh-keygen -t rsa -b 2048
```

Wait for prompts and **Press Enter 3 times** (Use defaults).

This creates:

- `~/.ssh/id_rsa`: Private Key (Secret).
- `~/.ssh/id_rsa.pub`: Public Key (To share).

The private key must remain secret because anyone who gets it may be able to authenticate as you. The public key is designed to be distributed.

*This step is checked by the lab.*

## 3. View Public Key

Look at your "Lock" (Public Key).

```bash
cat ~/.ssh/id_rsa.pub
```

It's a long text string starting with `ssh-rsa`.

You copy this text to servers to allow access.

That is one reason SSH keys scale so well: the server stores the public part, while only the client holds the secret part needed to prove identity.

*This step is checked by the lab.*

## 4. Install Key on Server (ssh-copy-id)

Install your "Lock" on the remote server (`labuser@localhost`).

```bash
ssh-copy-id labuser@localhost
```

1. Type `yes` to confirm connection.
2. Type password `labuser` to authorize installation.

It will say: `Number of key(s) added: 1`.

Tools like `ssh-copy-id` are convenient because they install the key in the right place with the expected format, reducing manual mistakes.

*This step is checked by the lab.*

## 5. Test Passwordless Login

Now try connecting again.

```bash
ssh labuser@localhost
```

It should log you in **without asking for a password**!

This does not mean "without authentication." It means authentication now happens through possession of the private key rather than a typed password.

Type `exit` to close.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned how to upgrade from "Secret Codes" (passwords) to "Physical Keys" (SSH Keys).

1. **Forged Keys**: You used `ssh-keygen` to make a Private Key (keep safe) and a Public Key (share).
2. **Inspected Keys**: You saw that a Public Key is just a long string of text.
3. **Installed the Lock**: You used `ssh-copy-id` to put your Public Key on the server.
4. **Logged in**: You verified that you can now enter the server without typing a password.

This "Key-based Authentication" is a critical skill for any Linux user. It is the gold standard for security.

