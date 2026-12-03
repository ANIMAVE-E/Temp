# Huge pages

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-huge-pages

Charvi ran the database platform at a health insurance company in Chennai. The claims system used PostgreSQL 17 on an OpenShift 4.20 cluster built on bare metal servers with 128 GB of RAM each. On normal days the claims API answered in 40 milliseconds. On the last three days of every month, when hospitals pushed settlements and a batch job opened up to 480 database connections, p95 latency climbed to 900 milliseconds and hospital staff waited on frozen screens.

CPU on the database node was busy, but strangely: 31% of it was *system* time, spent inside the kernel, not running queries. The hardware vendor proposed moving to 256 GB servers, about ₹18 lakh for the three nodes. Before signing, Charvi looked at one line in `/proc/meminfo` that nobody on the team had ever checked. It said the kernel was using 23 GB of RAM just to keep track of other memory.

![Map of this topic. A black header node reads Huge pages and points to six parts in a dashed box. Pages and the TLB, 4 KiB versus 2 MiB. Pod requests, hugepages-2Mi limits. THP or explicit, automatic or reserved. Charvi's month end, 23 GB of page tables. Allocating on nodes, the Tuned bootloader line. Interview questions, what they really ask.](../images/openshift-huge-pages/1796029180651-322223236.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Huge Pages Are

> 💡 **In one line**
> 
> Huge pages are memory pages much larger than the normal 4 KiB, usually 2 MiB or 1 GiB on x86_64, which a node reserves up front so that memory hungry workloads like databases need far fewer page table entries and far fewer TLB misses.

The kernel hands out memory in **pages**. Every process sees virtual addresses, and the kernel keeps **page tables** that map each virtual page to a physical one. The CPU caches recent mappings in the **TLB** (translation lookaside buffer), which holds only a few thousand entries. When a lookup misses the TLB, the CPU walks the page tables in memory, which costs time on every miss.

With 4 KiB pages, 32 GB of memory needs about 8.4 million mappings. With 2 MiB pages it needs 16,384. Fewer entries means the TLB covers far more memory and the page tables themselves shrink. On OpenShift, huge pages are a node resource like CPU, and pods ask for them by name.

---

## 2. How Address Translation Gets Expensive

![Address translation. In black, a virtual address from a Postgres process goes to a TLB lookup, a tiny CPU cache, in yellow. On a hit, the physical address is found in one step. On a miss, the CPU does a page table walk with several memory reads. For 32 GB of memory the walk covers either 4 KiB pages, 8.4 million entries, or 2 MiB pages, only 16,384 entries, in yellow.](../images/openshift-huge-pages/1796029181558-540659802.png)

*Bigger pages mean fewer entries, more TLB hits and much smaller page tables.*

PostgreSQL makes this worse in a specific way. Every connection is a separate process, and each process that touches `shared_buffers` builds its own page table entries for that shared memory. At 480 connections and 32 GB of shared buffers, each process held around 48 MB of page tables. That is where Charvi's 23 GB went.

| Page size | Entries to map 32 GB | How it is allocated | Typical users |
|---|---|---|---|
| 4 KiB (normal) | 8,388,608 | On demand, any time | Everything by default |
| 2 MiB | 16,384 | Reserved at boot or with vm.nr_hugepages | PostgreSQL, Oracle, JVMs with large pages |
| 1 GiB | 32 | Reserved at boot in practice | DPDK, telco network functions, big in memory stores |

---

## 3. Transparent Huge Pages Versus Explicit Huge Pages

Linux has two separate features with similar names, and mixing them up is the most common confusion in this topic.

- **Transparent Huge Pages (THP):** the kernel tries on its own to back normal anonymous memory with 2 MiB pages, and a background thread called khugepaged merges small pages later. Nothing is reserved, nothing is guaranteed, and the merging can add latency. Redis, for example, logs a warning at startup when THP is set to `always`.
- **Explicit huge pages (hugetlbfs):** a fixed number of huge pages reserved by the kernel, usually at boot. They are never swapped, never split and never used for anything else. Applications ask for them on purpose, for example PostgreSQL with `huge_pages=on`.

Charvi checked both on the database node. The output below is from db-node-1; your values will differ.

```bash
oc debug node/db-node-1 -- chroot /host sh -c 'grep -E "^(PageTables|HugePages_Total|Hugepagesize):" /proc/meminfo; cat /sys/kernel/mm/transparent_hugepage/enabled /sys/kernel/mm/transparent_hugepage/shmem_enabled'
```

*Page table size, explicit huge pages, then the THP settings for normal memory and for shared memory.*

```plaintext
Starting pod/db-node-1-debug-q8v4n ...
To use host binaries, run `chroot /host`
PageTables:     24117248 kB
HugePages_Total:       0
Hugepagesize:       2048 kB
[always] madvise never
always within_size advise [never] deny force

Removing debug pod ...
```

`PageTables` was 23 GiB and no explicit huge pages existed. THP was `always` for normal memory, but `shmem_enabled` was `never`. PostgreSQL's shared buffers are shared memory, so THP was not helping them at all. Explicit huge pages were the answer.

---

## 4. Reserving Huge Pages on OpenShift Nodes

Reserve huge pages at boot. Later, physical memory becomes fragmented and the kernel may not find enough contiguous 2 MiB blocks, and 1 GiB pages are practically impossible to get after boot. On OpenShift you put the kernel arguments in a Tuned profile, and the Node Tuning Operator hands them to the Machine Config Operator, which reboots the nodes. Charvi first gave the three database nodes their own pool.

```bash
oc label node db-node-1 db-node-2 db-node-3 node-role.kubernetes.io/worker-hp=""
```

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: worker-hp
  labels:
    worker-hp: ""
spec:
  machineConfigSelector:
    matchExpressions:
      - key: machineconfiguration.openshift.io/role
        operator: In
        values:
          - worker
          - worker-hp
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/worker-hp: ""
```

*A custom pool that still inherits every worker MachineConfig and adds its own.*

```yaml
apiVersion: tuned.openshift.io/v1
kind: Tuned
metadata:
  name: hugepages
  namespace: openshift-cluster-node-tuning-operator
spec:
  profile:
    - name: openshift-node-hugepages
      data: |
        [main]
        summary=Boot time huge pages for database nodes
        include=openshift-node
        [bootloader]
        cmdline_openshift_node_hugepages=hugepagesz=2M hugepages=17408
  recommend:
    - machineConfigLabels:
        machineconfiguration.openshift.io/role: worker-hp
      priority: 30
      profile: openshift-node-hugepages
```

*The [bootloader] line adds kernel arguments. machineConfigLabels ties the profile to the worker-hp pool.*

- **hugepagesz=2M hugepages=17408:** reserve 17,408 pages of 2 MiB, which is 34 GiB. PostgreSQL needed about 16,850 for 32 GB of shared buffers, so this leaves a little headroom.
- **cmdline_openshift_node_hugepages:** a TuneD variable whose name starts with `cmdline`; its value is added to the kernel command line.
- **machineConfigLabels:** required for bootloader settings, because kernel arguments are rolled out per MachineConfigPool, not per node label.

> **Note**
> 
> Reserved huge pages leave the normal memory pool. A 128 GB node with 34 GiB of huge pages has about 94 GiB left for everything else, and the kubelet lowers allocatable memory to match. Do not reserve more than the workloads on that node will really use.

After the pool rolled, Charvi checked the node again.

```bash
oc debug node/db-node-1 -- chroot /host grep -E '^(HugePages_|Hugepagesize|Hugetlb)' /proc/meminfo
oc get node db-node-1 -o jsonpath='{.status.allocatable.hugepages-2Mi}{"\n"}'
```

```plaintext
HugePages_Total:   17408
HugePages_Free:    17408
HugePages_Rsvd:        0
HugePages_Surp:        0
Hugepagesize:       2048 kB
Hugetlb:        35651584 kB
34Gi
```

![How huge pages reach a pod, in two rows. First row, left to right: the Tuned bootloader setting with hugepages=17408, in yellow. The Machine Config Operator reboots the worker-hp pool. The kernel reserves 34 GiB at boot. Second row, left to right: the kubelet reports hugepages-2Mi of 34Gi. The pod is scheduled because its limit fits the node, in yellow. In black, Postgres maps its shared buffers on huge pages.](../images/openshift-huge-pages/1796029182336-932743694.png)

*From one kernel argument to a database using huge pages, every step can be checked.*

---

## 5. Requesting Huge Pages in a Pod

Pods ask for huge pages with the resource names `hugepages-2Mi` and `hugepages-1Gi`. Charvi's PostgreSQL StatefulSet looked like this.

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: claims-db
  namespace: claims
spec:
  serviceName: claims-db
  replicas: 1
  selector:
    matchLabels:
      app: claims-db
  template:
    metadata:
      labels:
        app: claims-db
    spec:
      nodeSelector:
        node-role.kubernetes.io/worker-hp: ""
      containers:
        - name: postgres
          image: quay.io/example/claims-postgres:17.6
          args:
            - "-c"
            - "shared_buffers=32GB"
            - "-c"
            - "huge_pages=on"
          ports:
            - containerPort: 5432
          resources:
            requests:
              cpu: "8"
              memory: 24Gi
              hugepages-2Mi: 34Gi
            limits:
              cpu: "8"
              memory: 24Gi
              hugepages-2Mi: 34Gi
          volumeMounts:
            - name: data
              mountPath: /var/lib/pgsql/data
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes:
          - ReadWriteOnce
        resources:
          requests:
            storage: 500Gi
```

*Huge pages, CPU and memory are requested side by side. huge_pages=on makes PostgreSQL refuse to start instead of silently falling back to normal pages.*

- **Requests equal limits:** huge pages cannot be overcommitted. If you set only the limit, the request is set to the same value.
- **Memory is separate:** huge pages do not count toward the `memory` limit. The 24Gi covers connections, work_mem and everything else.
- **CPU or memory is required:** the API rejects a container that asks for huge pages without also asking for CPU or memory.
- **No mount needed here:** PostgreSQL maps huge pages anonymously. Applications that use hugetlbfs files mount an `emptyDir` with `medium: HugePages` instead.

Inside the database, PostgreSQL 17 can tell you how many pages it needs and whether it got them.

```bash
oc exec -n claims claims-db-0 -- psql -U postgres -Atc 'SHOW shared_memory_size_in_huge_pages' -c 'SHOW huge_pages_status'
```

```plaintext
16850
on
```

---

## 6. When Things Go Wrong

| What you see | What it means | Where to look |
|---|---|---|
| Pod Pending, Insufficient hugepages-2Mi | No node has enough free huge pages | Node allocatable and other pods using them |
| Postgres exits: could not map anonymous shared memory | huge_pages=on but the pod has no or too small a limit | The hugepages-2Mi value in the pod spec |
| HugePages_Total is 0 after the change | The kernel argument never reached the node | Tuned Profile status and the MachineConfigPool rollout |
| HugePages_Free equals Total under load | The app is not using them | The app setting, such as huge_pages or UseLargePages |

The last row is easy to miss. Reserved pages that nobody uses are simply wasted RAM. Always check `HugePages_Free` drop on the node after the application starts.

---

## 7. Charvi's Month End, Fixed Properly

1. **Measure:** `PageTables` at 23 GiB and 31% system CPU at 480 connections pointed at memory mapping, not queries.
2. **Rule out THP:** `shmem_enabled` was `never`, so shared buffers were on 4 KiB pages.
3. **Size it:** `shared_memory_size_in_huge_pages` said 16,850, so 17,408 pages of 2 MiB were reserved.
4. **Reserve at boot:** a `worker-hp` pool and a Tuned bootloader profile, rolled out on a Sunday night.
5. **Request in the pod:** `hugepages-2Mi: 34Gi` plus `huge_pages=on`, so a misconfiguration fails loudly.
6. **Verify at the next month end:** `HugePages_Free` dropped as expected, `PageTables` stayed under 600 MB and system CPU sat at 7%.

At 480 connections, p95 latency held at 55 milliseconds. Hospital staff stopped calling the help desk, and the ₹18 lakh order for bigger servers was dropped. More RAM would only have fed bigger page tables.

> 💡 **Why this worked**
> 
> The database was not short of memory. It was spending memory and CPU on bookkeeping. Huge pages shrank the bookkeeping by a factor of 512, and the RAM that came back went to real work.

---

## 8. Common Myths

**✅ Pros**

- Reality: THP and explicit huge pages are separate features, and THP does not cover shared memory by default.
- Reality: reserved huge pages are removed from normal memory and wasted if nothing uses them.
- Reality: huge pages are only worth it for large, long lived memory such as database buffers.
- Reality: on OpenShift they are reserved through Tuned or a PerformanceProfile, never by hand.

**❌ Cons**

- Myth: THP is on, so the database already uses huge pages.
- Myth: reserving extra huge pages costs nothing.
- Myth: every workload gets faster with huge pages.
- Myth: you can set vm.nr_hugepages over oc debug and be done.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reserving huge pages at runtime only | Fragmented memory gives fewer pages than asked | Reserve at boot with a Tuned bootloader line |
| Using huge_pages=try in PostgreSQL | It silently falls back to normal pages | Use on, so a problem stops startup |
| Forgetting the memory request | The API rejects the container or the app runs short | Set hugepages, CPU and memory together |
| Reserving 1 GiB pages for an app that maps 2 MiB | Pages sit unused and RAM is lost | Match the page size to what the app uses |
| Bootloader profile matched by node label | Kernel arguments never roll out | Use machineConfigLabels and a dedicated pool |

---

## 10. Interview Questions on This Topic

Huge pages come up in OpenShift interviews for database platform, telco and performance roles.

| Question | What a strong answer includes |
|---|---|
| Why do huge pages help? | Fewer page table entries, fewer TLB misses, smaller page tables |
| THP versus explicit huge pages? | Automatic and best effort versus reserved and guaranteed |
| How do you reserve them on OpenShift? | Tuned bootloader line or PerformanceProfile, per MachineConfigPool, at boot |
| How does a pod use them? | hugepages-2Mi or hugepages-1Gi with requests equal to limits, plus CPU or memory |
| How do you prove they are used? | HugePages_Free drops on the node; huge_pages_status in PostgreSQL |

#### A weak answer and a strong one

> Huge pages are bigger memory pages that make the application faster, so we enable them on all nodes.

> Huge pages cut page table entries by 512 for 2 MiB pages. Our PostgreSQL node had 23 GB of page tables at 480 connections and 31% system CPU. THP did not cover shared memory, so I reserved 17,408 explicit pages at boot with a Tuned bootloader profile on a dedicated pool, requested hugepages-2Mi in the pod with huge_pages=on, and checked HugePages_Free. p95 went from 900 to 55 milliseconds.

The strong answer explains the mechanism, separates THP from explicit pages and proves the pages were actually used.

---

## 11. Try This Today

Use any Linux VM, free, with at least 4 GB of RAM.

- **Read your pages:** run `grep -i huge /proc/meminfo` and `grep PageTables /proc/meminfo`, and note the values.
- **Reserve a few:** run `sudo sysctl vm.nr_hugepages=128` and check `HugePages_Total`. This is fine for a lab; on OpenShift use boot time reservation.
- **Watch them get used:** install PostgreSQL, set `shared_buffers = 200MB` and `huge_pages = on`, restart it, and watch `HugePages_Free` drop.
- **On OpenShift Local:** run `oc describe node` and find `hugepages-2Mi` under Capacity and Allocatable.

---

## 12. Key Takeaways

- Huge pages map memory in 2 MiB or 1 GiB pieces, so page tables shrink and TLB misses drop.
- THP is automatic and best effort; explicit huge pages are reserved and guaranteed, and only they covered Charvi's shared buffers.
- On OpenShift, reserve huge pages at boot with a Tuned bootloader line tied to a MachineConfigPool.
- Pods request hugepages-2Mi or hugepages-1Gi with requests equal to limits, plus CPU or memory.
- Always verify use with HugePages_Free; unused huge pages are wasted RAM.
- Next up is **NUMA**, which explains why where memory sits relative to a CPU matters and how OpenShift keeps a pod's CPUs, memory and devices together.
