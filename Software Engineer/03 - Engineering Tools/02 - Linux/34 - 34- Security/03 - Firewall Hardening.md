# Firewall Hardening

*Linux › 34: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/firewall-hardening

A firewall decides what can reach your machine at all. Getting the default right matters more than any individual rule.

---

## 1. Default Deny

![Allowing only what is needed against blocking things as you find them](../images/firewall-hardening/1785571019827-202311829.png)

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw enable
```

Deny everything, then allow what you actually need. The opposite approach means a service you install next month is exposed the moment it starts.

---

## 2. Only Open What Is Used

```bash
sudo ss -tulpn                 # what is listening
sudo ufw status numbered       # what is allowed
```

Compare those two lists. A port that is open in the firewall and has nothing listening is a rule to delete. A service listening on a port that is blocked is one to investigate.

---

## 3. A Real-Life Analogy

A building where every door is locked and specific ones are unlocked for a reason.

The alternative is unlocking everything and locking doors as you notice problems. You will always be one door behind.

---

## 4. Restrict by Source

```bash
sudo ufw allow from 192.168.1.0/24 to any port 5432
sudo ufw allow from 10.0.0.5 to any port 22
```

A database should be reachable from the application servers and from nowhere else. Opening the port to the world when three addresses need it is a large unnecessary risk.

---

## 5. Bind Services Locally

```bash
# postgresql.conf
listen_addresses = 'localhost'

# redis.conf
bind 127.0.0.1
```

A firewall is a second line. A service listening only on loopback cannot be reached from the network at all, whatever the firewall says.

Defence in depth means both. A firewall rule can be removed by mistake and a service bound to localhost stays unreachable.

---

## 6. Watch Out for Docker

```bash
docker run -p 5432:5432 postgres
sudo ufw status                     # says the port is blocked
# it is reachable anyway
```

Docker writes its own `iptables` rules that bypass `ufw`. A published port is open regardless of what `ufw` reports.

```bash
docker run -p 127.0.0.1:5432:5432 postgres     # bind to loopback only
```

Always verify from another machine rather than trusting the rule list.

---

## 7. Test From Outside

```bash
# from another machine
nmap -Pn your-server-ip
nc -zv your-server-ip 5432
```

The only reliable check is from outside. Everything else is what the machine believes about itself, and Docker is one of several ways that belief can be wrong.

---

