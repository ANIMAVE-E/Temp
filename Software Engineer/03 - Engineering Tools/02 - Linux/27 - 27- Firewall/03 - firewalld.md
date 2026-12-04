# firewalld

*Linux › 27: Firewall*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/firewalld

`firewalld` is the firewall manager on Red Hat systems. Its distinctive idea is zones, which group rules by how much you trust a network.

---

## 1. Zones

![Interfaces assigned to zones with different trust levels](../images/firewalld/1785571018858-286227024.png)

```bash
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --list-all
sudo firewall-cmd --get-zones
```

| Zone | Trust level |
|---|---|
| drop | Nothing in no replies |
| public | Untrusted the usual default |
| internal | A network you mostly trust |
| trusted | Everything allowed |

Each interface belongs to a zone. A laptop can treat the office network as internal and a coffee shop as public, with different rules automatically.

---

## 2. Adding Rules

```bash
sudo firewall-cmd --add-service=http
sudo firewall-cmd --add-port=8080/tcp
sudo firewall-cmd --list-services
```

These apply immediately and are lost on reload. That is deliberate, and it means a mistake is undone by a restart.

```bash
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --reload
```

`--permanent` writes it to disk and `--reload` applies it. Forgetting the reload is the most common confusion, since the rule exists in the config and not in the running firewall.

---

## 3. A Real-Life Analogy

Different rules for the front door, the office and the server room.

You do not write one policy and apply it everywhere. Each area gets a level of access appropriate to who is expected to be there.

---

## 4. Testing Safely

```bash
sudo firewall-cmd --add-port=9000/tcp --timeout=300
```

`--timeout` removes the rule automatically after the given number of seconds. It is an excellent way to test something without risking a permanent mistake.

---

## 5. Services Instead of Ports

```bash
sudo firewall-cmd --get-services | tr ' ' '\n' | grep -i sql
sudo firewall-cmd --permanent --add-service=postgresql
```

Named services are more readable than port numbers, and a rule that says `postgresql` still makes sense to whoever reads it in a year.

---

## 6. Source Restrictions

```bash
sudo firewall-cmd --permanent --zone=internal --add-source=192.168.1.0/24
sudo firewall-cmd --permanent --zone=internal --add-service=postgresql
sudo firewall-cmd --reload
```

This is the zone model doing its job. The database is reachable from the internal network and invisible from anywhere else, expressed as two rules rather than a list of exceptions.

---

## 7. Which Firewall Tool

| Tool | Found on |
|---|---|
| ufw | Ubuntu and Debian |
| firewalld | Red Hat Fedora Rocky |
| iptables or nft | Underneath both of the above |

Use whichever your distribution ships. Running two of them at once produces rules that fight each other and behaviour nobody can explain.

---

