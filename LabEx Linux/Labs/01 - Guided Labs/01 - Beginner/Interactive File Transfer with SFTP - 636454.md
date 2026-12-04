# Interactive File Transfer with SFTP

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Remote File Transfer, Directory Listing, Terminal Sessions, SSH Remote Access, Directory Navigation |
| Lab page | [https://labex.io/labs/interactive-file-transfer-with-sftp-636454](https://labex.io/labs/interactive-file-transfer-with-sftp-636454) |

> In this lab, you will learn how to use SFTP (Secure File Transfer Protocol) to securely transfer files between a local and a remote host using an interactive FTP-like interface.

## Steps

1. Introduction
2. Start SFTP Session *(checked)*
3. List Files (ls vs lls) *(checked)*
4. Change Local Directory (lcd) *(checked)*
5. Upload File (put) *(checked)*
6. Download File (get) *(checked)*
7. Summary

---

## 1. Introduction

**SFTP (Secure File Transfer Protocol)** is like an interactive portal.

Unlike `scp` (throw and close), `sftp` keeps the connection open.

You can browse folders and transfer multiple files.

**Key Commands:**

- `ls` / `cd` for Remote.
- `lls` / `lcd` for Local.
- `put` (Upload) / `get` (Download).

In this lab, you will use `sftp` to browse and transfer files.

SFTP is useful when you want a remote file management session rather than a single copy command. It gives you a navigable interface on top of the secure SSH connection.

## 2. Start SFTP Session

Connect to the server.

```bash
sftp labuser@localhost
```

You will see the `sftp>` prompt.
**Note**: You are now inside the SFTP program. Normal shell commands won't work.

This is the same important terminal pattern you saw with tools like `less`, `top`, and editors: the shell has handed control to another interactive program.

*This step is checked by the lab.*

## 3. List Files (ls vs lls)

- `ls`: List **Remote** files.
- `lls`: List **Local** files (`l` = local).

That local-vs-remote distinction is central in SFTP. Many commands have twins so you can clearly control which machine you are acting on.

Try it:

```bash
ls
lls
```

You should see `remote_file.txt` on the remote side.

*This step is checked by the lab.*

## 4. Change Local Directory (lcd)

Change your local view to `/tmp` (where our upload file is).

```bash
lcd /tmp
```

Now `lls` shows files in `/tmp`. `ls` still shows remote files.

This dual perspective is what makes SFTP feel interactive: you are effectively navigating two filesystems from one session.

*This step is checked by the lab.*

## 5. Upload File (put)

Upload `local_file.txt` (from local `/tmp`) to remote.

```bash
put local_file.txt
```

Verify upload:

```bash
ls
```

You should see `local_file.txt` on the server now.

*This step is checked by the lab.*

## 6. Download File (get)

Download `remote_file.txt` from server to local `/tmp`.

```bash
get remote_file.txt
```

Exit SFTP:

```bash
bye
```

Verify download (in normal shell):

```bash
ls /tmp/remote_file.txt
```

*This step is checked by the lab.*

## 7. Summary

In this lab, you explored the **SFTP** interactive shell.

1. **Connected**: `sftp user@host` to start the session.
2. **Navigation**: `ls`, `cd` for Remote. `lls`, `lcd` for Local.
3. **Transfers**: `put` to Upload, `get` to Download.
4. **Disconnect**: `bye` to finish.

This is very useful when you don't know the exact file path and need to explore the remote server before transferring files.

