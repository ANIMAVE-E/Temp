# Volumes

*Kubernetes › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-volumes

Kartik was a DevOps engineer at an OTT streaming startup in Chennai that serves Tamil and Telugu shows to about 9 lakh monthly users. A thumbnailer service ran as 12 Pods on EKS. Each Pod had two containers: an app that generated poster thumbnails, and nginx that served them to the mobile app. Each Pod built up about 6 GB of thumbnails as a cache.

Two things kept going wrong. First, nginx returned 404 for every thumbnail, because the two containers each had their own filesystem and could not see each other's files. A developer patched that by writing thumbnails to a `hostPath` on the node. Then, every time the app container hit its memory limit and restarted, or a Pod moved to another node, the cache was gone or stranded. Regenerating 6 GB took about 20 minutes per Pod, CPU on the nodes spiked to 90%, and users stared at grey boxes on the home screen. Kartik needed to understand what a Kubernetes volume really is and which kind fits which job.

![Map of this topic. A black header node says Volumes and points to a dashed box with six parts in two rows. Top row: why volumes, because container files vanish, in yellow. How they are wired, volumes and mounts. emptyDir, shared scratch space. Bottom row: hostPath, node files with big risks, in yellow. Other types, projected, ephemeral and PVC. Interview questions, what they really ask, in grey.](../images/kubernetes-volumes/1796029043084-540814807.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why Containers Need Volumes

> 💡 **In one line**
> 
> A Kubernetes volume is a directory defined at the Pod level and mounted into one or more of its containers, whose contents and lifetime depend on the volume type, so data can survive a container restart and be shared between containers in the same Pod.

Every container writes to a thin writable layer on top of its image. That layer belongs to that one container instance. When the container restarts after a crash or an out of memory kill, the kubelet starts a fresh container from the image and the old layer is thrown away. Anything written there is gone.

Volumes fix two problems at once. They give data a lifetime longer than a single container, and they let several containers in a Pod read and write the same files. Some volume types go further and keep data even after the Pod is deleted; those are covered in the next few topics on persistent storage.

---

## 2. How a Volume Is Wired

Two fields always work together. `spec.volumes` declares what backs the storage. Each container's `volumeMounts` says where that storage appears inside the container. The `name` links them.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: thumbnailer
  namespace: media
spec:
  replicas: 12
  selector:
    matchLabels:
      app: thumbnailer
  template:
    metadata:
      labels:
        app: thumbnailer
    spec:
      containers:
        - name: app
          image: ghcr.io/reelkadai/thumbnailer:5.2.0
          volumeMounts:
            - name: thumbs
              mountPath: /data/thumbs
            - name: scratch
              mountPath: /scratch
          resources:
            limits:
              memory: 1Gi
        - name: nginx
          image: nginx:1.28
          ports:
            - containerPort: 80
          volumeMounts:
            - name: thumbs
              mountPath: /usr/share/nginx/html/thumbs
              readOnly: true
      volumes:
        - name: thumbs
          emptyDir:
            sizeLimit: 8Gi
        - name: scratch
          emptyDir:
            medium: Memory
            sizeLimit: 256Mi
```

*The same thumbs volume is mounted at different paths in two containers. nginx gets it read only.*

- **name:** must match between the volume and the mount.
- **mountPath:** the directory inside the container. It hides whatever the image had at that path.
- **readOnly:** stops a container from writing, which is good practice for anything that only serves or reads files.
- **subPath:** mounts a single file or subfolder of the volume instead of the whole thing.

![A Pod with two containers sharing one volume. The app container, which writes to /data/thumbs, and the nginx container, which serves the same files, both point to a yellow emptyDir volume named thumbs that lives as long as the Pod. The emptyDir points down to the node disk under /var/lib/kubelet/pods, shown in black.](../images/kubernetes-volumes/1796029043867-258430534.png)

*Both containers see the same directory because they mount the same Pod level volume.*

---

## 3. Volume Types at a Glance

| Type | Data lives until | Typical use |
|---|---|---|
| emptyDir | The Pod is removed from its node | Caches, scratch space, sharing files between containers |
| emptyDir with medium: Memory | The Pod is removed; held in RAM | Fast temporary files, small sensitive scratch data |
| hostPath | The node itself is gone | Node agents reading /var/log or a container runtime socket |
| configMap, secret | The source object is deleted | Config files, certificates, keys |
| downwardAPI and projected | The Pod is removed | Pod labels and names as files, merging several sources |
| persistentVolumeClaim | The claim and its volume are deleted | Databases, uploads, anything that must survive the Pod |
| ephemeral (generic) | The Pod is deleted | Large per Pod scratch disks from a StorageClass |
| csi | Depends on the driver | Cloud disks, file shares, secret stores |

> **Note**
> 
> Older in tree cloud volume types such as awsElasticBlockStore, azureDisk and gcePersistentDisk have been removed or redirected to CSI drivers. The gitRepo type is deprecated; clone with an init container into an emptyDir instead.

---

## 4. emptyDir in Practice

An `emptyDir` starts empty when the Pod is scheduled to a node and is deleted when the Pod leaves that node. It survives container crashes and restarts, which is exactly what Kartik's cache needed. On the node it lives under `/var/lib/kubelet/pods/<pod-uid>/volumes/kubernetes.io~empty-dir/`.

Check that both containers see the same files and how much space they have. The outputs below are from an EKS node on Amazon Linux 2023; your sizes will differ.

```bash
kubectl exec deploy/thumbnailer -n media -c nginx -- ls /usr/share/nginx/html/thumbs | head -3
kubectl exec deploy/thumbnailer -n media -c app -- df -h /data/thumbs /scratch
```

```plaintext
kaathal-s01e01.webp
kaathal-s01e02.webp
kaathal-s01e03.webp
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme0n1p1   80G   31G   50G  39% /data/thumbs
tmpfs           256M   12M  245M   5% /scratch
```

The disk backed volume reports the node's root disk, because that is where it lives. The memory backed one is a tmpfs.

- **sizeLimit:** if the Pod writes more than this, the kubelet evicts the Pod. Without a limit, one Pod can fill the node's disk and trigger disk pressure for every Pod there.
- **medium: Memory:** fast, but every byte counts against the container's memory limit. A 256Mi tmpfs inside a 1Gi limit leaves less room for the app.

Prove that the cache survives a container restart by killing the main process and checking again:

```bash
kubectl exec deploy/thumbnailer -n media -c app -- kill 1
kubectl get pods -n media -l app=thumbnailer | head -2
kubectl exec deploy/thumbnailer -n media -c nginx -- sh -c 'ls /usr/share/nginx/html/thumbs | wc -l'
```

*The thumbnailer app handles SIGTERM by shutting down, so the container exits and the kubelet starts a new one in the same Pod.*

```plaintext
NAME                           READY   STATUS    RESTARTS      AGE
thumbnailer-6d9f7c8b54-2xkqp   2/2     Running   1 (8s ago)    3h12m
41872
```

The container restarted, but all 41,872 thumbnails are still there. Note that `kubectl exec deploy/...` picks one Pod of the Deployment, so run the checks against a single named Pod in real debugging.

---

## 5. hostPath and Its Risks

A `hostPath` volume mounts a file or directory from the node itself. It is the right tool for a small set of jobs: log collectors reading `/var/log`, monitoring agents reading `/proc`, or tools that talk to the container runtime socket. These usually run as DaemonSets.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: log-reader
  namespace: logging
spec:
  containers:
    - name: reader
      image: busybox:1.37
      command: ["sh", "-c", "tail -F /host/var/log/syslog"]
      volumeMounts:
        - name: node-logs
          mountPath: /host/var/log
          readOnly: true
  volumes:
    - name: node-logs
      hostPath:
        path: /var/log
        type: Directory
```

*type: Directory makes the Pod fail to start if the path is missing, instead of silently creating an empty folder. DirectoryOrCreate, File, FileOrCreate and Socket are other options.*

For application data it is a trap. Data is tied to one node, so a rescheduled Pod lands on a different node with an empty or stale directory. A writable hostPath can also let a container change files on the node, which is a real security risk. The Pod Security Standards *baseline* profile forbids hostPath volumes for exactly this reason, so many clusters reject them outside system namespaces.

---

## 6. Other Types You Will Meet

#### projected, configMap, secret and downwardAPI

You saw configMap and secret volumes in the configuration module. A `projected` volume merges several such sources into one directory, and `downwardAPI` exposes Pod facts like labels as files.

#### Generic ephemeral volumes

When a Pod needs a large scratch disk that should not fill the node's root disk, a generic ephemeral volume creates a PersistentVolumeClaim from a StorageClass for that Pod and deletes it with the Pod.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: player-api
  namespace: media
  labels:
    app: player-api
spec:
  containers:
    - name: api
      image: ghcr.io/reelkadai/player-api:1.9.3
      volumeMounts:
        - name: app-config
          mountPath: /etc/player
          readOnly: true
        - name: cache
          mountPath: /var/cache/player
  volumes:
    - name: app-config
      projected:
        sources:
          - configMap:
              name: player-settings
          - secret:
              name: player-cdn-key
          - downwardAPI:
              items:
                - path: labels
                  fieldRef:
                    fieldPath: metadata.labels
    - name: cache
      ephemeral:
        volumeClaimTemplate:
          spec:
            accessModes: ["ReadWriteOnce"]
            storageClassName: gp3
            resources:
              requests:
                storage: 20Gi
```

*One directory gets config, a key and the Pod's labels. The cache gets its own 20 GiB disk from the gp3 StorageClass for the life of the Pod.*

#### persistentVolumeClaim

For data that must outlive the Pod, such as database files or user uploads, the Pod mounts a `persistentVolumeClaim`. The claim is backed by real storage such as an EBS volume, an Azure Disk or an NFS share. That is the subject of the next topics.

![Lifetime of data across volume kinds in two rows. Top row: the container layer, lost on restart, in grey. Then emptyDir, lost when the Pod goes. Then hostPath, stuck on one node. Bottom row: a PersistentVolumeClaim that outlives the Pod and the node, in yellow, connected to a storage backend such as EBS, Azure Disk or NFS, in black.](../images/kubernetes-volumes/1796029044658-709406315.png)

*Pick the shortest lifetime that is still long enough for your data.*

---

## 7. Kartik's Fix

1. **Remove hostPath:** thumbnails no longer touch the node's own folders, so Pods can move freely.
2. **Share an emptyDir:** one `thumbs` volume mounted in the app and, read only, in nginx. The 404s stopped.
3. **Cap it:** `sizeLimit: 8Gi` so one runaway Pod cannot fill an 80 GB node disk.
4. **Keep RAM separate:** only small scratch files go to a 256Mi memory backed emptyDir.
5. **Test restarts:** killing the app container left every thumbnail in place.

Container restarts now cost seconds instead of 20 minutes of regeneration, and node CPU stays near its normal 35%. Kartik also noted the limit: if a Pod is deleted, its emptyDir goes with it. For thumbnails that is fine, because they can be rebuilt. For user uploads it would not be, and that needs a PersistentVolumeClaim.

> 💡 **The question to ask**
> 
> How long must this data live? Until the container restarts, until the Pod goes, or beyond the Pod? Each answer points to a different volume type, and picking the shortest safe lifetime keeps clusters simple.

---

## 8. Common Myths

**✅ Pros**

- Reality: emptyDir survives container restarts and is deleted only when the Pod leaves the node.
- Reality: memory backed emptyDir counts against the container's memory limit.
- Reality: hostPath ties data to one node and is blocked by the baseline Pod Security profile.
- Reality: a volume is declared once per Pod and can be mounted by many containers.

**❌ Cons**

- Myth: emptyDir is wiped every time a container restarts.
- Myth: a tmpfs emptyDir is free extra memory.
- Myth: hostPath is an easy way to persist app data.
- Myth: each container needs its own copy of a volume.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing important files to the container layer | Lost on every restart | Mount a volume at that path |
| emptyDir without sizeLimit | One Pod fills the node disk and causes evictions | Set sizeLimit |
| hostPath for app data | Data stranded on one node, security risk | Use emptyDir or a PVC |
| Mounting over an image folder by mistake | Files baked into the image disappear | Mount at a dedicated path |
| Using emptyDir for user uploads | Uploads vanish when the Pod is deleted | Use a PersistentVolumeClaim |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a volume in Kubernetes? | Pod level directory, volumes plus volumeMounts, lifetime depends on type |
| When is an emptyDir deleted? | When the Pod leaves the node, not on container restart |
| Why avoid hostPath? | Node coupling, security risk, blocked by baseline Pod Security |
| How do two containers share files? | Both mount the same Pod volume, often an emptyDir |
| Volume vs PersistentVolume? | Volume lives in the Pod spec; PV is a cluster object that outlives Pods |

#### A weak answer and a strong one

> A volume is used to store data permanently in Kubernetes.

> A volume is a directory declared in the Pod spec and mounted into containers. Its lifetime depends on the type: emptyDir lives as long as the Pod, hostPath is tied to a node, and a persistentVolumeClaim outlives the Pod. I used a shared emptyDir with a sizeLimit so an app and an nginx sidecar could share a thumbnail cache that survives container restarts.

The strong answer avoids the word permanently, ties lifetime to type and gives a real use.

---

## 11. Try This Today

About 20 minutes on a free kind or minikube cluster.

- **Share files:** create a Pod with a busybox writer that runs `sh -c 'date >> /data/log.txt; sleep 30'` and an nginx container mounting the same emptyDir.
- **Watch restarts:** the writer exits every 30 seconds and the kubelet restarts it. After a few restarts, `cat` the file from nginx and see one line per run, proving the data survived.
- **Delete the Pod:** recreate it and confirm the file is gone. That is the emptyDir lifetime.
- **Try tmpfs:** set `medium: Memory` and run `df -h` inside to see the tmpfs.

---

## 12. Key Takeaways

- Container layers are lost on restart; volumes give data a longer life and let containers share it.
- Every volume is declared in spec.volumes and attached with volumeMounts.
- emptyDir lives as long as the Pod; always set a sizeLimit, and remember memory backed ones use RAM.
- hostPath is for node level agents, not application data.
- Use a PersistentVolumeClaim for anything that must survive the Pod.
- Next up is **Persistent Volume (PV)**, which explains the cluster level storage object that keeps data alive after Pods are gone.
