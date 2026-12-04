# ufw

*Linux › 27: Firewall*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/ufw

`ufw` is a simple front end to the Linux firewall. It exists because `iptables` syntax is unpleasant enough that people skip firewalls entirely.

---

## 1. Turning It On

![ufw providing simple rules on top of iptables](../images/ufw/1785571018857-55154293.png)

```bash
sudo ufw allow ssh          # do this FIRST
sudo ufw enable
sudo ufw status verbose
```

Allow SSH before enabling. Enabling first on a remote server locks you out immediately and the only fix is console access.

> **The mistake everyone makes once**
> 
> sudo ufw enable on a remote machine with no SSH rule ends the session and every future one. Always allow ssh first and keep a second session open until you have confirmed the new one works.

---

## 2. Rules

```bash
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow from 192.168.1.0/24 to any port 5432
sudo ufw deny 23
sudo ufw delete allow 80/tcp
```

Rules can name a port, a service or a source network. Limiting a database port to one subnet is far better than opening it to everyone.

---

## 3. A Real-Life Analogy

A door policy written in plain words.

Deliveries yes, salespeople no, staff from the side entrance only. The same policy in legal language would be correct and nobody would read it.

---

## 4. Default Deny

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
```

This is the right posture. Nothing gets in unless a rule allows it, and anything can go out.

It also means a service you install later is not reachable until you open its port, which is a feature rather than an inconvenience.

---

## 5. Rate Limiting

```bash
sudo ufw limit ssh
```

This blocks an address that makes six or more connections in thirty seconds. It cuts most automated SSH brute forcing without any extra software.

---

## 6. Checking What Is Active

```bash
sudo ufw status numbered
sudo ufw status verbose
sudo ufw show added
```

`numbered` is what you want before deleting anything, since rules can be removed by number.

---

## 7. It Is Not the Whole Picture

```bash
sudo iptables -L -n | head -30
sudo ss -tulpn
```

Docker in particular writes its own `iptables` rules that bypass `ufw`. A published container port is reachable even when `ufw` says the port is blocked.

Always confirm from outside the machine rather than trusting the rule list.

---

