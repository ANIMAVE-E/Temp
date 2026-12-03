# kubectl exec

*Kubernetes › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubectl-exec

Charvi was a backend engineer who had recently moved into the platform team at a food delivery startup in Hyderabad. On a Saturday evening, at the start of the dinner rush, the `orders-api` service began failing about a quarter of checkout requests with a 502 error. Eight Pods were running, all of them showed *Running* and *Ready*, and the logs only said `connection refused` with no host name. Roughly 2,300 orders had failed in 20 minutes, and every minute cost the company money and goodwill.

The senior engineer on call was stuck in a flight. Charvi knew how to read logs and describe a Pod, but those did not show what the running process actually saw: which environment variables it had, which config file was mounted, and whether it could reach the database. Charvi needed to stand inside the container for a minute and look around. That is exactly what `kubectl exec` is for, and by the end of this lesson you will see how Charvi used it to find the problem in under ten minutes.

![Map of this topic. A black header node, kubectl exec, points to a dashed box with six parts in two rows. What exec does, a process in a container. The flags that matter, -it, -c and the double dash. How the call travels, from the API to the kubelet. Debugging recipes, env, DNS and files. Access and safety, RBAC, audit and limits. Interview questions, what they really ask.](../images/kubernetes-kubectl-exec/1796029213738-614863481.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl exec Actually Does

> 💡 **In one line**
> 
> `kubectl exec` starts a new process inside a container that is already running in a Pod, and streams its input and output back to your terminal, so you can run one command or open an interactive shell without restarting anything.

Think of a container as a sealed room. `kubectl logs` lets you hear the app from outside. `kubectl exec` opens the door and lets you walk in, with the same view of files, environment variables and network that the app has.

Three facts are worth remembering from day one. The process you start is new; it is not the app's main process, which keeps running as PID 1 or close to it. The process uses whatever tools exist in the image, so if the image has no shell or no `curl`, neither do you. And anything you change inside the container lives only until that container restarts.

> exec is a window into a running container, not a way to fix it permanently.

---

## 2. The Syntax and the Flags That Matter

The general shape is `kubectl exec [target] [flags] -- command args`. The double dash separates kubectl's own flags from the command you want to run inside. Recent kubectl versions reject the old form without `--`, so build the habit now.

```bash
kubectl exec orders-api-7d9f8c6b5-x2kqp -n checkout -- env
kubectl exec -it orders-api-7d9f8c6b5-x2kqp -n checkout -- sh
kubectl exec -it orders-api-7d9f8c6b5-x2kqp -n checkout -c app -- bash
kubectl exec -it deploy/orders-api -n checkout -- sh
```

*One off command, interactive shell, a named container, and letting kubectl pick a Pod from a Deployment.*

| Flag or form | What it does | When you use it |
|---|---|---|
| -i (--stdin) | Passes your keyboard input to the process | Interactive shells, piping a file in |
| -t (--tty) | Allocates a terminal so prompts and colours work | Together with -i for a shell |
| -c NAME | Chooses the container inside the Pod | Pods with sidecars or more than one container |
| -n NAMESPACE | Looks for the Pod in that namespace | Almost always, unless your context sets it |
| deploy/NAME or svc/NAME | kubectl picks one Pod behind that object | Quick checks when any replica will do |
| -- command | Everything after it runs inside the container | Every exec call |

If a Pod has more than one container and you skip `-c`, kubectl uses the container named in the `kubectl.kubernetes.io/default-container` annotation, or else the first one, and prints a line telling you which it picked. With a service mesh sidecar like Envoy that line matters, because you may land in the proxy instead of your app.

```plaintext
Defaulted container "app" out of: app, istio-proxy, istio-init (init)
```

---

## 3. How an exec Request Travels

`kubectl exec` does not SSH into the node. It goes through the Kubernetes API like everything else, which is why RBAC and audit logs apply to it.

![Path of an exec request in two rows. First row: you run kubectl exec, which goes to the API server, highlighted in yellow, where RBAC is checked on pods/exec, then to the kubelet on that node. Second row: the kubelet asks the container runtime, containerd or CRI-O, which starts a new process inside the container, shown as the final black node.](../images/kubernetes-kubectl-exec/1796029215188-378447465.png)

*The API server checks permissions, the kubelet and the runtime start the process, and the stream comes back the same way.*

1. kubectl sends a request to the `exec` subresource of the Pod, with the container name and command as parameters.
2. The API server authenticates you and checks RBAC for the `create` verb on `pods/exec`.
3. The API server opens a streaming connection to the kubelet on the Pod's node, on port 10250. Recent kubectl versions use WebSockets for this stream; older ones used SPDY.
4. The kubelet asks the container runtime through the CRI to run the command inside the container's existing namespaces and cgroup.
5. Input, output and the exit code flow back through the same chain to your terminal.

Because the request goes through the API server, exec works without any network route to the node. The new process also counts against the container's CPU and memory limits.

---

## 4. Debugging Recipes You Will Use Every Week

These are the commands Charvi ran that Saturday. The outputs come from a Pod based on an Alpine image on a managed cluster; your names and numbers will differ.

#### What environment does the app really have?

```bash
kubectl exec deploy/orders-api -n checkout -- printenv DB_HOST DB_PORT
```

*`printenv` with names prints only those variables, so you do not dump secrets onto the screen.*

```plaintext
orders-db.checkout-old.svc.cluster.local
5432
```

#### Is the mounted config what you expect?

```bash
kubectl exec deploy/orders-api -n checkout -- cat /etc/orders/app.yaml
kubectl exec deploy/orders-api -n checkout -- ls -l /etc/orders
```

*ConfigMap and Secret volumes appear as files, often through symlinks to a hidden timestamped folder.*

#### Can the Pod resolve and reach its dependency?

```bash
kubectl exec deploy/orders-api -n checkout -- cat /etc/resolv.conf
kubectl exec deploy/orders-api -n checkout -- nslookup orders-db.checkout-old.svc.cluster.local
kubectl exec deploy/orders-api -n checkout -- nc -zv -w 3 orders-db.checkout.svc.cluster.local 5432
```

```plaintext
search checkout.svc.cluster.local svc.cluster.local cluster.local
nameserver 10.96.0.10
options ndots:5

Server:		10.96.0.10
Address:	10.96.0.10:53

** server can't find orders-db.checkout-old.svc.cluster.local: NXDOMAIN

orders-db.checkout.svc.cluster.local (10.104.18.77:5432) open
```

#### Which processes are running, and how much memory do they hold?

```bash
kubectl exec deploy/orders-api -n checkout -- ps -o pid,user,rss,args
kubectl exec deploy/orders-api -n checkout -- cat /sys/fs/cgroup/memory.max
```

Reading `/sys/fs/cgroup/memory.max` on a cgroup v2 node shows the real memory limit the kernel enforces on that container, which is a quick way to confirm that your `resources.limits` landed as expected.

> **Note**
> 
> A non zero exit code inside the container comes back as kubectl's exit code too, with a line like `command terminated with exit code 1`. That makes exec usable in scripts, where you check `$?` after the call.

---

## 5. When exec Is the Wrong Tool

Many modern images are distroless or built from `scratch` to cut size and attack surface. They have no shell, so an exec into them fails like this on a containerd node:

```plaintext
error: Internal error occurred: error executing command in container: failed to exec in container: failed to start exec "4f1c2a...": OCI runtime exec failed: exec failed: unable to start container process: exec: "sh": executable file not found in $PATH: unknown
```

You also cannot exec into a container that is not running, such as one stuck in *CrashLoopBackOff* between restarts. Pick the tool by the state of the container.

![Decision tree. A black node, need to look inside a Pod, branches three ways. Container is running and has a shell, highlighted in yellow, leads to kubectl exec -it to open a shell. Running but no shell, because the image is distroless or scratch, leads to kubectl debug with an ephemeral container. Container keeps crashing in CrashLoopBackOff leads to kubectl logs --previous or kubectl debug --copy-to.](../images/kubernetes-kubectl-exec/1796029216197-798204206.png)

*exec needs a running container with the tools you want to use.*

| Situation | Best first tool | Why |
|---|---|---|
| Running, image has sh and basic tools | kubectl exec -it | Fastest look at the real process view |
| Running, distroless image | kubectl debug -it --target=app | Brings its own tools into the same Pod |
| Crashing on start | kubectl logs --previous | Shows output of the last failed run |
| Need a file out of the container | kubectl cp | Uses exec and tar under the hood, so tar must exist |

---

## 6. Access Control and Safety

Exec into a production Pod is powerful. Anyone who can do it can read mounted Secrets, environment variables and data files, and can run any binary in the image. Treat `pods/exec` as a sensitive permission.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: oncall-exec
  namespace: checkout
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list"]
  - apiGroups: [""]
    resources: ["pods/exec"]
    verbs: ["create", "get"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: oncall-exec
  namespace: checkout
subjects:
  - kind: Group
    name: oncall-engineers
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: oncall-exec
  apiGroup: rbac.authorization.k8s.io
```

*A namespaced Role that lets the on call group find Pods and exec into them only in checkout. The create verb on pods/exec is what current clusters check; get is kept for older clients.*

```bash
kubectl auth can-i create pods --subresource=exec -n checkout
kubectl auth can-i create pods --subresource=exec -n checkout --as=dev-intern@example.com
```

*Check your own access, or impersonate another user if you are allowed to.*

```plaintext
yes
no
```

- **Audit:** with an audit policy in place, the API server records who opened an exec session, on which Pod and with which command. What you type inside an interactive shell is not recorded, so keep notes in the incident channel.
- **Least privilege:** give exec in specific namespaces to an on call group, not cluster wide to every developer.
- **No hot fixes:** editing a file inside a container fixes one replica until its next restart. Change the image, ConfigMap or manifest instead.

> 💡 **What a careful engineer does**
> 
> Read first, change nothing. Use exec to confirm a theory with one or two commands, write down what you found, and then make the real fix through the normal deployment path so every replica gets it.

---

## 7. Charvi's Saturday, Solved Properly

Here is how the 502 incident went once Charvi reached for exec. The whole investigation took about eight minutes.

1. **Find a bad Pod:** `kubectl get pods -n checkout -o wide` showed two Pods created 25 minutes earlier, right when errors began.
2. **Compare environments:** `printenv DB_HOST` on an old Pod returned `orders-db.checkout.svc.cluster.local`; on a new Pod it returned the `checkout-old` name.
3. **Prove the effect:** `nslookup` from the new Pod gave NXDOMAIN, while `nc -zv` to the correct name reported the port open.
4. **Trace the cause:** a ConfigMap edit that afternoon had put back an old database host. Only Pods started after the edit picked it up, which explained why 2 of 8 replicas failed, matching the 25% error rate.
5. **Fix through the pipeline:** the ConfigMap was corrected in Git, applied, and `kubectl rollout restart deploy/orders-api -n checkout` replaced all Pods.
6. **Verify:** one more `printenv DB_HOST` on a fresh Pod and the error graph dropped to zero within three minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: exec goes through the API server and the kubelet, so no SSH access to nodes is needed.
- Reality: changes made inside a container vanish when it restarts and reach only that one replica.
- Reality: exec can only use tools that exist in the image; distroless images need kubectl debug.
- Reality: exec permission is sensitive because it exposes Secrets and data inside the container.

**❌ Cons**

- Myth: kubectl exec is just SSH into the node with extra steps.
- Myth: exec is a quick way to patch production.
- Myth: exec works on every container as long as it is running.
- Myth: exec is harmless, so every developer should have it everywhere.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the -- separator | Newer kubectl rejects the command or parses flags wrongly | Always write kubectl exec POD -- command |
| Skipping -c in multi container Pods | You land in the sidecar and debug the wrong process | Pass -c app or check the defaulted container line |
| Running env in front of others | Secrets and tokens appear on screen or in recordings | Use printenv with only the names you need |
| Using -it inside a script or CI job | The job fails because there is no terminal | Drop -t, and use -i only when piping input |
| Fixing things by hand inside the Pod | The fix disappears on restart and other replicas stay broken | Change the image, ConfigMap or manifest |

---

## 10. Interview Questions on This Topic

exec usually comes up in the troubleshooting part of a Kubernetes interview, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| What does kubectl exec do? | Starts a new process in a running container and streams its I/O, no restart |
| What do -i and -t mean? | stdin passthrough and a terminal; together they give an interactive shell |
| How does exec reach the container? | API server, pods/exec RBAC, kubelet on port 10250, CRI runtime |
| exec fails with executable not found. Why? | No shell in the image, so use kubectl debug with an ephemeral container |

#### A weak answer and a strong one

> kubectl exec is used to go inside a pod and run commands, like SSH.

> kubectl exec starts a new process inside a running container through the API server, which checks the create verb on pods/exec, then the kubelet asks the runtime to run it in the container's namespaces. I use it read only to check env, mounted config, DNS and connectivity. If the image is distroless I switch to kubectl debug, and I never hot fix inside a Pod. Recently I found a bad DB host in a ConfigMap this way in a few minutes.

The strong answer explains the path, names the permission, knows the limits of the tool and ends with a real example the interviewer can dig into.

---

## 11. Try This Today

You can do all of this for free on a laptop with kind or minikube, in about 20 minutes.

- **Create a cluster:** `kind create cluster` or `minikube start`.
- **Run a Pod:** `kubectl run web --image=nginx:1.27`, then exec in with `kubectl exec -it web -- bash` and run `cat /etc/resolv.conf` and `ls /usr/share/nginx/html`.
- **Break and observe:** inside the shell, delete `index.html`, exit, then `kubectl delete pod web` and run it again. Exec back in and notice the file is back, because the change never left that container.
- **Hit the limit:** run `kubectl run tiny --image=registry.k8s.io/pause:3.10` and try to exec `sh` into it. Read the error and explain it in your own words.

---

## 12. Key Takeaways

- `kubectl exec` runs a new process inside a running container and streams its output, without restarting the Pod.
- Always use `--` before the command, `-it` for shells and `-c` for multi container Pods.
- The request goes through the API server, which checks `pods/exec` RBAC, then the kubelet and the container runtime.
- exec can only use tools in the image; for distroless images use `kubectl debug`, and for crashing containers start with `logs --previous`.
- Use exec to look, not to fix. Real fixes go through images, ConfigMaps and manifests.
- Next up is **kubectl top**, which shows how much CPU and memory your nodes and Pods are really using right now.
