# /etc/hosts

*Linux › Networking Basics on Linux*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-etchosts

Irfan was the on call SRE at a B2B billing SaaS company in Chennai. On Sunday night the team moved the main PostgreSQL database to a bigger instance. The old primary at 10.0.1.25 became read only, the new one came up at 10.0.2.40, and the private DNS record `db.internal` was switched to the new IP. Fourteen app servers were supposed to follow the change on their own.

At 9:20 on Monday, alerts started. Invoice saves were failing with *cannot execute INSERT in a read only transaction*, but only on 3 of the 14 servers. Irfan ran `dig db.internal` on one of them and saw the correct new IP. Everything looked right, and yet 2,300 invoices failed in 50 minutes. The cause turned out to be one line, added by hand during a hotfix in 2022, in a small text file that the application reads before it ever asks DNS: `/etc/hosts`.

![Map of this topic. A black header node labelled /etc/hosts points to six parts in a dashed box. What the file is, a static name to IP table. Editing it safely, with tee, sudoedit and cloud-init. The file format, IP, name and aliases. Containers and Kubernetes, with --add-host and hostAliases. Lookup order, files before DNS. And Irfan's stale entry plus interview questions.](../images/linux-etchosts/1796022064091-369508317.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What /etc/hosts Is

> 💡 **In one line**
> 
> /etc/hosts is a plain text file that maps host names to IP addresses on one machine, and on most Linux systems it is checked before DNS, so whatever it says wins for that machine.

Before DNS existed, every computer on the early internet kept a copy of a single hosts file and updated it by hand. DNS replaced that for the world, but the local file never went away. Today it does a few small jobs well: it makes `localhost` and the machine's own name resolve with no network, it lets you override a name on one box for testing, and it can block a domain by pointing it at `0.0.0.0`.

The key word is *local*. A change to `/etc/hosts` affects only the machine where you made it. No other server, laptop or container sees it. That is its power and, as Irfan found, its danger.

---

## 2. The File Format

Here is the file on a fresh Ubuntu 24.04 install named `app-07`. Cloud images can look slightly different.

```bash
cat /etc/hosts
```

```plaintext
127.0.0.1 localhost
127.0.1.1 app-07

# The following lines are desirable for IPv6 capable hosts
::1     ip6-localhost ip6-loopback
fe00::0 ip6-localnet
ff00::0 ip6-mcastprefix
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
```

Each line is one IP address followed by one or more names, separated by spaces or tabs. The first name is the canonical name and the rest are aliases. Anything after `#` is a comment.

```plaintext
10.0.2.40   db-primary.internal   db.internal   pg
0.0.0.0     tracker.example.com
```

*One IP with a canonical name and two aliases, then a blocked domain.*

The `127.0.1.1` line is a Debian and Ubuntu convention. It makes the machine's own host name resolve even when the network is down, which avoids warnings like *sudo: unable to resolve host*.

| What you can do | What you cannot do |
|---|---|
| Map a name to an IPv4 or IPv6 address | Use wildcards like *.example.com |
| Give one IP several names | Add a port number to an entry |
| Block a domain with 0.0.0.0 | Create CNAME, MX or TXT records |
| Override DNS on this one machine | Push the change to other machines |

---

## 3. The Lookup Order: Files Before DNS

When a program connects to a name, it usually calls the C library function `getaddrinfo()`. The library then reads `/etc/nsswitch.conf` to learn where to look and in what order.

```bash
grep '^hosts' /etc/nsswitch.conf
```

```plaintext
hosts:          files dns
```

That line, typical for an Ubuntu 24.04 server, means: check `files` (that is, `/etc/hosts`) first, and only ask `dns` if the name is not there. Desktop systems often add entries such as `mdns4_minimal`, but `files` nearly always comes first.

![How a name lookup works on Linux. An app connects to db.internal and calls getaddrinfo. NSS reads nsswitch.conf, which says hosts: files dns. A yellow decision asks whether the name is found in /etc/hosts. If yes, the file's IP is used and DNS is never asked, shown in black. If no, the DNS resolver is asked and its answer is used. A grey node shows that dig and nslookup skip the file entirely and go straight to the DNS resolver.](../images/linux-etchosts/1796022065007-893060421.png)

*Programs check /etc/hosts first. dig does not, which is exactly why Irfan's check looked fine.*

#### The trap: dig ignores /etc/hosts

`dig`, `nslookup` and `host` are DNS tools. They send a query straight to a DNS server and never read `/etc/hosts`. To see what your application will actually get, use `getent`, which goes through the same NSS path as the app. This is what Irfan saw on one of the three bad servers:

```bash
dig +short db.internal
getent hosts db.internal
```

```plaintext
10.0.2.40
10.0.1.25       db.internal
```

Two different answers for the same name on the same server. DNS said new, the hosts file said old, and the app listened to the hosts file.

> 💡 **Why this matters**
> 
> When a name resolves differently on one server than on the others, check getent hosts and /etc/hosts before blaming DNS. dig tells you what DNS thinks. getent tells you what your application thinks.

---

## 4. Editing /etc/hosts Safely

The file is owned by root, so you need `sudo`. The common first attempt fails:

```bash
sudo echo "10.0.2.40 db.internal" >> /etc/hosts
```

```plaintext
bash: /etc/hosts: Permission denied
```

The `>>` redirection is done by your own shell, not by `sudo`, so it runs without root. Use `tee`, which runs as root and writes the file itself, or edit it with `sudoedit`.

```bash
echo "10.0.2.40 db.internal" | sudo tee -a /etc/hosts
sudoedit /etc/hosts
getent hosts db.internal
```

*`tee -a` appends as root. `sudoedit` opens a safe copy in your editor and writes it back as root.*

```plaintext
10.0.2.40 db.internal
10.0.2.40       db.internal
```

Changes apply immediately. There is no service to restart, because the file is read on every lookup. On Ubuntu, systemd resolved also reads `/etc/hosts`, so `resolvectl query` agrees. Long running apps can still hold an old answer: the JVM caches lookups, and connection pools keep sockets open to the old IP until they reconnect.

#### When your edits vanish after a reboot

On many cloud images, cloud-init can rewrite the file at boot. If the file starts with a comment about `manage_etc_hosts`, your edits are temporary. Change the template under `/etc/cloud/templates/` or the cloud-init setting instead.

#### Testing without touching the file

```bash
curl --resolve shop.example.com:443:10.0.2.20 https://shop.example.com/health
```

*For a quick HTTP check, curl can pin a name to an IP for one request only.*

---

## 5. Testing a Migration Before DNS Changes

The best everyday use of `/etc/hosts` is testing a new server under its real name before anyone else is sent there. Your laptop goes to the new server; the rest of the world still goes where DNS points.

![Testing a migration with /etc/hosts, in two rows. Top row: Irfan's laptop has a hosts entry mapping shop to 10.0.2.20, highlighted in yellow, so it reaches the new server at 10.0.2.20, which is tested first, shown in black. Bottom row: every other user asks public DNS and still reaches the old server at 10.0.1.10, which stays live.](../images/linux-etchosts/1796022065755-735748890.png)

*One line on one laptop lets you test the new server under its real name and real TLS certificate.*

1. Add `10.0.2.20 shop.example.com` to `/etc/hosts` on your laptop.
2. Open the site, log in, place a test order. TLS works because the name matches the certificate.
3. Fix whatever breaks while real users are still on the old server.
4. Change the DNS record when you are happy.
5. Remove the line from your laptop the same day, so you see what users see.

> **Note**
> 
> On a Mac the file is also /etc/hosts. On Windows it is C:\Windows\System32\drivers\etc\hosts and needs an editor run as administrator. Browsers keep their own DNS cache, so restart the browser if a change does not show.

---

## 6. /etc/hosts in Containers and Kubernetes

Containers get their own `/etc/hosts`, written by the container runtime. Editing it inside a running container works until the container restarts, then it is gone. Set entries where the platform expects them.

```bash
docker run --rm --add-host db.internal:10.0.2.40 busybox:1.36 grep db.internal /etc/hosts
```

```plaintext
10.0.2.40	db.internal
```

In Docker Compose the same thing is `extra_hosts`. The special value `host-gateway` points a name at the Docker host itself.

```yaml
services:
  billing-api:
    image: nginx:1.27
    extra_hosts:
      - "db.internal:10.0.2.40"
      - "host.docker.internal:host-gateway"
```

*compose.yaml*

In Kubernetes the kubelet manages each pod's hosts file. Use `hostAliases` in the pod spec, and the kubelet writes the entries for you.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: billing-api
spec:
  hostAliases:
    - ip: "10.0.2.40"
      hostnames:
        - "db.internal"
        - "db-primary.internal"
  containers:
    - name: billing-api
      image: nginx:1.27
```

*hostAliases is fine for a quick override. For anything permanent, a Kubernetes Service or a proper DNS record is better.*

---

## 7. Irfan's Fix, Done Properly

Back in Chennai, here is how Irfan closed the incident and made sure it could not come back.

1. **Confirm:** `getent hosts db.internal` on all 14 servers showed 10.0.1.25 on exactly three.
2. **Find the line:** `grep -n db.internal /etc/hosts` showed the 2022 hotfix entry.
3. **Remove it everywhere:** an Ansible playbook deleted any line mapping `db.internal` on every app server.
4. **Reconnect:** a rolling restart of the app cleared the connection pools still holding the old IP.
5. **Prevent:** a nightly Ansible check now alerts if any hosts file contains an `.internal` name.

```yaml
- name: Remove stale db.internal entries from /etc/hosts
  hosts: app_servers
  become: true
  tasks:
    - name: Delete any hosts line that maps db.internal
      ansible.builtin.lineinfile:
        path: /etc/hosts
        regexp: '\sdb\.internal(\s|$)'
        state: absent
```

*clean-hosts.yml. Run it with `ansible-playbook -i inventory.ini clean-hosts.yml`.*

Invoice saves recovered within four minutes of the playbook run. The 2,300 failed invoices were replayed from the queue, and since then `db.internal` has lived in exactly one place: DNS.

---

## 8. Common Myths

**✅ Pros**

- Reality: on most Linux systems /etc/hosts is checked before DNS, as nsswitch.conf decides.
- Reality: dig and nslookup ignore the file; getent shows what apps really get.
- Reality: changes apply at once, though apps and browsers may cache old answers.
- Reality: it is a local override for testing, not a way to run service discovery.

**❌ Cons**

- Myth: DNS always wins over a local file.
- Myth: if dig shows the right IP, every app on the box uses it.
- Myth: you must restart networking after editing /etc/hosts.
- Myth: a hosts file on each server is a fine replacement for internal DNS.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving test entries in place | Months later a migration silently skips that server | Remove overrides the same day, track them in a ticket |
| Debugging with dig only | The hosts file override stays hidden | Use getent hosts and grep /etc/hosts |
| sudo echo with >> | Permission denied, nothing written | Use sudo tee -a or sudoedit |
| Editing inside a container or pod | The change disappears on restart | Use --add-host, extra_hosts or hostAliases |
| Using .local for dev names | Clashes with mDNS on Macs and Linux desktops | Use the reserved .test or .localhost names |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is /etc/hosts used for? | Local static name to IP mapping, localhost, testing overrides, blocking |
| Which wins, /etc/hosts or DNS? | nsswitch.conf decides; usually files dns, so the file wins |
| dig shows the right IP but the app hits the old one. Why? | dig skips /etc/hosts; check getent, the hosts file and app caches |
| How do you add a host entry in Kubernetes? | hostAliases in the pod spec, because the kubelet manages the file |
| Why not manage internal names with hosts files? | No central control, drift between servers, stale entries break migrations |

#### A weak answer and a strong one

> /etc/hosts is a file where you can put IP addresses and names. It is like a local DNS.

> /etc/hosts is a local static table, and nsswitch.conf usually says files before dns, so it overrides DNS on that machine only. I use it to test a new server under its real name before a DNS cutover. When debugging, I use getent hosts rather than dig, because dig ignores the file. I once traced failed writes on 3 of 14 servers to a stale entry pointing at an old database, and we removed it fleet wide with Ansible.

The strong answer explains the order, names the debugging trap and ends with a real incident.

---

## 11. Try This Today

Free, about 10 minutes, on any Linux machine, WSL or a free tier instance.

- **Read:** run `cat /etc/hosts` and `grep '^hosts' /etc/nsswitch.conf` and note the order.
- **Override:** add `127.0.0.1 example.com` with `sudo tee -a`, then compare `getent hosts example.com` with `dig +short example.com`.
- **Prove it:** run `curl -I http://example.com` and watch it go to your own machine instead, failing unless something listens on port 80.
- **Clean up:** remove the line with `sudoedit /etc/hosts` and run `getent` again.

---

## 12. Key Takeaways

- /etc/hosts maps names to IPs on one machine only.
- nsswitch.conf usually says files dns, so the file overrides DNS.
- dig ignores the file; getent hosts shows what your application really resolves.
- Edit with sudo tee -a or sudoedit; in containers use --add-host, extra_hosts or hostAliases.
- Use it for short tests, then remove the entry; stale lines break migrations.
- Next up is **DNS Resolution**, which follows a name past /etc/hosts through the local resolver, root, TLD and authoritative servers, and shows how TTL and caching shape every change you make.
