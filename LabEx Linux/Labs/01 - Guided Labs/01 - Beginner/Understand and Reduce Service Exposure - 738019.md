# Understand and Reduce Service Exposure

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, Network Security, Network Connection Inspection, Attack Surface, IP Addressing, Service Control, Remediation Validation |
| Lab page | [https://labex.io/labs/linux-understand-and-reduce-service-exposure-738019](https://labex.io/labs/linux-understand-and-reduce-service-exposure-738019) |

> Limit a management listener to the local machine while preserving business access and testing both network paths.

## Steps

1. Introduction
2. Recognize the Two Service Entrances *(checked)*
3. Read the Listening Addresses *(checked)*
4. Test the Exposure Before Repair *(checked)*
5. Restrict and Apply the Management Address *(checked)*
6. Confirm Both Sides of the Boundary *(checked)*
7. Summary

---

## 1. Introduction

A service can reveal too much simply by accepting requests from the wrong audience. DeskLite has two entrances: a ticket service for users and a management service intended only for this machine. Both currently listen on every IPv4 interface.

You will learn what listening addresses and ports mean, inspect the running services, and narrow only the management entrance. Basic terminal navigation and the HTTP/configuration workflow from Your First DevSecOps Lab are enough; networking commands are introduced here.

## 2. Recognize the Two Service Entrances

In this step, you will distinguish the business entrance from the management entrance before changing either one.

A network **address** identifies an interface on a machine. A **port** selects a service at that address. Two services can share one machine while answering on different ports, just as two departments can share a street address but have different entrances.

Enter the prepared workspace:

```bash
cd /home/labex/project/exposure
```

Request the ticket service and the management service separately:

```bash
curl http://127.0.0.1:8080/tickets
```

The response contains the original ticket, with title `Printer offline`. This is the business feature that must remain available.

```bash
curl http://127.0.0.1:9090/admin
```

Expect `{"admin": "ready"}`, formatted across several lines. This is a management readiness response. Its simple content does not change who should be allowed to reach it.

Our boundary is:

```text
Ticket users   -> machine network address:8080 -> /tickets
Local operator -> 127.0.0.1:9090                  -> /admin
Other machines -> machine network address:9090 -> must not connect
```

`127.0.0.1` is the **loopback** address: a request sent there stays on the same machine. The diagram describes the intended boundary; it does not yet prove that the running service follows it.

*This step is checked by the lab.*

## 3. Read the Listening Addresses

In this step, you will connect the services you requested to the addresses on which they accept connections.

A service **listens** while it waits for incoming connections. Run `ss`, a tool that lists sockets, which are communication endpoints. The combined options `-ltn` mean show **listening** sockets, **TCP** connections, and **numeric** addresses and ports:

```bash
ss -ltn
```

Look in the `Local Address:Port` column for ports `8080` and `9090`. Other rows belong to the lab platform and are outside this task. You should find these address fragments; queue sizes and spacing can vary:

```text
0.0.0.0:8080
0.0.0.0:9090
```

`0.0.0.0` is a wildcard listening address: accept IPv4 connections arriving on any interface, including loopback and the machine's network interface. It is a server setting, not the destination you should type into `curl`.

Read the configuration:

```bash
cat service.conf
```

The `admin_host` setting is `0.0.0.0`. This explains the management row in `ss`. Restricting this listener will reduce the service's **exposure**, the network paths through which it can be reached.

We want `127.0.0.1:9090` for management, while the business listener remains `0.0.0.0:8080`. Changing both would also block the intended users. A listening address describes local behavior; actual reachability can additionally depend on routing and firewalls. Next you will test the relevant paths directly.

*This step is checked by the lab.*

## 4. Test the Exposure Before Repair

In this step, you will prove that the unwanted access path currently works, so you can compare it with the repaired state.

The machine also has a non-loopback network address. `hostname -I` lists its assigned addresses; capital `I` matters:

```bash
hostname -I
```

The address varies between lab sessions. It is different from `127.0.0.1`. You do not need to copy it into a configuration file.

The course provides `probe.sh` to request three known paths using the actual IPv4 network address. `bash` runs the helper; it does not change settings:

```bash
bash probe.sh
```

Expect these result labels and statuses, each followed by the URL tested:

```text
Local admin: 200 (...)
Non-loopback admin: 200 (...)
Non-loopback business: 200 (...)
```

`200` means an HTTP request succeeded. The second result is the unwanted path: management accepts a request addressed to the non-loopback interface. The third result is the business path we must preserve.

This probe runs inside the same lab machine but uses its real network interface address. It tests the listening boundary without needing another machine. It does not prove reachability from the public Internet or test a production firewall.

If the second result is already `unreachable` before any edit, the baseline is not as expected. Restart using `bash restart.sh` and retry before continuing. A failed connection caused by a broken baseline would not prove that your repair worked.

*This step is checked by the lab.*

## 5. Restrict and Apply the Management Address

In this step, you will change only the management listening address and apply the saved configuration.

The required audience is a local operator. The loopback address meets that need without accepting management connections addressed to other interfaces.

Open the supplied configuration:

```bash
nano service.conf
```

Replace only the value of `admin_host` with `127.0.0.1`. Preserve the heading and comment. Save with **Ctrl+O**, **Enter**, then exit with **Ctrl+X**. Read the saved file:

```bash
cat service.conf
```

Expect:

```ini
[service]
## Address on which the management service accepts connections.
admin_host = 127.0.0.1
```

Apply the setting using the supplied restart script, as in the first lab:

```bash
bash restart.sh
```

Expect `DeskLite services restarted.` The restart applies the management setting and also brings the original business service back up. Saving a file alone does not change a process that has already read its settings.

Inspect the listeners again:

```bash
ss -ltn
```

Management should now show `127.0.0.1:9090`; business should still show `0.0.0.0:8080`. If management is still on the wildcard address, recheck the saved setting and restart. If startup fails, restore the exact heading and setting name above.

You have changed a network boundary without changing application code. The step check also exercises the live connection paths, so a correct file with an old process will not pass.

*This step is checked by the lab.*

## 6. Confirm Both Sides of the Boundary

In this step, you will confirm that local management still works, non-loopback management is closed, and business access survives another restart.

Run the same probe used before the repair:

```bash
bash probe.sh
```

Now expect:

```text
Local admin: 200 (...)
Non-loopback admin: unreachable (...)
Non-loopback business: 200 (...)
```

Here, `unreachable` is the expected successful security outcome. The helper prints that label when it cannot obtain an HTTP response. It then continues to the business check. A refusal would be a problem on the business path, so always interpret the label together with the path being tested.

Check the saved configuration survives another restart:

```bash
bash restart.sh
```

```bash
bash probe.sh
```

Expect the same three results. Finally, read the actual business data:

```bash
curl http://127.0.0.1:8080/tickets
```

The original ticket should remain. A closed port alone is insufficient: stopping the whole application would also close it but would break the users' feature.

Compare the final listeners and requests with the boundary diagram from step 1. No report file is needed. This verification establishes an IPv4 loopback binding for this teaching service; it is not a substitute for authentication or a production network review.

*This step is checked by the lab.*

## 7. Summary

You connected listening addresses to their intended audience, limited management to loopback, and tested the saved configuration against live behavior. Local administration and the original business feature remained available while the unwanted network path was closed.

