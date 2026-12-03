# Infrastructure requirements

*OpenShift › OpenShift Installation & Setup*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-infrastructure-requirements

Vanya was a platform engineer at a healthcare software company in Ahmedabad whose apps handle appointments and lab reports for 40 hospitals. The company bought OpenShift to run 30 services on its own VMware cluster. The virtualisation team created the machines from the minimum numbers in a quick search: control plane nodes with 4 vCPU and 16 GB RAM, on a shared NFS datastore that also received the nightly backups. The install finished in 70 minutes and everyone moved on.

Then the nights went bad. Every night around 1 AM, when the backup jobs started, the API began timing out. `oc get pods` hung for 20 seconds, deployments failed, and lab reports could not be uploaded for up to 20 minutes. The etcd logs were full of leader elections. In the same fortnight one worker drifted 90 seconds away from real time because the firewall blocked NTP, and pods on it started failing TLS checks with certificate errors. Vanya spent two weeks firefighting problems that were decided before the installer even ran.

![Map of this topic. A black header node, Infrastructure requirements, points to six parts. Machine sizes for bootstrap, masters and workers. Network and ports, what must be open. Disk speed for etcd, the 10 ms fsync rule. Vanya's cluster, rebuilt on solid ground. Time and registries, NTP, pull secret and egress. And interview questions, what they really ask.](../images/openshift-infrastructure-requirements/1796033225092-667589472.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Infrastructure Requirements Really Cover

> 💡 **In one line**
> 
> Infrastructure requirements are the minimum compute, storage, network, time and registry conditions that the machines under OpenShift must meet, such as CPU and RAM per node, disks fast enough for etcd, open ports between nodes, synced clocks and access to release images.

The installer checks very little of this. It will happily build a cluster on slow disks or with drifting clocks, and the trouble only appears later under load. So experienced engineers verify the infrastructure before running the installer.

![Infrastructure layout in three rows. Row one: the bastion with the installer and oc connects to the API load balancer on 6443 and 22623, which fronts three control plane nodes with etcd on fast SSD, in yellow. Row two: users and apps such as browsers, mobile and APIs reach the ingress load balancer on 443 and 80, which fronts the worker nodes that run the router and apps, in yellow. Row three: a black node, every node needs outbound services, points to NTP and DNS for time and names, and to a registry or mirror for release images.](../images/openshift-infrastructure-requirements/1796033234376-492740001.png)

*Everything in this picture has a requirement. Most install and stability problems come from one box that did not meet it.*

---

## 2. Machine Sizes: The Minimums and the Reality

These are Red Hat's published minimums for each machine in a standard installation:

| Machine | OS | vCPU | RAM | Storage |
|---|---|---|---|---|
| Bootstrap | RHCOS | 4 | 16 GB | 100 GB |
| Control plane | RHCOS | 4 | 16 GB | 100 GB |
| Compute (worker) | RHCOS | 2 | 8 GB | 100 GB |

- **vCPU:** one vCPU equals one physical core when SMT or hyperthreading is off, and one thread when it is on. Ask the virtualisation team which they mean.
- **Bootstrap:** is temporary. You delete it once the control plane takes over, so its resources come back.
- **RHCOS:** Red Hat Enterprise Linux CoreOS is required on control plane nodes and is the normal choice for workers too.

Minimums are for a cluster that does almost nothing. Control plane load grows with the number of nodes and objects. Red Hat's sizing guidance for the control plane looks roughly like this:

| Worker nodes | Control plane vCPU | Control plane RAM |
|---|---|---|
| Up to about 24 | 4 | 16 GB |
| Up to about 120 | 8 | 32 GB |
| More than that | Check the current sizing guide | Check the current sizing guide |

Vanya's first cluster had 12 workers, so 4 vCPU and 16 GB was technically enough, but with monitoring and logging the masters sat at 85% memory every evening.

---

## 3. Other Topologies and What They Need

| Topology | Machines | Minimum per node | Good for |
|---|---|---|---|
| Standard HA | 3 control plane plus 2 or more workers | As in the table above | Most production clusters |
| Compact three node | 3 nodes that are both control plane and worker | Control plane minimum plus room for your apps | Small sites, labs, branch offices |
| Single node OpenShift | 1 node does everything | 8 vCPU, 16 GB RAM, 120 GB | Edge locations, retail stores, factories |

Single node OpenShift has no high availability: if that machine reboots, everything on it is down.

---

## 4. Disk Speed: Why etcd Is So Demanding

etcd stores every object in the cluster. Before it confirms any write, it appends the change to its write ahead log and waits for the disk to confirm with fsync. Red Hat's guidance is that etcd needs a 99th percentile fsync duration under 10 ms. Shared spinning disks and busy NFS often cannot meet that.

![Failure chain in two rows. Row one: every API write, such as pods, leases and events, leads to etcd appending to its write ahead log and waiting for fsync, in yellow, which hits a slow shared disk with a p99 fsync of 38 ms, also yellow. Row two: heartbeats arrive late and followers lose the leader, then a leader election pauses writes, then API timeouts make deploys and oc hang, shown in black.](../images/openshift-infrastructure-requirements/1796033240244-106991626.png)

*A slow disk on the control plane does not stay a storage problem. It becomes an API outage.*

Test the storage before install with `fio`, using the write pattern etcd uses. Run it on a test VM placed on the same datastore the masters will use:

```bash
mkdir -p /var/tmp/etcd-test
fio --rw=write --ioengine=sync --fdatasync=1 --directory=/var/tmp/etcd-test --size=22m --bs=2300 --name=etcd-perf
```

*Small sequential writes, each followed by fdatasync, just like etcd's write ahead log.*

This is the relevant part of the output Vanya got on the old NFS datastore while backups ran:

```plaintext
  fsync/fdatasync/sync_file_range:
    sync (usec): min=1871, max=96535, avg=9417.62, stdev=8120.44
    sync percentiles (usec):
     |  1.00th=[ 2245],  5.00th=[ 2737], 10.00th=[ 3195], 20.00th=[ 4113],
     | 30.00th=[ 5014], 40.00th=[ 5997], 50.00th=[ 7111], 60.00th=[ 8455],
     | 70.00th=[10159], 80.00th=[12649], 90.00th=[17171], 95.00th=[23200],
     | 99.00th=[38011], 99.50th=[46400], 99.90th=[70779], 99.95th=[80217],
     | 99.99th=[96994]
```

Read the `99.00th` value: 38,011 microseconds, or 38 ms, almost four times the limit. On the new all flash datastore the same test gave a 99th percentile of about 2.6 ms. On a running cluster, the `etcdHighFsyncDurations` alert and this PromQL query tell you the same thing:

```plaintext
histogram_quantile(0.99, rate(etcd_disk_wal_fsync_duration_seconds_bucket[5m]))
```

> **Note**
> 
> On some cloud volume types, IOPS grow with volume size. A small root disk can be too slow for etcd even on a fast cloud, so check the volume type and size for control plane nodes.

---

## 5. Network: Ports That Must Be Open

Nodes talk to each other on many ports. If a firewall between VLANs or a security group blocks one, you get strange half working clusters. These are the main ones from Red Hat's port tables:

| Port | Protocol | Between | Used for |
|---|---|---|---|
| 6443 | TCP | All nodes and the load balancer to control plane | Kubernetes API |
| 22623 | TCP | All nodes to control plane, internal only | Machine Config Server |
| 2379 to 2380 | TCP | Control plane to control plane | etcd client and peer traffic |
| 10250 to 10259 | TCP | All nodes | Kubelet and other Kubernetes components |
| 6081 | UDP | All nodes | Geneve tunnels for OVN-Kubernetes |
| 9000 to 9999 | TCP and UDP | All nodes | Host level services such as node exporter |
| 30000 to 32767 | TCP and UDP | All nodes | NodePort Services |
| 500 and 4500 | UDP | All nodes | IPsec, when enabled |
| 80 and 443 | TCP | Ingress load balancer to router nodes | Application and console traffic |

Two quieter requirements matter as much as ports. The MTU must be consistent across the node network, because OVN-Kubernetes adds a 100 byte Geneve header to every packet. And the three control plane nodes should sit close together on a low latency network, because etcd waits for a majority on every write.

---

## 6. Time, DNS and Release Images

- **Time:** every node runs chrony. Clocks that drift break certificate checks and etcd leases. Nodes must reach an NTP server on UDP 123.
- **DNS:** the api, api-int, apps wildcard and node records from the previous lesson.
- **Release images:** nodes pull OpenShift images from Red Hat registries such as `quay.io` and `registry.redhat.io` using your pull secret, so the firewall or proxy must allow them. Without internet access you need a mirror registry instead.

If DHCP does not hand out NTP servers, point the nodes at your company's time servers with a MachineConfig. Vanya added this file at the manifests stage, plus a matching one for workers:

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 99-master-chrony
  labels:
    machineconfiguration.openshift.io/role: master
spec:
  config:
    ignition:
      version: 3.4.0
    storage:
      files:
        - path: /etc/chrony.conf
          mode: 420
          overwrite: true
          contents:
            source: data:text/plain;charset=utf-8;base64,c2VydmVyIG50cDEuY29ycC5leGFtcGxlLmluIGlidXJzdApzZXJ2ZXIgbnRwMi5jb3JwLmV4YW1wbGUuaW4gaWJ1cnN0CmRyaWZ0ZmlsZSAvdmFyL2xpYi9jaHJvbnkvZHJpZnQKbWFrZXN0ZXAgMS4wIDMKcnRjc3luYwpsb2dkaXIgL3Zhci9sb2cvY2hyb255Cg==
```

*The base64 text decodes to a chrony.conf with two servers, ntp1 and ntp2.corp.example.in, plus the usual driftfile, makestep, rtcsync and logdir lines. Mode 420 is the decimal form of octal 0644.*

To check time on a running node, use a debug pod. The output below is from an OpenShift 4.x master; your values will differ.

```bash
oc debug node/master0.ocp4.corp.example.in -- chroot /host chronyc tracking
```

```plaintext
Reference ID    : 0A140105 (ntp1.corp.example.in)
Stratum         : 3
Ref time (UTC)  : Mon Nov 30 06:12:41 2026
System time     : 0.000021345 seconds fast of NTP time
Last offset     : +0.000012004 seconds
RMS offset      : 0.000034871 seconds
Frequency       : 11.482 ppm slow
Residual freq   : +0.001 ppm
Skew            : 0.032 ppm
Root delay      : 0.002841365 seconds
Root dispersion : 0.000412887 seconds
Update interval : 64.2 seconds
Leap status     : Normal
```

---

## 7. A Preflight Script Before Every Install

Vanya now runs this on a RHEL test VM built exactly like each node type, on the same datastore and VLAN, before any install:

```bash
#!/usr/bin/env bash
set -euo pipefail

ROLE="${1:-master}"
DISK="${2:-/dev/sda}"

case "$ROLE" in
  master|bootstrap) need_cpu=4; need_mem=16 ;;
  worker) need_cpu=2; need_mem=8 ;;
  *) echo "role must be master, bootstrap or worker"; exit 1 ;;
