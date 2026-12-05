# Listening Ports and Services

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Network Connection Inspection, Process Inspection, Elevated Privileges, Text Pattern Searching |
| Lab page | [https://labex.io/labs/listening-ports-and-services-636129](https://labex.io/labs/listening-ports-and-services-636129) |

> In this lab, you will learn how to inspect network activity on a Linux server. You will identify listening TCP and UDP ports and discover which services and processes are using them.

## Steps

1. Introduction
2. Check TCP Ports (ss -ltn) *(checked)*
3. Check UDP Ports (ss -lun) *(checked)*
4. Identify Process (ss -p) *(checked)*
5. Search for Specific Suites (Grep) *(checked)*
6. Summary

---

## 1. Introduction

**Analogy: Office Building**

- **IP Address**: Building Address.
- **Port**: Suite Number.
- **Service**: Business in the suite.

If a Port is **Listening** (Open), the service is ready.

If it is **Closed**, nobody answers.

In this lab, you will use `ss` (Socket Statistics) to inspect open ports.

This is an important layer in networking. IP addresses identify the machine, but ports identify the specific service on that machine.

## 2. Check TCP Ports (ss -ltn)

List open **TCP** ports (Formal connections like Web/SSH).

```bash
ss -ltn
```

- **`-l`**: Listening (Open ports).
- **`-t`**: TCP.
- **`-n`**: Numeric (e.g., "80" instead of "http").

**Output:**

`LISTEN ... 0.0.0.0:80`
Port 80 is open.

Listening means the service is waiting for incoming connections. It does not guarantee the service is healthy in every way, but it does show that something has opened that network endpoint.

*This step is checked by the lab.*

## 3. Check UDP Ports (ss -lun)

List open **UDP** ports (Fast connections like DNS).

```bash
ss -lun
```

- **`-u`**: UDP.

**Output:**

`127.0.0.53%lo:53`
Port 53 (DNS) is open.

UDP behaves differently from TCP, but the same general question still applies: which services are prepared to receive traffic on which ports?

*This step is checked by the lab.*

## 4. Identify Process (ss -p)

Who is using the port? Add `-p` (Process).

```bash
sudo ss -ltnp
```

**Output:**

`users:(("sshd",pid=852...))`
Process **sshd** (PID 852) is using this port.

That connection between ports and processes is crucial in troubleshooting. If a port is open, you often want to know exactly which program owns it.

*This step is checked by the lab.*

## 5. Search for Specific Suites (Grep)

In a big building (a server running many apps), the list of open doors can be huge.

Sometimes you just want to know: "Is the Web Server running?"

We know Web Servers typically live in **Suite 80**.

We can filter the output to look just for `:80`.

Check if the door is open:

```bash
ss -ltn | grep :80
```

And check who is inside:

```bash
sudo ss -ltnp | grep :80
```

You should see: `users:(("nginx",pid=...))`

This confirms that the **Nginx Business** is open and operating in **Suite 80**.

If this command returned nothing, it would mean Nginx crashed or went home!

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned to be the **Port Security Guard**.

1. **`ss -ltn`**: Walk the halls and list all open TCP doors (Suites).
2. **`ss -lun`**: List all open UDP doors.
3. **`ss -ltnp`**: Check the ID badge (Process Name) of who is inside the room.

If a user complains "I can't connect to the website," your first step is to check if Suite 80 is open (`LISTEN`)!

