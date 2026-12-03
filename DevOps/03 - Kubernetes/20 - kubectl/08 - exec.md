# exec

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-exec

Saanvi was a platform engineer at a payments startup in Pune. One Tuesday at 11:40 AM, a routine ConfigMap change went out and the `payments-api` pods started returning HTTP 500 for every UPI collect request. The logs said only *connection refused*. Nothing else.

Saanvi did what many people do. The team added debug logging, rebuilt the image and redeployed. Each cycle took about 8 minutes, and it took three cycles and 50 minutes to see the real cause: the database host in the pod's environment pointed to an old server that had been shut down the week before. Around 2,400 payments failed in that window. Later a senior engineer showed Saanvi that one command could have read that variable from inside the running pod in five seconds. That command is `kubectl exec`.

![Map of this topic. At the top is kubectl exec. Below it are six parts: what exec does, run a command in a container. Real checks for env, DNS, files and health. The flags, -it, -c, -n and the double dash. Saanvi's payment outage, a wrong DB host. How it connects, from the API server to the kubelet. And interview questions, what they really ask.](../images/kubernetes-exec/1796029362186-385627625.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl exec Actually Does

> 💡 **In one line**
> 
> kubectl exec runs a command inside a container that is already running, so you can see the pod's files, environment and network exactly as the application sees them.

It is the Kubernetes version of `docker exec`. Nothing new is created. There is no new pod and no new container. kubectl asks the cluster to start one extra process inside the existing container, streams its output back to your terminal, and returns its exit code.

That makes exec the fastest way to answer questions like: which environment variables did the app really get, which config file is mounted, can this pod resolve the database name, and does the app answer on its own port.

```bash
kubectl exec payments-api-6c8d9b7f4-2xkqp -n payments -- printenv DB_HOST
```

*Run one command and print the result. Everything after `--` is the command that runs inside the container.*

```plaintext
postgres-old.db.svc.cluster.local
```

That single line would have ended Saanvi's outage in the first minute.

---

## 2. The Flags You Will Use Every Day

| Flag | What it does | When you need it |
|---|---|---|
| -i, --stdin | Keeps stdin open and sends your input to the process | Interactive shells, piping a file in |
| -t, --tty | Gives the process a terminal | Shells, so prompts and line editing work |
| -c, --container | Picks the container in a multi container pod | Pods with sidecars like istio-proxy |
| -n, --namespace | Picks the namespace | Almost always outside default |
| -- | Ends kubectl flags; the rest is the command | Every time, so flags are not confused |

#### An interactive shell

```bash
kubectl exec -it payments-api-6c8d9b7f4-2xkqp -n payments -c app -- sh
```

*`-it` together gives you a live shell. Use `bash` if the image has it; many slim images only have `sh`.*

#### Exec into a Deployment without copying a pod name

```bash
kubectl exec -it deploy/payments-api -n payments -- sh
```

*kubectl picks one pod of the Deployment for you. Handy, but you do not choose which one.*

#### Which container did I land in?

If a pod has more than one container and you skip `-c`, kubectl uses the default container and tells you. The outputs in this lesson are from a kind cluster on Kubernetes 1.31; your pod names will differ.

```plaintext
Defaulted container "app" out of: app, istio-proxy, istio-init (init)
```

Teams can set the `kubectl.kubernetes.io/default-container` annotation on the pod template so the right container is always picked.

> **Note**
> 
> Always put `--` before the command. The old form without it was deprecated, and recent kubectl versions reject it. The double dash also stops flags like `-l` in `ls -l` from being read as kubectl flags.

---

## 3. How exec Reaches the Container

![Flow of kubectl exec in two rows. Top row: you run kubectl exec -it. The API server, highlighted in yellow, checks RBAC on the pods/exec subresource. It then connects to the kubelet on the Pod's node. Bottom row: the container runtime starts the process. The process runs inside the container with the same files, network and resource limits.](../images/kubernetes-exec/1796029364332-185442156.png)

*exec is a streaming connection through the API server to the node, not an SSH session.*

kubectl sends a request to the `exec` subresource of the pod. The API server checks your permissions, then opens a streaming connection to the kubelet on that node. Recent kubectl versions use WebSockets for this; older ones used SPDY. The kubelet asks the container runtime, usually containerd, to start your command inside the container's namespaces.

- **Same view as the app:** the process sees the container's file system, environment variables, mounted Secrets and network.
- **Same limits:** it runs inside the container's cgroup, so a heavy command uses the container's CPU and memory limits.
- **No SSH needed:** you never log in to the node, and nodes do not need port 22 open.
- **Audited:** every exec call goes through the API server, so audit logs can record who ran it.

Access is controlled by RBAC on `pods/exec`. Here is a Role that lets an on call group exec into pods in one namespace.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: oncall-exec
  namespace: payments
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list"]
  - apiGroups: [""]
    resources: ["pods/exec"]
    verbs: ["create", "get"]

```

*oncall-exec.yaml: `create` on pods/exec is the classic permission, and `get` covers WebSocket based clients. Being able to exec is close to full access to the app's secrets, so grant it carefully.*

```bash
kubectl auth can-i create pods/exec -n payments --as=saanvi@example.com
```

*Check whether a user may exec before an incident, not during one.*

```plaintext
yes
```

---

## 4. Checks You Will Actually Run

#### What environment did the app get?

```bash
kubectl exec deploy/payments-api -n payments -- sh -c 'env | grep ^DB_ | sort'
```

*`sh -c` runs the pipe inside the container. Without it, `| grep` would run on your laptop.*

```plaintext
DB_HOST=postgres-old.db.svc.cluster.local
DB_NAME=payments
DB_PORT=5432
```

#### Is the mounted config what you expect?

```bash
kubectl exec deploy/payments-api -n payments -- ls -l /etc/payments
```

```plaintext
total 0
lrwxrwxrwx    1 root     root            23 Nov 30 06:10 application.yaml -> ..data/application.yaml
```

ConfigMap volumes show up as symlinks into a `..data` folder. That is how the kubelet swaps in new versions.

#### Can the pod resolve and reach the database?

```bash
kubectl exec deploy/payments-api -n payments -- cat /etc/resolv.conf
kubectl exec deploy/payments-api -n payments -- nslookup postgres-old.db.svc.cluster.local
```

*If the image has no `nslookup`, that is a sign to use `kubectl debug` with a tools image instead.*

```plaintext
search payments.svc.cluster.local svc.cluster.local cluster.local
nameserver 10.96.0.10
options ndots:5

Server:		10.96.0.10
Address:	10.96.0.10:53

** server can't find postgres-old.db.svc.cluster.local: NXDOMAIN
```

#### Does the app answer on its own port?

```bash
kubectl exec deploy/payments-api -n payments -- wget -qO- http://localhost:8080/actuator/health
```

```plaintext
{"status":"DOWN","components":{"db":{"status":"DOWN"}}}
```

#### Exit codes come back to you

kubectl exec returns the exit code of the command, so it works in scripts. A failing command prints `command terminated with exit code 1` and kubectl itself exits with 1.

---

## 5. exec Compared With Its Neighbours

![Decision for looking inside a Pod. At the top is need to look inside a Pod. Three branches: running and has a shell, highlighted in yellow, so use kubectl exec to inspect env, files and network live. Running but no shell because it is a distroless image, so use kubectl debug with an ephemeral container. Keeps crashing, so there is nothing to exec into, and you use kubectl logs with --previous.](../images/kubernetes-exec/1796029365495-96394459.png)

*exec needs a running container that has the tool you want to run.*

| Command | What it does | Works when |
|---|---|---|
| kubectl exec | Runs a process in an existing container | Container is running and has the binary |
| kubectl debug | Adds an ephemeral container with your own tools | Image is distroless or missing tools |
| kubectl logs | Reads what the app printed | Always, including the last crash with --previous |
| kubectl attach | Connects to the main process's stdin and stdout | The main process reads input |
| kubectl cp | Copies files in or out (uses tar through exec) | The image has tar |

If the image has no shell, exec fails with a message ending in `executable file not found in $PATH`. That is not a cluster problem. The binary simply is not in the image.

---

## 6. Saanvi's Outage, Replayed Properly

A month later a similar change hit the refunds service. This time Saanvi had a short runbook, and the fix took 6 minutes.

1. **Confirm the symptom:** `kubectl logs deploy/refunds-api -n payments --tail=20` shows connection errors.
2. **Read the real environment:** exec `printenv` for the DB variables in one pod.
3. **Check every pod, not one:** run the script below, because `deploy/` only picks a single pod.
4. **Test DNS and the port:** `nslookup` and a health call from inside the pod.
5. **Fix the source:** correct the ConfigMap in Git and roll the Deployment. Never edit files inside the container as the fix.
6. **Verify:** the health endpoint returns `UP` and the error rate drops to zero.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:-payments}"
app="${2:-refunds-api}"

kubectl get pods -n "$ns" -l app="$app" -o name | while read -r pod; do
  host=$(kubectl exec -n "$ns" "$pod" -c app -- printenv DB_HOST)
  printf '%s %s\n' "$pod" "$host"
done

```

*check-db-host.sh: prints the DB host each pod really has. A mix of old and new values means a rollout is still in progress.*

```plaintext
pod/refunds-api-5f7c9d6b8-8wq2m postgres-old.db.svc.cluster.local
pod/refunds-api-5f7c9d6b8-kx4tz postgres-old.db.svc.cluster.local
pod/refunds-api-5f7c9d6b8-r9n6v postgres-old.db.svc.cluster.local
```

> 💡 **What changed**
> 
> The bug was the same kind of bug. What changed was looking at the running pod directly instead of guessing through redeploys. exec answered the question in seconds, and the actual fix still went through Git.

---

## 7. Common Myths

**✅ Pros**

- Reality: exec starts a process inside the existing container; no new pod or container is created.
- Reality: anything you change inside the container is lost when the pod restarts.
- Reality: exec goes through the API server and kubelet, so nodes need no SSH access.
- Reality: exec permission is powerful, because it exposes the app's secrets and files.

**❌ Cons**

- Myth: kubectl exec creates a new debug pod next to the app.
- Myth: fixing a file inside the container with exec is a real fix.
- Myth: exec works by opening an SSH session to the node.
- Myth: exec is harmless, so everyone can have it in production.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Piping without sh -c | grep or the redirect runs on your laptop, not in the pod | Wrap the whole pipeline in sh -c '...' |
| Forgetting -c in sidecar pods | You land in the default container and inspect the wrong thing | Pass -c app every time |
| Patching files inside the container | The fix vanishes on the next restart or rollout | Change the image, ConfigMap or Secret instead |
| Running heavy commands like a big find or dump | It uses the container's memory and can get it OOMKilled | Keep commands light or use a separate debug pod |
| Trusting one pod from deploy/ | Other pods may differ during a rollout | Loop over all pods with a label selector |

---

## 9. Interview Questions on This Topic

exec questions are usually part of a debugging scenario: a pod is up but misbehaving, what do you do?

| Question | What a strong answer includes |
|---|---|
| What does kubectl exec do? | Runs a process in a running container through the API server and kubelet |
| Why -it and why --? | -i for stdin, -t for a terminal, -- separates kubectl flags from the command |
| How do you exec into one container of many? | -c container name, or the default-container annotation |
| The image has no shell. Now what? | kubectl debug with an ephemeral container and a tools image |
| How do you limit who can exec? | RBAC on the pods/exec subresource, plus audit logging |

#### A weak answer and a strong one

> kubectl exec is used to go inside the pod and run commands, like SSH.

> kubectl exec asks the API server to start a process in a running container, and the kubelet and container runtime run it in the container's namespaces, so I see the same env, mounts and network as the app. I use -it for a shell, -c to pick a container, and sh -c when I need a pipe. Access is controlled by RBAC on pods/exec. If the image is distroless I switch to kubectl debug, and I never treat a change made inside the container as the fix.

The second answer explains the path, the flags with reasons, the security side and the limits. That is what separates someone who has used exec in an incident from someone who has only read about it.

---

## 10. Try This Today

Use a free kind or minikube cluster. It takes about 20 minutes.

- **Create:** `kubectl create deployment web --image=nginx:1.27` and wait for it to be ready.
- **Shell:** `kubectl exec -it deploy/web -- bash`, then read `/etc/nginx/conf.d/default.conf` and `/etc/resolv.conf`.
- **One shot command:** run `kubectl exec deploy/web -- sh -c 'env | sort'` and compare it with running the pipe outside sh -c.
- **Exit codes:** run `kubectl exec deploy/web -- ls /missing` and then `echo $?` on your laptop.
- **Change is temporary:** create a file inside the container, delete the pod, and check that the new pod does not have it.

---

## 11. Key Takeaways

- kubectl exec runs a process inside a running container through the API server and kubelet.
- Use -it for shells, -c to pick a container, -n for the namespace, and always -- before the command.
- Wrap pipes and redirects in sh -c so they run inside the pod.
- exec permission is controlled by RBAC on pods/exec and is powerful, so grant it carefully.
- Use exec to look; fix through images, ConfigMaps and Git, because container changes do not survive restarts.
- Next up is **logs**, which shows how to read what your containers print, follow it live and see why the last crash happened.
