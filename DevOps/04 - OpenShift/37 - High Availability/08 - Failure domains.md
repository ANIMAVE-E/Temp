# Failure domains

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-failure-domains

Aarav ran the platform team at an insurance tech company in Pune. Their OpenShift cluster on AWS Mumbai served the claims portal for about 18,000 agents and garages across Maharashtra. The installer had spread the cluster across three availability zones, but eight months earlier someone had scaled the worker MachineSets for zones 1b and 1c down to zero and pushed zone 1a up to six workers. The reason looked sensible on a spreadsheet: cross zone data transfer and two extra NAT gateways were costing roughly ₹9,000 a month.

Then one Tuesday at 11:40 AM, zone ap-south-1a had a networking problem that lasted about 50 minutes. The control plane survived, because two of the three masters were in other zones. Every single application pod did not. All six workers went NotReady together, the claims portal returned 503 for 52 minutes, and the PostgreSQL pod could not move anywhere because its EBS volume lived in 1a. Aarav spent the outage watching pods sit in Pending, and wrote one line in the incident report: *we had three zones on paper and one zone in reality*.

![Map of this topic. At the top is a black header node, Failure domains, pointing to six parts in a dashed box. What a failure domain is, things that break together. Zone labels on nodes, how OpenShift knows. The layers, host, rack, zone and region. Install config and MachineSets, one MachineSet per zone. Storage pins to zones, Aarav's stuck database. And interview questions, what they really ask.](../images/openshift-failure-domains/1796028978724-760458246.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Failure Domain Actually Is

> 💡 **In one line**
> 
> A failure domain is any group of infrastructure that can fail at the same time because it shares something, such as a host, a rack, a power feed, a data hall or a cloud availability zone, and high availability only works when copies of your workload sit in different failure domains.

Running three replicas is not high availability by itself. If all three run on the same node, one kernel panic takes them all out. If they run on three nodes in the same rack, one top of rack switch takes them all out. If they run in the same availability zone, one zone outage takes them all out. The question is never "how many copies" but "how many copies survive when this particular thing breaks".

OpenShift and Kubernetes cannot guess your failure domains. They learn them from **labels on nodes**, and the scheduler, the storage drivers and your spreading rules all read those labels. If the labels are wrong or every node has the same one, every HA feature above them is working with bad information.

---

## 2. The Layers: Host, Rack, Zone, Region

Failure domains nest inside each other. Each level is bigger, fails less often and costs more to spread across.

| Failure domain | Typical cause of failure | How OpenShift sees it | Cost of spreading |
|---|---|---|---|
| Node or host | Kernel panic, disk fault, bad upgrade | kubernetes.io/hostname label | Almost free |
| Hypervisor host or rack | Hypervisor crash, top of rack switch, PDU | Your own label on bare metal or vSphere | Low |
| Availability zone or data hall | Power, cooling or network for a whole building | topology.kubernetes.io/zone label | Cross zone traffic and extra capacity |
| Region | Large scale outage, natural disaster | topology.kubernetes.io/region label | A second cluster and data replication |

A standard OpenShift cluster lives in **one region** and spreads across **zones**. etcd needs low latency between its members, so stretching one control plane across distant regions is not the normal design. Region level protection comes from a second cluster, which is the job of disaster recovery.

![One region, ap-south-1, holds one OpenShift cluster shown as a black node. It points to three zone nodes side by side: ap-south-1a, ap-south-1b and ap-south-1c, each with one control plane node and two workers. All three point to a yellow outcome node: lose any one zone and etcd keeps 2 of 3 members while 4 of 6 workers keep serving.](../images/openshift-failure-domains/1796028979761-361959410.png)

*The shape Aarav should have had: every zone carries one control plane node and an equal share of workers.*

---

## 3. How OpenShift Knows Where a Node Lives

On AWS, Azure and Google Cloud the cloud provider integration sets the well known topology labels automatically when a node joins. You read them with `-L`, which adds a label as a column.

```bash
oc get nodes -L topology.kubernetes.io/region -L topology.kubernetes.io/zone
```

*Each `-L` adds one label column to the normal node list.*

On Aarav's cluster before the incident, an OpenShift 4.18 cluster on AWS, the output looked like this; your node names and versions will differ.

```plaintext
NAME                                         STATUS   ROLES                  AGE    VERSION   REGION       ZONE
ip-10-0-12-41.ap-south-1.compute.internal    Ready    control-plane,master   212d   v1.31.6   ap-south-1   ap-south-1a
ip-10-0-14-88.ap-south-1.compute.internal    Ready    worker                 212d   v1.31.6   ap-south-1   ap-south-1a
ip-10-0-15-17.ap-south-1.compute.internal    Ready    worker                 97d    v1.31.6   ap-south-1   ap-south-1a
ip-10-0-16-203.ap-south-1.compute.internal   Ready    worker                 97d    v1.31.6   ap-south-1   ap-south-1a
ip-10-0-18-9.ap-south-1.compute.internal     Ready    worker                 97d    v1.31.6   ap-south-1   ap-south-1a
ip-10-0-19-152.ap-south-1.compute.internal   Ready    worker                 97d    v1.31.6   ap-south-1   ap-south-1a
ip-10-0-20-76.ap-south-1.compute.internal    Ready    worker                 97d    v1.31.6   ap-south-1   ap-south-1a
ip-10-0-44-130.ap-south-1.compute.internal   Ready    control-plane,master   212d   v1.31.6   ap-south-1   ap-south-1b
ip-10-0-71-58.ap-south-1.compute.internal    Ready    control-plane,master   212d   v1.31.6   ap-south-1   ap-south-1c
```

Three masters in three zones, six workers in one. The problem was sitting in plain sight in a single command.

#### Bare metal and other platforms without a cloud provider

On bare metal there is no cloud API to ask, so nobody sets the zone label for you. You decide what a failure domain means in your data centre, usually a rack or a data hall, and label each node yourself.

```bash
oc label node worker-0.ocp.lab topology.kubernetes.io/zone=rack-a
```

*Use the standard key so the scheduler and spreading rules pick it up. Put it in your node onboarding runbook, or new nodes join without it.*

---

## 4. Failure Domains in the Install Config

On installer provisioned clusters you declare zones before the cluster exists. This excerpt of `install-config.yaml` places the three control plane machines and the workers across all three Mumbai zones.

```yaml
apiVersion: v1
baseDomain: claims.example.in
metadata:
  name: claims-prod
controlPlane:
  name: master
  replicas: 3
  platform:
    aws:
      type: m6i.xlarge
      zones:
      - ap-south-1a
      - ap-south-1b
      - ap-south-1c
compute:
- name: worker
  replicas: 6
  platform:
    aws:
      type: m6i.2xlarge
      zones:
      - ap-south-1a
      - ap-south-1b
      - ap-south-1c
platform:
  aws:
    region: ap-south-1
```

*Excerpt only. A real file also has pullSecret, sshKey and networking. If you leave zones out, the installer picks zones in the region for you.*

Many Indian enterprises run OpenShift on VMware in their own data centres. Since OpenShift 4.13 the vSphere platform supports `failureDomains`, where each entry maps a region and zone to a vCenter datacenter, compute cluster, datastore and network. The vSphere objects also need tags in the `openshift-region` and `openshift-zone` tag categories.

```yaml
platform:
  vsphere:
    vcenters:
    - server: vcenter.dc.example.in
      user: ocp-installer@vsphere.local
      password: <password>
      datacenters:
      - BLR-DC
    failureDomains:
    - name: hall-a
      region: blr
      zone: hall-a
      server: vcenter.dc.example.in
      topology:
        datacenter: BLR-DC
        computeCluster: /BLR-DC/host/cluster-hall-a
        datastore: /BLR-DC/datastore/ds-hall-a
        networks:
        - ocp-vlan-210
    - name: hall-b
      region: blr
      zone: hall-b
      server: vcenter.dc.example.in
      topology:
        datacenter: BLR-DC
        computeCluster: /BLR-DC/host/cluster-hall-b
        datastore: /BLR-DC/datastore/ds-hall-b
        networks:
        - ocp-vlan-210
```

*Two data halls in one Bengaluru data centre, each with its own vSphere cluster and datastore. Three halls are better, for the same quorum reason as three AWS zones.*

---

## 5. MachineSets: One Per Zone

After installation, workers are managed by MachineSets in the `openshift-machine-api` namespace. On AWS the installer creates one worker MachineSet per zone, which is exactly what makes it easy to break the spread by scaling just one of them.

```bash
oc get machinesets -n openshift-machine-api
```

```plaintext
NAME                                   DESIRED   CURRENT   READY   AVAILABLE   AGE
claims-prod-7xk2p-worker-ap-south-1a   6         6         6       6           212d
claims-prod-7xk2p-worker-ap-south-1b   0         0                             212d
claims-prod-7xk2p-worker-ap-south-1c   0         0                             212d
```

The fix is to scale the zones back to an even split. Scale the empty zones up first and wait for the new nodes to be Ready, then scale 1a down, so capacity never drops in between.

```bash
oc scale machineset claims-prod-7xk2p-worker-ap-south-1b --replicas=2 -n openshift-machine-api
oc scale machineset claims-prod-7xk2p-worker-ap-south-1c --replicas=2 -n openshift-machine-api
oc scale machineset claims-prod-7xk2p-worker-ap-south-1a --replicas=2 -n openshift-machine-api
```

*Run the last line only after the four new workers show Ready in `oc get nodes`.*

Control plane machines have their own object, the **ControlPlaneMachineSet** named `cluster`. On supported cloud platforms it lists the failure domains the masters must use and keeps one master per domain when it replaces a machine.

```bash
oc get controlplanemachineset cluster -n openshift-machine-api \
  -o jsonpath='{.spec.template.machines_v1beta1_machine_openshift_io.failureDomains.aws[*].placement.availabilityZone}'
```

```plaintext
ap-south-1a ap-south-1b ap-south-1c
```

---

## 6. Storage Is a Failure Domain Too

This is the part that hurt Aarav most. An AWS EBS volume exists in exactly one availability zone, and only a node in that zone can attach it. The persistent volume carries a node affinity that pins it there. When the zone goes, the pod cannot follow its data.

```bash
oc get storageclass
oc get pv -o custom-columns=NAME:.metadata.name,CLAIM:.spec.claimRef.name,ZONE:.spec.nodeAffinity.required.nodeSelectorTerms[0].matchExpressions[0].values[0]
```

```plaintext
NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   212d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   212d

NAME                                       CLAIM            ZONE
pvc-3f1c9a2e-8d41-4b7a-9e0f-5c2d7a61b0e4   claims-db-data   ap-south-1a
```

`WaitForFirstConsumer` means the volume is created in whatever zone the scheduler first picks for the pod. That is good behaviour, but once created the volume stays in that zone forever. During the outage, the replacement database pod showed this event. Every worker was unreachable, and even a healthy worker in 1b could not have attached that volume:

```plaintext
Warning  FailedScheduling  0/9 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 6 node(s) had untolerated taint {node.kubernetes.io/unreachable: }. preemption: 0/9 nodes are available: 9 Preemption is not helpful for scheduling.
```

Even with workers in all three zones, a single database pod on a zonal volume is still a single failure domain. The real options are to replicate data at the application level, for example a PostgreSQL operator running one replica per zone each with its own volume, or to use storage that already spans zones, such as OpenShift Data Foundation spread over three zones or Amazon EFS for shared file workloads.

![Flow from top to bottom. Zone ap-south-1a fails, a network cut for 50 minutes, shown in black. Nodes go NotReady because kubelets stop reporting. Pods are evicted after 300 seconds by the default unreachable toleration. The flow then splits in two. Stateless pods restart in zones 1b and 1c. The pod with a zonal volume stays Pending, shown in yellow, and leads to the black final node: the real fix is to replicate data per zone.](../images/openshift-failure-domains/1796028981033-652640965.png)

*What a zone failure does to stateless pods and to a pod tied to a zonal disk.*

---

## 7. Aarav's Cluster, Rebuilt Properly

Two weeks after the outage, Aarav's team fixed the failure domains layer by layer. The whole change took one afternoon plus a database migration over the weekend.

1. **Audit:** `oc get nodes -L topology.kubernetes.io/zone` confirmed masters in three zones and workers in one.
2. **Rebalance workers:** scaled the 1b and 1c MachineSets to 2, waited for Ready, then scaled 1a down to 2.
3. **Check where pods landed:** ran a small script that counts an app's pods per zone.
4. **Move the database:** replaced the single PostgreSQL pod with an operator managed cluster of three instances, one per zone.
5. **Accept the bill:** about ₹9,000 a month more, against 52 minutes of a down claims portal.
6. **Drill it:** cordoned and drained every worker in 1a during a quiet Sunday window and watched the portal stay up.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:?usage: zones.sh <namespace> <app label value>}"
app="${2:?usage: zones.sh <namespace> <app label value>}"
declare -A zone
while read -r node z; do
  zone["$node"]="$z"
