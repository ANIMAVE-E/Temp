# Linux capabilities

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-linux-capabilities

Siya was a site reliability engineer at a lending fintech in Gurugram. The loan disbursal service ran 23 replicas on OpenShift and sent every payout to a partner bank's API. The bank required mutual TLS, so each pod had a small proxy sidecar, and an init container wrote one iptables rule that redirected traffic for the bank's network, 10.60.0.0/16, to the proxy on port 15001. The init container needed network admin rights, and the fastest way anyone had found was `privileged: true` on the whole pod.

In the quarterly security scan, those 23 pods were the only application pods in the cluster running privileged. Each one could see the node's devices and had all 41 Linux capabilities, for the sake of a rule that took two seconds to write at startup. The auditor's note said "privileged containers in a payments path, fix within 30 days". The platform lead asked Siya a simple question: what exactly does that init container need? Answering it meant understanding Linux capabilities.

![Map of this topic. A black header node reads Linux capabilities and points to six parts in a dashed box. Root split up, 41 separate powers. SCC rules, allowed, default and drop. The five sets, effective, bounding and more. Siya's 23 pods, from privileged to two capabilities. In containers, add and drop in YAML. Interview questions, what they really ask.](../images/openshift-linux-capabilities/1796024951938-701383255.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Linux Capabilities Are

> 💡 **In one line**
> 
> Linux capabilities split the all powerful root user into about 41 separate privileges, such as binding to low ports or changing network settings, so a process can be given only the specific privileges it needs instead of full root.

Old Unix had two kinds of process: root (UID 0), which skipped almost every permission check, and everyone else. That was too coarse. A web server that only needs port 80 should not also be able to load kernel modules.

Since kernel 2.2, Linux checks a named **capability** for each privileged action. Changing a file's owner needs `CAP_CHOWN`. Binding a port below 1024 needs `CAP_NET_BIND_SERVICE`. Changing routes or firewall rules needs `CAP_NET_ADMIN`. Current kernels define 41 of them, from `CAP_CHOWN` (number 0) to `CAP_CHECKPOINT_RESTORE` (number 40).

> Root is not one power. It is a bundle of 41, and containers let you hand out just the ones you need.

---

## 2. The Capabilities You Will Meet

| Capability | Lets a process | Where you see it |
|---|---|---|
| CHOWN | Change file owners | Entrypoints that run chown on start |
| DAC_OVERRIDE | Ignore file read, write and execute permissions | Root containers writing anywhere |
| SETUID, SETGID | Switch to other users or groups | Images that start as root, then drop to a user |
| KILL | Send signals to processes of other users | Process supervisors |
| NET_BIND_SERVICE | Bind ports below 1024 | Web servers on port 80 or 443 |
| NET_RAW | Use raw and packet sockets | ping, tcpdump, some iptables use |
| NET_ADMIN | Change interfaces, routes and firewall rules | Service mesh init containers, VPN tools |
| SYS_PTRACE | Trace and inspect other processes | Debuggers, some profilers |
| SYS_ADMIN | Mount file systems and much more | Treat it as nearly full root |
| SYS_MODULE | Load kernel modules | Almost never in a container |

Kubernetes and OpenShift YAML use the names without the `CAP_` prefix, so `CAP_NET_ADMIN` becomes `NET_ADMIN`.

---

## 3. The Five Capability Sets

Every process carries five sets of capabilities. You only need to remember what each one is for.

- **Effective:** the set the kernel actually checks right now.
- **Permitted:** the upper limit the process may switch on in its effective set.
- **Bounding:** a ceiling. Nothing outside it can ever be gained, even by running a program with file capabilities.
- **Inheritable:** capabilities that may pass across `execve` to a new program.
- **Ambient:** capabilities a non root process keeps across `execve` without file capabilities.

The kernel shows all five in `/proc/<pid>/status` as hex bitmasks, and `capsh` from the libcap tools turns them into names. These outputs are from an Ubuntu 24.04 VM; your values for a normal user shell will look similar.

```bash
grep Cap /proc/self/status
capsh --decode=000001ffffffffff
```

*A normal user shell, then decoding the full 41 bit mask.*

```plaintext
CapInh:	0000000000000000
CapPrm:	0000000000000000
CapEff:	0000000000000000
CapBnd:	000001ffffffffff
CapAmb:	0000000000000000
0x000001ffffffffff=cap_chown,cap_dac_override,cap_dac_read_search,cap_fowner,cap_fsetid,cap_kill,cap_setgid,cap_setuid,cap_setpcap,cap_linux_immutable,cap_net_bind_service,cap_net_broadcast,cap_net_admin,cap_net_raw,cap_ipc_lock,cap_ipc_owner,cap_sys_module,cap_sys_rawio,cap_sys_chroot,cap_sys_ptrace,cap_sys_pacct,cap_sys_admin,cap_sys_boot,cap_sys_nice,cap_sys_resource,cap_sys_time,cap_sys_tty_config,cap_mknod,cap_lease,cap_audit_write,cap_audit_control,cap_setfcap,cap_mac_override,cap_mac_admin,cap_syslog,cap_wake_alarm,cap_block_suspend,cap_audit_read,cap_perfmon,cap_bpf,cap_checkpoint_restore
```

The normal user has nothing effective, but the bounding set is full, so a program with file capabilities could still gain some. Files can carry capabilities too. On the same VM, a small Go status server built by the team could not listen on port 80 as user `app` until a file capability was set on it.

```bash
./status-server --port 80
sudo setcap cap_net_bind_service=+ep ./status-server
getcap ./status-server
./status-server --port 80
```

```plaintext
listen tcp :80: bind: permission denied
./status-server cap_net_bind_service=ep
listening on :80
```

---

## 4. Capabilities Inside Containers

A container is just a Linux process, so all of this applies. The container runtime, CRI-O on OpenShift, builds the capability sets from a short default list and from the pod's `securityContext`. The default list includes `CHOWN`, `DAC_OVERRIDE`, `FOWNER`, `SETUID`, `SETGID`, `KILL` and `NET_BIND_SERVICE`, but the restricted-v2 SCC drops all of them.

```yaml
securityContext:
  capabilities:
    drop:
      - ALL
    add:
      - NET_ADMIN
```

*Drop everything, then add back exactly one. This is the pattern to aim for.*

![Flow from top to bottom. The pod securityContext says drop ALL and add NET_ADMIN. In yellow, SCC admission checks whether NET_ADMIN is allowed. CRI-O builds the sets, so the bounding set is NET_ADMIN only. In yellow, which UID runs, root or non root. In black, the effective set: root gets the capability, a non root process does not.](../images/openshift-linux-capabilities/1796024952880-243461452.png)

*The UID decides whether an added capability is actually usable.*

That last box catches almost everyone. When the container runs as root (UID 0), the added capabilities land in the permitted and effective sets, so the process can use them. When it runs as a non root UID, the added capabilities reach only the bounding set, and the effective set stays empty. Kubernetes does not set ambient capabilities, and with `allowPrivilegeEscalation: false` file capabilities are not honoured either.

> **Note**
> 
> For a non root app that wants port 80, the simple answer is not a capability at all. Listen on 8080 and let the Service map port 80 to it.

---

## 5. How SCCs Control Capabilities

Three SCC fields decide what a pod may do with capabilities.

- **allowedCapabilities:** capabilities a container may add. `*` means any.
- **defaultAddCapabilities:** capabilities added to every container even if the pod does not ask.
- **requiredDropCapabilities:** capabilities that are always dropped. `ALL` drops everything not explicitly added.

```bash
oc get scc anyuid nonroot-v2 privileged restricted-v2 -o custom-columns='NAME:.metadata.name,ALLOWED:.allowedCapabilities,DROP:.requiredDropCapabilities'
```

*Output from an OpenShift 4.18 cluster.*

```plaintext
NAME            ALLOWED              DROP
anyuid          <none>               [MKNOD]
nonroot-v2      [NET_BIND_SERVICE]   [ALL]
privileged      [*]                  <none>
restricted-v2   [NET_BIND_SERVICE]   [ALL]
```

When Siya removed `privileged: true` and simply added NET_ADMIN, the ReplicaSet could not create pods. The event, trimmed to the interesting providers, read:

```plaintext
Error creating: pods "disbursal-7c4d8f9b6-" is forbidden: unable to validate against any security context constraint: [provider restricted-v2: .initContainers[0].runAsUser: Invalid value: 0: must be in the ranges: [1000720000, 1000729999], provider restricted-v2: .initContainers[0].capabilities.add: Invalid value: "NET_ADMIN": capability may not be added, provider restricted-v2: .initContainers[0].capabilities.add: Invalid value: "NET_RAW": capability may not be added]
```

---

## 6. Siya's Fix, Step by Step

![Two rows. Top row from left to right, in grey: before, privileged true. Then 41 capabilities plus host devices. Then in yellow, find the real need, one iptables nat rule. This leads to the second row: in yellow the init container with NET_ADMIN and NET_RAW, then the app and proxy containers with drop ALL and non root, then in black, after: 23 pods and zero privileged.](../images/openshift-linux-capabilities/1796024953838-309679121.png)

*Replace the privileged flag with the two capabilities the init container really uses.*

Siya built a custom SCC from restricted-v2 with three changes: it allows NET_ADMIN and NET_RAW, it lets the init container run as UID 0, and it allows fewer volume types. Writing iptables rules needs the capability in the effective set, and as section 4 showed, that only happens for root.

```yaml
apiVersion: security.openshift.io/v1
kind: SecurityContextConstraints
metadata:
  name: egress-init-caps
allowHostDirVolumePlugin: false
allowHostIPC: false
allowHostNetwork: false
allowHostPID: false
allowHostPorts: false
allowPrivilegeEscalation: false
allowPrivilegedContainer: false
allowedCapabilities:
  - NET_ADMIN
  - NET_RAW
defaultAddCapabilities: null
requiredDropCapabilities:
  - ALL
fsGroup:
  type: MustRunAs
priority: null
readOnlyRootFilesystem: false
runAsUser:
  type: RunAsAny
seLinuxContext:
  type: MustRunAs
seccompProfiles:
  - runtime/default
supplementalGroups:
  type: RunAsAny
users: []
groups: []
volumes:
  - configMap
  - downwardAPI
  - emptyDir
  - projected
  - secret
```

*egress-init-caps.yaml: granted only to the disbursal service account through a RoleBinding, as in the Custom SCC lesson.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: disbursal
  namespace: lending
spec:
  replicas: 23
  selector:
    matchLabels:
      app: disbursal
  template:
    metadata:
      labels:
        app: disbursal
      annotations:
        openshift.io/required-scc: egress-init-caps
    spec:
      serviceAccountName: disbursal
      securityContext:
        seccompProfile:
          type: RuntimeDefault
      initContainers:
        - name: egress-init
          image: registry.example.com/platform/egress-init:1.3.0
          command:
            - iptables
            - -t
            - nat
            - -A
            - OUTPUT
            - -p
            - tcp
            - -d
            - 10.60.0.0/16
            - -j
            - REDIRECT
            - --to-ports
            - "15001"
          securityContext:
            runAsUser: 0
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
              add:
                - NET_ADMIN
                - NET_RAW
      containers:
        - name: app
          image: registry.example.com/lending/disbursal:4.8.2
          securityContext:
            runAsNonRoot: true
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
        - name: mtls-proxy
          image: registry.example.com/platform/mtls-proxy:2.1.0
          ports:
            - containerPort: 15001
          securityContext:
            runAsNonRoot: true
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
```

*disbursal-deploy.yaml: root with two capabilities for a few seconds in the init container, nothing for the long running containers.*

- **runAsUser: 0 only on the init container:** the SCC allows any UID, so the app and proxy set `runAsNonRoot: true`, and their images declare a numeric non root USER.
- **NET_ADMIN and NET_RAW:** the rule changes the pod's own network namespace, not the node's, so the blast radius is one pod.
- **drop ALL everywhere:** nothing from the runtime's default list survives.

Before rolling out, Siya ran a throwaway pod with the same init container security settings and `sleep` as its command, then read its capabilities.

```bash
oc exec -n lending capcheck -- grep Cap /proc/1/status
capsh --decode=0000000000003000
```

```plaintext
CapInh:	0000000000000000
CapPrm:	0000000000003000
CapEff:	0000000000003000
CapBnd:	0000000000003000
CapAmb:	0000000000000000
0x0000000000003000=cap_net_admin,cap_net_raw
```

Two bits, numbers 12 and 13, instead of all 41. The bounding set matches, so nothing else can ever be gained in that container.

> 💡 **What changed**
> 
> The payouts still flow through the same proxy, with the same iptables rule. The difference is that the only privileged step is a short lived init container holding two capabilities inside its own pod network, and the long running app holds none. The auditor closed the finding in 9 days, and the platform team later noted that service meshes on OpenShift use a CNI plugin to avoid even that init container.

---

## 7. Myth vs Reality

**✅ Pros**

- Reality: root in a container with all capabilities dropped cannot change routes, bind low ports or load modules.
- Reality: an added capability is effective only for root; a non root process gets it in the bounding set only.
- Reality: SYS_ADMIN covers so many actions that it is close to full root, so treat it like privileged.
- Reality: privileged also gives device access and turns off other protections, far beyond capabilities.

**❌ Cons**

- Myth: UID 0 in a container is always all powerful.
- Myth: adding NET_BIND_SERVICE lets any non root container bind port 80.
- Myth: SYS_ADMIN is a narrow, safe capability to add.
- Myth: privileged: true is the same as adding every capability.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using privileged for one capability | The pod gets 41 capabilities and host devices | Drop ALL and add only what is needed |
| Writing CAP_NET_ADMIN in YAML | The pod fails validation or the add is wrong | Use NET_ADMIN without the prefix |
| Adding a capability to a non root container | It never becomes effective, the app still fails | Run that step as root briefly or redesign |
| Adding SYS_ADMIN to make something work | Near root power inside the pod | Find the exact capability from the error |
| Forgetting the SCC side | Pod is rejected with capability may not be added | Grant a custom SCC with allowedCapabilities |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are Linux capabilities? | Root split into about 41 privileges, checked per action by the kernel |
| Name the capability sets. | Effective, permitted, bounding, inheritable, ambient, and what bounding means |
| How do you give a container one capability? | drop ALL, add one, plus an SCC whose allowedCapabilities includes it |
| Why might an added capability not work? | Non root UID: it lands only in bounding, no ambient, no_new_privs blocks file caps |
| How do you check a running container's capabilities? | grep Cap /proc/1/status and capsh --decode |

#### A weak answer and a strong one

> Capabilities are like permissions for containers. If a container needs more access, I make it privileged.

> Capabilities split root into about 41 privileges like NET_ADMIN and NET_BIND_SERVICE. I drop ALL and add only what the process uses, and on OpenShift the SCC must list it in allowedCapabilities. Added capabilities become effective only for root, so for a non root app I usually redesign instead, like listening on 8080. I replaced privileged on 23 pods with an init container holding NET_ADMIN and NET_RAW, and checked CapEff in /proc/1/status was 3000.

The strong answer explains the model, the OpenShift control point and the root versus non root rule, and backs it with a real check.

---

## 10. Try This Today

This takes about 20 minutes on any Linux VM, WSL or a free tier cloud instance, plus OpenShift Local if you have it.

- **Read your own:** run `grep Cap /proc/self/status` as a normal user and with `sudo`, then decode both with `capsh --decode=`.
- **Try a file capability:** write a tiny server that listens on port 80, see it fail, then `sudo setcap cap_net_bind_service=+ep` on it and run it again.
- **In a container:** with Podman, run `podman run --rm --cap-drop=ALL --cap-add=NET_ADMIN registry.access.redhat.com/ubi9/ubi-minimal grep Cap /proc/1/status` and decode CapEff.
- **On OpenShift Local:** create a pod that adds NET_ADMIN under restricted-v2 and read the *capability may not be added* error.

---

## 11. Key Takeaways

- Linux capabilities split root into about 41 separate privileges that the kernel checks per action.
- The effective set is what counts; the bounding set is a ceiling nothing can go above.
- In pods, drop ALL and add back only the exact capability, written without the CAP_ prefix.
- Added capabilities are effective for root only; a non root process gets them in the bounding set alone.
- On OpenShift, allowedCapabilities, defaultAddCapabilities and requiredDropCapabilities in the SCC decide what a pod may add.
- Next up is **UID/GID**, which explains how OpenShift picks user and group IDs for every pod and how to build images that work with them.
