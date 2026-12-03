# Seccomp

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-seccomp

Neel was a site reliability engineer at a stock broking app in Mumbai. About 220 application pods ran on OpenShift: order routing, market data, margin checks and a dozen back office jobs. Ten days before the yearly regulator review, an external security auditor sent a finding that the team had never heard of: *18 pods run without a seccomp profile, so any process inside them can make every system call the kernel offers*.

The order routing pods were not on the list, but the PDF contract note generator was. It parsed files uploaded by customers, exactly the kind of service an attacker would try to break into. A teammate shrugged: "We already drop capabilities and SELinux is on. Do we really need this?" Neel was not sure either, so before changing 18 pods in production Neel set out to understand what seccomp actually adds and why those pods were missing it.

![Map of this topic. A black header node reads Seccomp on OpenShift and points to six parts in a dashed box. System call filters, what seccomp blocks. Profile types, RuntimeDefault and Localhost. SCC and pod spec, where the profile is set. Finding unconfined pods, an audit in one command. Neel's audit finding, 18 pods with no filter. Interview questions, what they really ask.](../images/openshift-seccomp/1796025194165-386010852.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Seccomp Is

> 💡 **In one line**
> 
> Seccomp (secure computing mode) is a Linux kernel feature that attaches a filter to a process and checks every system call it makes, allowing the safe ones and making the rest fail, so a compromised container can only ask the kernel for a limited set of things.

Every useful action a program takes goes through a **system call**: `openat` to open a file, `read` and `write`, `connect` for a network socket, `clone` to start a thread. Linux on x86_64 has more than 350 of them. A web service uses a small part of that list. Calls like `kexec_load` (load a new kernel), `init_module` (load a kernel module), `mount` or `keyctl` are never needed by an order API.

Seccomp in **filter mode** lets the container runtime attach a small BPF program to the container's first process. Children inherit it and can never remove it. Each system call is checked against the filter before the kernel acts.

![System call flow from top to bottom. The app needs the kernel, for example open, read, mount or ptrace. A system call is made and its number goes to the kernel. In yellow, the seccomp filter runs and checks the call number. If allowed, in black, the kernel does the work and the result goes back. If blocked, in grey, the call fails with Operation not permitted.](../images/openshift-seccomp/1796025195537-761674141.png)

*The filter sits in front of the kernel. A blocked call never reaches the code that would run it.*

---

## 2. Why Seccomp Matters When You Already Have SELinux

Neel's teammate had a fair question. The answer is that each layer guards a different door.

| Layer | What it controls | What it cannot stop |
|---|---|---|
| UID and GID | Which files a process may read or write by owner and mode | Anything allowed by mode bits |
| Capabilities | Privileged actions such as changing file owners or binding low ports | Unprivileged system calls |
| SELinux | Which labelled objects a process type may touch | Calls into rarely used kernel code with no labelled object |
| Seccomp | Which system calls can be made at all | Misuse of allowed calls |

Many serious container escapes in the past started with a bug in kernel code that a normal process could reach through an unusual system call. Seccomp shrinks the **kernel attack surface**: if the call is blocked, the buggy code is never reached, whatever the bug is. That is why the restricted Pod Security Standard requires a seccomp profile.

---

## 3. The Three Profile Types

A pod or container chooses its profile in `securityContext.seccompProfile`.

| type | What runs | When to use it |
|---|---|---|
| RuntimeDefault | The default profile shipped with CRI-O | Almost every workload. Blocks a few dozen dangerous calls |
| Localhost | A profile file on the node, named by localhostProfile | Tight, app specific allowlists, often recorded with an operator |
| Unconfined | No filter at all | Never for apps; only special node level tools |

The runtime default profile is an *allowlist*: it allows the few hundred calls normal programs use and makes the rest fail. Calls like `kexec_load`, `init_module`, `mount`, `swapon`, `reboot` and `bpf` are blocked or only allowed with capabilities a restricted pod does not have. Ordinary apps such as Java, Node.js, Python, Go and nginx run under it without changes.

> **Note**
> 
> If a pod sets no profile at all, Kubernetes treats it as `Unconfined` unless the kubelet's SeccompDefault setting is turned on. On OpenShift, the SCC usually fills in the profile for you, which is exactly where Neel's 18 pods slipped through.

---

## 4. Where OpenShift Sets the Profile

The `seccompProfiles` field of an SCC lists the profiles a pod may use. The first entry is the default that admission writes into the pod when the pod does not ask for one.

```bash
oc get scc restricted-v2 -o jsonpath='{.seccompProfiles}{"\n"}'
oc get scc privileged -o jsonpath='{.seccompProfiles}{"\n"}'
```

*Compare the default SCC with the privileged one.*

```plaintext
["runtime/default"]
["*"]
```

| SCC | seccompProfiles | Effect on a pod with no profile |
|---|---|---|
| restricted-v2 | runtime/default | RuntimeDefault is filled in |
| nonroot-v2 | runtime/default | RuntimeDefault is filled in |
| hostnetwork-v2 | runtime/default | RuntimeDefault is filled in |
| restricted, nonroot (older) | not set | Nothing is filled in, so the pod runs unconfined |
| anyuid | not set | Nothing is filled in, so the pod runs unconfined |
| privileged | * | Any profile allowed, none forced |

Note the SCC uses its own spelling, `runtime/default`, while the pod spec uses `type: RuntimeDefault`. The `-v2` SCCs arrived in OpenShift 4.11 partly to add this field.

![Two rows. Top row from left to right: in yellow, the SCC lists runtime/default. The pod spec gets seccompProfile RuntimeDefault. The kubelet asks CRI-O to start it. An arrow leads down to the bottom row: in yellow, CRI-O with crun or runc loads the BPF filter. In black, the container starts and shows Seccomp: 2 in /proc.](../images/openshift-seccomp/1796025196930-371367454.png)

*The SCC decides the profile at admission. The runtime applies it before your first line of code runs.*

---

## 5. Checking a Running Pod

The kernel reports a process's seccomp mode in `/proc/<pid>/status`. `0` means no filter, `2` means filter mode. These outputs are from an OpenShift 4.16 cluster; your pod names will differ.

```bash
oc exec deploy/order-router -n trading -- grep -E 'NoNewPrivs|Seccomp' /proc/1/status
oc exec deploy/contract-notes -n backoffice -- grep -E 'NoNewPrivs|Seccomp' /proc/1/status
```

*A pod admitted by restricted-v2, then one of the 18 from the audit.*

```plaintext
NoNewPrivs:	1
Seccomp:	2
Seccomp_filters:	1
NoNewPrivs:	0
Seccomp:	0
Seccomp_filters:	0
```

The order router has a filter and `NoNewPrivs` set, from `allowPrivilegeEscalation: false`. The contract note generator has neither. Neel checked which SCC had admitted it.

```bash
oc get pod -n backoffice -l app=contract-notes -o jsonpath='{.items[0].metadata.annotations.openshift\.io/scc}{"\n"}'
```

```plaintext
anyuid
```

Two years earlier someone had granted `anyuid` to the back office service account to get a vendor image running. `anyuid` lists no seccomp profile, so every pod that service account created ran with no filter.

---

## 6. Finding Every Unconfined Pod

Neel wrote a small audit script. It prints application pods where neither the pod nor every container sets a profile, or where the profile is `Unconfined`.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get pods -A -o json | jq -r '
  .items[]
  | select(.metadata.namespace | test("^(openshift|kube)") | not)
  | (.spec.securityContext.seccompProfile.type // "") as $pod
  | [.spec.containers[] | (.securityContext.seccompProfile.type // $pod)] as $c
  | select(any($c[]; . == "" or . == "Unconfined"))
  | [.metadata.namespace, .metadata.name, (.metadata.annotations["openshift.io/scc"] // "none")]
  | @tsv'
```

*seccomp-audit.sh, checked with shellcheck. A container level profile overrides the pod level one.*

```plaintext
backoffice	contract-notes-7d5c9b8f6-2kq9x	anyuid
backoffice	contract-notes-7d5c9b8f6-x7m4p	anyuid
backoffice	ledger-export-5f8b7c6d4-q2wzn	anyuid
reports	daily-pnl-28861620-hv7rt	restricted
...
```

The full list matched the auditor's 18. Fifteen came from `anyuid` and three from the old `restricted` SCC, which an upgraded cluster still had granted to one group.

---

## 7. Setting the Profile Explicitly

The safest habit is to write the profile in every pod spec, so it no longer depends on which SCC wins admission.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: contract-notes
  namespace: backoffice
spec:
  replicas: 2
  selector:
    matchLabels:
      app: contract-notes
  template:
    metadata:
      labels:
        app: contract-notes
      annotations:
        openshift.io/required-scc: restricted-v2
    spec:
      serviceAccountName: contract-notes
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: generator
          image: quay.io/example/contract-notes:3.2.0
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
```

*Validated with kubeconform and yamllint.*

- **seccompProfile at pod level:** applies to every container, including sidecars added later.
- **openshift.io/required-scc:** pins the pod to `restricted-v2`, so a stray `anyuid` grant cannot take over again.
- **allowPrivilegeEscalation: false:** sets `NoNewPrivs`, so no setuid program inside can gain more rights than the filter assumes.

Seeing a block in action is easiest on a Linux VM with Podman. This profile allows everything except changing file modes.

```json
{
  "defaultAction": "SCMP_ACT_ALLOW",
  "syscalls": [
    {
      "names": ["chmod", "fchmod", "fchmodat"],
      "action": "SCMP_ACT_ERRNO"
    }
  ]
}
```

*no-chmod.json, a teaching profile only. Real profiles start from deny and allow what the app needs.*

```bash
podman run --rm --security-opt seccomp=no-chmod.json registry.fedoraproject.org/fedora:41 chmod 600 /etc/hostname
```

```plaintext
chmod: changing permissions of '/etc/hostname': Operation not permitted
```

The container runs as root inside, yet the call still fails. Seccomp does not care who you are, only what you call.

---

## 8. When RuntimeDefault Breaks Something

One of Neel's 18 pods had a profiling sidecar that used the `perf_event_open` system call to sample CPU stacks. Under `RuntimeDefault` that call is not available to a pod without extra capabilities, and the sidecar refused to start. There were three choices.

1. **Change the tool's mode:** the profiler, async-profiler, supports `-e itimer`, which samples with timers instead of perf events. Neel chose this. Flame graphs were slightly less detailed and no permission changed.
2. **Write a Localhost profile:** install the Security Profiles Operator, record the calls the app really makes, and allow exactly those through a custom SCC that lists the profile.
3. **Unconfined:** rejected. It would have undone the whole audit fix for one sidecar.

For the second option, the operator can record a profile while you run your tests. You label the namespace for recording and create a `ProfileRecording`.

```yaml
apiVersion: security-profiles-operator.x-k8s.io/v1alpha1
kind: ProfileRecording
metadata:
  name: contract-notes
  namespace: backoffice
spec:
  kind: SeccompProfile
  recorder: logs
  podSelector:
    matchLabels:
      app: contract-notes
```

*Pods matching the selector that start after this exists are recorded. Delete the recording to save the profile.*

The result is a `SeccompProfile` object. Pods then reference it with `type: Localhost` and a `localhostProfile` path under `operator/<namespace>/`, which the operator shows in the profile's status. Recorded profiles are only as good as the tests that ran during recording, so record with real traffic patterns and keep the profile in Git.

> 💡 **RuntimeDefault first**
> 
> A Localhost profile is tighter, but every new library version may need a new system call. For most teams RuntimeDefault everywhere gives most of the benefit for almost no maintenance. Save custom profiles for internet facing pods that parse untrusted input.

---

## 9. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: seccomp limits kernel calls even for root inside the container.
- Reality: most apps run unchanged under RuntimeDefault.
- Reality: anyuid and the older SCCs do not fill in a profile.
- Reality: SELinux and seccomp guard different doors and work together.

**❌ Cons**

- Myth: dropping capabilities makes seccomp pointless.
- Myth: turning seccomp on will break most applications.
- Myth: every pod on OpenShift gets a seccomp profile automatically.
- Myth: with SELinux enforcing, seccomp adds nothing.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on the SCC to fill the profile | An anyuid grant silently removes the filter | Set seccompProfile RuntimeDefault in every pod spec |
| Setting Unconfined to fix one failing call | All protection is gone for the whole pod | Change tool mode or use a Localhost profile |
| Recording a profile with a quick smoke test | Rare code paths crash later in production | Record during full test runs and real traffic |
| Checking only the pod level field | A container level Unconfined overrides it | Audit both levels, as the script does |
| Forgetting allowPrivilegeEscalation false | NoNewPrivs is off and setuid helpers gain rights | Set it on every container |

---

## 10. Interview Questions on This Topic

Seccomp often appears in security rounds as a follow up to SELinux and capabilities.

| Question | What a strong answer includes |
|---|---|
| What is seccomp? | Kernel system call filter in BPF, inherited by children, cannot be removed |
| RuntimeDefault vs Localhost vs Unconfined? | Runtime allowlist, node file profile, no filter; Unconfined only for special tools |
| How does OpenShift apply it? | SCC seccompProfiles; restricted-v2 fills runtime/default at admission |
| How do you check a pod? | Seccomp line in /proc/1/status: 0 none, 2 filter |
| A tool fails under RuntimeDefault. What now? | Find the call, change tool mode or record a Localhost profile, never Unconfined |

#### A weak answer and a strong one

> Seccomp is a Docker security setting. Kubernetes handles it for us, so we do not need to think about it.

> Seccomp is a kernel filter on system calls. On OpenShift, restricted-v2 fills in RuntimeDefault, but anyuid and the older SCCs do not, so pods can end up with Seccomp 0. I set RuntimeDefault in every pod spec, pin the SCC with required-scc, and audit both pod and container fields. When an audit found 18 unconfined pods, we fixed all of them in a week and moved one profiler to itimer mode instead of opening it up.

The strong answer knows the exact gap, the check and a real result.

---

## 11. Try This Today

A free Fedora or Ubuntu VM with Podman is enough. The Developer Sandbox for Red Hat OpenShift, free with a Red Hat account, covers the cluster part.

- **See the mode:** run `podman run --rm registry.fedoraproject.org/fedora:41 grep Seccomp /proc/self/status`, then again with `--security-opt seccomp=unconfined`, and compare 2 with 0.
- **Block a call:** save the `no-chmod.json` profile above and run the chmod example.
- **Check a pod:** on the sandbox, deploy any image and run `oc exec` with `grep Seccomp /proc/1/status`.
- **Run the audit:** run the jq script against your sandbox project and confirm every pod shows RuntimeDefault.

Neel's change went out in two batches. On the morning of the review the audit script printed nothing at all, and the auditor closed the finding the same day.

---

## 12. Key Takeaways

- Seccomp filters system calls before they reach the kernel and makes blocked ones fail, even for root.
- Use RuntimeDefault for almost everything, Localhost for high risk pods, and Unconfined for no application.
- restricted-v2 fills in runtime/default, but anyuid and the older SCCs do not, so set the profile in every pod spec.
- Check with the Seccomp line in /proc/1/status and audit both pod and container fields.
- When a tool breaks, change its mode or record a profile. Neel took 18 unconfined pods to zero without opening anything up.
- Next up is **Container security**, which brings UIDs, SELinux, seccomp, capabilities and image hygiene together into one checklist.
