# oc cp

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-cp

Zara was an SRE at a logistics company in Hyderabad that tracked about 40,000 parcels an hour across south India. The `route-planner` service, a Java app on OpenShift 4.16, had started eating memory every evening. Around 7 PM each day one of its four pods would climb past 3.5 GB, get killed by the out of memory killer, restart, and drop about 600 route calculations on the floor. The developers kept asking the same thing: "Can you get us a heap dump?"

The first time, Zara ran `jcmd` inside the pod to write a 1.4 GB dump to `/tmp`, then tried to download it by opening a terminal in the web console and printing the file. It did not work, of course. By the time Zara found the right approach the pod had restarted, and the dump vanished with the container's temporary filesystem. The next evening Zara was ready with one command, `oc cp`, and the dump was on a laptop in under two minutes. This lesson shows exactly how, and when to reach for something else.

![Map of this topic. A black header node reads oc cp and points to six parts. What oc cp does, files in and out of pods. How it works, exec plus a tar stream. Path syntax, project slash pod colon path. Zara's heap dump, 1.4 GB before a restart. oc rsync and others, pick the right tool. Interview questions, what they really ask.](../images/openshift-oc-cp/1796027039154-858623385.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc cp Does

> 💡 **In one line**
> 
> `oc cp` copies files and folders between your machine and a running container in a pod, in either direction, by streaming a tar archive over an exec connection through the OpenShift API server.

You use it when you need a file that only exists inside a running container: a heap dump, a thread dump, a crash report, a generated PDF, a log file the app writes to disk instead of stdout. You also use it the other way, to push a test config, a SQL script or a small debug tool into a pod for a quick check.

The command is the same as `kubectl cp`, because `oc` includes all of kubectl's commands. Everything you learn here works on plain Kubernetes too. What OpenShift adds is a richer sibling, `oc rsync`, which you will meet in section 6.

> oc cp is for getting evidence out and test files in. It is not a deployment tool.

---

## 2. The Path Syntax

One side of the copy is always a local path. The other side is a container path written as `[project/]pod:path`. The colon is what tells `oc` which side is the pod.

| Form | Meaning | Example |
|---|---|---|
| pod:path | Pod in your current project | route-planner-7d9c6b5f4-q2mzx:/tmp/heap.hprof |
| project/pod:path | Pod in another project | logistics-prod/route-planner-7d9c6b5f4-q2mzx:/tmp |
| -n project | Same as the prefix form | oc cp -n logistics-prod pod:/tmp/a.txt ./a.txt |
| -c container | Pick a container in a multi container pod | oc cp pod:/tmp/a.txt ./a.txt -c app |

You need the exact pod name, not the Deployment name. Get it first with a label selector so you are not typing random suffixes by hand.

```bash
oc get pods -l app=route-planner -n logistics-prod
POD=$(oc get pods -l app=route-planner -n logistics-prod -o jsonpath='{.items[0].metadata.name}')
echo "$POD"
```

*List the pods, then store the first pod's name in a shell variable.*

```plaintext
NAME                             READY   STATUS    RESTARTS      AGE
route-planner-7d9c6b5f4-hx8tn    1/1     Running   0             5h12m
route-planner-7d9c6b5f4-q2mzx    1/1     Running   2 (26h ago)   3d
route-planner-7d9c6b5f4-t5wkd    1/1     Running   0             5h12m
route-planner-7d9c6b5f4-zp4lc    1/1     Running   1 (50h ago)   3d
route-planner-7d9c6b5f4-hx8tn
```

---

## 3. Copying Files Out of a Pod

This is the most common direction. The outputs below are from an OpenShift 4.16 cluster; your pod names and sizes will differ.

#### One file

```bash
oc cp logistics-prod/route-planner-7d9c6b5f4-q2mzx:/tmp/heap.hprof ./heap.hprof -c app
ls -lh heap.hprof
```

*Copy one file from the `app` container to the current folder. A successful copy prints nothing.*

```plaintext
-rw-r--r--  1 zara  staff   1.4G Nov 30 19:06 heap.hprof
```

#### A whole folder

```bash
oc cp logistics-prod/route-planner-7d9c6b5f4-q2mzx:/var/log/route-planner ./rp-logs
ls rp-logs
```

*Copying a directory copies everything under it. The local folder `rp-logs` is created if it does not exist.*

```plaintext
gc.log  gc.log.1  planner-2026-11-30.log  planner-2026-11-29.log
```

#### Check the file arrived intact

A big copy over a slow VPN can be cut short. Compare checksums on both sides before you hand a file to anyone.

```bash
oc exec route-planner-7d9c6b5f4-q2mzx -n logistics-prod -c app -- sha256sum /tmp/heap.hprof
shasum -a 256 heap.hprof
```

*`sha256sum` runs inside the Linux container; `shasum -a 256` does the same job on a Mac.*

```plaintext
9f2b6c41d0a87e35b4c1f0e2d97a6b58c3e14f7a20d9b6e85c71f3a4d2b09e61  /tmp/heap.hprof
9f2b6c41d0a87e35b4c1f0e2d97a6b58c3e14f7a20d9b6e85c71f3a4d2b09e61  heap.hprof
```

> **Note**
> 
> `oc cp` does not understand wildcards on the pod side. `pod:/tmp/*.log` will not work, because no shell inside the container expands the star. Copy the folder, or use `oc rsync` with `--include`.

---

## 4. Copying Files Into a Pod

Swap the two arguments to copy into a container. The target folder must be writable by the user the container runs as.

```bash
oc cp ./debug-routes.json logistics-prod/route-planner-7d9c6b5f4-q2mzx:/tmp/debug-routes.json -c app
oc exec route-planner-7d9c6b5f4-q2mzx -n logistics-prod -c app -- ls -l /tmp/debug-routes.json
```

*Push a test input file, then confirm it landed.*

```plaintext
-rw-r--r--. 1 1000680000 root 4821 Nov 30 19:20 /tmp/debug-routes.json
```

Look at the owner: `1000680000`, not root and not a named user. Under the default `restricted-v2` security context constraint, OpenShift runs every container with a random high user ID from the project's range and group `0`. That is why copying into `/` or `/opt/app` usually fails with permission denied, while `/tmp` and any mounted volume path normally work.

```plaintext
tar: debug-routes.json: Cannot open: Permission denied
tar: Exiting with failure status due to previous errors
command terminated with exit code 2
```

> 💡 **Remember where it lands**
> 
> A file copied into a container lives in that container's writable layer. When the pod restarts or is replaced, it is gone. If the file must survive, copy it into a path backed by a PersistentVolumeClaim, or better, ship it properly in the image, a ConfigMap or a Secret.

---

## 5. How oc cp Works Under the Hood

There is no file transfer protocol on the node. `oc cp` is a clever wrapper around `oc exec`.

![How oc cp copies a file out of a pod, from top to bottom: your laptop runs oc cp pod colon /tmp/heap.hprof dot. The API server checks the pods/exec permission, highlighted in yellow. The kubelet on the node opens an exec stream. Tar inside the container packs the file to stdout, highlighted in yellow. The local file is written as oc unpacks the stream, shown as the black final outcome.](../images/openshift-oc-cp/1796027040270-420191230.png)

*Every oc cp is really an exec that runs tar inside the container.*

- **Copying out:** `oc` runs `tar cf - /tmp/heap.hprof` inside the container and unpacks the stream on your machine.
- **Copying in:** `oc` packs the local file into a tar stream and runs `tar xf -` inside the container to unpack it.
- **Permission:** your user needs the `create` verb on `pods/exec` in that project. The `edit` and `admin` roles have it; `view` does not.
- **Requirement:** the container image must contain a `tar` binary. Minimal images often do not.

If tar is missing you get an error like the one below. The exact wording varies with the container runtime version.

```plaintext
error: Internal error occurred: error executing command in container: failed to exec in container: exec: "tar": executable file not found in $PATH
```

Because the data goes through the API server, a 1.4 GB copy also puts real load on it. That is fine for an occasional dump, and a good reason not to script hourly copies of big files.

---

## 6. oc rsync and the Other Options

OpenShift ships `oc rsync`, which keeps a local folder and a pod folder in step. It uses `rsync` if the image has it and falls back to tar if it does not.

```bash
oc rsync route-planner-7d9c6b5f4-q2mzx:/var/log/route-planner ./rp-logs -c app --include='*.log' --exclude='*'
oc rsync ./templates/ route-planner-7d9c6b5f4-q2mzx:/tmp/templates -c app --delete --watch
```

*Pull only .log files, then keep pushing local template changes and delete files that were removed locally.*

When the image has no tar at all, stream a single file through `oc exec` without a terminal. Without `-t` the bytes pass through untouched, so binary files are safe.

```bash
oc exec route-planner-7d9c6b5f4-q2mzx -n logistics-prod -c app -- cat /tmp/heap.hprof > heap.hprof
```

*Works on any image that has cat. For images with no shell tools at all, use `oc debug` on the node or an ephemeral debug container instead.*

![Decision tree for moving files. A black node asks what do you need to move. Three white branches: one file or folder once with tar in the image, which leads to oc cp, simple and quick. A folder you keep editing and sync many times, which leads to oc rsync with watch and delete. An image with no tar, distroless or scratch, which leads to oc exec cat or an oc debug copy. The three answers are yellow.](../images/openshift-oc-cp/1796027041205-472705696.png)

*Pick the tool by how often you copy and what the image contains.*

| Tool | Best for | Needs in the image | Direction |
|---|---|---|---|
| oc cp | One off files and folders | tar | In and out |
| oc rsync | Repeated syncs, filters, live reload | rsync, or tar as fallback | In and out |
| oc exec ... cat | A single file from a minimal image | cat | Out only, easily |
| ConfigMap or Secret | Config that must survive restarts | Nothing | Into the pod, declaratively |
| PVC plus a helper pod | Large or permanent data | Depends on helper | Both, durable |

---

## 7. Zara's Heap Dump, Done Properly

Here is the evening routine Zara wrote up for the on call runbook. Total time from alert to dump on a laptop: about four minutes.

1. **Find the hot pod:** `oc adm top pods -l app=route-planner -n logistics-prod` shows which pod is near its 4 GiB limit.
2. **Write the dump:** run `jcmd 1 GC.heap_dump /tmp/heap.hprof` through `oc exec`. PID 1 is the JVM in this image.
3. **Copy it out:** `oc cp` with `--retries=5` so a VPN blip does not waste the attempt.
4. **Verify:** compare sha256 sums on both sides.
5. **Clean up:** delete the dump inside the pod so `/tmp` does not eat the container's ephemeral storage.
6. **Compress and share:** gzip it and upload to the team's restricted bucket, never a chat app, because heap dumps contain customer data.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS=logistics-prod
POD="$1"
OUT="heap-${POD}-$(date +%Y%m%d-%H%M).hprof"

oc exec "$POD" -n "$NS" -c app -- jcmd 1 GC.heap_dump /tmp/heap.hprof
oc cp "$NS/$POD:/tmp/heap.hprof" "./$OUT" -c app --retries=5

remote=$(oc exec "$POD" -n "$NS" -c app -- sha256sum /tmp/heap.hprof | cut -d' ' -f1)
local_sum=$(shasum -a 256 "$OUT" | cut -d' ' -f1)

if [ "$remote" != "$local_sum" ]; then
  echo "checksum mismatch, copy again" >&2
  exit 1
fi

oc exec "$POD" -n "$NS" -c app -- rm -f /tmp/heap.hprof
gzip "$OUT"
echo "saved ${OUT}.gz"
```

*heap-dump.sh: run it as `./heap-dump.sh route-planner-7d9c6b5f4-q2mzx`.*

```plaintext
1:
Dumping heap to /tmp/heap.hprof ...
Heap dump file created [1489203312 bytes in 6.842 secs]
saved heap-route-planner-7d9c6b5f4-q2mzx-20261130-1904.hprof.gz
```

Two evenings later the developers found the leak in the dump: a route cache keyed by a timestamp that never expired. The fix went out on Friday, memory stayed flat at 1.8 GB, and the 7 PM restarts stopped. Zara's script went into the runbook and nobody had to race a pod restart again.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc cp needs tar in the image and pods/exec permission, nothing else on the node.
- Reality: files copied into a container disappear when the pod is replaced.
- Reality: oc cp and kubectl cp are the same command with the same flags.
- Reality: it is a debugging tool; deployments belong in images, ConfigMaps and Git.

**❌ Cons**

- Myth: oc cp uses SSH or SCP to reach the node.
- Myth: copying a fixed config into a pod is a permanent fix.
- Myth: oc cp is an OpenShift only command that kubectl lacks.
- Myth: you can patch production quickly by copying new code into pods.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the Deployment name instead of the pod name | error: pods not found | Get the pod name with oc get pods -l |
| Using a wildcard on the pod side | Nothing is copied because no shell expands it | Copy the folder or use oc rsync --include |
| Copying into / or the app folder | Permission denied under the random UID | Use /tmp or a mounted volume path |
| Forgetting -c in a multi container pod | File lands in the wrong container, or a default container warning | Always pass -c with the container name |
| Leaving a 1.4 GB dump in /tmp | Ephemeral storage limit is hit and the pod is evicted | Delete it inside the pod after copying |
| Not checking the copy | A truncated file wastes hours of analysis | Compare sha256 sums on both sides |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does oc cp work? | exec into the container, tar stream through the API server, needs tar |
| oc cp fails with tar not found. Now what? | oc exec cat for one file, oc debug, or add tar to a debug image |
| oc cp vs oc rsync? | rsync syncs folders repeatedly with --watch, --delete and filters, falls back to tar |
| Why permission denied when copying into a pod? | restricted-v2 SCC, random UID with group 0, write to /tmp or a volume |
| What permission does a user need? | create on pods/exec in that project; edit or admin role |

#### A weak answer and a strong one

> I use oc cp to copy files to a pod. It works like scp.

> oc cp runs tar inside the container through an exec call, so it needs tar in the image and pods/exec rights. I use it to pull heap dumps and logs out, always with -c and a checksum check, and I write into /tmp because OpenShift runs pods with a random UID. For repeated syncs I use oc rsync, and anything permanent goes into the image or a ConfigMap, never a manual copy.

The strong answer explains the mechanism, names the two requirements, mentions an OpenShift specific detail and draws the line between debugging and deploying.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on your laptop. About 15 minutes.

- **Create a pod:** `oc run box --image=registry.access.redhat.com/ubi9/ubi --command -- sleep infinity`, then wait for `oc get pod box` to show Running.
- **Copy in:** make a file with `echo hello > hello.txt` and run `oc cp hello.txt box:/tmp/hello.txt`.
- **Copy out:** run `oc exec box -- sh -c 'date > /tmp/now.txt'`, then `oc cp box:/tmp/now.txt ./now.txt` and read it.
- **Break it:** try `oc cp hello.txt box:/hello.txt` and read the permission error, then run `oc exec box -- id` to see your random UID.
- **Clean up:** `oc delete pod box`.

---

## 12. Key Takeaways

- `oc cp` copies files between your machine and a container using a tar stream over exec.
- Container paths are written `[project/]pod:path`; always pass `-c` for multi container pods.
- It needs tar in the image and `pods/exec` permission; there are no wildcards on the pod side.
- OpenShift's random UID means you write into `/tmp` or a volume, and copied files vanish on restart.
- Use `oc rsync` for repeated syncs and `oc exec cat` for images without tar.
- Next up is **oc rollout**, which shows how to watch, pause, restart and roll back a Deployment when a release goes wrong.
