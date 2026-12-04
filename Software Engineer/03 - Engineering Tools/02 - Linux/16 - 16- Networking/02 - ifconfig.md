# ifconfig

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/ifconfig

`ifconfig` is the old way to view and configure network interfaces. It is deprecated and you will still meet it constantly.

---

## 1. Viewing Interfaces

```bash
ifconfig            # all active interfaces
ifconfig -a         # including inactive ones
ifconfig eth0       # just one
```

The output shows the address, netmask, broadcast address and packet counters for each interface.

---

## 2. It May Not Be Installed

```bash
ifconfig
Command 'ifconfig' not found

sudo apt install net-tools    # if you really want it
```

Modern Ubuntu, Debian and most container images leave out `net-tools` entirely. That is the usual reason a tutorial command fails on a fresh server.

Use `ip addr` instead. It is always present.

---

## 3. A Real-Life Analogy

A phrase in a language that is being replaced.

Older people still use it and everyone understands it. New material teaches the modern form, and eventually you meet someone who has only ever heard that one.

---

## 4. Reading the Output

![The packet and error counters in ifconfig output](../images/ifconfig/1785570108430-451981205.png)

```bash
eth0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 192.168.1.50  netmask 255.255.255.0  broadcast 192.168.1.255
        RX packets 84213  bytes 98234123
        TX packets 45231  bytes 12093421
        RX errors 0  dropped 0  overruns 0
```

`UP` and `RUNNING` in the flags mean the interface is enabled and has a link.

The error and dropped counters are the useful part. Anything other than zero suggests a cable, driver or hardware problem rather than a configuration one.

---

## 5. Configuring With It

```bash
sudo ifconfig eth0 192.168.1.50 netmask 255.255.255.0
sudo ifconfig eth0 up
sudo ifconfig eth0 down
```

Same as with `ip`, these are temporary and gone after a reboot.

---

## 6. Why It Was Retired

`ifconfig` predates modern networking. It does not represent multiple addresses on one interface well, and it has limited support for IPv6 and for the features the kernel gained over the last twenty years.

`ip` was written to expose all of it through one consistent command, which is why it covers what four older tools used to do.

---

## 7. Translating Between Them

```bash
ifconfig             -->  ip -brief addr
ifconfig eth0 up     -->  ip link set eth0 up
ifconfig eth0 1.2.3.4 -->  ip addr add 1.2.3.4/24 dev eth0
```

Knowing both directions is genuinely useful. Old documentation is everywhere and the machine in front of you may only have the new tool.

---

