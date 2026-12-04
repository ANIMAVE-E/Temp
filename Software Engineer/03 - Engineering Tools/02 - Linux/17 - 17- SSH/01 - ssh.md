# ssh

*Linux › 17: SSH*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/ssh

`ssh` gives you a shell on another machine over an encrypted connection. Almost everything you will ever do on a server happens through it.

---

## 1. Connecting

![An encrypted tunnel carrying a remote shell](../images/ssh/1785570108432-764146500.png)

```bash
ssh asha@server.example.com
ssh asha@192.168.1.50
ssh -p 2222 asha@server        # a non standard port
ssh server 'uptime'             # run one command and exit
```

That last form is worth knowing. It connects, runs the command, prints the output and disconnects, which is exactly what a script wants.

---

## 2. The First Connection

```bash
The authenticity of host 'server' can't be established.
ED25519 key fingerprint is SHA256:abc123...
Are you sure you want to continue connecting?
```

SSH has never seen this host and is asking you to confirm its identity. Saying yes records the fingerprint in `~/.ssh/known_hosts`.

If that warning appears again later for a host you have used before, something changed. Usually the server was rebuilt. Occasionally it means you are connecting to a different machine than you think.

---

## 3. A Real-Life Analogy

A private line into a building.

Anyone can see that a cable runs there. Nobody listening on it can make sense of what travels through, and the building checks your identity before letting you in.

---

## 4. Keys Instead of Passwords

![A private key and its matching public key on the server](../images/ssh/1785570108432-153803843.png)

```bash
ssh-keygen -t ed25519
ssh-copy-id asha@server
ssh asha@server        # no password now
```

Keys are both more convenient and considerably safer. Nothing secret crosses the network, and a stolen password is no longer enough to get in.

---

## 5. The Config File

```bash
# ~/.ssh/config
Host prod
    HostName 203.0.113.10
    User deploy
    Port 2222
    IdentityFile ~/.ssh/id_ed25519_prod
```

With that in place, `ssh prod` is the whole command. It also makes `scp` and `rsync` understand the same shorthand.

Anyone managing more than three servers should have this file.

---

## 6. Keeping the Session Alive

```bash
# in ~/.ssh/config
Host *
    ServerAliveInterval 60
    ServerAliveCountMax 3
```

This stops idle connections being dropped by a firewall. Without it, a session left alone for a few minutes freezes and has to be killed.

---

## 7. Port Forwarding

```bash
ssh -L 8080:localhost:80 server        # remote port 80 appears as local 8080
ssh -L 5432:db.internal:5432 jumphost  # reach a database through a bastion
```

This is how you reach a service that only listens on the server's loopback address. Rather than exposing it, you tunnel it through the SSH connection you already trust.

---

