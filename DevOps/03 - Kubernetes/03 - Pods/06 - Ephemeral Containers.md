# Ephemeral Containers

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-ephemeral-containers

Vanya was a site reliability engineer at a payments startup in Gurugram. At 7:40 PM on a Friday, the busiest hour for UPI collect requests, the `payments-api` dashboard turned red. Nearly half of the calls to the partner bank's gateway were hanging for 30 seconds and then failing. About 4,000 payments had already been declined, and merchants were calling the support line.

Vanya ran `kubectl exec` to look inside a Pod and got an error. The team had moved to a distroless Java image three months earlier to pass a security audit. There was no shell, no `curl`, no `dig`, nothing. The usual plan was to rebuild the image with debugging tools and redeploy, which took about 25 minutes, and a restart would also wipe out the stuck connections Vanya wanted to examine.

Kubernetes has a better tool for exactly this moment: an ephemeral container. Vanya found the cause in six minutes without restarting a single Pod. This lesson shows how.

![Map of this topic. A black header node, Ephemeral Containers, points to a dashed box with six parts. What they are, a temporary debug container. Why exec fails, distroless with no shell. How kubectl debug works, a subresource patch. Hands on debugging, network, processes and files. Rules and other modes, limits, copy, node and RBAC. Interview questions, what they really ask.](../images/kubernetes-ephemeral-containers/1796028470593-980083046.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ephemeral Containers Are

> 💡 **In one line**
> 
> An ephemeral container is a temporary container you add to an already running Pod, usually with `kubectl debug`, so you can troubleshoot it with your own tools without restarting the Pod or changing its image.

Ephemeral containers became stable in Kubernetes 1.25. They live in a separate list in the Pod spec, `spec.ephemeralContainers`, next to `containers` and `initContainers`. You never write them in your Deployment YAML. They are added at runtime, for one debugging session, and they are not part of the app.

Because the debug container joins the Pod, it shares the Pod's network namespace. It sees the same IP, the same open ports and the same DNS settings as the app. With one extra flag, it can also see the app's processes and files.

---

## 2. Why kubectl exec Is Not Enough

`kubectl exec` runs a command inside an existing container. That only works if the command exists in that container's image. Here is what Vanya saw. The output is from a Pod running a `gcr.io/distroless/java21-debian12` based image.

```bash
kubectl exec -it payments-api-6f7b9c8d4-qx2lm -n payments -- sh
```

```plaintext
error: Internal error occurred: error executing command in container: failed to exec in container: failed to start exec "3be1f0c9d2a7": OCI runtime exec failed: exec failed: unable to start container process: exec: "sh": executable file not found in $PATH: unknown
```

- **Distroless and scratch images:** ship only the app and its runtime. Great for security and size, useless for debugging from inside.
- **Crash looping containers:** restart before you can exec into them.
- **Restarting to add tools:** destroys the exact state you wanted to inspect: open connections, stuck threads, memory.

Ephemeral containers solve all three. You bring the tools in a separate image, and the app keeps running untouched.

---

## 3. How kubectl debug Works

You cannot add an ephemeral container with `kubectl edit` or `kubectl apply`. Kubernetes accepts it only through a special subresource of the Pod, `pods/ephemeralcontainers`, and `kubectl debug` handles that for you.

![How an ephemeral container is added, in two rows. First row: you run kubectl debug. The API server receives the change on the debug subresource, pods/ephemeralcontainers, shown in yellow. The kubelet starts the container. Second row: the container joins the running Pod with a shared network and volumes, shown in yellow, and you get your shell with the tools the app lacks, shown as the black outcome.](../images/kubernetes-ephemeral-containers/1796028471335-331825309.png)

*The Pod is never restarted. The kubelet simply starts one more container inside it.*

1. `kubectl debug` reads the Pod and adds an entry to `spec.ephemeralContainers` with the image you chose.
2. It sends that change to the `pods/ephemeralcontainers` subresource on the API server.
3. The kubelet on the Pod's node sees the change and starts the new container inside the existing Pod sandbox.
4. With `-it`, kubectl attaches your terminal to it, much like `kubectl attach`.

---

## 4. Hands On: Debugging the Network

Vanya picked `nicolaka/netshoot`, a popular image packed with network tools such as `dig`, `curl`, `ss` and `tcpdump`. Outputs below are from an EKS cluster on Kubernetes 1.34; your names and IPs will differ.

```bash
kubectl debug -it payments-api-6f7b9c8d4-qx2lm -n payments \
  --image=nicolaka/netshoot:v0.13 --profile=general -- bash
```

*No --target here, because network debugging only needs the shared network namespace.*

```plaintext
Defaulting debug container name to debugger-7wq4z.
If you don't see a command prompt, try pressing enter.
```

Now Vanya is inside the Pod's network. First question: what does the gateway hostname resolve to?

```bash
dig +short upi-gw.partnerbank.example.in
```

```plaintext
198.51.100.20
203.0.113.45
```

Two addresses. The second one was new: the bank had added a gateway in a second data centre the night before. Vanya tested each address directly with a short loop, forcing curl to use one IP at a time.

```bash
for ip in 198.51.100.20 203.0.113.45; do
  curl -s -o /dev/null --connect-timeout 5 \
    --resolve "upi-gw.partnerbank.example.in:443:$ip" \
    -w "$ip %{http_code} %{time_connect}s\n" \
    https://upi-gw.partnerbank.example.in/health || echo "$ip failed with curl exit $?"
done
```

*--resolve pins the hostname to one IP, so each address is tested on its own.*

```plaintext
198.51.100.20 200 0.031208s
203.0.113.45 000 0.000000s
203.0.113.45 failed with curl exit 28
```

Curl exit code 28 means the operation timed out. The new IP was unreachable from this Pod, but not from Vanya's laptop. That pointed straight at the cluster's own egress rules, and the namespace's NetworkPolicy allowed only `198.51.100.0/24`. Every payment that DNS sent to the new address hung until the app's 30 second timeout.

---

## 5. Seeing the App's Processes and Files

Network problems need only the shared network. For memory, threads or files, you want the app's processes too. The `--target` flag puts the debug container in the target container's process namespace.

```bash
kubectl debug -it payments-api-6f7b9c8d4-qx2lm -n payments \
  --image=busybox:1.36 --target=payments-api --profile=general -- sh
```

```plaintext
Targeting container "payments-api". If you don't see processes from this container it may be because the container runtime doesn't support this feature.
Defaulting debug container name to debugger-m2h8d.
If you don't see a command prompt, try pressing enter.
```

```bash
ps
ls /proc/1/root/app
```

```plaintext
PID   USER     TIME  COMMAND
    1 65532     2:41 java -jar /app/payments.jar
   47 root      0:00 sh
   53 root      0:00 ps
payments.jar
```

PID 1 is the Java app, running as the distroless `nonroot` user 65532. Through `/proc/1/root` you can read the app container's filesystem, such as its config files, without any shell in the app image. The `general` profile adds the `SYS_PTRACE` capability, which this kind of inspection needs.

> **Note**
> 
> Always pass `--profile` explicitly. The built in profiles are `legacy`, `general`, `baseline`, `restricted`, `netadmin` and `sysadmin`, and `legacy` is deprecated. Use `restricted` in namespaces that enforce the restricted Pod Security Standard, or the debug container will be rejected.

---

## 6. Rules, Limits and Other Debug Modes

| Behaviour | Ephemeral container | Regular app container |
|---|---|---|
| How it is added | At runtime through pods/ephemeralcontainers | In the Pod spec at creation |
| Restarts the Pod | No | Adding one means a new Pod |
| Ports, probes, resources | Not allowed | Allowed |
| Restarted if it exits | Never | Depends on restartPolicy |
| Can be removed | No, it stays in the spec until the Pod is deleted | Only by replacing the Pod |
| Shares network and volumes | Yes, network always; volumes if mounted | Yes |

An ephemeral container also cannot be reused. Once it exits, its name stays in `status.ephemeralContainerStatuses` as terminated, and the next `kubectl debug` creates a new one with a new name.

#### Two other kubectl debug modes

![Choosing a kubectl debug mode. A black node, Pod needs debugging, has two branches. If the Pod is running, shown in yellow, attach with kubectl debug, which leads to an ephemeral container in the same Pod with no restart, shown in black. If the Pod crashes on start, add --copy-to, which leads to a new debug Pod while the original is left alone.](../images/kubernetes-ephemeral-containers/1796028472113-503695390.png)

*Only the left path creates an ephemeral container. --copy-to and node debugging both create new Pods.*

- **--copy-to:** `kubectl debug POD -it --copy-to=payments-debug --container=payments-api -- sh` creates a new Pod that copies the original and starts that container with your command instead. Add `--set-image=payments-api=IMAGE` to swap in an image that has a shell. Useful when the app crashes on start, and the original Pod is left alone.
- **Node debugging:** `kubectl debug node/ip-10-0-3-21.ap-south-1.compute.internal -it --image=ubuntu:24.04 --profile=sysadmin` starts a Pod on that node with the host filesystem mounted at `/host`. Delete that Pod when you are done.

#### Who is allowed to debug

Adding an ephemeral container is powerful: it can read memory and files of a production app. Grant it on purpose, with a Role like this one.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-debugger
  namespace: payments
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list"]
  - apiGroups: [""]
    resources: ["pods/ephemeralcontainers"]
    verbs: ["patch", "update"]
  - apiGroups: [""]
    resources: ["pods/attach"]
    verbs: ["create", "get"]
```

*Bind this Role only to the on call group. Pod Security Admission also checks ephemeral containers.*

> 💡 **Why not just ship a shell?**
> 
> A shell in the app image is there all the time, for every attacker who finds a remote code bug. An ephemeral container brings tools only when an authorised engineer asks, it is recorded in the API audit log, and it leaves the app image small and clean.

---

## 7. Vanya's Incident, Replayed Properly

1. **Notice the symptom:** about half of gateway calls time out after 30 seconds; `kubectl exec` fails on the distroless image.
2. **Attach tools without a restart:** `kubectl debug` with netshoot and the general profile.
3. **Check DNS:** `dig +short` shows a new second gateway IP.
4. **Test each IP:** the curl loop with `--resolve` shows the new IP times out with exit 28.
5. **Fix the real cause:** add the new range to the egress NetworkPolicy and apply it.
6. **Verify and leave:** rerun the loop, see 200 on both IPs, type `exit`; the ephemeral container stops on its own.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: payments-egress
  namespace: payments
spec:
  podSelector:
    matchLabels:
      app: payments-api
  policyTypes:
    - Egress
  egress:
    - to:
        - ipBlock:
            cidr: 198.51.100.0/24
        - ipBlock:
            cidr: 203.0.113.0/24
      ports:
        - protocol: TCP
          port: 443
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: kube-system
          podSelector:
            matchLabels:
              k8s-app: kube-dns
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
```

*The fixed policy allows both gateway ranges on 443, plus DNS to CoreDNS.*

The failures stopped within a minute of the apply, at 7:46 PM. No Pod was restarted, no image was rebuilt, and the team added a note to the bank's change process: tell us before adding new IPs.

---

## 8. Common Myths

**✅ Pros**

- Reality: adding an ephemeral container never restarts the Pod.
- Reality: you add them through kubectl debug, not by editing the Deployment.
- Reality: the debug container can use any image, independent of the app image.
- Reality: an ephemeral container cannot be removed; it stays in the Pod spec until the Pod is deleted.

**❌ Cons**

- Myth: debugging a Pod with kubectl debug always restarts it.
- Myth: you declare ephemeral containers in your Deployment YAML.
- Myth: you need a shell in the app image to debug it.
- Myth: you can delete an ephemeral container once you are done.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting --target | ps shows only the debug shell, not the app | Add --target=APP_CONTAINER for process work |
| Using the root busybox in a restricted namespace | Pod Security Admission rejects the debug container | Pass --profile=restricted |
| Adding shells to production images for debugging | Bigger attack surface every day | Keep images distroless and use kubectl debug |
| Giving everyone pods/ephemeralcontainers | Anyone can read app memory and files | Grant it only to on call engineers |
| Leaving node debug Pods running | A privileged Pod sits on the node | Delete the node debugger Pod after use |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an ephemeral container? | Temporary container added to a running Pod, stable since 1.25, for debugging |
| How is it different from kubectl exec? | Exec needs tools in the app image; ephemeral brings its own image |
| What does --target do? | Shares the target container's process namespace to see its processes and files |
| What can't an ephemeral container have? | Ports, probes, resources; it is never restarted or removed |
| How do you secure it? | RBAC on pods/ephemeralcontainers, Pod Security Admission, audit logs |

#### A weak answer and a strong one

> Ephemeral containers are temporary containers you can use for debugging.

> An ephemeral container is a debug container I add to a running Pod with kubectl debug, so I can use tools like dig and curl on a distroless app without restarting it. It shares the Pod's network, and with --target it also sees the app's processes. It cannot have ports or probes and stays in the spec until the Pod goes. During a payments incident I used netshoot this way and found a NetworkPolicy blocking a new gateway IP in six minutes.

The strong answer explains the why, the key flag and the limits, then proves it with a real incident.

---

## 11. Try This Today

Free on a laptop with Docker, in about 15 minutes.

- **Create a cluster:** `kind create cluster --name lab`.
- **Run a Pod with no shell:** `kubectl run app --image=registry.k8s.io/pause:3.10`. The pause image contains a single tiny binary and nothing else.
- **Try exec:** `kubectl exec -it app -- sh` and read the error.
- **Debug it:** `kubectl debug -it app --image=busybox:1.36 --target=app --profile=general -- sh`, then run `ps` and find the pause process.
- **Inspect the Pod:** `kubectl get pod app -o jsonpath='{.spec.ephemeralContainers[*].name}'` shows the debugger you added.

---

## 12. Key Takeaways

- An ephemeral container is a temporary debug container added to a running Pod without restarting it.
- Use `kubectl debug`; it goes through the `pods/ephemeralcontainers` subresource.
- It always shares the Pod's network; `--target` adds the app's processes and files.
- It cannot have ports, probes or resources, is never restarted and cannot be removed.
- Control it with RBAC and Pod Security Admission, and keep production images free of shells.
- Next up is **Pod Phases**, which explains Pending, Running, Succeeded, Failed and Unknown, and what each one really tells you.
