# port-forward

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-port-forward

Esha was a backend developer at a digital lending startup in Gurugram. The staging environment ran on a GKE cluster in Mumbai: a loan application API, a scoring worker, a RabbitMQ broker and a PostgreSQL database, all inside the cluster with no public access. On a Monday morning the QA team reported that every test loan in staging was stuck in *pending*. About 6,300 applications had piled up since Friday.

Esha needed two things quickly: a `psql` session on the staging database and a look at the RabbitMQ management page. A teammate suggested the shortcut used last quarter: change the Postgres Service to `type: LoadBalancer` for an hour. That shortcut had a history. The previous time, the public IP stayed up for three weeks, the logs showed around 14,000 failed login attempts from bots, and the security audit put it on the first page of its report.

Esha did not need a public IP. Esha needed a private path from one laptop to one Pod for twenty minutes. That is exactly what `kubectl port-forward` gives you, and this lesson shows how it works, where it is the right tool and where it is not.

![Map of this topic. A black header node, kubectl port-forward, points to a dashed box with six parts. What it does, a private tunnel to a Pod. How it works, via the API server. Syntax and targets, Pod, Service and Deployment. Safety rules, localhost, RBAC and TCP. Scripts and comparisons, versus Services. And interview questions, what they really ask.](../images/kubernetes-port-forward/1796029589639-227456678.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl port-forward Does

> 💡 **In one line**
> 
> `kubectl port-forward` opens a port on your own machine and tunnels every connection to it, through the Kubernetes API server, to a port inside one Pod, so you can reach a private app as if it ran on localhost.

Nothing in the cluster changes. No Service is created, no firewall rule is opened and no IP address becomes public. The tunnel lives inside the kubectl process on your laptop. Close the terminal, and it is gone.

That makes it the standard way to reach things that should never be public: a staging database, an admin page, a metrics endpoint, a message broker's dashboard, or a new build of your own service before you wire up any Ingress.

---

## 2. How the Tunnel Works

![How a port-forward connection travels, in two rows. Top row from left to right: psql on the laptop, connecting to localhost:15432. Then kubectl, which listens on that port and wraps the bytes. Then the API server, which carries the port-forward stream. An arrow goes down to the second row: the kubelet and container runtime, highlighted in yellow, which enter the Pod's network namespace. Then Postgres in the Pod on port 5432, shown in black.](../images/kubernetes-port-forward/1796029590492-353649832.png)

*Your laptop never talks to the Pod IP directly. Everything travels through the API server and the kubelet.*

- **kubectl:** listens on a local port, by default only on `127.0.0.1` and `::1`.
- **API server:** receives a request on the Pod's `portforward` subresource and upgrades it to a long lived stream. Recent versions use WebSockets for this; older ones used SPDY.
- **Kubelet and runtime:** on the Pod's Node connect the stream to the requested port inside the Pod's network namespace.

Because the path goes through the API server, port-forward works from anywhere you can run kubectl: home Wi Fi, a VPN, a CI runner. You never need a route to the Pod network. The flip side is that every byte crosses the API server, so it is fine for a database session and a poor choice for moving large amounts of traffic.

---

## 3. Syntax and Targets

The form is `kubectl port-forward TARGET [LOCAL_PORT:]REMOTE_PORT`. The outputs below are from the GKE staging cluster; your names will differ.

```bash
kubectl port-forward -n staging pod/postgres-0 5432:5432
```

*Forward local port 5432 to port 5432 in the Pod.*

```plaintext
Unable to listen on port 5432: Listeners failed to create with the following errors: [unable to create listener: Error listen tcp4 127.0.0.1:5432: bind: address already in use unable to create listener: Error listen tcp6 [::1]:5432: bind: address already in use]
error: unable to listen on any of the requested ports: [{5432 5432}]
```

Esha already ran Postgres locally for development, so port 5432 on the laptop was taken. The fix is to pick a different local port. Only the left side changes.

```bash
kubectl port-forward -n staging pod/postgres-0 15432:5432
```

```plaintext
Forwarding from 127.0.0.1:15432 -> 5432
Forwarding from [::1]:15432 -> 5432
Handling connection for 15432
```

The command stays in the foreground. Each new client connection prints a *Handling connection* line. Press Ctrl+C to close the tunnel.

| Target or form | Example | What happens |
|---|---|---|
| Pod | pod/postgres-0 15432:5432 | Tunnels to exactly that Pod |
| Service | svc/rabbitmq 15672:15672 | Picks one Pod behind the Service and maps the Service port to its targetPort |
| Deployment | deployment/loan-api 8080:8080 | Picks one Pod of the Deployment |
| Same port both sides | pod/postgres-0 5432 | Local and remote are both 5432 |
| Random local port | pod/postgres-0 :5432 | kubectl picks a free local port and prints it |
| Several ports | pod/loan-api-0 8080 9090 | Opens one tunnel per port in the same command |

> **Note**
> 
> Forwarding to a Service does not load balance. kubectl chooses one running Pod when the command starts and sticks to it. If that Pod is deleted or restarts, the session ends with `error: lost connection to pod` and you must run the command again.

---

## 4. Esha's Staging Investigation

With the database tunnel open in one terminal, Esha queried the stuck applications from a second one. The password came from `~/.pgpass`, not from the command line.

```bash
psql "host=127.0.0.1 port=15432 user=loans_ro dbname=loans" -c "select status, count(*) from loan_applications where created_at > now() - interval '3 days' group by status;"
```

```plaintext
  status  | count
----------+-------
 approved |  1842
 pending  |  6315
 rejected |   977
(3 rows)
```

Approvals had stopped on Friday evening. The scoring worker read jobs from RabbitMQ, so the queue was the next place to look. A third terminal opened the management UI.

```bash
kubectl port-forward -n staging svc/rabbitmq 15672:15672
```

*Then open http://localhost:15672 in the browser.*

The `loan-scoring` queue held 6,315 messages and had **0 consumers**. The scoring worker was running but connected to the wrong virtual host, because a config change on Friday had renamed it. Esha fixed the value in the Git repo, Argo CD rolled the worker, the consumer count went to 4 and the queue drained in about six minutes. No Service type was changed and nothing was ever exposed.

---

## 5. Safety Rules

- **Keep it on localhost:** the default listens only on your own machine. `--address 0.0.0.0` lets anyone on your network reach the Pod through your laptop. Use it only when you understand who is on that network.
- **RBAC controls it:** a user needs `get` on pods and `create` on `pods/portforward`. Production roles for developers often leave out the second one on purpose.
- **TCP only:** port-forward carries TCP. UDP services, such as DNS queries to a CoreDNS Pod, cannot be forwarded this way.
- **Idle tunnels close:** the kubelet closes idle streaming connections after a timeout, 4 hours by default, and some platforms set it shorter.
- **Low ports need root:** on Linux and macOS, binding a local port below 1024 usually needs elevated rights, so pick 8080 rather than 80.

---

## 6. Using port-forward in Scripts

Sometimes you want a tunnel for one job, such as taking a schema dump, and want it closed automatically. Run it in the background and kill it on exit.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="staging"
LOCAL_PORT=15432
LOG_FILE=$(mktemp)

kubectl port-forward -n "$NS" svc/postgres "${LOCAL_PORT}:5432" >"$LOG_FILE" 2>&1 &
PF_PID=$!
trap 'kill "$PF_PID" 2>/dev/null || true; rm -f "$LOG_FILE"' EXIT

for _ in $(seq 1 20); do
  if nc -z 127.0.0.1 "$LOCAL_PORT" 2>/dev/null; then
    break
  fi
  sleep 0.5
done

pg_dump "host=127.0.0.1 port=${LOCAL_PORT} user=loans_ro dbname=loans" \
  --schema-only --file=loans-schema.sql
echo "Schema saved to loans-schema.sql"
```

*schema-dump.sh: the trap closes the tunnel even if pg_dump fails.*

The wait loop matters. kubectl needs a moment to open the listener, and a script that connects instantly often fails with *connection refused*. `nc -z` checks that the port is open before the real work starts.

> 💡 **A tunnel is not a deployment**
> 
> If a script or a teammate depends on a port-forward staying up all day, the app needs a proper Service, and maybe an Ingress with authentication. port-forward is for one person, for a short time.

---

## 7. port-forward Compared With Other Ways In

![Decision for exposing an app, from top to bottom. A yellow question asks who needs to reach it. If only me, use kubectl port-forward, temporary and private, shown in black. If other Pods, use a ClusterIP Service, stable inside the cluster. If outside users, use an Ingress or a LoadBalancer Service, public and always on.](../images/kubernetes-port-forward/1796029591339-980052900.png)

*Pick the access method by who needs it, not by what is quickest to type.*

| Method | Who can reach it | Lifetime | Good for |
|---|---|---|---|
| kubectl port-forward | Only your machine | While the command runs | Debugging, admin pages, one off queries |
| kubectl proxy | Only your machine | While the command runs | Calling the Kubernetes API itself |
| ClusterIP Service | Pods inside the cluster | Until deleted | Service to service traffic |
| NodePort Service | Anyone who can reach a Node IP | Until deleted | Labs and simple setups |
| LoadBalancer or Ingress | The internet or a private network | Until deleted | Real user traffic |

---

## 8. Common Myths

**✅ Pros**

- Reality: the tunnel goes through the API server, so you never need a route to the Pod IP.
- Reality: a Service target picks one Pod and does not balance traffic.
- Reality: the tunnel ends when the command, the connection or the Pod ends.
- Reality: by default only your own machine can use the forwarded port.

**❌ Cons**

- Myth: port-forward needs a VPN into the Pod network.
- Myth: forwarding to a Service spreads requests across all Pods.
- Myth: once opened, the tunnel keeps running like a Service.
- Myth: port-forward exposes the app to your whole office.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a local port that is already taken | bind: address already in use | Pick another local port such as 15432 |
| Expecting it to survive a Pod restart | lost connection to pod, script breaks | Rerun it, or use a Service for anything lasting |
| Adding --address 0.0.0.0 casually | Others on the network reach the database | Stay on localhost unless truly needed |
| Changing a Service to LoadBalancer to debug | Public IP, bots, audit findings | Use port-forward for personal access |
| Connecting the instant the script starts it | Connection refused | Wait until the port is open |
| Forwarding a UDP port | It never works | Use a debug Pod inside the cluster |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does port-forward reach a Pod? | A stream through the API server to the kubelet, into the Pod network namespace |
| port-forward to a Service: is it load balanced? | No, one Pod is chosen and the session ends if it goes away |
| Why not use a LoadBalancer for debugging? | It is public, always on, costs money and needs cleanup |
| What RBAC does it need? | get on pods and create on pods/portforward |
| Can you forward UDP? | No, only TCP |

#### A weak answer and a strong one

> port-forward lets you access a pod from your local machine on a port.

> port-forward opens a local port and tunnels it through the API server and the kubelet into one Pod's network namespace, so nothing is exposed and no Service changes. Even with svc/ it picks a single Pod, so it is not load balanced and ends if that Pod restarts. I use it for staging databases and admin UIs, and access is controlled by the pods/portforward permission.

The strong answer covers the path, the single Pod behaviour and the security angle, which are the three things interviewers usually probe.

---

## 11. Try This Today

About 15 minutes on minikube or kind, free.

- **Start an app:** `kubectl create deployment web --image=nginx` and `kubectl expose deployment web --port=80`.
- **Forward to the Pod:** `kubectl port-forward deployment/web 8080:80`, then open `http://localhost:8080` and watch the *Handling connection* lines.
- **Forward to the Service:** stop it and run `kubectl port-forward svc/web :80`, and note the random local port kubectl prints.
- **Break it:** while the tunnel runs, delete the Pod with `kubectl delete pod -l app=web` and read the error.
- **Collide:** start two forwards on the same local port and read the bind error.

---

## 12. Key Takeaways

- `kubectl port-forward` opens a private tunnel from a local port to a port inside one Pod.
- Traffic goes through the API server and kubelet, so no Service, Ingress or public IP is needed.
- Service and Deployment targets still pick a single Pod, and the tunnel ends if that Pod goes away.
- Keep it on localhost, control it with the pods/portforward permission, and remember it is TCP only.
- Use it for personal, short lived access; anything lasting needs a Service or Ingress.
- Next up is **expose**, which creates a real Service for a Deployment or Pod in one command.
