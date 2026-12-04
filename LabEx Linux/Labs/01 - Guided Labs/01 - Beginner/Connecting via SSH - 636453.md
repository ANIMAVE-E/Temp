# Connecting via SSH

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | SSH Remote Access, User Identity, File Creation, Terminal Sessions |
| Lab page | [https://labex.io/labs/connecting-via-ssh-636453](https://labex.io/labs/connecting-via-ssh-636453) |

> In this lab, you will learn how to securely log in to remote servers using the SSH protocol, a fundamental skill for Linux system administration.

## Steps

1. Introduction
2. Initiate SSH Connection (ssh) *(checked)*
3. Accept Host Fingerprint (Trust) *(checked)*
4. Verify Connection (whoami) *(checked)*
5. Exit Session (exit) *(checked)*
6. Summary

---

## 1. Introduction

**SSH (Secure Shell)** is a magic portal. It securely connects your keyboard and screen to a remote computer.

SSH became one of the defining tools of Linux administration because it lets you manage a remote machine almost as if you were sitting at its terminal, while encrypting the session over the network.

In this lab, you will connect to `localhost` (your own machine) to simulate a remote connection. You will learn how to:

1. **Connect**: Log in to a remote system.
2. **Trust**: Accept host keys.
3. **Verify**: Confirm your location.
4. **Exit**: Close the session securely.

## 2. Initiate SSH Connection (ssh)

Use `ssh` to "call" a remote server.

Syntax: `ssh user@address`.

Connect to `labuser` at `localhost`:

```bash
ssh labuser@localhost
```

You are asking to log in as user `labuser` on machine `localhost`.

That `user@host` pattern is a foundational SSH habit. It combines identity and destination in one compact form.

*This step is checked by the lab.*

## 3. Accept Host Fingerprint (Trust)

SSH asks you to trust the remote server on first connection.

**Fingerprint Prompt:**

```plaintext
The authenticity of host ... can't be established.
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

1. Type `yes` and press **Enter**.
2. Type password `labuser` (It will be hidden).

That host fingerprint prompt is part of SSH's security model. It helps you verify that the remote machine is the one you intended to contact and not an impostor.

If successful, you will see a welcome message.

*This step is checked by the lab.*

## 4. Verify Connection (whoami)

You are now in the remote session. Commands run "over there".

Check who you are:

```bash
whoami
```

Output should be `labuser`.

Verifying identity after login is a good operational habit, especially when managing multiple systems.

Create a file to leave a mark:

```bash
touch proof.txt
ls
```

*This step is checked by the lab.*

## 5. Exit Session (exit)

"Hang up the phone" when done.

```bash
exit
```

You will see: `Connection to localhost closed.`
You are now back in your local shell.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have successfully learned the basics of connecting to a remote server using SSH. You have practiced:

1. **Initiating a connection**: Using `ssh user@host` to start a call.
2. **Trusting a Host**: Accepting the fingerprint with `yes` for the first time.
3. **Authentication**: Typing a password blindly for security.
4. **Verification**: Using `hostname` to confirm where you are.
5. **Disconnecting**: Using `exit` to close the session safely.

These skills are the foundation for managing any Linux server in the world!