done < <(oc get nodes -L topology.kubernetes.io/zone --no-headers | awk '{print $1, $NF}')
oc get pods -n "$ns" -l app="$app" --field-selector=status.phase=Running \
  -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' |
  while read -r node; do
    echo "${zone[$node]:-unknown}"
  done | sort | uniq -c
```

*zones.sh counts the running pods of one app per zone. Run it from a Linux bastion with bash 4 or newer: `./zones.sh claims claims-api`.*

```plaintext
      2 ap-south-1a
      2 ap-south-1b
      2 ap-south-1c
```

> 💡 **What changed**
> 
> Nothing about the application code. The same six pods and the same database engine now sit in three separate failure domains, so losing any one of them costs a third of the capacity instead of the whole portal.

---

## 8. Common Myths

**✅ Pros**

- Reality: replicas only help if they sit in different failure domains.
- Reality: the default scheduler spreading is a soft preference and can still pile pods into one zone.
- Reality: a zonal disk ties its pod to one zone, so stateful data needs its own replication.
- Reality: on bare metal, nobody labels zones for you; you define and label them.

**❌ Cons**

- Myth: three replicas means the app is highly available.
- Myth: OpenShift always spreads pods across zones evenly on its own.
- Myth: once workers are in three zones, the database is safe too.
- Myth: zone labels appear automatically on every platform.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling only one zone's MachineSet | All workers end up in one zone | Scale every zone's MachineSet together |
| Using two zones for the control plane | Losing the zone with two masters loses etcd quorum | Use three zones, one master in each |
| Running one database pod on a zonal volume | A zone outage strands the data | Replicate per zone or use multi zone storage |
| Forgetting labels on new bare metal nodes | The scheduler thinks every node is in the same place | Label zones in the node onboarding runbook |
| Inventing custom zone label keys | Spreading rules and storage ignore them | Use topology.kubernetes.io/zone and region |

---

## 10. Interview Questions on This Topic

HA questions in OpenShift interviews often begin here, because failure domains decide whether every later answer actually works.

| Question | What a strong answer includes |
|---|---|
| What is a failure domain? | Things that fail together, with layers from node to region |
| How does OpenShift know a node's zone? | topology.kubernetes.io/zone label, set by the cloud provider or by you on bare metal |
| Why three control plane nodes in three zones? | etcd quorum of 2 survives losing one zone |
| Why might a pod stay Pending after a zone outage? | Its persistent volume is zonal and pinned by node affinity |
| How do you spread workers across zones on AWS? | One MachineSet per zone, scaled evenly, plus zones in install-config |

#### A weak answer and a strong one

> A failure domain is when something fails. We run three replicas so we are covered.

> A failure domain is a group of things that fail together: a node, a rack, a zone, a region. OpenShift reads them from the topology.kubernetes.io labels. On AWS I keep one master and an equal share of workers in each of three zones through per zone MachineSets, and I watch zonal EBS volumes because a database pod cannot follow them. In one incident, workers had drifted into a single zone, and rebalancing the MachineSets plus a per zone database fixed it.

The strong answer names the layers, explains how OpenShift learns them, covers both compute and storage, and ends with a real fix.

---

## 11. Try This Today

You can see failure domains in action for free on your laptop with kind, in about 30 minutes.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
- role: worker
- role: worker
- role: worker
```

