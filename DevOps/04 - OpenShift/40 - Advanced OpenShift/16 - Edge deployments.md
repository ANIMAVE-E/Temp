# Edge deployments

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-edge-deployments

Aadhya is a platform engineer at a grocery retail chain with its head office in Bengaluru and 220 stores across Karnataka and Tamil Nadu. Every billing counter, the inventory sync and a camera based shelf monitoring app talked to services running in a central cloud region. That worked well until the store's broadband dropped, which happened two or three times a week in many towns, for 20 to 90 minutes each time.

One Saturday evening the link at a busy Koramangala store went down for 50 minutes. Six billing counters fell back to a slow offline mode, queues reached the door, and the store manager estimated about ₹60,000 of abandoned baskets. Aadhya's first fix had been to add store servers as remote worker nodes of the central cluster. It did not help: when the link dropped, the nodes went NotReady and the store could not get new pods, config changes or images until the link came back. The real fix needed each store to run on its own, while the head office still managed all 220 sites from one place.

![Map of this topic. At the top is a black header, Edge deployments. Below it, inside a dashed box, are six parts. What the edge is, small sites and weak links, in yellow. One hub, many sites, RHACM and GitOps, in yellow. Edge topologies, compact, SNO and MicroShift. Safe rollouts, ZTP, TALM and greenboot. SNO and MicroShift, sizing and setup. And interview questions, what they really ask, in grey.](../images/openshift-edge-deployments/1796028510305-352639062.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Edge Deployment Is

> 💡 **In one line**
> 
> An edge deployment runs applications on small clusters close to where data is created, such as stores, factories, cell towers or ships, so the site keeps working on its own even when the link to the central data centre or cloud is slow or down.

The edge is defined by its constraints, not by a product. Every design decision comes back to these five.

- **Small hardware:** one or a few servers, sometimes a fanless box on a shelf.
- **No local IT staff:** nobody on site can type commands or reinstall a node.
- **Unreliable links:** slow, metered or often down.
- **Many sites:** hundreds or thousands, so anything manual does not scale.
- **Physical exposure:** a server in a store can be unplugged, moved or stolen.

---

## 2. Edge Topologies on OpenShift

Red Hat offers several shapes for the edge. Picking the right one per site is the first real decision.

| Topology | What it is | Fits | Watch out for |
|---|---|---|---|
| Three node compact cluster | Three nodes, each both control plane and worker | Regional sites that need high availability | Needs three servers per site |
| Single Node OpenShift (SNO) | Full OpenShift on one node | Larger sites with one capable server | No HA, a node reboot is downtime |
| Remote worker nodes | Workers at the site, control plane central | Sites with a reliable, low latency link | Link loss leaves the site unmanaged |
| MicroShift (Red Hat Device Edge) | Small Kubernetes distribution on RHEL | Tiny devices and small sites | No console, OperatorHub or cluster operators |

![A decision tree for choosing an edge topology. A yellow decision asks whether the site needs high availability. If yes, use a compact cluster with three nodes. If no, a second yellow decision asks whether the hardware has 8 cores and 16 GB or more. If yes, use Single Node OpenShift, the full platform on one box, shown in black. If no, use MicroShift on RHEL, which needs a minimum of 2 cores and 2 GB, also shown in black.](../images/openshift-edge-deployments/1796028511139-492854204.png)

*Start from the site's needs and hardware, not from the product list.*

Remote worker nodes are left out of the tree on purpose. They make sense only where the link is as reliable as a data centre network, which was exactly what Aadhya's stores did not have.

---

## 3. Single Node OpenShift

SNO is the full OpenShift platform, control plane and workloads together, on one machine. The documented minimum is 8 vCPUs, 16 GB of RAM and 120 GB of storage, and the platform itself uses a good share of that, so real sites usually get more. Aadhya's large stores got a 16 core server with 64 GB of RAM.

```bash
oc get nodes
oc get clusterversion
```

*Run against a store cluster.*

On an SNO cluster running OpenShift 4.17 the output looks like this; names and versions will differ.

```plaintext
NAME            STATUS   ROLES                         AGE   VERSION
store-blr-042   Ready    control-plane,master,worker   41d   v1.30.6
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.17.12   True        False         9d      Cluster version is 4.17.12
```

One node holds all three roles. Because there is no second node, an OpenShift upgrade or a MachineConfig change means a reboot and a few minutes of downtime, so stores schedule them after closing time.

---

## 4. MicroShift for the Smallest Sites

MicroShift is part of Red Hat Device Edge. It runs as a single systemd service on RHEL and gives you the Kubernetes API with OpenShift pieces such as routes, security context constraints and OVN networking, in a footprint of about 2 CPU cores, 2 GB of RAM and 10 GB of storage. Aadhya used it in 140 small stores that had only a compact fanless PC.

```yaml
dns:
  baseDomain: store-hsr-118.retail.example.com
node:
  hostnameOverride: store-hsr-118
apiServer:
  subjectAltNames:
    - 10.42.8.10
debugging:
  logLevel: Normal
```

*/etc/microshift/config.yaml. The base domain and the extra API server name let the hub and local tools reach the device.*

```bash
sudo dnf install -y microshift
sudo systemctl enable --now microshift
mkdir -p ~/.kube
sudo cp /var/lib/microshift/resources/kubeadmin/kubeconfig ~/.kube/config
sudo chown "$USER": ~/.kube/config
oc get pods -A
```

*On RHEL 9 with the MicroShift repositories enabled.*

A few minutes after the service starts, the output looks like this; pod names and counts vary by version.

```plaintext
NAMESPACE                  NAME                                      READY   STATUS    RESTARTS   AGE
kube-system                csi-snapshot-controller-6d9f8c7b5-k2l8p   1/1     Running   0          3m
openshift-dns              dns-default-v9x4q                         2/2     Running   0          2m
openshift-ingress          router-default-5d8c6b7f9-xr4tn            1/1     Running   0          3m
openshift-ovn-kubernetes   ovnkube-master-8wz6d                      4/4     Running   0          3m
openshift-service-ca       service-ca-6f7d9c8b4-mm2hq                1/1     Running   0          3m
openshift-storage          topolvm-node-2kxvw                        3/3     Running   0          2m
```

There is no web console and no OperatorHub. You deploy plain manifests, Helm charts or Kustomize overlays, which suits a fleet managed from Git anyway.

---

## 5. One Hub, Many Sites

Two hundred clusters cannot be managed one by one. **Red Hat Advanced Cluster Management** (RHACM) runs on a central hub cluster and treats every store as a managed cluster. A small agent at each site connects to the hub, so the hub never needs to reach into the store network.

![Hub and spoke layout. A black RHACM hub holding Git, policies and placements points to a dashed group of sites. The group shows a large store running Single Node OpenShift, a small store running MicroShift on RHEL, a regional data centre running a compact cluster, and a yellow note that when the link drops, apps keep running locally.](../images/openshift-edge-deployments/1796028512114-797604669.png)

*The hub manages; each site runs on its own.*

```bash
oc get managedclusters
```

*Run on the hub cluster.*

```plaintext
NAME            HUB ACCEPTED   MANAGED CLUSTER URLS                                 JOINED   AVAILABLE   AGE
local-cluster   true           https://api.hub.retail.example.com:6443              True     True        210d
store-blr-042   true           https://api.store-blr-042.retail.example.com:6443    True     True        41d
store-mys-007   true           https://api.store-mys-007.retail.example.com:6443    True     Unknown     38d
```

`Unknown` for store-mys-007 means the hub has lost contact, most likely because the store's link is down. The store's apps are unaffected. When the link returns, the agent reconnects and the hub applies anything that changed in the meantime.

---

## 6. Shipping Apps to the Fleet

Aadhya labels every managed cluster with its size and state, then uses a `Placement` to choose clusters by label. OpenShift GitOps (Argo CD) on the hub turns each chosen cluster into an Argo CD Application.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: Placement
metadata:
  name: large-stores
  namespace: openshift-gitops
spec:
  clusterSets:
    - stores
  predicates:
    - requiredClusterSelector:
        labelSelector:
          matchLabels:
            store-size: large
```

*placement.yaml. The stores ClusterSet must be bound to the openshift-gitops namespace with a ManagedClusterSetBinding.*

```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: billing
  namespace: openshift-gitops
spec:
  generators:
    - clusterDecisionResource:
        configMapRef: acm-placement
        labelSelector:
          matchLabels:
            cluster.open-cluster-management.io/placement: large-stores
        requeueAfterSeconds: 180
  template:
    metadata:
      name: "billing-{{name}}"
    spec:
      project: default
      source:
        repoURL: https://git.retail.example.com/platform/store-apps.git
        targetRevision: main
        path: billing/overlays/store
      destination:
        server: "{{server}}"
        namespace: billing
      syncPolicy:
        automated:
          prune: true
          selfHeal: true
```

*applicationset-billing.yaml. One Git change reaches every large store, and offline stores catch up when they reconnect.*

---

## 7. Zero Touch Installs and Safe Upgrades

Nobody at a store can install OpenShift. With **GitOps Zero Touch Provisioning** (ZTP), the hub holds a definition per site in Git: hostname, network, BMC address and install settings. Recent releases describe each site with a `ClusterInstance` resource. Someone plugs in the server, the hub boots it through its BMC and installs it, and RHACM policies configure it.

Upgrades are where fleets break. The **Topology Aware Lifecycle Manager** (TALM) rolls policies, including OpenShift updates, out in controlled waves.

```yaml
apiVersion: ran.openshift.io/v1alpha1
kind: ClusterGroupUpgrade
metadata:
  name: stores-wave-1
  namespace: ztp-install
spec:
  clusters:
    - store-blr-042
    - store-blr-051
    - store-mys-007
  managedPolicies:
    - stores-ocp-4-17-update
  remediationStrategy:
    maxConcurrency: 2
    timeout: 240
  enable: true
```

*clustergroupupgrade.yaml. At most two stores update at a time, and the wave stops after 240 minutes.*

MicroShift devices use a different safety net. On RHEL for Edge or RHEL image mode, an update is a new system image, and **greenboot** runs health checks after the reboot. If MicroShift or your own checks fail, the device rolls back to the previous image by itself, with nobody on site.

---

## 8. Designing for a Bad Network

- **Keep images local:** preload images or run a small registry mirror, so a pod restart never needs the internet.
- **Use local storage:** LVM Storage (the TopoLVM based operator, called LVMS) on SNO and MicroShift's built in TopoLVM give persistent volumes from local disks.
- **Queue, do not call:** store data locally and sync to the centre when the link is up, instead of calling central APIs on every request.
- **Expect drift:** the hub reconciles when a site reconnects, so design apps to accept late configuration changes.
- **Lock it down:** encrypt disks and assume the box can be stolen.

> 💡 **Design for disconnection as normal**
> 
> At the edge, being offline is a regular state, not an incident. Ask of every component: what happens at this site if the link is gone for six hours? If the answer is "it stops", it does not belong only in the cloud.

---

## 9. Aadhya's Rollout, Step by Step

1. **Group the sites:** 80 large stores on SNO, 140 small stores on MicroShift, two regional compact clusters.
2. **Build the hub:** RHACM and OpenShift GitOps on a central cluster, with each site described in Git.
3. **Make apps offline first:** billing writes to a local database and syncs to the centre when the link is up.
4. **Pilot ten stores:** install through ZTP and pull the network cable during business hours to test.
5. **Roll out in waves:** TALM and image updates in batches of ten, after closing time.
6. **Watch the fleet:** alerts for clusters stuck in Unknown for more than a day, not for every short outage.

Three months later, the Koramangala store lost its link for over an hour during the Diwali rush. The counters kept billing normally, the sales synced when the link came back, and the only sign of trouble was one row turning Unknown on the hub dashboard.

---

## 10. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: OpenShift runs on one node with SNO, and MicroShift runs on even smaller devices.
- Reality: sites must keep working alone; the hub only manages them.
- Reality: with ZTP, a site can be installed by plugging in a server.
- Reality: MicroShift is a different, smaller product, so check what it supports before you plan.

**❌ Cons**

- Myth: OpenShift needs a full data centre rack.
- Myth: edge sites should depend on the central cluster at all times.
- Myth: every site needs an engineer to install it.
- Myth: MicroShift is just OpenShift with fewer nodes.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Remote worker nodes over a flaky link | The site cannot recover when the link drops | Use SNO or MicroShift so each site runs alone |
| Pulling images from the internet at start | Pods fail to restart during an outage | Preload images or mirror them locally |
| Upgrading the whole fleet at once | One bad update breaks every site | Use TALM waves and greenboot rollback |
| Undersizing SNO hardware | Platform pods eat the CPU the apps need | Size above the minimum and measure |
| Alerting on every lost heartbeat | On call drowns in noise | Alert on long outages and failed syncs |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What edge topologies does OpenShift offer? | Compact three node, SNO, remote workers, MicroShift, with trade offs |
| When would you avoid remote worker nodes? | Unreliable or high latency links, because the site depends on the central control plane |
| How do you manage hundreds of clusters? | RHACM hub, Placements, GitOps, policies, ZTP |
| How do you upgrade a fleet safely? | TALM waves with limited concurrency, maintenance windows, greenboot rollback for MicroShift |
| What happens when a site loses its link? | Apps keep running locally, hub shows Unknown, reconciles on reconnect |

#### A weak answer and a strong one

> I would install OpenShift at every store and connect them to the cloud.

> I would pick the topology per site: SNO where there is one capable server, MicroShift on small devices, a compact cluster where HA matters. Every site runs on its own, with local images and local data. RHACM on a hub handles placement, policies and ZTP installs from Git, and TALM rolls updates out in small waves. Losing the link is treated as normal, not as an incident.

---

## 12. Try This Today and Key Takeaways

#### Try this today

- **Run MicroShift locally:** install Red Hat OpenShift Local with a free Red Hat account, run `crc config set preset microshift`, then `crc setup` and `crc start`.
- **Deploy and disconnect:** deploy a small nginx app with a route, turn off your Wi-Fi and confirm it still answers locally.
- **Write the fleet files:** write the Placement and ApplicationSet from this lesson for your own app and check them with `kubeconform -strict -ignore-missing-schemas`.

#### Key takeaways

- Edge sites have small hardware, no local staff and unreliable links, so each one must keep running on its own.
- OpenShift covers the edge with compact clusters, Single Node OpenShift, remote worker nodes and MicroShift on RHEL.
- RHACM on a hub manages the fleet with Placements, GitOps and policies, and sites catch up after reconnecting.
- ZTP installs sites from Git, TALM upgrades them in waves and greenboot rolls back bad MicroShift updates.
- Next up is **OpenShift on AWS**, which covers running OpenShift on Amazon Web Services, from self managed installs to the ROSA managed service.
