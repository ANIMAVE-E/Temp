# SSH Basics

*Linux › Networking Basics on Linux*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-ssh-basics

Gaurav had joined a logistics startup in Pune as its second DevOps engineer. The company ran 35 EC2 servers in the Mumbai region, and every engineer reached them the same way: one shared key file called `prod.pem`, kept in a Google Drive folder that 22 people could open. An intern who had left three months earlier still had a copy on a personal laptop. Nobody could say who had logged in to which server, because every login was simply `ubuntu`.

Then a large retail client sent a security questionnaire before signing a contract worth 18 lakh rupees a year. Question 14 asked how server access was revoked when someone left. While Gaurav was writing an honest answer, a quick look at a staging box showed something worse. Someone had turned on password login there for a quick test, and `/var/log/auth.log` held 14,382 failed password attempts from the internet in a single night. The CTO gave Gaurav two days to fix server access properly. That meant actually understanding SSH, not just copying the `ssh -i` line from the team wiki.

![Map of this topic. A black header node, SSH Basics, points to six parts. What SSH is, an encrypted remote shell. Key based login, ed25519 and authorized_keys. The handshake, keys, host check and login. Config and jump hosts, one short name per server. Locking down sshd, no passwords and no root. Interview questions, what they really ask.](../images/linux-ssh-basics/1796021869599-784347265.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SSH Actually Is

> 💡 **In one line**
> 
> SSH (Secure Shell) is a protocol that gives you an encrypted, authenticated connection to a remote machine, so you can run a shell, execute commands, copy files and forward ports as if you were sitting at that machine.

SSH replaced `telnet` and `rsh`, which sent passwords as plain text. Almost every Linux server today runs **OpenSSH**, which comes in two halves.

- **The client:** the `ssh` command on your laptop, plus helpers like `scp`, `sftp`, `ssh-keygen` and `ssh-copy-id`.
- **The server:** the `sshd` daemon on the remote machine. It listens on TCP port 22 by default and reads its settings from `/etc/ssh/sshd_config`.

On Ubuntu the server package is `openssh-server` and its systemd unit is called `ssh`. On Red Hat Enterprise Linux, Rocky and Amazon Linux the unit is called `sshd`. Same software, different unit name, and it trips people up during incidents.

---

## 2. What Happens When You Connect

Typing `ssh gaurav@10.0.3.21` sets off a short conversation before you ever see a prompt. Knowing the order of these steps is what lets you read error messages correctly.

![SSH connection flow in two rows. First row: the ssh client runs ssh gaurav@host, then a TCP connection to port 22, then key exchange to agree a session key, highlighted in yellow. Second row: host key check against known_hosts, highlighted in yellow, then user login with a key or password, then the session for shell, commands and tunnels, shown in black.](../images/linux-ssh-basics/1796021870277-201537445.png)

*Encryption is set up first, then the client checks the server, and only then does the server check you.*

1. **TCP connect:** the client opens a connection to port 22. If this fails you see *Connection timed out* (a firewall or security group) or *Connection refused* (nothing listening).
2. **Key exchange:** both sides agree on algorithms and derive a shared session key. From here on, everything is encrypted.
3. **Host key check:** the server proves its identity with its host key. Your client compares it with `~/.ssh/known_hosts`.
4. **User authentication:** you prove who you are, usually with a key pair. A failure here shows *Permission denied (publickey)*.
5. **Session:** you get a shell, or a single command runs, or a tunnel opens.

---

## 3. Your First Connection and Host Keys

The basic forms of the command cover most daily work.

```bash
ssh ubuntu@13.234.56.78
ssh -p 2222 gaurav@13.234.56.78
ssh -i ~/.ssh/id_ed25519 gaurav@13.234.56.78
ssh -v gaurav@13.234.56.78
```

*`-p` picks a port, `-i` picks a private key file, and `-v` prints debug lines that show exactly where a login fails.*

The very first time you connect to a server, the client has never seen its host key and asks you to confirm it. This is what a recent OpenSSH client prints; your fingerprint will differ.

```plaintext
The authenticity of host '13.234.56.78 (13.234.56.78)' can't be established.
ED25519 key fingerprint is SHA256:Xq3v9h2Lk0bWm4R1tYpE7sNcVu8aZf6dJg5HiOw2yQk.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added '13.234.56.78' (ED25519) to the list of known hosts.
```

Typing yes saves the key in `~/.ssh/known_hosts`. Next time, if the server presents a different key, SSH refuses loudly with *REMOTE HOST IDENTIFICATION HAS CHANGED*. That can mean a man in the middle, but in the cloud it usually means the instance was rebuilt behind the same IP. Once you have confirmed that, remove only the old entry.

```bash
ssh-keygen -R 13.234.56.78
```

*Deletes the saved host key for that address so the next connection can record the new one.*

---

## 4. Key Based Login

A key pair has two parts. The **private key** stays on your laptop and never leaves it. The **public key** is safe to share and goes onto every server you need to reach. Create one per person, per laptop.

```bash
ssh-keygen -t ed25519 -C "gaurav@laptop"
```

*`-t ed25519` picks the modern key type and `-C` adds a comment so the key is easy to identify on servers. Set a passphrase when asked.*

Here is the output on a laptop. The randomart picture is just a visual form of the fingerprint.

```plaintext
Generating public/private ed25519 key pair.
Your identification has been saved in /home/gaurav/.ssh/id_ed25519
Your public key has been saved in /home/gaurav/.ssh/id_ed25519.pub
The key fingerprint is:
SHA256:fAGSku0LTEzUN8TZ8s9i0Yiz46VbrLO3FWUglMVbThc gaurav@laptop
The key's randomart image is:
+--[ED25519 256]--+
|   +o+.+o+o+o  E.|
|    = +.*.o...o .|
|   o o . =.o =o. |
|    o ..o +.oo.  |
|     . .So.+.    |
|      . oo+ o.   |
|       . =o..    |
|        +o..     |
|        +=..     |
+----[SHA256]-----+
```

Next, put the public key on the server. `ssh-copy-id` appends it to `~/.ssh/authorized_keys` for that user and fixes the permissions. It needs one working login first, either a password or an existing key passed with `-o IdentityFile=`.

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub gaurav@10.0.3.21
```

```plaintext
...
Number of key(s) added: 1

Now try logging into the machine, with:   "ssh 'gaurav@10.0.3.21'"
and check to make sure that only the key(s) you wanted were added.
```

Here is what happens on the next login. The private key never travels; the client only proves it holds it.

![Public key login in two rows. First row: the private key stays on the laptop, highlighted in yellow. The client signs session data. The server reads authorized_keys. Second row: signature check with the public key, highlighted in yellow, then login granted with no secret sent, shown in black.](../images/linux-ssh-basics/1796021870865-591483762.png)

*The server keeps only public keys, so a stolen server copy is useless for logging in elsewhere.*

sshd is strict about permissions. If the home folder, `~/.ssh` or `authorized_keys` is writable by other users, the key is silently ignored.

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

*Run on the server as the login user. On your laptop the private key file also needs 600, or the client refuses to use it.*

| Key type | Command | When to use it |
|---|---|---|
| Ed25519 | ssh-keygen -t ed25519 | Default choice for new keys; short, fast, strong |
| RSA | ssh-keygen -t rsa -b 4096 | Only for old systems that do not accept Ed25519 |
| ECDSA | ssh-keygen -t ecdsa -b 521 | Rarely needed; some hardware tokens use it |
| DSA | none | Deprecated and refused by current OpenSSH; replace any you find |

---

## 5. The SSH Config File and Jump Hosts

Gaurav's team typed long commands with IP addresses and key paths every day. The client reads `~/.ssh/config`, where you give each server a short name. Private servers with no public IP are reached through a **bastion** (jump host) using `ProxyJump`.

```plaintext
Host bastion
    HostName 13.234.56.78
    User gaurav
    IdentityFile ~/.ssh/id_ed25519

Host prod-api-1
    HostName 10.0.3.21

Host prod-api-2
    HostName 10.0.3.22

Host prod-*
    User gaurav
    IdentityFile ~/.ssh/id_ed25519
    ProxyJump bastion

Host *
    ServerAliveInterval 60
    IdentitiesOnly yes
```

*~/.ssh/config. For each setting, the first value that matches wins, so specific hosts go at the top and `Host *` goes last.*

Now `ssh prod-api-1` connects to the bastion, then hops to 10.0.3.21 inside the VPC. Your private key stays on your laptop the whole time, unlike the older habit of copying keys onto the bastion. To check what the client will actually use without connecting, ask it to print the merged settings.

```bash
ssh -G prod-api-1 | grep -E '^(hostname|user|proxyjump) '
```

```plaintext
user gaurav
hostname 10.0.3.21
proxyjump bastion
```

---

## 6. Remote Commands, File Copies and Tunnels

SSH is not only for interactive shells. Much of DevOps automation is SSH under the hood.

```bash
ssh prod-api-1 'df -h / && systemctl is-active nginx'
scp ./release.tar.gz prod-api-1:/tmp/
rsync -avz -e ssh ./build/ prod-api-1:/var/www/app/
ssh -N -L 5433:orders-db.internal:5432 bastion
```

*Run a command and exit, copy one file, sync a folder, and open a tunnel to a private database.*

- **Remote command:** runs the quoted command on the server and returns its exit code, which makes it perfect inside scripts.
- **scp and rsync:** both use SSH for transport. rsync only sends what changed, so it is the better choice for big folders.
- **Local forward with -L:** listens on port 5433 on your laptop and carries that traffic through the bastion to port 5432 on the database. `-N` means no remote command, just the tunnel. Then `psql -h localhost -p 5433` reaches the private database.

---

## 7. Locking Down the Server

The 14,382 failed attempts on the staging box were bots trying common passwords. The fix is to switch password login off completely. On Ubuntu 24.04, `/etc/ssh/sshd_config` includes every file in `/etc/ssh/sshd_config.d/` near the top, so a small drop in file is the cleanest place for changes.

```plaintext
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
PubkeyAuthentication yes
MaxAuthTries 3
LoginGraceTime 30
```

*/etc/ssh/sshd_config.d/10-hardening.conf*

Never reload sshd without testing first, and keep your current session open while you try a new one from a second terminal.

```bash
sudo sshd -t
sudo sshd -T | grep -E '^(passwordauthentication|permitrootlogin|maxauthtries) ' | sort
sudo systemctl reload ssh
```

*`sshd -t` checks syntax and prints nothing when the file is fine. `sshd -T` prints the settings sshd will really use. On RHEL family systems the unit is `sshd`.*

```plaintext
maxauthtries 3
passwordauthentication no
permitrootlogin no
```

> **Note**
> 
> sshd also uses the first value it reads for each setting. If an earlier file in sshd_config.d says PasswordAuthentication yes, your later line is ignored. That is why sshd -T, which shows the effective value, matters more than reading one file.

To see who is knocking, look at the auth log. On Ubuntu with rsyslog it is `/var/log/auth.log`; on systems without it, use `journalctl -u ssh`.

```bash
sudo grep -c 'Failed password' /var/log/auth.log
```

```plaintext
14382
```

---

## 8. Gaurav's Fix, Done Properly

Over the two days Gaurav replaced the shared key with personal access, in this order.

1. Every engineer ran `ssh-keygen -t ed25519` with a passphrase and sent only the `.pub` file.
2. Each person got a named Linux user on the servers, created by an Ansible playbook that also wrote their public key to `authorized_keys`.
3. Only the bastion kept port 22 open to the office and VPN ranges; private servers accepted SSH only from the bastion's security group.
4. A shared `~/.ssh/config` template with `ProxyJump` went into the team repo.
5. The hardening drop in file went to all 35 servers, tested with `sshd -t` before each reload.
6. Finally `prod.pem` was removed from every `authorized_keys` file and the AWS key pair was deleted.

Revoking access is now one playbook run that removes one user. The failed password count on staging dropped to zero, because the server no longer offers passwords at all.

> 💡 **What changed**
> 
> The servers and the cloud account stayed the same. What changed was identity: every login now maps to one person and one key, so access can be granted, audited and taken away per person instead of all or nothing.

| Access method | How it works | Good fit |
|---|---|---|
| Passwords | User types a secret that crosses into sshd | Lab VMs only, never internet facing |
| Personal SSH keys | Public key in authorized_keys per user | Small and mid sized teams |
| SSH certificates | A team CA signs short lived user keys | Larger fleets that want expiry built in |
| EC2 Instance Connect | AWS pushes a temporary key valid for 60 seconds | Ad hoc access controlled by IAM |
| AWS Systems Manager Session Manager | Agent opens a shell over HTTPS, no port 22 | Private fleets with no inbound SSH |

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: keys with a passphrase are far safer than any password, because nothing guessable is offered to bots.
- Reality: moving SSH to port 2222 only cuts log noise; real protection comes from disabling passwords.
- Reality: a public key is meant to be shared; only the private key must stay secret.
- Reality: ProxyJump reaches private servers without ever copying a private key to the bastion.

**❌ Cons**

- Myth: a long password is just as good as a key.
- Myth: changing the port makes SSH secure.
- Myth: you must hide your public key like a password.
- Myth: to reach private servers you must copy your key onto the bastion.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One shared key for the whole team | No audit trail and no way to revoke one person | One key and one user per engineer |
| Reloading sshd untested | A typo locks everyone out of the server | Run sshd -t and keep a second session open |
| Deleting the whole known_hosts file | Every host is trusted again blindly | Remove one entry with ssh-keygen -R |
| Loose permissions on ~/.ssh | sshd ignores the key and asks for a password | chmod 700 on the folder, 600 on the files |
| Agent forwarding to shared bastions | Anyone with root there can use your agent | Use ProxyJump instead of ssh -A |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does SSH key authentication work? | Private key stays local, server holds the public key, client signs session data, server verifies |
| What is known_hosts for? | Verifies the server's host key so you are not talking to an impostor |
| You get Permission denied (publickey). What do you check? | ssh -v, the right user, the right key, authorized_keys content and permissions, auth log |
| How do you reach servers in a private subnet? | Bastion with ProxyJump, or Session Manager with no inbound port |
| How do you harden sshd? | No passwords, no root login, test with sshd -t, check with sshd -T, limit port 22 by firewall |

#### A weak answer and a strong one

> SSH is used to log in to Linux servers. You use a pem file and the IP address to connect.

> SSH gives an encrypted channel, then checks the server's host key against known_hosts, then authenticates the user, usually with a key pair where the private key never leaves the laptop. At my last job we moved from one shared pem to personal Ed25519 keys, named users created by Ansible, ProxyJump through a bastion and PasswordAuthentication off, so revoking someone became one playbook run.

The strong answer walks through the handshake in order and ends with a real change that solved a real access problem.

---

## 11. Try This Today

You need any Linux VM: WSL on Windows, Multipass on a Mac, or a free tier Ubuntu instance on AWS.

- **Make a key:** run `ssh-keygen -t ed25519 -C "you@laptop"` and look at the two files it creates.
- **Install it:** copy the public key to the VM with `ssh-copy-id` and log in without a password.
- **Debug on purpose:** `chmod 777 ~/.ssh` on the VM, try again with `ssh -v`, read why the key is refused, then fix it back to 700.
- **Harden:** add the drop in file from section 7, run `sudo sshd -t` and `sudo sshd -T`, reload, and confirm password login now fails.
- **Name it:** add the VM to `~/.ssh/config` so `ssh lab` just works.

---

## 12. Key Takeaways

- SSH sets up encryption first, then checks the server's host key, then checks you.
- The private key never leaves your laptop; servers only store public keys in authorized_keys.
- Use Ed25519 keys with a passphrase, one per person, and named users so access can be revoked per person.
- ~/.ssh/config with ProxyJump turns long commands into `ssh prod-api-1` and keeps keys off the bastion.
- Disable password and root login in a drop in file, test with sshd -t and confirm with sshd -T before reloading.
- Next up is **crontab**, which shows how to make a Linux server run your scripts on a schedule without anyone logging in.