*kind.yaml: one control plane node and three workers, each acting as a separate zone.*

```bash
kind create cluster --name zones --config kind.yaml
kubectl label node zones-worker topology.kubernetes.io/zone=zone-a
kubectl label node zones-worker2 topology.kubernetes.io/zone=zone-b
kubectl label node zones-worker3 topology.kubernetes.io/zone=zone-c
kubectl create deployment web --image=nginx:1.27 --replicas=6
kubectl get pods -o wide
docker stop zones-worker
```

- **Look:** use `kubectl get nodes -L topology.kubernetes.io/zone` and note how many pods landed in each zone.
- **Break a zone:** `docker stop zones-worker` stops the zone-a node. Watch it go NotReady, then wait about five minutes and see its pods recreated elsewhere.
- **Clean up:** `kind delete cluster --name zones`.

---

## 12. Key Takeaways

- A failure domain is anything that can fail as one unit: node, rack, zone or region.
- OpenShift learns failure domains from the topology.kubernetes.io/zone and region labels on nodes.
- Use three zones with one master in each so etcd keeps quorum when a zone fails.
- On AWS, keep worker MachineSets for every zone scaled evenly; one command shows drift.
- Zonal disks pin pods to a zone, so stateful data needs replication across zones.
- Next up is **Zone-aware deployments**, which shows how to make the scheduler place your replicas evenly across these zones with topology spread constraints.
