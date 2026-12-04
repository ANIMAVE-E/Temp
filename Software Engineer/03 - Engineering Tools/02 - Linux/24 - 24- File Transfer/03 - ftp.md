# ftp

*Linux › 24: File Transfer*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/ftp

`ftp` is the original file transfer protocol. It still exists, it still works, and you should not use it for anything that matters.

---

## 1. Using It

```bash
ftp ftp.example.com
Name: anonymous
Password: 
ftp> ls
ftp> get file.txt
ftp> put local.txt
ftp> bye
```

The commands are almost identical to `sftp`, which is not a coincidence. `sftp` was designed to be a drop in replacement.

---

## 2. Everything Is in Clear Text

![FTP sending credentials in clear against SFTP encrypting everything](../images/ftp/1785570537669-904993790.png)

The username, the password and the file contents all travel unencrypted. Anyone on the network path can read them.

This was acceptable in 1985 on a trusted campus network. It is not acceptable on the internet, and it is the reason FTP has been steadily removed from browsers and tools.

---

## 3. A Real-Life Analogy

Shouting your password across a room.

It works. Everyone present now knows it, and you have no way of knowing who was listening.

---

## 4. What to Use Instead

| Instead of | Use | Why |
|---|---|---|
| ftp | sftp | Same commands encrypted over SSH |
| ftp | scp | Single command transfers |
| ftp | rsync over ssh | Efficient repeated syncing |
| ftp | https | For public downloads |

```bash
sftp user@server      # instead of ftp user@server
```

---

## 5. Passive and Active Mode

FTP uses a second connection for the data, and there are two ways to open it.

In active mode the server connects back to the client, which almost every firewall blocks. In passive mode the client opens both connections, which usually works.

```bash
ftp> passive       # toggle passive mode
```

A session that connects and then hangs on `ls` is almost always this. It is a genuine design problem with the protocol rather than a configuration mistake.

---

## 6. Where You Still Meet It

- Anonymous mirrors for public software, where there is nothing to protect.
- Old embedded devices and industrial equipment.
- Legacy corporate systems nobody has replaced yet.

For anonymous public downloads it is harmless. For anything with a password it is not.

---

## 7. If You Must

```bash
ftps user@server         # FTP over TLS, if the server supports it
lftp -u user sftp://server    # lftp speaks several protocols
```

`ftps` adds TLS to FTP and is a genuine improvement. It is still more awkward than `sftp`, which needs nothing beyond an SSH server you probably already run.

---

