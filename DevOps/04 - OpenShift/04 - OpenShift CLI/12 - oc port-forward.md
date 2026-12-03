# oc port-forward

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-port-forward

Rehan is a backend engineer at a lending startup in Mumbai. On the last working day of the month, finance asked a simple question: why were 4,200 loan applications still sitting in *PENDING_KYC*, and how many were older than seven days? The answer lived in a PostgreSQL database running inside the company's OpenShift cluster, and that database had no route and no public address, as it should.

The last time somebody needed the same numbers, a teammate changed the database service to type LoadBalancer "just for the afternoon". It stayed that way for three weeks. The security team found it when the database logs showed over 9,000 failed login attempts from IP addresses all over the world. Nothing was breached, but the post incident review took two days. Rehan needed the query results by 6 PM, and did not want to be the subject of the next review.

![Map of this topic. A black header node reads oc port-forward and points to six parts. What it does, a private tunnel to a pod. How it works, from the API server to the kubelet. Everyday syntax, for pods, services and local ports. Services and ports, port versus targetPort. Rehan's database task, with no public endpoint. Interview questions, what they really ask.](../images/openshift-oc-port-forward/1796027346571-44306659.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc port-forward Actually Does

> 💡 **In one line**
> 
> `oc port-forward` opens a temporary, private tunnel from a port on your own machine to a port on a pod in the cluster, so tools on your laptop can talk to it as if it were running on localhost.

`oc port-forward` is the OpenShift CLI version of `kubectl port-forward`, with the same flags. While it runs, anything that connects to the local port, such as `psql`, a browser or `curl`, is carried through the tunnel to the pod. When you press Ctrl+C, the tunnel is gone. Nothing in the cluster changes: no new service, no route, no firewall rule.

That is the whole point. You get access for exactly as long as you need it, only from your own machine, and only if your OpenShift user is allowed to reach that pod. The database stays as private as it was before you started.

> A route opens a door for everyone. A port forward lends you a key for ten minutes.

---

## 2. How It Works Under the Hood

The tunnel is not a direct network path from your laptop to the pod. Your laptop usually cannot reach pod IPs at all. Instead, the traffic rides on the same connection you already have to the API server.

![Path of a port forward from top to bottom. psql on your laptop connects to 127.0.0.1 port 15432. A yellow node shows oc port-forward listening on that local port. The API server checks the pods/portforward permission. The kubelet on the node opens a stream to the pod. A black node at the bottom shows the pod network namespace with Postgres on port 5432.](../images/openshift-oc-port-forward/1796027347503-506096718.png)

*Traffic travels from a local port through the API server and the kubelet into the pod's own network namespace.*

- **Permission:** the API server checks the `pods/portforward` subresource. The built in *edit* and *admin* roles include it, and *view* does not.
- **TCP only:** port forwarding carries TCP. UDP services such as some DNS or metrics agents cannot be reached this way.
- **Inside the pod:** the connection arrives on the pod's own localhost, so the app must be listening on the port you name.
- **Not built for bulk:** every byte passes through the API server and kubelet, so it is fine for queries and admin pages but slow for copying gigabytes.

---

## 3. The Basic Syntax

The pattern is `oc port-forward TARGET LOCAL:REMOTE`. The outputs below are from `oc` 4.17 on a MacBook; your pod names will differ.

#### To a pod

```bash
oc port-forward pod/loans-db-0 15432:5432 -n lending-prod
```

*Local port 15432 goes to port 5432 in the pod. The command stays in the foreground until you press Ctrl+C.*

```plaintext
Forwarding from 127.0.0.1:15432 -> 5432
Forwarding from [::1]:15432 -> 5432
Handling connection for 15432
```

A new *Handling connection* line appears every time a client connects. It is a quick way to confirm that your tool really went through the tunnel.

#### To a service or deployment

```bash
oc port-forward svc/loans-db 15432:5432
oc port-forward deployment/loans-api 8080:8080
oc port-forward svc/loans-api :80
```

*With a service or deployment, oc picks one running pod behind it. A leading colon asks for a free random local port.*

```plaintext
Forwarding from 127.0.0.1:53817 -> 8080
Forwarding from [::1]:53817 -> 8080
```

#### Several ports at once

```bash
oc port-forward pod/loans-api-6c8d7b9f5-x2v7k 8080:8080 9090:9090
```

*One tunnel for the app and one for its metrics endpoint.*

> **Note**
> 
> Choose a local port above 1024, such as 15432 instead of 5432. Low ports need admin rights on Linux and macOS, and a local Postgres may already be using 5432 on your laptop.

---

## 4. Services, port and targetPort

When you forward to a service, you give the *service* port, and oc translates it to the container port using the service definition. This catches people out when the two numbers differ.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: loans-api
  namespace: lending-prod
spec:
  selector:
    app: loans-api
  ports:
    - name: http
      port: 80
      targetPort: 8080
```

*Clients inside the cluster call loans-api on port 80, and the service sends that to port 8080 in the pods.*

```bash
oc port-forward svc/loans-api 8080:80
curl -s http://localhost:8080/actuator/health
```

*Local 8080 maps to service port 80, which oc resolves to targetPort 8080 in the chosen pod.*

```plaintext
{"status":"UP"}
```

One important detail: forwarding to a service does not load balance. oc resolves the service to one pod when the command starts, and every connection goes to that pod. If that pod is deleted or restarted, the tunnel breaks with a *lost connection to pod* error and you have to start it again.

---

## 5. Flags and Behaviour Worth Knowing

| Flag or behaviour | What it means | When it matters |
|---|---|---|
| LOCAL:REMOTE | Local port first, pod port second | Always; reversing them is the most common slip |
| :REMOTE | Pick a free random local port | Scripts where fixed ports may be busy |
| --address | Local addresses to listen on, localhost by default | Leave it alone; 0.0.0.0 shares the tunnel with your whole network |
| --pod-running-timeout | How long to wait for a running pod, 1 minute by default | Forwarding to a deployment that is still starting |
| -n NAMESPACE | Project to look in | When your current project is a different one |
| Foreground process | Holds the terminal until Ctrl+C | Use a second terminal, or run it in the background in scripts |

If the local port is already taken, oc tells you clearly and exits.

```plaintext
Unable to listen on port 5432: Listeners failed to create with the following errors: [unable to create listener: Error listen tcp4 127.0.0.1:5432: bind: address already in use unable to create listener: Error listen tcp6 [::1]:5432: bind: address already in use]
error: unable to listen on any of the requested ports: [{5432 5432}]
```

---

## 6. Port Forward Compared With Other Ways In

| Option | Who can reach it | Lifetime | Good for |
|---|---|---|---|
| oc port-forward | Only the person running it, from their machine | Until Ctrl+C | Databases, admin UIs, quick debugging |
| Service (ClusterIP) | Other pods inside the cluster | Until deleted | App to app traffic |
| Route | Anyone who can reach the router, usually the internet | Until deleted | Websites and public APIs |
| LoadBalancer service | Anyone who can reach the cloud load balancer | Until deleted | Non HTTP traffic that must be public |
| oc exec | Only you, but no local tools | One command or shell | Checks from inside the pod |

![Decision flow. A black decision asks who needs to reach it. If just you, for now, a yellow node says use oc port-forward, a private and temporary tunnel. If other pods need it, a white node says use a Service, a stable name inside the cluster. If users outside need it, a white node says use a Route, a public HTTPS hostname.](../images/openshift-oc-port-forward/1796027348492-617200861.png)

*Match the access method to the audience. A temporary personal need never justifies a permanent public endpoint.*

---

## 7. Rehan's Task, Done Properly

Here is how Rehan answered finance without touching the database's exposure at all. The whole task took about fifteen minutes.

1. **Log in and switch project:** `oc login` with a personal account, then `oc project lending-prod`.
2. **Check the service:** `oc get svc loans-db` shows type ClusterIP on port 5432, private as expected.
3. **Open the tunnel:** `oc port-forward svc/loans-db 15432:5432` in a second terminal.
4. **Use a read only database user:** connect psql to 127.0.0.1 port 15432 as `report_ro`, with the password in `~/.pgpass`, not on the command line.
5. **Run the queries:** counts by status, then the PENDING_KYC applications older than seven days.
6. **Close it:** Ctrl+C. Nothing is left open in the cluster.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:?usage: stuck-loans.sh NAMESPACE}"
log=$(mktemp)
oc port-forward -n "$ns" svc/loans-db 15432:5432 > "$log" 2>&1 &
pf_pid=$!
trap 'kill "$pf_pid" 2>/dev/null || true; rm -f "$log"' EXIT
for _ in $(seq 1 20); do
  grep -q "Forwarding from" "$log" && break
  sleep 0.5
done
psql "host=127.0.0.1 port=15432 dbname=loans user=report_ro" \
  -c "SELECT status, count(*) FROM applications GROUP BY status ORDER BY 2 DESC;"
```

*stuck-loans.sh starts the tunnel in the background, waits until it is ready, runs the query and always closes the tunnel on exit, even if psql fails.*

```plaintext
    status     | count
---------------+--------
 APPROVED      | 118204
 PENDING_KYC   |   4213
 REJECTED      |   2987
 DISBURSED     |   1642
(4 rows)
```

> 💡 **What changed**
> 
> Rehan got the same data the teammate got three weeks earlier, but the database never had a public address, not even for a minute. Access depended on Rehan's own OpenShift login and ended with Ctrl+C. Security had nothing to review.

Finance had the numbers by 4:30 PM. The follow up query showed 1,860 applications stuck for more than seven days, all waiting on one KYC vendor callback, which turned into a separate ticket for the integrations team.

---

## 8. Common Myths

**✅ Pros**

- Reality: a port forward changes nothing in the cluster and ends with Ctrl+C.
- Reality: forwarding to a service sends every connection to one pod.
- Reality: by default it listens only on localhost, not on your network.
- Reality: it carries TCP only, through the API server, and suits small traffic.

**❌ Cons**

- Myth: port forwarding exposes the pod to the internet.
- Myth: forwarding to a service load balances across all pods.
- Myth: teammates on the office Wi-Fi can use your tunnel too.
- Myth: it is a fast way to move large data or UDP traffic.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reversing the ports | You connect to the wrong local port and get refused | Remember LOCAL:REMOTE, laptop first |
| Using local port 5432 or 80 | Clashes with local services or needs admin rights | Use a high port such as 15432 or 8080 |
| Adding --address 0.0.0.0 | Anyone on your network can reach the database | Keep the default localhost |
| Forwarding the targetPort to a service | The port does not exist on the service and oc errors | Give the service port, or forward to the pod directly |
| Leaving tunnels running in old terminals | Ports stay busy and access lingers | Close with Ctrl+C, use trap in scripts |
| Exposing a database with a route or LoadBalancer for a quick query | A private system becomes public and gets scanned | Use port-forward for personal, temporary access |

---

## 10. Interview Questions on This Topic

Port forwarding usually comes up as "how would you connect to a database running in the cluster?"

| Question | What a strong answer includes |
|---|---|
| How do you connect to a database in OpenShift from your laptop? | oc port-forward to the service or pod, high local port, read only user, close when done |
| How does port-forward reach the pod? | Through the API server and kubelet, pods/portforward permission, into the pod's network namespace |
| Does port-forward to a service load balance? | No, it picks one pod; if that pod dies the tunnel breaks |
| Port-forward versus a route? | Private, temporary, per user versus public, permanent, for everyone |
| Why might port-forward be blocked in production? | Teams remove the pods/portforward permission and use bastions or approved access |

#### A weak answer and a strong one

> I would expose the database with a route so I can connect to it.

> I would keep the database private and run oc port-forward svc/db 15432:5432, then connect psql to localhost with a read only user. The tunnel goes through the API server and kubelet, needs the pods/portforward permission and ends when I press Ctrl+C. It picks one pod, so for a replicated database I would target the primary pod directly. I used exactly this to pull month end loan numbers without opening anything to the internet.

The second answer keeps the system private, explains the mechanism and the one pod limit, and ends with real use. That combination is what interviewers listen for.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. Plan about 15 minutes.

- **Start an app:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24` and `oc expose deployment web --port=80 --target-port=8080`.
- **Forward to the pod:** `oc port-forward deployment/web 18080:8080`, then open http://localhost:18080 in a browser and watch the Handling connection lines.
- **Forward to the service:** stop it and run `oc port-forward svc/web 18080:80`. Notice you give the service port this time.
- **Break it on purpose:** while the forward runs, delete the pod in another terminal and read the error.
- **Clean up:** `oc delete deployment,service web`.

---

## 12. Key Takeaways

- oc port-forward opens a private, temporary tunnel from a local port to a pod port.
- Traffic goes through the API server and kubelet, needs pods/portforward and carries TCP only.
- The order is LOCAL:REMOTE; for a service, REMOTE is the service port.
- A forward to a service picks one pod and breaks if that pod goes away.
- Keep the default localhost address and never make a system public for a quick personal task.
- Next up is **oc cp**, which copies files between your machine and a container, for when you need the data itself and not a connection.