esac
need_disk=100
fail=0

report() {
  if [ "$2" -ge "$3" ]; then
    echo "ok    $1: $2 (need $3)"
  else
    echo "FAIL  $1: $2 (need $3)"
    fail=1
  fi
}

report "vCPU" "$(nproc)" "$need_cpu"
report "RAM GB" "$(awk '/MemTotal/ {printf "%d", $2/1048576 + 0.5}' /proc/meminfo)" "$need_mem"
report "Disk GB" "$(lsblk -bdno SIZE "$DISK" | awk '{printf "%d", $1/1073741824}')" "$need_disk"

tracking=$(chronyc tracking)
offset=$(awk '/System time/ {print $4}' <<<"$tracking")
if grep -q 'Not synchronised' <<<"$tracking"; then
  echo "FAIL  clock not synchronised, fix NTP first"
  fail=1
elif awk -v o="$offset" 'BEGIN {exit !(o < 0.5)}'; then
  echo "ok    clock offset: ${offset}s"
else
  echo "FAIL  clock offset: ${offset}s, fix NTP first"
  fail=1
fi

for host in quay.io registry.redhat.io api.openshift.com; do
  code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "https://${host}/" || true)
  if [ "$code" != "000" ]; then
    echo "ok    reach ${host} (HTTP ${code})"
  else
    echo "FAIL  cannot reach ${host}"
    fail=1
  fi
