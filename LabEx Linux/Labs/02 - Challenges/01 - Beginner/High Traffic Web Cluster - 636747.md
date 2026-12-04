# High Traffic Web Cluster

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, Terminal File Editing, Service Control, Elevated Privileges, File Viewing, Process Inspection, Process Signals, Shell Loops, Detached Command Execution, Directory Navigation |
| Lab page | [https://labex.io/labs/high-traffic-web-cluster-636747](https://labex.io/labs/high-traffic-web-cluster-636747) |

> In this challenge, you will configure HAProxy to load balance traffic across three web servers and ensure high availability using health checks.

## Steps

1. Introduction
2. Configure Balancing *(checked)*
3. Enable Health Checks *(checked)*
4. Simulate Failure *(checked)*
5. Verify Failover *(checked)*
6. Verify Recovery *(checked)*
7. Summary

---

## 1. Introduction

You have just joined a fast-growing tech startup as a Junior Site Reliability Engineer (SRE). The company's flagship application is currently running on a single server, and with the upcoming "Flash Sale" event, the traffic is expected to triple.

The engineering lead has tasked you with a critical mission: **Scale out the architecture.**

Your goal is to place a Load Balancer in front of a cluster of three web servers. This will distribute the incoming traffic evenly and, more importantly, ensure that if one server crashes, the users won't experience any downtime. You will be using **HAProxy**, a high-performance TCP/HTTP load balancer, to achieve this.

Are you ready to build a high-availability cluster?

## 2. Configure Balancing

The backend web servers are already running on ports `8001`, `8002`, and `8003` on `127.0.0.1`. You can verify this by running `curl 127.0.0.1:8001`.

Your first task is to configure HAProxy to listen on port `80` and distribute traffic to these three servers using the **Round Robin** algorithm. This algorithm cycles through the servers in order, ensuring an equal distribution of requests.

### Tasks

Edit `/etc/haproxy/haproxy.cfg` so HAProxy listens on port `80` and balances traffic across the three backend servers with the `roundrobin` algorithm, then restart the service.

### Requirements

- Define a `frontend` that binds to `*:80`.
- Connect that frontend to a backend section.
- Define a backend that uses `balance roundrobin`.
- Add backend server entries for `127.0.0.1:8001`, `127.0.0.1:8002`, and `127.0.0.1:8003`.
- Restart HAProxy after saving the configuration.

### Examples

When you check the output of `curl localhost` multiple times, you should see the responses cycling:

```plaintext
Response from Server 1
Response from Server 2
Response from Server 3
Response from Server 1
...
```

### Hints

<details>
<summary>Editing the Configuration</summary>

You can use `sudo nano /etc/haproxy/haproxy.cfg` to edit the file.

</details>

<details>
<summary>Configuration Structure</summary>

You need a `frontend` section that points to a backend with `default_backend`, and a `backend` section that contains one `server` line for each application server.

</details>

<details>
<summary>Restarting the Service</summary>

Use `sudo service haproxy restart` to apply your changes.

</details>

*This step is checked by the lab.*

## 3. Enable Health Checks

Great! The traffic is now being distributed. However, if one of the servers goes down, HAProxy will still try to send traffic to it, resulting in errors for your users.

To prevent this, you need to enable **Health Checks**. HAProxy can periodically check if a backend server is available. If a server fails the check, HAProxy will automatically remove it from the rotation.

### Tasks

Update the backend server definitions in `/etc/haproxy/haproxy.cfg` so each backend uses health checks every 2000 milliseconds, then restart HAProxy.

### Requirements

- Add health checks to all three backend server lines.
- Each server line must include `check`.
- Each server line must include `inter 2000`.
- Restart HAProxy after saving the configuration.

### Examples

Checking your configuration with `cat /etc/haproxy/haproxy.cfg` should show lines similar to:

```plaintext
server server1 127.0.0.1:8001 check inter 2000
...
```

### Hints

<details>
<summary>Adding Parameters</summary>

Keep the existing server definitions and extend them with the extra health-check parameters at the end of each line.

</details>

<details>
<summary>Validation</summary>
Always verify your config syntax with `haproxy -c -f /etc/haproxy/haproxy.cfg` before restarting.
</details>

*This step is checked by the lab.*

## 4. Simulate Failure

Now that health checks are configured, it's time to test the system's resilience. You need to simulate a crash of one of the web servers.

In a real scenario, a server might crash due to a software bug or hardware failure. Here, we will manually stop the process for **Server 1**.

### Tasks

Stop only the backend web server that is listening on port `8001`, and confirm that port `8001` no longer accepts connections.

### Requirements

- Stop only Server 1, which listens on port `8001`.
- Do not stop HAProxy.
- Do not stop the servers on ports `8002` or `8003`.
- Confirm that port `8001` is no longer listening after you stop the process.

### Examples

After stopping the server, connecting directly to it should fail:

```bash
curl 127.0.0.1:8001
## Output: curl: (7) Failed to connect to 127.0.0.1 port 8001: Connection refused
```

### Hints

<details>
<summary>Finding the PID</summary>

The setup script saved the Python server PIDs in files under `~/project`. Use the file for Server 1 if you want the quickest way to identify the correct process.

</details>

<details>
<summary>Killing the Process</summary>

Use a command that targets only the process bound to port `8001`.

</details>

*This step is checked by the lab.*

## 5. Verify Failover

With Server 1 down, HAProxy's health checks should detect the failure within approximately 2 seconds (since we set `inter 2000`).

Now you need to verify that the load balancer has successfully removed the failed node from the rotation. If the configuration is correct, users should never see an error page; they should only be served by Server 2 and Server 3.

### Tasks

Send repeated requests to the load balancer on port `80` and confirm that HAProxy serves traffic only from Server 2 and Server 3 after Server 1 fails.

### Requirements

- Use `curl` to test the load balancer through `localhost` on port `80`.
- Send enough requests to observe more than one backend response.
- Confirm that the load balancer still responds successfully.
- Confirm that `Response from Server 1` does not appear in the output.

### Examples

Sending requests repeatedly should produce:

```plaintext
Response from Server 2
Response from Server 3
Response from Server 2
...
```

Server 1 should be completely absent.

### Hints

<details>
<summary>Testing Loop</summary>

A short shell loop is a convenient way to make repeated requests and compare the responses.

</details>

*This step is checked by the lab.*

## 6. Verify Recovery

The engineering team has fixed the issue with Server 1! It's time to bring it back online.

HAProxy should automatically detect that the server is healthy again and add it back to the load balancing rotation without any manual intervention on the load balancer side.

### Tasks

Start the web server on port `8001` again, wait for HAProxy health checks to mark it healthy, and confirm that Server 1 appears in the load-balanced responses.

### Requirements

- Start the server on port `8001`.
- Serve files from `~/project/web1`, matching the original setup.
- Wait long enough for HAProxy to detect the server as healthy again.
- Confirm that requests sent to the load balancer eventually include `Response from Server 1`.

### Examples

After restoration, `curl http://localhost` should eventually return:

```plaintext
Response from Server 1
```

### Hints

<details>
<summary>Restarting the Server</summary>

Reuse the same Python HTTP server pattern from the setup script: same port and same document root.

</details>

*This step is checked by the lab.*

## 7. Summary

Congratulations! You have successfully built a High Availability Web Cluster.

In this challenge, you learned how to:

- **Configure HAProxy** to load balance traffic using the Round Robin algorithm.
- **Implement Health Checks** to automatically monitor backend server status.
- **Simulate Failures** to test the resilience of your architecture.
- **Verify Automatic Failover** and recovery.

This architecture is the foundation of modern, reliable web applications. By decoupling the frontend traffic from specific backend servers, you ensure that your application can withstand failures and scale horizontally to meet demand.

