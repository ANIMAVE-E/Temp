# oc exec

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-exec

Siya is a backend engineer at an edtech company in Noida. The live classes service runs as 8 pods on OpenShift, and one Monday morning the recommendations panel under every class started timing out. Around 12% of all requests on the platform were failing with a 30 second timeout, and support had 340 tickets by 11 AM from students who could not see their next lesson.

The logs only said *upstream timeout calling recommendations*. Siya wanted to know what the pod itself could see: which URL it was calling, whether the name resolved, whether the port answered. Without a way in, the only option was to add debug log lines, push, wait 11 minutes for the build and rollout, read the logs, and repeat. After four rounds and almost two hours, the team lead walked over, typed one `oc exec` command, and had the answer in under a minute.

![Map of this topic. A black header node reads oc exec and points to six parts. What it does, it runs a command in a container. How it works, from the API server to the kubelet. Everyday commands, env, DNS, curl and files. Shells and oc rsh, interactive sessions. OpenShift rules, a random UID and no root. Interview questions, what they really ask.](../images/openshift-oc-exec/1796027220408-314835963.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc exec Actually Does

> 💡 **In one line**
> 
> `oc exec` runs a command inside a container that is already running in a pod, using that container's files, environment variables and network, and streams the output and exit code back to your terminal.

`oc exec` is the OpenShift CLI version of `kubectl exec`, with the same flags. It does not start a new pod or a new container. It starts one extra process inside an existing container, so that process sees exactly what your app sees: the same environment variables, the same mounted secrets and config maps, the same DNS and the same network rules.

That is what makes it so useful for debugging. When the app says it cannot reach a service, you can ask the same question from the same place. And when the process ends, nothing is left behind except whatever that process changed, which is also the risk you will read about later.

> oc logs tells you what the app said. oc exec lets you ask the container yourself.

---

## 2. How It Works Under the Hood

An exec request goes through the API server like everything else. The API server checks that you are allowed to use the `pods/exec` subresource in that project, then connects you to the kubelet on the node where the pod runs. The kubelet asks CRI-O to start your command inside the container's namespaces, and the input and output are streamed both ways over that connection.

![Flow of oc exec from top to bottom. A black node reads oc exec pod -- curl the service. A yellow node shows the API server checking pods/exec permission. The kubelet on the node receives the exec request. CRI-O starts the process inside the container. A yellow node shows the running container, with the same files, env and network as the app. A black node at the bottom shows the output and exit code streamed back to you.](../images/openshift-oc-exec/1796027221515-856440820.png)

*oc exec reaches the container through the API server, the kubelet and the container runtime. Your command runs where the app runs.*

- **Permission:** the built in *edit* and *admin* roles allow exec in a project; the *view* role does not. Many companies remove it in production on purpose.
- **Running containers only:** exec needs a running container. A pod stuck in Pending or a container in CrashLoopBackOff has nothing to exec into.
- **Exit codes come back:** if the command fails, oc prints *command terminated with exit code N* and returns that code, so scripts can react to it.

---

## 3. The Basic Syntax

Everything after the double dash `--` is the command that runs inside the container. Everything before it belongs to `oc`. The outputs below are from an OpenShift 4.17 cluster; your pod names and values will differ.

```bash
oc exec live-classes-5d7f9b8c4-q8m2x -- date
oc exec live-classes-5d7f9b8c4-q8m2x -c app -- ls /etc/config
oc exec deployment/live-classes -- cat /etc/os-release
```

*Run one command in a pod, pick a container with -c, or let oc pick a pod from a deployment.*

```plaintext
Mon Nov 30 05:42:17 UTC 2026
application.properties
logback.xml
NAME="Red Hat Enterprise Linux"
VERSION="9.4 (Plow)"
```

#### Pipes run on your laptop

This is the part that trips everyone up. In the command below, `env` runs inside the container but `grep` runs on your machine, because your local shell sees the pipe first.

```bash
oc exec live-classes-5d7f9b8c4-q8m2x -- env | grep RECO
oc exec live-classes-5d7f9b8c4-q8m2x -- sh -c 'echo $RECO_URL; ls /tmp | wc -l'
```

*Use sh -c with single quotes when you want the pipe, variable or semicolon to run inside the container.*

```plaintext
RECO_URL=http://recommendations:8080
RECO_TIMEOUT_MS=30000
http://recommendations:8080
3
```

Both are useful. Filtering locally is fine for `grep`. But `$RECO_URL` without `sh -c` would be expanded by your laptop's shell, where that variable does not exist, and you would get an empty string.

---

## 4. Interactive Shells and oc rsh

For a longer look around, open a shell. `-i` keeps standard input open and `-t` gives you a terminal, so together they behave like an SSH session into the container.

```bash
oc exec -it live-classes-5d7f9b8c4-q8m2x -- /bin/bash
oc rsh live-classes-5d7f9b8c4-q8m2x
oc rsh -c app deployment/live-classes
```

*oc rsh is an OpenShift shortcut that opens a remote shell, /bin/sh by default.*

`oc rsh` is specific to OpenShift. It saves typing, accepts a deployment instead of a pod name, and can take `--shell=/bin/bash` if you prefer bash. Type `exit` or press Ctrl+D to leave either kind of shell.

| Command | What it starts | Best for |
|---|---|---|
| oc exec POD -- CMD | One command, then exits | Quick checks and scripts |
| oc exec -it POD -- /bin/bash | An interactive shell | Looking around for a few minutes |
| oc rsh POD | An interactive /bin/sh | The same, with less typing |
| oc debug pod/POD | A new copy of the pod with a shell | Crashing containers or images without tools |
| oc logs POD | Nothing, it only reads output | Reading what the app printed |

![Decision flow. A black decision asks what you need. If you only need to read output, use oc logs for stdout and stderr. If you need to look inside, a yellow decision asks whether the container is running with a shell. If yes, a yellow node says use oc exec or oc rsh to run commands inside. If no, a white node says use oc debug, which starts a copy with a shell.](../images/openshift-oc-exec/1796027222527-524268275.png)

*Pick the tool by what you need and whether the container can take a command.*

---

## 5. Everyday Debugging Commands

These are the questions engineers ask from inside a pod most often. Many slim images do not ship every tool, so use what exists; Java and Node images often have `curl`, while ubi-minimal does not have `ps` or `nslookup`.

| Question | Command inside the container | Why it helps |
|---|---|---|
| Which config did the app get? | env, or cat /etc/config/application.properties | Catches wrong env vars and stale config maps |
| Does the service name resolve? | getent hosts recommendations | Separates DNS problems from network problems |
| Does the port answer? | curl -sS -m 5 http://recommendations:8080/health | Proves reachability from the app's own network |
| Is the disk full? | df -h /tmp | Apps writing temp files can fill the ephemeral storage |
| Who am I? | id | Shows the random UID OpenShift assigned |

```bash
oc exec live-classes-5d7f9b8c4-q8m2x -- getent hosts recommendations
oc exec live-classes-5d7f9b8c4-q8m2x -- curl -sS -m 5 http://recommendations:8080/health
```

```plaintext
172.30.148.21   recommendations.learn-prod.svc.cluster.local
curl: (7) Failed to connect to recommendations port 8080 after 2 ms: Couldn't connect to server
command terminated with exit code 7
```

The name resolved, so DNS was fine. The connection was refused immediately, not slowly, which means something answered on that IP but nothing listened on port 8080. That is a port problem, not a network policy problem.

---

## 6. How OpenShift Changes the Picture

Exec on OpenShift feels a little different from a plain Kubernetes cluster, because of how OpenShift runs containers by default.

```bash
oc exec live-classes-5d7f9b8c4-q8m2x -- id
oc exec live-classes-5d7f9b8c4-q8m2x -- whoami
```

```plaintext
uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
whoami: cannot find name for user ID 1000680000
command terminated with exit code 1
```

- **A random UID, not root:** the restricted-v2 security context constraint runs containers as a high UID picked from the project's range. You cannot `dnf install` a missing tool or edit files owned by root.
- **A read only mindset:** many teams set read only root file systems, so only paths like `/tmp` or mounted volumes can be written.
- **Everything is temporary:** anything you change inside a container disappears when it restarts. A fix made with exec is a test, never the real fix.

> **Note**
> 
> Every exec request is recorded in the API server audit log with your user name. In production, treat exec like SSH into a server: look, do not change, and say in the incident channel what you ran.

---

## 7. Siya's Incident, Replayed Properly

Here is how the Monday morning goes with `oc exec` in hand. The diagnosis takes about four minutes and needs no new build.

1. **Check the config the pod got:** `oc exec deployment/live-classes -- env | grep RECO` shows `http://recommendations:8080`.
2. **Check DNS:** `getent hosts recommendations` resolves to a service IP, so names are fine.
3. **Check the port:** `curl` fails at once with exit code 7, connection refused.
4. **Compare with the service:** `oc get svc recommendations` shows port 8443. The recommendations team had moved to TLS on Friday.
5. **Check every pod:** run the script below so no single pod is assumed to speak for all 8.
6. **Fix it properly:** `oc set env deployment/live-classes RECO_URL=https://recommendations:8443` starts a rollout with the new value, then rerun the script.

```bash
#!/usr/bin/env bash
set -euo pipefail
label="${1:?usage: check-pods.sh LABEL URL}"
url="${2:?usage: check-pods.sh LABEL URL}"
while read -r pod; do
  code=$(oc exec "$pod" -- curl -sS -o /dev/null -m 5 -w '%{http_code}' "$url" < /dev/null) || code="failed"
  echo "$pod $code"
done < <(oc get pods -l "$label" -o name)
```

*check-pods.sh runs the same curl from every pod with a label and prints the HTTP status. Redirecting stdin from /dev/null stops oc exec from eating the list of pods.*

```plaintext
pod/live-classes-7b9d6c5f8-2kq4n 200
pod/live-classes-7b9d6c5f8-6tvxm 200
pod/live-classes-7b9d6c5f8-8wjr2 200
pod/live-classes-7b9d6c5f8-c5m9p 200
```

> 💡 **What changed**
> 
> Siya stopped guessing from outside and asked the question from where the app lives. Same env, same DNS, same network. Four commands replaced four builds, and the real fix still went through the deployment, not through a shell.

By 11:20 AM the timeout rate was back under 0.1%, and the support queue started shrinking. The team also added a startup check so the app fails fast when the recommendations URL does not answer.

---

## 8. Common Myths

**✅ Pros**

- Reality: exec changes vanish on restart, so real fixes go through the deployment or image.
- Reality: on OpenShift you usually run as a random non root UID.
- Reality: a pipe after the command runs on your laptop unless you use sh -c.
- Reality: a crashing container cannot be exec'd into; use oc debug instead.

**❌ Cons**

- Myth: you can patch production by editing files through exec.
- Myth: exec gives you root inside the container.
- Myth: everything on the oc exec line runs inside the container.
- Myth: you can always exec into a broken pod to see what is wrong.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the double dash | oc reads the command's flags as its own and errors out | Always put -- before the command |
| Using $VAR without sh -c | Your laptop's shell expands it to an empty string | Wrap it: sh -c 'echo $VAR' |
| Hot fixing config inside the pod | The fix disappears on the next restart or rollout | Change the deployment, config map or image |
| Assuming bash exists | Slim images fail with executable file not found | Try sh, or use oc debug |
| Exec in a while read loop without stdin redirect | The loop stops after the first pod | Redirect stdin from /dev/null on the exec line |
| Testing from your laptop instead of the pod | Your network is not the pod's network | Run curl and getent from inside the pod |

---

## 10. Interview Questions on This Topic

Exec usually comes up as part of a troubleshooting question about a service that cannot reach another.

| Question | What a strong answer includes |
|---|---|
| What is the difference between oc exec and oc rsh? | exec runs any command, rsh is an OpenShift shortcut for a shell, both need a running container |
| How does exec reach the container? | API server checks pods/exec, kubelet on the node, CRI-O runs the process in the container |
| Why can't you install a tool after exec on OpenShift? | Random non root UID under restricted-v2, possibly read only file system |
| A pod is crashing. Can you exec into it? | No running container, so use oc logs -p and oc debug |
| Is it fine to fix production through exec? | No, changes are lost on restart and never reach Git; fix the deployment and use exec only to look |

#### A weak answer and a strong one

> I would exec into the pod and check what is wrong.

> I would exec into one pod and check, from the app's own environment, the env var holding the URL, then getent for DNS, then curl with a short timeout for the port. A fast connection refused points at a wrong port, a slow timeout points at a network policy. Then I check every replica, and the fix goes into the deployment, not the container. That is how I found a stale service port last quarter.

The second answer has an order of checks, reads the meaning of each result and keeps changes out of the container. That is what interviewers want to hear.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. Plan about 20 minutes.

- **Start a pod:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24` and `oc expose deployment web --port=8080`.
- **Run single commands:** `oc exec deployment/web -- id` and `oc exec deployment/web -- env | grep -i http`.
- **Test the service:** `oc exec deployment/web -- curl -sS -m 5 http://web:8080`, then try port 9090 and read the exit code.
- **Open a shell:** `oc rsh deployment/web`, create a file in `/tmp`, exit, delete the pod and check that the file is gone.
- **Clean up:** `oc delete deployment,service web`.

---

## 12. Key Takeaways

- oc exec runs a command inside an already running container, with the app's own env, files and network.
- Everything after -- runs in the container; pipes and $VARS need sh -c to run there too.
- oc rsh is the OpenShift shortcut for an interactive shell; oc debug helps when the container is crashing.
- On OpenShift you run as a random non root UID, and every change disappears on restart.
- Use exec to look and test; fix through the deployment, config map or image.
- Next up is **oc port-forward**, which brings a port from a pod or service to your laptop without exposing it to the world.
