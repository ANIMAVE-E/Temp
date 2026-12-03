# Volume Configuration

*Kubernetes › Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-volume-configuration

Harsh worked on the platform team of a short video app in Gurugram. A `thumbnailer` Deployment on Amazon EKS pulled each uploaded video, cut frames with ffmpeg and wrote about 6 GB of temporary files per job. The files went straight into the container's own filesystem, because nobody had configured a volume. On a busy Saturday night at 9 PM, with 40 thumbnailer pods spread across 8 nodes, the node disks filled up.

The kubelet reported `DiskPressure` and began evicting pods, including the API pods sharing those nodes. For 14 minutes, about 30,000 new uploads showed grey boxes instead of thumbnails. While digging in, Harsh found a second problem: an nginx config change pushed two days earlier had never reached the pods, because the ConfigMap was mounted with `subPath`.

Both problems came down to how volumes were configured. This lesson covers the volume types you will use every day, how to mount them, and the options that decide whether things work.

![Map of this topic. A black header node, Volume Configuration, points to a dashed box with six parts. volumes and mounts, the two halves. emptyDir, scratch space and sharing. Config as files, ConfigMaps and Secrets. hostPath and PVCs, node and lasting data. Mount options, subPath and fsGroup. Interview questions, what they really ask.](../images/kubernetes-volume-configuration/1796029069083-116335363.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Volume Configuration Means

> 💡 **In one line**
> 
> Volume configuration is how you declare storage in a Pod spec under volumes and attach it to containers at chosen paths with volumeMounts, so data can outlive a container restart, be shared between containers, or arrive as files from ConfigMaps, Secrets and disks.

A container's own filesystem is temporary. Anything written there is lost when the container restarts, and it counts against the node's disk. Volumes fix that. Each volume type has a different lifetime and source.

| Volume type | Where the data comes from | How long it lives | Typical use |
|---|---|---|---|
| emptyDir | Empty directory on the node, or RAM | As long as the Pod | Scratch files, sharing between containers |
| configMap | A ConfigMap's keys as files | Follows the ConfigMap | nginx.conf, app.yaml |
| secret | A Secret's keys as files, in tmpfs | Follows the Secret | Passwords, TLS keys |
| projected | Several sources in one directory | Follows its sources | Config, Secret and token together |
| downwardAPI | Pod labels, annotations, resources | As long as the Pod | Labels read by an agent |
| hostPath | A path on the node itself | As long as the node | Node agents and log collectors |
| persistentVolumeClaim | A disk such as EBS or Azure Disk | Beyond the Pod | Databases, uploads |

---

## 2. volumes and volumeMounts: The Two Halves

Every volume is configured in two places. `spec.volumes` declares the volume once for the whole Pod. `volumeMounts` inside each container says where that container sees it. A volume declared but not mounted does nothing, and a mount that names a missing volume is rejected.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: thumbnailer
spec:
  containers:
    - name: worker
      image: ghcr.io/example/thumbnailer:1.8.0
      volumeMounts:
        - name: scratch
          mountPath: /scratch
    - name: nginx
      image: nginx:1.27
      volumeMounts:
        - name: scratch
          mountPath: /usr/share/nginx/html/thumbs
          readOnly: true
        - name: nginx-conf
          mountPath: /etc/nginx/conf.d
  volumes:
    - name: scratch
      emptyDir:
        sizeLimit: 10Gi
    - name: nginx-conf
      configMap:
        name: nginx-conf
```

*One emptyDir is shared by two containers at different paths. Only the worker can write to it.*

![Volumes and mounts in one Pod. At the top are two volumes: scratch, an emptyDir with a 10Gi limit, highlighted yellow, and nginx-conf, a configMap volume. Below, the worker container mounts scratch at /scratch, read write. The nginx container, shown in black, mounts scratch as its thumbs folder and nginx-conf as conf.d.](../images/kubernetes-volume-configuration/1796029070253-862217219.png)

*Volumes belong to the Pod. Each container picks which ones it mounts and where.*

To check what a running Pod actually mounted, use `kubectl describe pod thumbnailer`. The relevant part looks like this on a test cluster; names and paths match the YAML above.

```plaintext
    Mounts:
      /scratch from scratch (rw)
      /var/run/secrets/kubernetes.io/serviceaccount from kube-api-access-8xq2d (ro)
Volumes:
  scratch:
    Type:       EmptyDir (a temporary directory that shares a pod's lifetime)
    Medium:
    SizeLimit:  10Gi
  nginx-conf:
    Type:      ConfigMap (a volume populated by a ConfigMap)
    Name:      nginx-conf
    Optional:  false
```

The `kube-api-access` mount is added automatically. It is a projected volume holding the service account token, which you will meet again in section 4.

---

## 3. emptyDir: Scratch Space and Sharing

An `emptyDir` is created empty when the Pod starts on a node and deleted when the Pod is removed. It survives container restarts, so a crashed worker does not lose half finished files. It is the right home for temporary files, caches and anything two containers in one Pod need to share.

```yaml
volumes:
  - name: scratch
    emptyDir:
      sizeLimit: 10Gi
  - name: fast-cache
    emptyDir:
      medium: Memory
      sizeLimit: 256Mi
```

*This snippet goes in a Pod spec. The first volume uses node disk; the second is RAM backed tmpfs.*

- **sizeLimit:** if the volume grows past it, the kubelet evicts the Pod instead of letting it fill the node. The Pod is replaced, and other Pods on the node are protected.
- **medium: Memory:** mounts a tmpfs. It is very fast, but every byte written counts against the container's memory limit, so a large file can trigger an OOM kill.
- **ephemeral-storage limits:** also set `resources.limits.ephemeral-storage` on the container, which caps disk use of its writable layer, logs and disk backed emptyDir volumes together.

When a limit is hit, the Pod events tell you exactly why. This is the kind of event you see; your numbers will differ.

```bash
kubectl get events --field-selector reason=Evicted -n media
```

```plaintext
LAST SEEN   TYPE      REASON    OBJECT                             MESSAGE
2m          Warning   Evicted   pod/thumbnailer-7c9d4f6b8d-q8tln   Usage of EmptyDir volume "scratch" exceeds the limit "10Gi".
```

---

## 4. ConfigMap, Secret and Projected Volumes

Configuration files belong in ConfigMaps and credentials in Secrets. Mounted as volumes, each key becomes a file named after the key.

```yaml
volumes:
  - name: nginx-conf
    configMap:
      name: nginx-conf
      items:
        - key: default.conf
          path: default.conf
      defaultMode: 0444
  - name: tls
    secret:
      secretName: thumbs-tls
      defaultMode: 0400
  - name: app-bundle
    projected:
      sources:
        - configMap:
            name: app-settings
        - secret:
            name: api-keys
        - downwardAPI:
            items:
              - path: labels
                fieldRef:
                  fieldPath: metadata.labels
```

*`items` picks keys and file names. `defaultMode` sets file permissions. `projected` merges several sources into one directory.*

- **Updates:** when the ConfigMap or Secret changes, the kubelet updates the mounted files, usually within a minute or two. The app still has to reload; nginx needs `nginx -s reload` or a restart.
- **The subPath trap:** a file mounted with `subPath` is copied once and **never** updated. This was Harsh's second bug.
- **Mounting over a directory:** mounting a ConfigMap at `/etc/nginx` hides everything the image had there. Mount at a dedicated folder such as `/etc/nginx/conf.d` instead.

---

## 5. hostPath and PersistentVolumeClaims

`hostPath` mounts a file or directory from the node itself. Log collectors such as Fluent Bit use it to read `/var/log` on every node. For normal apps it is a bad idea: the data is tied to one node, and a container with write access to the host filesystem can damage the node or escape its isolation. The Pod Security Standards baseline profile does not allow hostPath at all.

When data must survive the Pod being deleted or moved, use a `persistentVolumeClaim`. The Pod only names the claim, and the cluster provides a real disk behind it. The storage modules later in this course go deep on PVs, PVCs and StorageClasses; here is just the Pod side.

```yaml
volumes:
  - name: uploads
    persistentVolumeClaim:
      claimName: uploads-pvc
```

*The claim must already exist in the same namespace, or the Pod stays Pending.*

![Decision tree for picking a volume type. A yellow question node, what does the data need, has three branches. Settings or secrets lead to configMap or secret volumes. Scratch or sharing leads to emptyDir, and from there, if it must be very fast and small, to medium Memory. Survive Pod deletion leads to persistentVolumeClaim, shown in black.](../images/kubernetes-volume-configuration/1796029070976-501616269.png)

*Start from what the data needs, not from the volume names.*

---

## 6. Mount Options That Decide Whether It Works

| Option | Where it goes | What it does |
|---|---|---|
| readOnly: true | volumeMounts | The container can read but never write the volume |
| subPath | volumeMounts | Mounts one file or subfolder instead of the whole volume; no live updates |
| subPathExpr | volumeMounts | Like subPath, but can use env vars such as $(POD_NAME) |
| items | configMap or secret volume | Picks which keys appear and under what file names |
| defaultMode | configMap or secret volume | File permissions, 0644 by default |
| fsGroup | Pod securityContext | Group ownership on supported volumes so non root users can write |

`fsGroup` solves the classic *permission denied* error when an image runs as a non root user. Kubernetes changes group ownership of supported volumes, such as emptyDir and most PVC disks, to that group when they mount.

```yaml
securityContext:
  runAsUser: 1000
  runAsGroup: 3000
  fsGroup: 3000
  fsGroupChangePolicy: OnRootMismatch
```

*This goes at Pod level. `OnRootMismatch` skips the slow recursive ownership change when the volume root already matches, which matters for large disks.*

> 💡 **A quick health check for any Pod**
> 
> For every volume, ask three questions. Is it mounted read only where it should be? Will it update if the source changes, or is it a subPath? And what stops it from filling the node, a sizeLimit or a real disk?

---

## 7. Harsh's Saturday Night, Fixed Properly

Here is what Harsh changed the following week.

1. **Give temp files a home:** add an emptyDir named `scratch` with `sizeLimit: 10Gi` and point ffmpeg's output at `/scratch`.
2. **Cap the whole container:** set `ephemeral-storage` requests of 8Gi and limits of 12Gi so the scheduler places pods on nodes with space.
3. **Clean up per job:** the worker deletes its files after each upload, so one pod stays well under the limit.
4. **Drop the subPath:** mount the nginx ConfigMap as a directory at `/etc/nginx/conf.d`, so updates arrive.
5. **Reload on change:** a small sidecar watches the folder and runs `nginx -s reload`, so new config applies without a restart.
6. **Fix permissions once:** set `fsGroup: 3000` so the non root worker can write to `/scratch`.

The next Saturday peak handled 52 thumbnailer pods. One video with a bug in ffmpeg grew its scratch folder past 10 GB; that single pod was evicted and replaced, and nothing else on the node noticed. A config change to nginx went live in about 90 seconds without a deploy.

---

## 8. Common Myths

**✅ Pros**

- Reality: emptyDir survives container restarts and is deleted only when the Pod goes away.
- Reality: subPath mounts never receive ConfigMap or Secret updates.
- Reality: a Memory backed emptyDir counts against the container's memory limit.
- Reality: hostPath ties a Pod to one node and weakens isolation, so keep it for node agents.

**❌ Cons**

- Myth: emptyDir data is lost every time the container crashes.
- Myth: every ConfigMap mount picks up changes automatically.
- Myth: a RAM backed emptyDir is free extra memory.
- Myth: hostPath is a simple way to persist app data.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing temp files to the container filesystem | Node disks fill and pods get evicted | Use an emptyDir with sizeLimit |
| Mounting a ConfigMap at /etc/nginx | Every file from the image disappears | Mount at a dedicated subfolder |
| Using subPath for config that changes | Changes never reach the Pod | Mount the whole volume as a directory |
| Running as non root without fsGroup | Permission denied on volume writes | Set fsGroup in the Pod securityContext |
| Using hostPath for app data | Data is lost when the Pod moves nodes | Use a persistentVolumeClaim |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| volumes vs volumeMounts? | Declared once per Pod, mounted per container at a path |
| When is emptyDir deleted? | When the Pod is removed; it survives container restarts |
| Why did my ConfigMap change not apply? | subPath mounts never update; env vars need a restart; app must reload |
| Why avoid hostPath? | Node coupling, security risk, blocked by Pod Security baseline |
| How do you fix permission denied on a volume? | fsGroup, runAsUser, and OnRootMismatch for big volumes |

#### A weak answer and a strong one

> Volumes are used to store data in Kubernetes. We use them so data is not lost.

> A volume is declared once in the Pod spec and mounted into each container with volumeMounts. I pick the type by lifetime: emptyDir with a sizeLimit for scratch files, ConfigMap and Secret volumes for config, and a PVC when data must outlive the Pod. Once a ConfigMap change never reached our nginx pods because of a subPath mount, so now we mount config directories and reload on change.

The second answer explains the structure, chooses types by lifetime and adds a real debugging story with the reason behind it.

---

## 11. Try This Today

About 30 minutes on a free kind or minikube cluster.

- **Share a folder:** create a Pod with two busybox containers sharing an emptyDir; write a file from one with `kubectl exec` and read it from the other.
- **Survive a restart:** give the writer the command `sleep 120` so it exits and restarts, then confirm the file is still there once the RESTARTS count goes up.
- **Hit the limit:** set `sizeLimit: 50Mi`, write 100 MB with `dd if=/dev/zero of=/data/big bs=1M count=100` and watch the eviction event appear within a minute or two.
- **Watch updates:** mount a ConfigMap once as a directory and once with subPath, edit it, and compare the two files after two minutes.

---

## 12. Key Takeaways

- Volumes are declared once under spec.volumes and mounted per container with volumeMounts.
- emptyDir lives as long as the Pod; give it a sizeLimit so it cannot fill the node.
- ConfigMap and Secret volumes update in place, except when mounted with subPath.
- Use hostPath only for node agents, and a persistentVolumeClaim for data that must last.
- readOnly, items, defaultMode and fsGroup decide whether a mount is safe and usable.
- Next up is **Secret Types**, which explains Opaque, TLS, docker registry, basic auth and service account token Secrets, and when to use each one.
