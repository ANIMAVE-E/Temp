# sftp

*Linux › 24: File Transfer*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/sftp-file-transfer

`sftp` is FTP's replacement. Same interactive feel, running entirely inside an SSH connection.

---

## 1. Why It Replaced FTP

It uses one encrypted connection rather than two unencrypted ones. That removes both the eavesdropping problem and the firewall problem in a single change.

```bash
sftp user@server
sftp> get remote.txt
sftp> put local.txt
sftp> bye
```

---

## 2. Nothing Extra to Set Up

Any machine running an SSH server already accepts `sftp`. There is no separate daemon, no separate port and no separate account.

```bash
sftp -P 2222 user@server
sftp prod                 # uses ~/.ssh/config
```

---

## 3. A Real-Life Analogy

A courier who already has building access.

No new pass to arrange and no separate entrance. The security arrangement that already exists covers this too.

---

## 4. Restricted Accounts

![An account limited to file transfer with no shell](../images/sftp-file-transfer/1785571018853-877987939.png)

```bash
# /etc/ssh/sshd_config
Match Group sftponly
    ForceCommand internal-sftp
    ChrootDirectory /var/sftp/%u
    PermitTunnel no
    AllowTcpForwarding no
```

This gives an account file transfer and nothing else, locked into one directory. It is the standard way to let an outside party drop files on your server.

The chroot directory must be owned by root and not writable by the user, or `sshd` refuses the connection with a message that does not explain why.

---

## 5. Scripting It

```bash
sftp -b - user@server << 'EOF'
cd /uploads
put report.csv
bye
EOF
```

Batch mode needs key based authentication, since there is nobody present to type a password.

---

## 6. Resuming

```bash
sftp> reget largefile.iso     # resume a download
sftp> reput largefile.iso     # resume an upload
```

`scp` cannot do this. For a large file over an unreliable connection it is a real advantage.

---

## 7. Which of the Three

| Tool | Best for |
|---|---|
| sftp | Browsing restricted accounts resuming |
| scp | One quick transfer in a single command |
| rsync | Repeated syncing of a directory |

All three run over SSH, so the security is the same. The choice is entirely about the shape of the task.

---