done

exit "$fail"
```

*preflight.sh: checks size, clock sync and access to Red Hat endpoints. Any HTTP code other than 000 means the host answered.*

On the old setup, a master shaped VM with NTP blocked gave this. HTTP codes depend on the site and can change:

```plaintext
ok    vCPU: 4 (need 4)
ok    RAM GB: 16 (need 16)
ok    Disk GB: 100 (need 100)
FAIL  clock not synchronised, fix NTP first
ok    reach quay.io (HTTP 200)
ok    reach registry.redhat.io (HTTP 200)
ok    reach api.openshift.com (HTTP 404)
```

---

## 8. Vanya's Cluster, Rebuilt on Solid Ground

1. **Size for the real load:** masters moved to 8 vCPU and 32 GB, workers to 8 vCPU and 32 GB, with room for monitoring and logging.
2. **Prove the disks:** a dedicated all flash datastore for the masters, with fio showing a p99 fsync of 2.6 ms while a backup ran on purpose.
3. **Fix time:** the firewall team opened UDP 123 to two internal NTP servers, and chrony MachineConfigs went in at the manifests stage.
4. **Open the right ports:** a written port list from the table above, signed off by the network team.
5. **Allow egress:** quay.io, registry.redhat.io and the other Red Hat endpoints opened on the proxy.
6. **Gate the install:** preflight.sh and fio results attached to the change request.

The rebuilt cluster has now run through 30 nights of backups with zero leader elections. The worst API response during the backup window is under 400 ms, and the lab report uploads that used to fail at 1 AM have not failed once.

> 💡 **What changed**
> 
> Vanya stopped treating the minimum numbers as a target and started treating requirements as tests: measured disk latency, measured clock offset, written port lists, all checked before install.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the published minimums are a floor for an empty cluster, not a production size.
- Reality: etcd cares about fsync latency, so a fast but shared datastore can still fail it.
- Reality: clock drift breaks certificates and leases, so NTP is a hard requirement.
- Reality: a successful install says nothing about how the cluster behaves under nightly load.

**❌ Cons**

- Myth: if it meets the minimums, it is ready for production.
- Myth: any SAN or NFS is fine for control plane disks.
- Myth: time sync is optional on a private network.
- Myth: the installer would have failed if the infrastructure was wrong.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Masters on shared, busy storage | Leader elections and API timeouts under load | Dedicated SSD or NVMe, tested with fio |
| NTP blocked at the firewall | Clock drift, certificate errors, failed leases | Open UDP 123 to internal NTP servers and check chronyc |
| Sizing masters at the minimum | No headroom for monitoring and growth | Size for node count and add platform services |
| Firewalls between node VLANs | Pods on different nodes cannot talk | Open the full port list, including UDP 6081 |
| No route to Red Hat registries | Nodes cannot pull release images | Allow the endpoints or build a mirror registry |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the minimum node sizes? | Bootstrap and control plane 4 vCPU 16 GB 100 GB, worker 2 vCPU 8 GB 100 GB, all RHCOS |
| Why is etcd sensitive to storage? | Every write waits for fsync to the WAL; p99 fsync should stay under 10 ms |
| How do you test a disk for etcd? | fio with sync writes and fdatasync, read the 99th percentile |
| Which ports must be open between nodes? | 6443, 22623, 2379 to 2380, 10250 to 10259, UDP 6081, 9000 to 9999, NodePorts |
| What happens if NTP is blocked? | Clock drift breaks certificate validation and etcd leases |

#### A weak answer and a strong one

> OpenShift needs three masters with 4 CPUs and 16 GB each, and some workers.

> The minimums are 4 vCPU, 16 GB and 100 GB for bootstrap and control plane, and 2 vCPU, 8 GB and 100 GB for workers, but I size masters by node count and platform services. The control plane disk must give etcd a p99 fsync under 10 ms, which I prove with fio on the real datastore. I also check the port list, NTP and access to the Red Hat registries before install. On one cluster a shared NFS datastore pushed fsync to 38 ms during backups and caused nightly API timeouts, so I now gate installs on these checks.

The strong answer explains why the numbers matter and how to test them.

---

## 11. Try This Today

- **Measure your own disk:** on a free tier Linux VM or your laptop's Linux VM, install fio and run the etcd style test. Note the 99th percentile.
- **Compare volumes:** on a cloud free tier instance, repeat the test on the root volume and on a second volume type if one is free, and compare.
- **Check time:** run `chronyc tracking` and `chronyc sources` and find your offset and stratum.
- **Run the script:** save preflight.sh, run it with `bash preflight.sh worker /dev/sda` (or your disk name, such as /dev/nvme0n1) and explain each line of output.

---

## 12. Key Takeaways

- Minimums are 4 vCPU, 16 GB, 100 GB for bootstrap and control plane, and 2 vCPU, 8 GB, 100 GB for workers.
- Size the control plane for node count and platform services, not just the minimum.
- etcd needs a p99 fsync under 10 ms, so test the real datastore with fio before install.
- Open the full node to node port list, sync time with NTP and allow access to release images or a mirror.
- Run a preflight check and attach the results to the change before every install.
- Next up is **Installation troubleshooting**, which shows how to find out where a stuck install is failing and how to fix it.
