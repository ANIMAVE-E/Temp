# route

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/route

A route tells the kernel where to send a packet. `route` shows and edits that table, and like `ifconfig` it has been replaced by `ip`.

---

## 1. The Routing Table

![A packet with no matching route going to the default gateway](../images/route/1785569602344-292276079.png)

```bash
route -n            # numeric, no name lookups
ip route            # the modern equivalent
```

Use `-n`. Without it the command tries to resolve every address to a name, which is slow and adds nothing.

---

## 2. Reading It

```bash
Destination     Gateway         Genmask         Flags Iface
0.0.0.0         192.168.1.1     0.0.0.0         UG    eth0
192.168.1.0     0.0.0.0         255.255.255.0   U     eth0
```

The second line means anything on 192.168.1.x is reachable directly on `eth0` with no gateway needed.

The first line is the default route. Destination 0.0.0.0 matches everything, so any packet not matched by a more specific rule goes to the gateway.

---

## 3. A Real-Life Analogy

Signposts at a junction.

Specific signs point to named towns. One sign says all other destinations. The specific ones are followed first and the general one catches everything else.

---

## 4. No Default Route

```bash
ip route | grep default    # nothing means no default route
```

A machine with an address and no default route can reach its own network and nothing beyond it.

The symptom is confusing. Local machines respond and the internet does not, which people usually blame on DNS.

```bash
sudo ip route add default via 192.168.1.1
```

---

## 5. Adding Routes

```bash
sudo ip route add 10.0.0.0/8 via 192.168.1.254
sudo ip route del 10.0.0.0/8
sudo route add -net 10.0.0.0/8 gw 192.168.1.254   # older form
```

A common case is reaching a VPN network through a specific gateway while everything else uses the normal default.

---

## 6. Which Route Would Be Used

```bash
ip route get 8.8.8.8
8.8.8.8 via 192.168.1.1 dev eth0 src 192.168.1.50
```

This is the most useful routing command there is. It answers which interface, which gateway and which source address, without you having to work it out from the table.

---

## 7. Making It Permanent

Everything above is lost on reboot. Permanent routes belong in the network configuration.

```bash
sudo nano /etc/netplan/01-netcfg.yaml    # Ubuntu
sudo nmcli connection modify eth0 +ipv4.routes "10.0.0.0/8 192.168.1.254"
```

Test with `ip route add` first, confirm it works, then write it into the configuration. Doing it the other way round can leave a machine unreachable after a reboot.

---

