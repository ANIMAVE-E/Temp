# FTP

*Linux › 26: Networking Services*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/ftp-networking-services

An earlier topic covered the `ftp` client. This one is about running an FTP server, and why you probably should not.

---

## 1. What a Server Involves

```bash
sudo apt install vsftpd
sudo systemctl enable --now vsftpd
sudo nano /etc/vsftpd.conf
```

`vsftpd` is the usual choice on Linux. It is well written and the protocol it speaks is the problem, not the software.

---

## 2. The Two Connection Problem

FTP uses one connection for commands and a second for data. That second connection is why FTP and firewalls fight.

In active mode the server connects back to the client. Almost every client firewall blocks that. In passive mode the client opens both, which needs a range of ports open on the server.

```bash
# in vsftpd.conf
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40100
```

```bash
sudo ufw allow 40000:40100/tcp
```

---

## 3. A Real-Life Analogy

A phone call where the parcel arrives through a separate door you have to unlock in advance.

It works when both sides cooperate. Every layer in between has to be told about the second door, and most of them refuse.

---

## 4. Use FTPS or SFTP

![FTPS adding TLS to FTP against SFTP running inside SSH](../images/ftp-networking-services/1785571500383-960950740.png)

```bash
# FTPS, adds TLS to FTP
ssl_enable=YES
rsa_cert_file=/etc/ssl/certs/vsftpd.pem
force_local_data_ssl=YES
```

FTPS encrypts an FTP connection and keeps the two connection design. SFTP runs inside SSH and has neither problem.

If you already run SSH, SFTP costs nothing to enable and is strictly better.

---

## 5. Anonymous FTP

```bash
# in vsftpd.conf
anonymous_enable=YES
local_enable=NO
write_enable=NO
```

For a public mirror this is defensible. Nothing is secret and there are no credentials to steal.

Allowing anonymous writes is not. It becomes a free file host for whoever finds it, and they always find it.

---

## 6. Locking Users to Their Directory

```bash
chroot_local_user=YES
allow_writeable_chroot=YES
```

Without this, an FTP user can browse the whole file system. Reading `/etc/passwd` is exactly the first thing anyone would do.

---

## 7. When You Are Handed One

```bash
sudo ss -tulpn | grep :21
sudo grep -E 'anonymous|chroot|ssl' /etc/vsftpd.conf
sudo tail -50 /var/log/vsftpd.log
```

Check whether it is exposed to the internet, whether anonymous access is on and whether TLS is enabled. Those three answers tell you how urgent the replacement is.

---

