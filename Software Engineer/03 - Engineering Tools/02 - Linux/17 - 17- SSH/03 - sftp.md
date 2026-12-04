# sftp

*Linux › 17: SSH*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/sftp

`sftp` is an interactive file transfer session over SSH. Where `scp` is one command, `sftp` gives you a prompt to browse and transfer from.

---

## 1. Starting a Session

![An interactive sftp session with get and put](../images/sftp/1785570108433-953573983.png)

```bash
sftp asha@server
sftp> ls
sftp> cd /var/log
sftp> get app.log
sftp> put local.txt
sftp> bye
```

You can look around before deciding what to transfer, which `scp` does not allow.

---

## 2. Local and Remote Commands

| Remote | Local | Does |
|---|---|---|
| ls | lls | List files |
| cd | lcd | Change directory |
| pwd | lpwd | Show current directory |

The `l` prefix means the command applies to your own machine. `lcd` before a `get` decides where the file lands.

---

## 3. A Real-Life Analogy

Visiting the archive room against sending a request slip.

The slip needs you to know exactly what you want. Visiting lets you look through the shelves and decide there.

---

## 4. Transferring Directories

```bash
sftp> get -r remote_folder
sftp> put -r local_folder
sftp> mget *.log
```

`-r` is recursive and `mget` takes a wildcard. Both are more convenient than running `scp` once per file.

---

## 5. Scripting It

```bash
sftp asha@server << 'EOF'
cd /var/log
get app.log
bye
EOF

sftp -b commands.txt asha@server
```

`-b` reads commands from a file. This is how you use `sftp` in an unattended job, and it needs key based authentication since there is nobody to type a password.

---

## 6. It Is a Restricted Shell Too

![An account limited to file transfer with no shell](../images/sftp/1785571018853-877987939.png)

```bash
# in /etc/ssh/sshd_config
Match User uploader
    ForceCommand internal-sftp
    ChrootDirectory /var/uploads
```

This gives an account file transfer access and no shell at all, locked to one directory. It is the standard way to let a partner drop files onto a server without giving them the machine.

---

## 7. Which of the Three

| Tool | Best for |
|---|---|
| scp | One file or folder in a single command |
| sftp | Browsing or a restricted transfer only account |
| rsync | Repeated syncing of a directory |

---

