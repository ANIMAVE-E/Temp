# netstat

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/netstat

`netstat` shows network connections and listening ports. It is deprecated in favour of `ss` and it is still in every guide written before about 2015.

---

## 1. What Is Listening

![A service binding a port and entering the listening state](../images/netstat/1785569602344-251105594.png)

```bash
sudo netstat -tulpn
```

Those flags are worth breaking down. `t` is TCP, `u` is UDP, `l` is listening only, `p` shows the process and `n` shows numbers rather than resolving names.

`sudo` matters. Without it the process column is blank for anything you do not own, which is usually the information you wanted.

---

## 2. Reading the Output

```bash
Proto Local Address      Foreign Address   State    PID/Program
tcp   0.0.0.0:22         0.0.0.0:*         LISTEN   812/sshd
tcp   127.0.0.1:5432     0.0.0.0:*         LISTEN   1420/postgres
```

The local address matters more than people notice. `0.0.0.0:22` means SSH accepts connections from anywhere. `127.0.0.1:5432` means Postgres only accepts them from this machine.

That difference is the answer to a great many cannot connect questions.

---

## 3. A Real-Life Analogy

A list of which doors are unlocked and who is behind each one.

Knowing a door is open is useful. Knowing which room it leads to and whether it opens onto the street or an internal corridor is what actually tells you the risk.

---

## 4. Established Connections

```bash
netstat -tn                    # current TCP connections
netstat -tn | grep ESTABLISHED | wc -l    # how many
```

Useful when a service is refusing new connections. A count near its configured limit explains it immediately.

---

## 5. Finding What Holds a Port

```bash
sudo netstat -tulpn | grep :8080
sudo lsof -i :8080
sudo ss -tulpn | grep :8080
```

This is the everyday use. A service will not start because the address is already in use, and one of these tells you which process has it.

---

## 6. Routing and Statistics

```bash
netstat -r      # routing table, same as ip route
netstat -i      # per interface statistics
netstat -s      # protocol statistics
```

`netstat -s` shows retransmissions and errors per protocol. A climbing retransmission count points at a link problem rather than at your application.

---

## 7. Use ss Instead

```bash
netstat -tulpn    -->    ss -tulpn
netstat -tn       -->    ss -tn
netstat -r        -->    ip route
```

The flags are almost identical, so switching costs nothing. `ss` is faster on a busy server and it is installed where `netstat` is not.

---

