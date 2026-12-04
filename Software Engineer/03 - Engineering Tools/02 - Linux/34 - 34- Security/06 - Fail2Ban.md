# Fail2Ban

*Linux › 34: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/fail2ban

`fail2ban` reads your logs, notices repeated failures and blocks the source. It is the simplest large improvement you can make to an internet facing server.

---

## 1. What It Does

![fail2ban reading logs and adding temporary firewall blocks](../images/fail2ban/1785571019828-703450286.png)

```bash
sudo apt install fail2ban
sudo systemctl enable --now fail2ban
sudo fail2ban-client status
```

It watches log files for patterns, counts failures per address and adds a firewall rule when the count crosses a threshold. The block expires on its own.

---

## 2. Configuring It

```bash
sudo nano /etc/fail2ban/jail.local
```

```bash
[DEFAULT]
bantime  = 1h
findtime = 10m
maxretry = 5

[sshd]
enabled = true
```

Edit `jail.local` and never `jail.conf`. The latter is replaced by package updates and your changes go with it.

Those settings mean five failures within ten minutes results in a one hour block.

---

## 3. A Real-Life Analogy

A doorman who remembers faces.

Someone who tries five wrong codes is asked to leave and not admitted for an hour. Nobody has to watch the door continuously.

---

## 4. Checking It Works

```bash
sudo fail2ban-client status sshd
Status for the jail: sshd
|- Currently failed: 2
|- Total failed:     4821
`- Currently banned: 7
```

A large total on an internet facing server is normal. What matters is that the currently banned list is not empty, which proves it is acting.

---

## 5. Unbanning Yourself

```bash
sudo fail2ban-client set sshd unbanip 203.0.113.5
sudo fail2ban-client status sshd | grep Banned
```

It will eventually ban you. Mistyping a password a few times from a new location is enough.

```bash
# in jail.local
ignoreip = 127.0.0.1/8 192.168.1.0/24 203.0.113.5
```

Adding your office address to `ignoreip` avoids the problem, at the cost of trusting that network.

---

## 6. Beyond SSH

```bash
[nginx-http-auth]
enabled = true

[postfix]
enabled = true

sudo fail2ban-client status     # every active jail
```

It ships with patterns for web servers, mail servers, FTP and more. Anything that logs authentication failures in a recognisable format can be protected.

---

## 7. It Is Not the Whole Answer

`fail2ban` reduces noise and stops slow brute forcing. It does not stop a distributed attack from thousands of addresses, and it does nothing about a leaked key.

Use it alongside key based SSH, a default deny firewall and least privilege accounts. Each layer covers what the others miss, which is the entire idea behind defence in depth.

---

