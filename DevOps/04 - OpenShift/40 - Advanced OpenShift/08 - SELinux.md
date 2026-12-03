# SELinux

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-selinux-2

Harsh was the platform engineer at a B2B software company in Pune. Every build for its 340 developers pulled Maven and npm packages through a single Nexus Repository pod on OpenShift. The pod's persistent volume was 1.2 TB and held about 7.8 million small files: jars, tarballs and their checksum files.

Once a month the worker nodes were patched and rebooted. Every time, the Nexus pod took 26 minutes to come back, and for those 26 minutes every pipeline in the company failed at the dependency step. The node showed almost no CPU use while the pod waited. A senior engineer suggested running Nexus under the `privileged` SCC, because "privileged pods start instantly." That would work, and would also remove SELinux confinement from the one pod every build trusted.

![Map of this topic. A black header node reads Advanced SELinux on OpenShift and points to six parts in a dashed box. SCC strategies, MustRunAs or RunAsAny. Booleans, set by MachineConfig. Slow volume relabels, millions of files. Harsh's slow restart, 26 minutes for Nexus. Skipping the relabel, CRI-O and mount options. Interview questions, what they really ask.](../images/openshift-selinux-2/1796028653554-375041418.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Advanced SELinux Work Looks Like

> 💡 **In one line**
> 
> Advanced SELinux work on OpenShift means controlling how labels are chosen, applied and changed at cluster scale, through SCC strategies, CRI-O and kubelet relabel behaviour, policy booleans set by MachineConfig and custom profiles, so that workloads stay confined and still start and run fast.

The earlier SELinux lesson covered labels, `container_t`, per project MCS categories and AVC denials. This one covers what platform teams hit next: pods slowed down by labelling, settings needed on every node, and workloads that need more than `container_t` allows.

The rule stays the same: never fix an SELinux problem with `setenforce 0` or the privileged SCC.

---

## 2. SCC Strategies and the Types You Will Meet

The `seLinuxContext` field of an SCC decides who chooses a pod's label. Check it for the two SCCs you will compare most often. The outputs in this lesson are from an OpenShift 4.20 cluster; your names and numbers will differ.

```bash
oc get scc restricted-v2 privileged -o custom-columns=NAME:.metadata.name,SELINUX:.seLinuxContext.type
```

```plaintext
NAME            SELINUX
restricted-v2   MustRunAs
privileged      RunAsAny
```

- **MustRunAs:** the pod gets the project's MCS level from the `openshift.io/sa.scc.mcs` annotation and cannot pick its own type. This is what almost every workload should use.
- **RunAsAny:** the pod may set any `seLinuxOptions` it likes, including a different type. Grant it only through a narrow custom SCC, never by default.

| SELinux type | Where you see it | What it means |
|---|---|---|
| container_t | Normal pod processes | Confined; may use container_file_t with matching categories |
| container_file_t | Image files and relabelled volumes | The file type container_t is allowed to read and write |
| spc_t | Privileged containers | Super privileged container; effectively unconfined by SELinux |
| container_init_t | Containers that run systemd as PID 1 | A confined type with extra rights an init system needs |
| Custom type from a profile | Pods using a SelinuxProfile | container_t plus the exact extra rules you wrote |

This is why "privileged pods start instantly" is true. A privileged container runs as `spc_t`, so CRI-O does not relabel its volumes at all. It is fast for the same reason it is dangerous.

---

## 3. Why Big Volumes Make Pods Slow

When a confined pod mounts a volume, CRI-O makes sure every file on it carries the pod's label, for example `container_file_t:s0:c12,c31`. On most block volumes it does this by walking the whole tree and writing a label on every file and folder. For a few thousand files that takes a blink. For 7.8 million files on network storage it took Harsh's pod 26 minutes, every single start.

![Pod start sequence in two rows. First row, left to right: the pod is scheduled and its volume attached. The kubelet mounts the PVC on the node. CRI-O, in yellow, creates the container. Second row, left to right: CRI-O relabels every file, in yellow, about 7.8 million label writes. In black, the container starts 26 minutes later.](../images/openshift-selinux-2/1796028654441-113551712.png)

*The time goes into writing labels, not into pulling images or starting Java.*

The pod's events made the gap obvious. The image was already on the node, yet the container was created 25 minutes after it was pulled.

```bash
oc get events -n nexus --field-selector involvedObject.name=nexus-0 --sort-by=.lastTimestamp
```

```plaintext
LAST SEEN   TYPE     REASON                   OBJECT        MESSAGE
27m         Normal   Scheduled                pod/nexus-0   Successfully assigned nexus/nexus-0 to worker-4
27m         Normal   SuccessfulAttachVolume   pod/nexus-0   AttachVolume.Attach succeeded for volume "pvc-8c1e2f4a-6b3d-4c9e-9a7f-2d5b1e0c3f81"
26m         Normal   Pulled                   pod/nexus-0   Container image "docker.io/sonatype/nexus3:3.78.2" already present on machine
1m          Normal   Created                  pod/nexus-0   Created container: nexus
1m          Normal   Started                  pod/nexus-0   Started container nexus
```

Between `Pulled` and `Created` is where CRI-O relabels the volume. The labels on disk were already correct from the previous start, so all that work was repeated for nothing.

```bash
oc debug node/worker-4 -- chroot /host sh -c 'ls -dZ /var/lib/kubelet/pods/*/volumes/kubernetes.io~csi/pvc-8c1e2f4a-6b3d-4c9e-9a7f-2d5b1e0c3f81/mount'
```

```plaintext
Starting pod/worker-4-debug-p2v7d ...
To use host binaries, run `chroot /host`
system_u:object_r:container_file_t:s0:c12,c31 /var/lib/kubelet/pods/5f0d9b2e-7c41-4a8e-b6d3-91e2a4c7f058/volumes/kubernetes.io~csi/pvc-8c1e2f4a-6b3d-4c9e-9a7f-2d5b1e0c3f81/mount

Removing debug pod ...
```

---

## 4. Skipping the Relabel With CRI-O

CRI-O supports a pod annotation, `io.kubernetes.cri-o.TrySkipVolumeSELinuxLabel`. When it is set, CRI-O first looks at the label on the top folder of the volume. If it already matches what the pod needs, CRI-O skips the walk. On OpenShift this works especially well, because every pod in a project gets the same MCS level, so a pod restarted in the same project needs exactly the label the volume already has.

CRI-O only honours annotations that a runtime handler allows. So Harsh added a runtime handler called `selinux` through a MachineConfig. The file it writes on each worker is shown first in plain text, then as the MachineConfig that carries it.

```plaintext
[crio.runtime.runtimes.selinux]
runtime_path = "/usr/bin/crun"
runtime_root = "/run/crun"
runtime_type = "oci"
allowed_annotations = ["io.kubernetes.cri-o.TrySkipVolumeSELinuxLabel"]
```

*Contents of /etc/crio/crio.conf.d/99-selinux-skip. crun is the default OCI runtime on current OpenShift releases.*

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 99-worker-selinux-skip
  labels:
    machineconfiguration.openshift.io/role: worker
spec:
  config:
    ignition:
      version: 3.2.0
    storage:
      files:
        - path: /etc/crio/crio.conf.d/99-selinux-skip
          mode: 420
          overwrite: true
          contents:
            source: data:text/plain;charset=utf-8;base64,W2NyaW8ucnVudGltZS5ydW50aW1lcy5zZWxpbnV4XQpydW50aW1lX3BhdGggPSAiL3Vzci9iaW4vY3J1biIKcnVudGltZV9yb290ID0gIi9ydW4vY3J1biIKcnVudGltZV90eXBlID0gIm9jaSIKYWxsb3dlZF9hbm5vdGF0aW9ucyA9IFsiaW8ua3ViZXJuZXRlcy5jcmktby5UcnlTa2lwVm9sdW1lU0VMaW51eExhYmVsIl0K
```

*The same file, base64 encoded inside an Ignition config. Applying it reboots the worker pool one node at a time.*

```yaml
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: selinux
handler: selinux
```

*A RuntimeClass whose handler name matches the CRI-O runtime section.*

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: nexus
  namespace: nexus
spec:
  serviceName: nexus
  replicas: 1
  selector:
    matchLabels:
      app: nexus
  template:
    metadata:
      labels:
        app: nexus
      annotations:
        io.kubernetes.cri-o.TrySkipVolumeSELinuxLabel: "true"
    spec:
      runtimeClassName: selinux
      containers:
        - name: nexus
          image: docker.io/sonatype/nexus3:3.78.2
          ports:
            - containerPort: 8081
          volumeMounts:
            - name: data
              mountPath: /nexus-data
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes:
          - ReadWriteOnce
        resources:
          requests:
            storage: 1200Gi
```

*Only two lines change in the Nexus pod: the annotation and runtimeClassName.*

![Decision flow when a pod starts with a volume. In black, the pod starts with a volume. Yellow question: is the skip annotation allowed, meaning the RuntimeClass handler permits it? If no, in grey, a recursive relabel of every file on every start. If yes, yellow question: does the top folder label match, the same type and MCS level? If no, relabel once, and later starts skip. If yes, skip the walk and the container starts in seconds.](../images/openshift-selinux-2/1796028655160-508451103.png)

*The first start after the change still relabels. Every start after that skips.*

> **Note**
> 
> The skip only checks the top folder. If someone copies files onto the volume from a debug pod or another project with a different label, those files keep the wrong label and the app gets AVC denials. Keep each volume owned by one project.

---

## 5. Mount Option Relabelling in Newer Kubernetes

Upstream Kubernetes is moving the same idea into the kubelet itself. If a CSI driver declares `seLinuxMount: true` in its `CSIDriver` object, the kubelet can mount the volume with a `-o context=` option. Every file then *appears* with the pod's label instantly, and nothing is written to disk.

```bash
oc get csidriver -o custom-columns=NAME:.metadata.name,SELINUXMOUNT:.spec.seLinuxMount
```

*Prints true for drivers that support mount option labelling and none when the field is not set.*

- **Where it started:** with `ReadWriteOncePod` volumes, and recent releases extend it to other access modes.
- **The pod field:** `spec.securityContext.seLinuxChangePolicy` with `MountOption` or `Recursive`. Recursive keeps the old behaviour for pods that must share a volume with different labels.
- **The catch:** a mount carries one label, so two pods with different MCS levels cannot use the same volume at the same time on the same node.

Which access modes use mount options by default depends on your OpenShift version and storage driver, so check the release notes. Harsh's driver did not support it yet.

---

## 6. Setting Booleans the Supported Way

SELinux **booleans** are switches built into the policy that turn groups of rules on or off. Harsh's QA team also ran an old test image that starts systemd as PID 1, which needs the `container_manage_cgroup` boolean. Running `setsebool` by hand is lost on new nodes. The supported way is a MachineConfig with a systemd unit that sets it before the kubelet starts.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 99-worker-setsebool
  labels:
    machineconfiguration.openshift.io/role: worker
spec:
  config:
    ignition:
      version: 3.2.0
    systemd:
      units:
        - name: setsebool.service
          enabled: true
          contents: |
            [Unit]
            Description=Set SELinux booleans
            Before=kubelet.service

            [Service]
            Type=oneshot
            ExecStart=/sbin/setsebool container_manage_cgroup=on
            RemainAfterExit=true

            [Install]
            WantedBy=multi-user.target graphical.target
```

*Sets the boolean on every worker at boot, before kubelet.service.*

```bash
oc debug node/worker-4 -- chroot /host getsebool container_manage_cgroup
```

```plaintext
Starting pod/worker-4-debug-q8n3c ...
To use host binaries, run `chroot /host`
container_manage_cgroup --> on

Removing debug pod ...
```

One boolean affects every container on the pool, so read what it allows with `semanage boolean -l` before turning it on.

---

## 7. Recording a Profile Instead of Guessing

Some workloads need more than `container_t` gives, for example a backup job that reads a host path. The **Security Profiles Operator** can *record* what a pod actually does and produce a `SelinuxProfile` for you.

```bash
oc -n openshift-security-profiles patch spod spod --type=merge -p '{"spec":{"enableLogEnricher":true}}'
oc label namespace nexus spo.x-k8s.io/enable-recording=true
```

*Turn on the log enricher, then allow recording in the nexus project.*

```yaml
apiVersion: security-profiles-operator.x-k8s.io/v1alpha1
kind: ProfileRecording
metadata:
  name: blob-backup
  namespace: nexus
spec:
  kind: SelinuxProfile
  recorder: logs
  podSelector:
    matchLabels:
      app: blob-backup
```

*Record SELinux activity of pods labelled app=blob-backup.*

Run the workload through a normal cycle, then delete the pod. The operator writes a profile named after the recording and the container.

```bash
oc get selinuxprofiles -n nexus
```

```plaintext
NAME                 USAGE                              STATE
blob-backup-backup   blob-backup-backup_nexus.process   Installed
```

| Tool | How it builds policy | Best for |
|---|---|---|
| SPO ProfileRecording | Watches a real pod run and records what it touched | Cluster workloads, policy stored as YAML |
| SelinuxProfile by hand | You write allow rules for each type | Small, known extra permissions |
| udica | Reads a container's inspect output on a RHEL host | Single host containers with Podman |
| audit2allow | Turns AVC denials into rules | Learning only; often far too broad |

Always review a recorded profile. Anything the pod touched during recording ends up in it.

---

## 8. Harsh's Fix, Step by Step

1. **Measure:** pod events showed 25 minutes between `Pulled` and `Created` with the image already present.
2. **Confirm the cause:** `ls -dZ` showed the volume already labelled with the project's level, so the relabel was repeated work.
3. **Reject privileged:** `spc_t` would skip the relabel by removing confinement from the build system's most trusted pod.
4. **Allow the annotation:** a MachineConfig added a CRI-O runtime handler named `selinux`, rolled out on a Saturday.
5. **Opt in one workload:** a `selinux` RuntimeClass plus the skip annotation on the Nexus StatefulSet only.
6. **Verify:** the first start relabelled as before; the next restart reached Ready in 48 seconds with no AVC denials.

At the next monthly patch window, builds failed for under a minute instead of 26, and Nexus still ran as `container_t` with its project's categories.

> 💡 **Why this beats the privileged SCC**
> 
> Privileged would have solved the start time by dropping every SELinux wall around a pod that serves code to every build. The annotation removes only the repeated work, and only when the labels are already correct, so the protection stays exactly where it was.

---

## 9. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: slow starts on huge volumes are usually repeated relabelling, and CRI-O can skip it safely.
- Reality: privileged pods start fast because they run as spc_t, which is unconfined.
- Reality: booleans and CRI-O settings belong in MachineConfigs so every node gets them.
- Reality: a recorded profile is a draft you review, not a finished policy.

**❌ Cons**

- Myth: a slow pod start with idle CPU means the storage is broken.
- Myth: privileged is a harmless way to make a pod start faster.
- Myth: setsebool on one node over oc debug is good enough.
- Myth: whatever the operator records is safe to use as is.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting privileged to fix slow starts | The pod runs as spc_t, unconfined | Use the skip annotation with a RuntimeClass |
| Allowing the skip annotation in the default runtime | Every pod can skip, including shared volumes | Add a separate handler and opt in per workload |
| Sharing one big volume across projects | Different MCS levels force relabels or denials | One project owns the volume |
| Setting booleans by hand | Lost on new nodes, unknown to the cluster | MachineConfig with a setsebool unit |
| Trusting audit2allow output | Rules far broader than needed | Record with SPO and review each rule |

---

## 10. Interview Questions on This Topic

Senior OpenShift and platform interviews ask these to see whether you can keep SELinux on under pressure.

| Question | What a strong answer includes |
|---|---|
| Why do privileged pods skip volume relabels? | They run as spc_t, so CRI-O does not label their volumes |
| A pod with a huge PVC takes 20 minutes to start. Why? | Recursive relabel by CRI-O on each start; check events and ls -dZ |
| How do you avoid repeated relabels safely? | TrySkipVolumeSELinuxLabel through a RuntimeClass, or mount option relabel where supported |
| How do you set an SELinux boolean on all workers? | MachineConfig with a systemd unit running setsebool before kubelet |
| MustRunAs versus RunAsAny? | Project MCS level forced, versus pod chooses its own seLinuxOptions |

#### A weak answer and a strong one

> If a pod is slow because of SELinux we give it the privileged SCC, or set the node to permissive for that app.

> Our Nexus pod took 26 minutes to start. Events showed the gap between Pulled and Created, and ls -dZ showed the volume was already labelled with the project's MCS level, so CRI-O was relabelling 7.8 million files for nothing. I added a CRI-O runtime handler that allows TrySkipVolumeSELinuxLabel through a MachineConfig, exposed it as a RuntimeClass, and opted in only Nexus. Restarts went to 48 seconds and the pod stayed container_t.

The strong answer proves the cause, rejects privileged with a reason and scopes the fix.

---

## 11. Try This Today

A free Fedora or RHEL VM shows the relabel cost on your own laptop. OpenShift Local, free with a Red Hat developer account, covers the cluster parts.

- **Feel the relabel:** on Fedora run `mkdir ~/big && for i in $(seq 1 200000); do : > ~/big/f$i; done`, then time `podman run --rm -v ~/big:/data:Z fedora true` twice and compare.
- **See the label it wrote:** run `ls -dZ ~/big` and find `container_file_t` with the categories Podman picked.
- **Compare SCCs:** on OpenShift Local run the `oc get scc` custom columns command above and list which SCCs use RunAsAny.
- **Read booleans:** on the VM run `getsebool -a | grep container` and look up what two of them allow.

---

## 12. Key Takeaways

- restricted-v2 uses MustRunAs for SELinux; privileged uses RunAsAny and runs containers as spc_t, unconfined.
- CRI-O relabels volume files on each start for confined pods, which can take many minutes on millions of files.
- TrySkipVolumeSELinuxLabel, allowed through a CRI-O handler and RuntimeClass, skips the walk when labels already match. Harsh cut Nexus restarts from 26 minutes to 48 seconds.
- Mount option relabelling with seLinuxChangePolicy is the upstream direction; check your version and CSI driver.
- Set booleans and CRI-O settings through MachineConfigs, and record custom profiles with the Security Profiles Operator.
- Next up is **Kernel tuning**, which shows how to change sysctls and boot arguments across nodes and pods the supported way.
