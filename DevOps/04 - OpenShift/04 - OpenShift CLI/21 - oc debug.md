# oc debug

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-debug

Prisha was a DevOps engineer at a healthtech startup in Chennai that sent lab test results to about 2,400 clinics. One Thursday at 7:40 PM the new release of the lab reports service went out on OpenShift, and all three pods went into `CrashLoopBackOff`. Within 20 minutes they had restarted 47 times. Clinics were calling because reports for evening patients were stuck.

The logs were no help. Each container printed one line, `Starting lab-reports 2.14.0`, and exited with code 78 about three seconds later. Prisha tried `oc rsh` to look inside, but the container was always dead before the shell could attach. On the old setup someone would have SSH'd into a VM and poked around. Here there was nothing to SSH into. The tool that solved it in 12 minutes was `oc debug`.

![Map of this topic. A black header node reads oc debug and points to a dashed box with six parts. What it does, a safe copy with a shell. Debugging nodes, chroot /host, crictl and journalctl. How the copy works, no probes and no labels. Fixing a crash loop, Prisha's lab service. Useful flags, --as-root, --image and -c. Interview questions, what they really ask.](../images/openshift-oc-debug/1796027225874-584714519.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc debug Does

> 💡 **In one line**
> 
> `oc debug` starts a new, temporary pod that copies a workload's spec but runs a shell instead of the normal command, or a privileged pod on a node with the host filesystem mounted, so you can investigate problems from inside without touching the running workload.

The key word is *copy*. `oc debug` never attaches to the broken pod. It reads the pod template of a Deployment, StatefulSet, Job or a single pod, builds a fresh pod from it with a few changes, and gives you an interactive shell in that copy. Because the copy does not run the app's start command, it does not crash, and you have all the time you need.

It has a second job that matters just as much. On OpenShift 4, nodes run Red Hat Enterprise Linux CoreOS, and Red Hat recommends against SSH as the normal way in. `oc debug node/<name>` is the supported way to get a root shell on a node.

| Tool | What it gives you | Works when the container keeps crashing? |
|---|---|---|
| oc logs --previous | Output of the last crashed container | Yes, but only what the app printed |
| oc rsh / oc exec | A shell inside the running container | No, the container must be running |
| oc debug deploy/name | A shell in a copy of the pod | Yes, the copy runs a shell instead |
| oc debug node/name | A root shell on the node itself | Not about containers; for node problems |

---

## 2. How the Debug Copy Works

![Debug copy flow in two rows. First row: you run oc debug deploy/app, oc copies the pod template, then it changes the copy so it runs a shell with no probes, highlighted in yellow. Second row: the debug pod starts with no labels and no traffic, highlighted in yellow, you investigate with the same image and env, and when you exit the pod is deleted, shown in black.](../images/openshift-oc-debug/1796027226930-594271747.png)

*The copy keeps the image, environment and volumes but removes everything that would kill it or send it traffic.*

- **Command replaced:** the container runs `/bin/sh` instead of the image's entrypoint, so it stays alive.
- **Probes removed:** liveness, readiness and startup probes are dropped by default, so the kubelet does not restart the shell.
- **Labels removed:** the copy does not match the Service selector, so no user traffic reaches it.
- **Everything else kept:** same image, environment variables, ConfigMaps, Secrets, volumes and service account. That is what makes it useful.
- **Cleaned up on exit:** when you leave the shell, the debug pod is deleted.

This design is what makes `oc debug` safe during a live incident. The broken pods keep their place in the ReplicaSet, the Service keeps sending traffic only to healthy pods, and your experiments happen in a pod nobody else can reach. You can run the start command ten times, or change an environment variable for one test, and production is never touched.

Want to see exactly what will be created before running it? `oc debug deploy/lab-reports -o yaml` prints the debug pod spec without starting anything.

---

## 3. Fixing Prisha's Crash Loop

```bash
oc debug deploy/lab-reports -n diagnostics
```

On an OpenShift 4.18 cluster the output looks like this; your pod name and IP will differ.

```plaintext
Starting pod/lab-reports-debug-q8m4z, command was: /opt/app/bin/start.sh
Pod IP: 10.128.2.47
If you don't see a command prompt, try pressing enter.
sh-5.1$
```

Notice the line `command was`. It tells you what the container normally runs, so you can run it by hand and watch. Prisha checked the environment and the config path first.

```bash
env | grep CONFIG
ls -l /etc/lab-reports/
ls -l /config/
```

```plaintext
CONFIG_PATH=/etc/lab-reports/config.yaml
ls: cannot access '/etc/lab-reports/': No such file or directory
total 0
lrwxrwxrwx. 1 root 1000710000 18 Nov 27 14:02 config.yaml -> ..data/config.yaml
```

There it was. The new release had changed the ConfigMap `mountPath` to `/config`, but the app still read `CONFIG_PATH` from `/etc/lab-reports`. With no config file the app exited with code 78 before its logger even started, which is why the logs showed nothing. Prisha confirmed by running the real start command with the correct path inside the debug shell.

```bash
CONFIG_PATH=/config/config.yaml /opt/app/bin/start.sh
```

```plaintext
Starting lab-reports 2.14.0
Loaded config from /config/config.yaml
Listening on :8080
```

The fix went into the Deployment, mounting the ConfigMap back where the app expects it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: lab-reports
  namespace: diagnostics
spec:
  replicas: 3
  selector:
    matchLabels:
      app: lab-reports
  template:
    metadata:
      labels:
        app: lab-reports
    spec:
      containers:
        - name: lab-reports
          image: image-registry.openshift-image-registry.svc:5000/diagnostics/lab-reports:2.14.0
          command: ["/opt/app/bin/start.sh"]
          env:
            - name: CONFIG_PATH
              value: /etc/lab-reports/config.yaml
          ports:
            - containerPort: 8080
          volumeMounts:
            - name: app-config
              mountPath: /etc/lab-reports
              readOnly: true
      volumes:
        - name: app-config
          configMap:
            name: lab-reports-config

```

*The corrected Deployment: mountPath and CONFIG_PATH agree again.*

```bash
exit
oc apply -f lab-reports-deploy.yaml
oc rollout status deploy/lab-reports -n diagnostics
```

```plaintext
Removing debug pod ...
deployment.apps/lab-reports configured
Waiting for deployment "lab-reports" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "lab-reports" rollout to finish: 2 of 3 updated replicas are available...
deployment "lab-reports" successfully rolled out
```

---

## 4. Flags Worth Knowing

| Flag | What it does | When to use it |
|---|---|---|
| -- command args | Runs one command and exits | oc debug deploy/app -- cat /etc/hosts |
| -c name | Picks a container in a multi container pod | Debugging a sidecar or the second container |
| --as-root | Runs the copy as UID 0 | Need root to inspect files; requires SCC permission |
| --as-user=1001 | Runs as a specific UID | Reproducing a permission problem |
| --image=ubi9/ubi | Swaps the image for another one | Image has no shell or tools |
| --keep-liveness, --keep-readiness | Keeps the probes in the copy | Testing whether probes cause the restarts |
| --keep-labels | Keeps labels so the copy can get traffic | Rarely; only when you want real requests |
| --to-namespace | Where the node debug pod runs | Clusters that restrict the default namespace |

```bash
oc debug deploy/lab-reports -n diagnostics -- ls /config
oc debug pod/lab-reports-7d9c6b5f8-x2kqp -n diagnostics --as-root
```

*The first runs a single command and exits. The second gives a root shell in a copy of one specific pod.*

> **Note**
> 
> If you use `--image` to swap in a tools image, you lose the app's own files, but you keep its environment, volumes and network identity. That is often enough to test DNS, reach a database or read a mounted Secret.

---

## 5. Debugging Nodes

The next morning Prisha hit a different problem: new pods on worker-2 were stuck in `ContainerCreating`. That is a node problem, so the shell has to be on the node.

![Node debugging flow from top to bottom. oc debug node/worker-2 creates a temporary namespace. A privileged pod runs on that node with the host filesystem at /host. chroot /host, highlighted in yellow, switches to the host binaries. Node tools such as crictl, journalctl and systemctl are now available. Exit, shown in black, removes the pod and the namespace.](../images/openshift-oc-debug/1796027228062-790879342.png)

*A node debug pod borrows the host's filesystem, so chroot gives you the node's own tools.*

```bash
oc debug node/worker-2.ocp.example.in
```

```plaintext
Temporary namespace openshift-debug-k7r2x is created for debugging node...
Starting pod/worker-2ocpexamplein-debug-7kq2m ...
To use host binaries, run `chroot /host`
Pod IP: 10.0.12.25
If you don't see a command prompt, try pressing enter.
sh-5.1#
```

```bash
chroot /host
systemctl is-active kubelet crio
df -h /var
journalctl -u kubelet --since "15 min ago" --no-pager | tail -3
crictl ps --name lab-reports
```

*Switch to the host, check the two key services, check disk, read recent kubelet logs, list containers.*

```plaintext
active
active
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda4       120G  118G  2.0G  99% /var
Nov 28 09:14:02 worker-2 kubenswrapper[2381]: E1128 09:14:02.118 kubelet.go:2412] "Eviction manager: attempting to reclaim" resourceName="ephemeral-storage"
Nov 28 09:14:05 worker-2 kubenswrapper[2381]: I1128 09:14:05.552 image_gc_manager.go:391] "Disk usage on image filesystem is over the high threshold, trying to free bytes down to the low threshold"
Nov 28 09:14:09 worker-2 kubenswrapper[2381]: W1128 09:14:09.007 eviction_manager.go:363] "Eviction manager: must evict pod(s) to reclaim" resourceName="ephemeral-storage"
```

The node disk was at 99%, so the kubelet was busy evicting pods and cleaning images instead of starting new ones. A batch job had been writing large temporary files into an `emptyDir`. Prisha added an ephemeral storage limit to that job, and the node recovered on its own once the job's pods were gone.

> 💡 **Look, do not change**
> 
> Treat a node debug shell as read only. RHCOS is managed by the Machine Config Operator, and hand edits to files it manages are detected as drift and can mark the node's pool as degraded. Read logs and state, then make the real fix through MachineConfigs, workloads or support.

---

## 6. A Repeatable Crash Loop Routine

1. **Read what you can:** `oc describe pod` for events and exit codes, `oc logs --previous` for the last output.
2. **Open a safe copy:** `oc debug deploy/<name> -n <project>` and note the `command was` line.
3. **Check the inputs:** environment, mounted files, Secrets and network reachability.
4. **Run the start command by hand** and watch where it fails.
5. **Fix it in YAML or Git,** never inside the debug pod, then roll out.
6. **Exit the debug shell** so the copy is removed, and confirm with `oc rollout status`.

---

## 7. Common Myths

**✅ Pros**

- Reality: oc debug creates a separate copy and leaves the original pods alone.
- Reality: the copy has no labels by default, so it receives no Service traffic.
- Reality: oc debug node is the supported way into RHCOS nodes.
- Reality: changes inside a debug pod vanish when it is deleted.

**❌ Cons**

- Myth: oc debug attaches to the crashing container and pauses it.
- Myth: a debug pod will start taking real user requests.
- Myth: you need SSH keys to troubleshoot OpenShift nodes.
- Myth: fixing a file in the debug shell fixes the app.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trying oc rsh on a crash loop | The container dies before the shell attaches | Use oc debug to get a copy that stays up |
| Fixing the problem inside the debug pod | The fix disappears when the pod is deleted | Change the Deployment or Git, then roll out |
| Forgetting chroot /host on a node | Tools like crictl are missing or wrong | Run chroot /host first |
| Editing RHCOS files by hand | Machine Config drift and a degraded pool | Use MachineConfigs for node changes |
| Using --keep-labels casually | The copy starts serving real users | Leave labels off unless you truly need traffic |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you debug a pod in CrashLoopBackOff? | logs --previous, describe, then oc debug for a copy with a shell |
| What does oc debug change in the copy? | Command becomes a shell, probes and labels removed, rest kept |
| How do you get onto an OpenShift node? | oc debug node/name, then chroot /host |
| oc debug vs oc rsh? | rsh needs a running container; debug builds a new pod |
| Can you fix things on the node directly? | Read only; real changes go through MachineConfigs |

#### A weak answer and a strong one

> If a pod is crashing I check the logs and maybe restart it.

> I start with oc describe and oc logs --previous. If the app dies before logging anything, I run oc debug on the Deployment. It creates a copy with the same image, env and volumes, but runs a shell, drops probes and removes labels so no traffic reaches it. I run the original command by hand and see where it fails. In one incident that showed a ConfigMap mounted at the wrong path, fixed in 12 minutes.

The strong answer shows the order of tools, explains what the copy keeps and drops, and ends with a real result.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift. Node debugging needs cluster admin, so try that part on OpenShift Local.

- **Step 1:** create a Deployment whose command is `sh -c 'exit 1'` and watch it crash loop.
- **Step 2:** run `oc debug deploy/<name>` and read the `command was` line.
- **Step 3:** inside the shell, run `env`, `id` and `ls /var/run/secrets/kubernetes.io/serviceaccount`.
- **Step 4:** on OpenShift Local, run `oc debug node/<node>`, then `chroot /host` and `crictl ps`.

---

## 11. Key Takeaways

- oc debug builds a temporary copy of a workload with a shell instead of the normal command.
- The copy keeps image, env and volumes but drops probes and labels, so it stays up and gets no traffic.
- It is the answer when oc rsh fails because the container keeps crashing.
- oc debug node/name plus chroot /host is the supported way onto RHCOS nodes; look, do not change.
- Always put the real fix in YAML or Git, never inside the debug pod.
- Next up is **oc wait**, which pauses a script until a resource reaches a condition such as Ready or Available.
