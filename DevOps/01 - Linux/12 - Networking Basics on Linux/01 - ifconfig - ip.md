# ifconfig / ip

*Linux › Networking Basics on Linux*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-ifconfig-ip

Chitra had joined the infrastructure team of a SaaS company in Chennai that sends GST invoices for about 1,200 small businesses. The team was moving its servers off CentOS 7, which reached end of life in 2024, onto fresh Ubuntu 24.04 virtual machines. Each new VM had two network cards: one for user traffic and one for a private network that reached the PostgreSQL server at `10.20.1.15`.

On the first night after the move, the 1 AM invoice job failed. The app timed out on every database call, and by 1:50 AM around 300 customers had missing invoices. Chitra opened the old runbook and typed its first command, `ifconfig`. The server replied `Command 'ifconfig' not found`. Chitra installed it, saw only one interface listed, and lost another 20 minutes before realising the second card was not missing. It was simply down, with no address at all.

This lesson covers both tools Chitra met that night: the old `ifconfig` you will still see in runbooks and blog posts, and the modern `ip` command you should actually use.

![Map of this topic. A black header node named ifconfig / ip points to six parts. Old tool, new tool, net-tools versus iproute2. Making it permanent, netplan and nmcli. Reading the network, ip addr and ip route. Chitra's outage, a NIC left down. Changing on the fly, ip link and ip addr add. And interview questions, what they really ask.](../images/linux-ifconfig-ip/1796022169382-654055408.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ifconfig and ip Are

> 💡 **In one line**
> 
> ifconfig and ip both show and change a Linux server's network interfaces, addresses and routes; ifconfig is the old net-tools command, and ip from the iproute2 package is its modern replacement that every current distribution ships.

`ifconfig` comes from the **net-tools** package, along with `route`, `arp` and `netstat`. That package has been deprecated for years and is not installed by default on recent Ubuntu, Debian, RHEL or Amazon Linux images. `ip` comes from **iproute2**, which is always present, together with `ss`, the replacement for `netstat`.

The `ip` command is organised by object: `ip link` for interfaces, `ip addr` for addresses, `ip route` for routes and `ip neigh` for the ARP table. Every object takes `show`, `add`, `del` or `set`, and most can be shortened, so `ip a`, `ip r` and `ip n` all work.

---

## 2. How Linux Sees a Network Interface

The kernel holds all network state. A tool only asks the kernel for it or asks the kernel to change it. `ip` talks to the kernel through a **netlink** socket, which understands modern features like multiple addresses per interface, VLANs, bridges and network namespaces. `ifconfig` uses older ioctl calls and cannot show all of that.

![How the tools reach the kernel, from top to bottom. ip, from iproute2, uses netlink and is shown in yellow. ifconfig, from net-tools, uses older ioctl calls and is shown in grey. Both point to the kernel network stack in black, which holds all network state. The kernel keeps three kinds of objects: a link, such as ens160 with its MAC, MTU and UP state; an address, such as 192.168.10.24/24; and a route, such as default via 192.168.10.1.](../images/linux-ifconfig-ip/1796022170107-834268954.png)

*Links, addresses and routes are separate objects in the kernel, and ip has a subcommand for each.*

- **Link:** the interface itself: name, MAC address, MTU and whether it is UP or DOWN.
- **Address:** an IP address with its prefix length, attached to a link. One link can have many.
- **Route:** a rule that says which link and gateway to use for a destination network.

Interface names follow predictable naming. You will see `ens160` and `ens192` on VMware, `ens5` on many AWS instances, `eth0` inside containers, `lo` for loopback and `docker0` once Docker is installed.

---

## 3. Reading Interfaces, Addresses and Routes

These outputs are from Chitra's Ubuntu 24.04 VM on VMware; your names and numbers will differ.

#### The quick overview

```bash
ip -br addr
```

*`-br` gives brief output: one line per interface with its state and addresses.*

```plaintext
lo               UNKNOWN        127.0.0.1/8 ::1/128
ens160           UP             192.168.10.24/24 fe80::250:56ff:fe8a:1b2c/64
ens192           DOWN
```

That last line is the whole outage: the second card exists, is DOWN and has no address.

#### The full detail for one interface

```bash
ip addr show ens160
```

```plaintext
2: ens160: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc mq state UP group default qlen 1000
    link/ether 00:50:56:8a:1b:2c brd ff:ff:ff:ff:ff:ff
    altname enp3s0
    inet 192.168.10.24/24 brd 192.168.10.255 scope global ens160
       valid_lft forever preferred_lft forever
    inet6 fe80::250:56ff:fe8a:1b2c/64 scope link
       valid_lft forever preferred_lft forever
```

- **UP,LOWER_UP:** UP means the interface is switched on; LOWER_UP means a cable or virtual link is actually connected.
- **mtu 1500:** the largest packet size, which matters for VPNs and overlay networks.
- **link/ether:** the MAC address.
- **inet:** the IPv4 address with its prefix, here a /24, which is netmask 255.255.255.0.

#### The same thing with ifconfig

```bash
ifconfig ens160
```

*Only after `sudo apt install net-tools`. Note the older netmask style and the packet counters.*

```plaintext
ens160: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 192.168.10.24  netmask 255.255.255.0  broadcast 192.168.10.255
        inet6 fe80::250:56ff:fe8a:1b2c  prefixlen 64  scopeid 0x20<link>
        ether 00:50:56:8a:1b:2c  txqueuelen 1000  (Ethernet)
        RX packets 184213  bytes 201593812 (201.5 MB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 97120  bytes 12841733 (12.8 MB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
```

Plain `ifconfig` lists only interfaces that are UP, which is why Chitra did not see `ens192`. You need `ifconfig -a` to see all of them. `ip addr` shows every interface by default.

#### Routes and the most useful debugging command

```bash
ip route
ip route get 10.20.1.15
```

*`ip route get` asks the kernel which route, interface and source address it would use for one destination.*

```plaintext
default via 192.168.10.1 dev ens160 proto static
192.168.10.0/24 dev ens160 proto kernel scope link src 192.168.10.24
10.20.1.15 via 192.168.10.1 dev ens160 src 192.168.10.24 uid 1000
    cache
```

The database traffic was going out of the wrong card, to a default gateway that had no path to the private network. `ip neigh` shows the ARP table, the MAC addresses of nearby machines, which helps when a gateway is unreachable.

```bash
ip -j -4 addr show ens160 | jq -r '.[0].addr_info[0].local'
```

*`-j` prints JSON, which is much safer to use in scripts than cutting text. This prints `192.168.10.24`.*

---

## 4. Changing Things on the Fly

Changes made with `ip` take effect at once and are lost on reboot. That makes them perfect for testing and emergencies, and wrong as the final fix.

```bash
sudo ip link set ens192 up
sudo ip addr add 10.20.1.24/24 dev ens192
sudo ip route add 10.30.0.0/16 via 10.20.1.1 dev ens192
ip -br addr show ens192
ip route get 10.20.1.15
```

*Bring the link up, give it an address, add a route to another private network, then check.*

```plaintext
ens192           UP             10.20.1.24/24 fe80::250:56ff:fe8a:4d71/64
10.20.1.15 dev ens192 src 10.20.1.24 uid 1000
    cache
```

Adding `10.20.1.24/24` also creates a route for `10.20.1.0/24` on `ens192` automatically, so traffic to the database now leaves through the right card. To undo, use `del` in place of `add`, for example `sudo ip addr del 10.20.1.24/24 dev ens192`.

> **Note**
> 
> Never run ip link set down, ip addr del or ip route del on the interface your SSH session uses. The connection drops instantly, and on a cloud VM you may need the serial console to get back in.

---

## 5. Making Changes Permanent

Each distribution stores network config in its own place. On Ubuntu Server it is **netplan**, which writes config for systemd-networkd. On RHEL 9, Rocky and Alma it is **NetworkManager**, managed with `nmcli`.

```yaml
network:
  version: 2
  ethernets:
    ens192:
      addresses:
        - 10.20.1.24/24
      routes:
        - to: 10.30.0.0/16
          via: 10.20.1.1
```

*/etc/netplan/60-db-network.yaml: a static address and one extra route for the private card. No gateway here, because the default route stays on ens160.*

```bash
sudo chmod 600 /etc/netplan/60-db-network.yaml
sudo netplan try
sudo netplan apply
```

*`netplan try` applies the config and rolls it back after 120 seconds unless you confirm, which protects you from locking yourself out. Netplan also warns if the file is readable by other users.*

```bash
sudo nmcli con mod ens192 ipv4.method manual ipv4.addresses 10.20.1.24/24 +ipv4.routes "10.30.0.0/16 10.20.1.1"
sudo nmcli con up ens192
```

*The same change on RHEL 9, assuming the connection is named after the interface. `nmcli con show` lists the real names.*

---

## 6. ifconfig to ip Cheat Sheet

Old runbooks are full of net-tools commands. Here is how each one translates.

| Task | Old net-tools | Modern iproute2 |
|---|---|---|
| Show all interfaces | ifconfig -a | ip addr or ip -br a |
| Bring an interface up | ifconfig ens192 up | ip link set ens192 up |
| Add an address | ifconfig ens192 10.20.1.24 netmask 255.255.255.0 | ip addr add 10.20.1.24/24 dev ens192 |
| Change MTU | ifconfig ens160 mtu 9000 | ip link set ens160 mtu 9000 |
| Show routes | route -n | ip route |
| Add a default gateway | route add default gw 192.168.10.1 | ip route add default via 192.168.10.1 |
| Show the ARP table | arp -n | ip neigh |
| Interface counters | ifconfig ens160 | ip -s link show ens160 |
| Listening ports | netstat -tlnp | ss -tlnp |

---

## 7. Chitra's Outage, Replayed Properly

A week later the same thing happened on a freshly built VM in staging. This time Chitra found and fixed it in six minutes using a fixed order of checks.

![Troubleshooting flow in two rows. First row, left to right: the app cannot reach the database, 10.20.1.15 times out. Then ip -br link, is ens192 UP? Then ip -br addr, does it have a 10.20.1.x address? Second row: ip route get 10.20.1.15, does traffic leave via ens192? Then a black final node, fixed and tested, with ping and then the app. The three checks are highlighted in yellow.](../images/linux-ifconfig-ip/1796022170687-575407133.png)

*Check the link, then the address, then the route. Most network problems on one server are found in that order.*

1. **Link:** `ip -br link` shows `ens192` DOWN.
2. **Address:** `ip -br addr show ens192` shows no IPv4 address.
3. **Route:** `ip route get 10.20.1.15` shows traffic leaving through `ens160`.
4. **Test fix:** `ip link set up` and `ip addr add`, then `ping -c 3 10.20.1.15` replies.
5. **Make it stick:** add the netplan file, run `netplan try`, confirm, and reboot once to prove it survives.
6. **Fix the source:** add the netplan file to the VM template so new servers never come up half configured.

> 💡 **What changed**
> 
> The network was the same and so was the server. What changed was knowing that ifconfig hides DOWN interfaces, that ip shows links, addresses and routes as separate things, and that ip route get answers the real question: which way will this packet go?

---

## 8. Common Myths

**✅ Pros**

- Reality: ifconfig is deprecated and missing on new images; ip is always there.
- Reality: plain ifconfig hides DOWN interfaces, while ip addr shows everything.
- Reality: ip changes are live and lost on reboot unless saved in netplan or NetworkManager.
- Reality: one interface can carry several addresses, and ip shows all of them.

**❌ Cons**

- Myth: ifconfig is the standard tool on every Linux server.
- Myth: if ifconfig does not list a card, the card does not exist.
- Myth: ip addr add is a permanent configuration change.
- Myth: each network card can only have one IP address.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing net-tools to follow an old runbook | You miss DOWN links and extra addresses | Use ip and the cheat sheet |
| Downing the SSH interface | Your session drops and you are locked out | Use netplan try or the console |
| Treating ip addr add as the fix | The outage returns after the next reboot | Save it in netplan or nmcli |
| Adding a second default gateway | Traffic leaves through the wrong card at random | Add specific routes for private networks |
| Writing 255.255.255.0 with ip | ip expects prefix length | Use /24 style notation |
| Parsing ifconfig text in scripts | Output format differs between versions | Use ip -j with jq |

---

## 10. Interview Questions on This Topic

Networking basics come up in nearly every DevOps and SRE interview, often as a troubleshooting scenario.

| Question | What a strong answer includes |
|---|---|
| ifconfig vs ip? | net-tools is deprecated, ip from iproute2 uses netlink and shows more |
| How do you find a server's IP? | ip -br a or ip addr show, and hostname -I for a quick list |
| What does ip route get do? | Shows the route, interface and source address for one destination |
| Are ip changes permanent? | No, persist with netplan on Ubuntu or nmcli on RHEL |
| A server cannot reach one subnet. Steps? | Link up, address present, route correct, then ping and app test |

#### A weak answer and a strong one

> I use ifconfig to check the IP address and if there is a problem I restart the network.

> I use ip from iproute2 because ifconfig is deprecated and hides interfaces that are down. I check in order: ip -br link for the state, ip -br addr for the address, and ip route get for the path to the target. I test fixes live with ip, then make them permanent in netplan with netplan try. That is exactly how I found a private NIC left down after a CentOS to Ubuntu migration.

The strong answer shows a method, knows why the old tool falls short, and separates a live fix from a lasting one.

---

## 11. Try This Today

Use any Linux machine: WSL, a Multipass VM or a free tier cloud instance. It takes about 20 minutes and changes nothing permanent.

- **Look around:** run `ip -br a`, `ip addr show`, `ip route` and `ip neigh`, and name each part of the output.
- **Trace a path:** run `ip route get 8.8.8.8` and note the interface and gateway.
- **Play safely:** create a dummy interface with `sudo ip link add lab0 type dummy`, then `sudo ip link set lab0 up` and `sudo ip addr add 10.99.0.1/24 dev lab0`.
- **Check it:** run `ip -br a show lab0` and `ip route get 10.99.0.5`.
- **Clean up:** run `sudo ip link del lab0`, or reboot, and confirm it is gone.

---

## 12. Key Takeaways

- ifconfig is the old net-tools command; ip from iproute2 is the modern tool on every current distribution.
- ip works by object: link for interfaces, addr for addresses, route for routes, neigh for ARP.
- ip -br a is the fastest overview, and ip route get shows exactly which way a packet will go.
- Changes made with ip are live and lost on reboot; persist them with netplan or nmcli.
- Troubleshoot in order: link, address, route, then test.
- Next up is **ping**, which checks whether another host is reachable and how long packets take to get there and back.
