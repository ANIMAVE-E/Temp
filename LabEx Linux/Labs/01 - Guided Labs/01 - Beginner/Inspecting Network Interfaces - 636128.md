# Inspecting Network Interfaces

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Network Interface Inspection, IP Addressing, Connectivity Testing |
| Lab page | [https://labex.io/labs/inspecting-network-interfaces-636128](https://labex.io/labs/inspecting-network-interfaces-636128) |

> In this lab, you will learn how to inspect network interfaces on a Linux system. You will use the ip command to list interfaces, identify the primary network adapter, find its IPv4 address, and verify the loopback interface configuration.

## Steps

1. Introduction
2. List Network Interfaces (ip link) *(checked)*
3. Find IPv4 Address (ip addr) *(checked)*
4. Verify Loopback (ping) *(checked)*
5. Summary

---

## 1. Introduction

Computers have "Addresses" just like houses.

- **Network Interface**: The "Mailbox" (Door).
- **IP Address**: The "House Number".

In this lab, you will check your "Door" and "House Number" using the `ip` command.

Networking becomes much easier once you separate the layers in your mind: interfaces are connection points, addresses identify those points, and later tools like routing and DNS build on top of that.

## 2. List Network Interfaces (ip link)

See your hardware "doors".

```bash
ip link show
```

**Common Interfaces:**

- **`lo` (Loopback)**: Virtual mirror (Talking to yourself).
- **`eth0` / `ens33`** (Ethernet): Real connection to the outside world.

`UP` means the interface is active.

Modern Linux systems may use different naming styles for interfaces, but the underlying idea stays the same: each interface represents a distinct network connection point.

*This step is checked by the lab.*

## 3. Find IPv4 Address (ip addr)

Find your "House Number".

```bash
ip addr show
```

Look for `inet` under your interface (e.g., `eth0` or `eth1`):

```plaintext
inet 172.17.0.2/16 ...
```

- **`inet`**: Your IPv4 Address (`172.17.0.2`).
- **`/16`**: Subnet Mask.

An IP address identifies a host on a network, while the subnet prefix helps define which addresses are considered local to that network segment.

*This step is checked by the lab.*

## 4. Verify Loopback (ping)

Can you talk to yourself?

The Loopback IP is always **`127.0.0.1`** (Localhost).

Ping yourself:

```bash
ping -c 4 127.0.0.1
```

If you see replies, your internal network stack is working.

Loopback is a very important concept because it proves that networking is not only about external cables and routers. The system also has an internal network path to itself.

*This step is checked by the lab.*

## 5. Summary

In this lab, you inspected your system's "ID Card".

1. **`ip link`**: Showed your hardware interfaces (The doors).
2. **`ip addr`**: Showed your IP addresses (The house numbers).
3. **`lo` (Loopback)**: The internal interface (`127.0.0.1`) for talking to yourself.
4. **`eth0`** or **`eth1`**: The primary interface for talking to the world.

Next time someone asks "What's your server's IP?", you know exactly which command to run!

