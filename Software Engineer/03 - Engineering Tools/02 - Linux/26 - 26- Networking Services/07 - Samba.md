# Samba

*Linux › 26: Networking Services*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/samba

Samba lets a Linux machine share files with Windows and macOS. It implements the SMB protocol those systems already speak.

---

## 1. What It Is For

![Samba letting Windows and macOS clients use a Linux server](../images/samba/1785571018857-586733260.png)

NFS is for Unix to Unix. Samba is what you use when the clients are Windows machines, or a mixed office where they might be anything.

---

## 2. Setting Up a Share

```bash
sudo apt install samba
sudo nano /etc/samba/smb.conf
```

```bash
[shared]
   path = /srv/shared
   browseable = yes
   read only = no
   valid users = @smbusers
```

```bash
sudo smbpasswd -a asha        # Samba keeps its own passwords
sudo systemctl restart smbd
```

Samba users and their passwords are separate from Linux accounts. The account must exist on the system and its Samba password is set separately.

---

## 3. A Real-Life Analogy

A translator in a room where people speak two languages.

Neither side changes how they talk. Something in the middle makes the conversation work.

---

## 4. Connecting

```bash
# from Linux
smbclient -L //server -U asha
sudo mount -t cifs //server/shared /mnt/shared -o username=asha

# from Windows
\\\\server\\shared
```

```bash
# in /etc/fstab, with credentials in a protected file
//server/shared /mnt/shared cifs credentials=/root/.smbcred,_netdev 0 0
```

Putting the password in `fstab` makes it world readable. A credentials file owned by root with mode 600 is the correct way.

---

## 5. Testing the Config

```bash
testparm                      # check smb.conf for errors
sudo systemctl status smbd
sudo tail -f /var/log/samba/log.smbd
```

`testparm` catches syntax errors before a restart. It is the Samba equivalent of `nginx -t` and worth running every time.

---

## 6. Do Not Use SMB1

```bash
# in smb.conf
server min protocol = SMB2
client min protocol = SMB2
```

SMB1 is the version the WannaCry ransomware spread through. It is disabled by default in modern Windows and there is no reason to enable it.

Old scanners and printers sometimes only speak SMB1. Putting those on an isolated network is a better answer than turning it back on.

---

## 7. NFS or Samba

|  | NFS | Samba |
|---|---|---|
| Clients | Unix and Linux | Anything including Windows |
| Permissions | Unix uid and gid | Its own user database |
| Performance | Faster between Linux machines | Good enough |
| Setup | Simpler | More configuration |

On an all Linux network, NFS. Anywhere with a Windows machine in it, Samba.

---

