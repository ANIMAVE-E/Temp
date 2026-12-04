# DHCP

*Linux › 26: Networking Services*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/dhcp

DHCP hands out network configuration automatically. Without it every device would need an address set by hand.

---

## 1. The Exchange

![A client requesting configuration and a server granting a lease](../images/dhcp/1785571018856-100214898.png)

A new device broadcasts asking for configuration. A DHCP server offers one. The client accepts and the server confirms.

What comes back is more than an address. It includes the subnet mask, the default gateway and the DNS servers to use.

---

## 2. It Is a Lease

```bash
sudo dhclient -v eth0        # request a lease now
sudo dhclient -r eth0        # release it
cat /var/lib/dhcp/dhclient.leases
```

An address is borrowed for a period rather than owned. The client renews about halfway through, so a device that stays connected keeps the same address.

A machine switched off for a week may come back with a different one, which matters if anything was pointing at the old address.

---

## 3. A Real-Life Analogy

Being given a locker number when you arrive.

You did not choose it and you do not keep it forever. Come back tomorrow and it is probably the same one, because they remember you.

---

## 4. Static Against Dynamic

Servers should have fixed addresses. If a database server's address changes, everything pointing at it breaks.

There are two ways to fix one. Configure it on the machine, or reserve it on the DHCP server against the machine's MAC address.

```bash
# DHCP reservation is usually better
# the machine still gets DNS and gateway settings automatically
```

The reservation approach keeps all configuration in one place, which is easier to manage across a fleet.

---

## 5. Configuring a Client

```bash
# Ubuntu netplan
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: true

sudo netplan apply
```

```bash
# static instead
    eth0:
      dhcp4: false
      addresses: [192.168.1.50/24]
      routes:
        - to: default
          via: 192.168.1.1
      nameservers:
        addresses: [8.8.8.8]
```

---

## 6. When It Fails

```bash
ip addr show eth0
inet 169.254.12.34/16
```

An address starting `169.254` means the machine gave up and assigned itself one. That is the signature of no DHCP server responding.

```bash
sudo journalctl -u systemd-networkd -n 30
sudo dhclient -v eth0        # watch the exchange
```

---

## 7. Two Servers Is a Problem

A rogue DHCP server, often somebody's home router plugged into the office network, hands out wrong gateways and breaks connectivity for whoever it reaches first.

```bash
sudo nmap --script broadcast-dhcp-discover
```

That script finds every DHCP server responding on the network. Two replies means you have found the problem.

---

