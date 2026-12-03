# Infrastructure nodes

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-infrastructure-nodes

Aarav looked after OpenShift at a logistics startup in Gurugram whose app guided about 4,000 delivery drivers across the NCR. The cluster ran on AWS with three control plane nodes and six m5.2xlarge workers. Everything shared those six workers: the driver API, the nightly route optimisation jobs, the OpenShift router, the internal image registry and the monitoring stack with its two Prometheus pods using about 9 GiB of memory each.

Every night at 9 PM the route optimiser started 30 memory hungry pods. One Tuesday the node holding a router pod and a Prometheus pod hit memory pressure, and the kubelet began evicting pods. The router lost a replica, the driver app saw 502 errors for 14 minutes, and because Prometheus was also being evicted, the team had almost no graphs to explain what happened. The next morning the finance team asked a second question: why were they paying OpenShift subscriptions on capacity that was half spent on the platform's own plumbing?

Aarav's answer to both questions was the same: infrastructure nodes. This lesson walks through building them and moving the platform onto them.

![Map of this topic. A black header node reads Infrastructure nodes and points to six parts in a dashed box. Top row: what infra nodes are, platform pods only, and moving the router, IngressController, both in yellow. Middle row: why separate them, noise and subscriptions, and registry, monitoring, selector and toleration. Bottom row: building them, MachineSet and taint, and interview questions in grey, what they really ask.](../images/openshift-infrastructure-nodes/1796030152688-454010742.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Infrastructure Node Is

> 💡 **In one line**
> 
> An infrastructure node is a worker node labelled node-role.kubernetes.io/infra and usually tainted, so that it runs only the cluster's own platform components, such as the router, the image registry, monitoring and logging, and none of your applications.

OpenShift has no special binary or installer option for infra nodes. They are ordinary RHCOS worker machines with an extra role label. What makes them infra nodes is placement: you point platform components at them with node selectors, and you keep apps away with a taint that only platform components tolerate.

| Component | Namespace | Where you set placement |
|---|---|---|
| Default router | openshift-ingress | IngressController default, spec.nodePlacement |
| Internal image registry | openshift-image-registry | configs.imageregistry.operator.openshift.io cluster |
| Platform monitoring | openshift-monitoring | ConfigMap cluster-monitoring-config |
| Logging stack such as Loki | openshift-logging | Node selector and tolerations in its own custom resources |
| Your applications | Your projects | Not infra workloads; keep them on workers |

---

## 2. Why Separate the Platform From Your Apps

There are three solid reasons, and Aarav's team had hit all of them.

- **Noisy neighbours:** a batch job that eats memory can push the router or Prometheus into eviction. On infra nodes, platform pods only compete with each other.
- **Cleaner upgrades and maintenance:** you can drain and patch app workers without moving the router each time, and size infra nodes for what the platform actually needs.
- **Subscriptions:** Red Hat's subscription terms allow nodes that run only supported infrastructure components to stay out of the OpenShift subscription count. Confirm the current terms with your Red Hat account team before you plan budgets around it.

![Scheduling decision. At the top, in black, the scheduler checks selectors and taints. It sends router, registry and Prometheus pods, which carry an infra node selector plus a toleration, to infra nodes with the taint infra=reserved, both shown in yellow. It sends your app pods, which have no infra toleration, to worker nodes, which now have all their room for apps. A dotted line shows app pods blocked by the taint from reaching infra nodes.](../images/openshift-infrastructure-nodes/1796030154215-414155560.png)

*The label pulls platform pods in. The taint keeps everything else out.*

Both pieces are needed. A label without a taint lets app pods drift onto infra nodes. A taint without selectors on the platform components leaves the router and Prometheus on workers, and the infra nodes sit empty.

---

## 3. Building Infra Nodes With a MachineSet

Here is the full plan Aarav followed. Each step gets its own part below.

![Plan in two rows. Top row from left: infra MachineSets, one per zone, then nodes Ready with roles infra and worker, then move the router with an IngressController patch, in yellow. Bottom row: move the registry with a registry config patch, move monitoring with the cluster-monitoring-config ConfigMap, both yellow, then verify placement with oc get pods -o wide, in black.](../images/openshift-infrastructure-nodes/1796030156036-158992554.png)

*Create the nodes first, then move each platform component, then check where every pod landed.*

The easiest way to build an infra MachineSet is to export an existing worker MachineSet, then change the name, the role labels and add the taint. Create one per availability zone so the router and Prometheus keep their high availability.

```bash
oc get machineset logi-prod-4hz9m-worker-ap-south-1a -n openshift-machine-api -o yaml > infra-1a.yaml
```

*Start from a working worker MachineSet so the AMI, subnet and security groups are already correct.*

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineSet
metadata:
  name: logi-prod-4hz9m-infra-ap-south-1a
  namespace: openshift-machine-api
  labels:
    machine.openshift.io/cluster-api-cluster: logi-prod-4hz9m
spec:
  replicas: 1
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-cluster: logi-prod-4hz9m
      machine.openshift.io/cluster-api-machineset: logi-prod-4hz9m-infra-ap-south-1a
  template:
    metadata:
      labels:
        machine.openshift.io/cluster-api-cluster: logi-prod-4hz9m
        machine.openshift.io/cluster-api-machine-role: infra
        machine.openshift.io/cluster-api-machine-type: infra
        machine.openshift.io/cluster-api-machineset: logi-prod-4hz9m-infra-ap-south-1a
    spec:
      metadata:
        labels:
          node-role.kubernetes.io/infra: ""
      taints:
        - key: node-role.kubernetes.io/infra
          value: reserved
          effect: NoSchedule
```

*The parts you change. Keep spec.template.spec.providerSpec from the exported worker MachineSet, and delete status, uid, resourceVersion and creationTimestamp before applying.*

```bash
oc apply -f infra-1a.yaml
oc get nodes -l node-role.kubernetes.io/infra
```

*After all three zones are applied and the machines boot, the new nodes show both roles. Output from an OpenShift 4.20 cluster on AWS; your names will differ.*

```plaintext
NAME                                         STATUS   ROLES          AGE   VERSION
ip-10-0-18-92.ap-south-1.compute.internal    Ready    infra,worker   9m    v1.33.5
ip-10-0-49-176.ap-south-1.compute.internal   Ready    infra,worker   9m    v1.33.5
ip-10-0-83-31.ap-south-1.compute.internal    Ready    infra,worker   8m    v1.33.5
```

> **Note**
> 
> The taint goes into the MachineSet so every replacement node is born tainted. If you taint nodes by hand with oc adm taint, a machine replaced by a MachineHealthCheck comes back without it, and app pods start landing there.

---

## 4. Do Infra Nodes Need Their Own MachineConfigPool?

Not always. Nodes with both the worker and infra roles stay in the worker MachineConfigPool and get exactly the same OS config as workers. That is fine for most clusters.

Create an **infra** pool only when infra nodes need something different, such as a kernel argument, a chrony setting or different kubelet reserves. The pool inherits every worker config and adds infra ones.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: infra
spec:
  machineConfigSelector:
    matchExpressions:
      - key: machineconfiguration.openshift.io/role
        operator: In
        values:
          - worker
          - infra
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/infra: ""
```

*Once applied, nodes with the infra label move from the worker pool to this pool, and upgrades roll through it separately.*

A separate pool also lets you pause infra updates for a busy night while workers keep updating, using `oc patch mcp infra --type=merge -p '{"spec":{"paused":true}}'`. Remember to unpause it, because every config change and upgrade for that pool waits until you do.

---

## 5. Moving the Router

The default IngressController decides where router pods run. Give it the infra selector, a matching toleration, and three replicas so each zone gets one.

```bash
oc patch ingresscontroller/default -n openshift-ingress-operator --type=merge \
  -p '{"spec":{"replicas":3,"nodePlacement":{"nodeSelector":{"matchLabels":{"node-role.kubernetes.io/infra":""}},"tolerations":[{"key":"node-role.kubernetes.io/infra","value":"reserved","effect":"NoSchedule"}]}}}'
oc get pods -n openshift-ingress -o wide
```

*The Ingress Operator rolls the router pods one by one, so traffic keeps flowing during the move.*

```plaintext
ingresscontroller.operator.openshift.io/default patched
NAME                              READY   STATUS    RESTARTS   AGE   IP            NODE                                         NOMINATED NODE   READINESS GATES
router-default-5c7d9b8f6d-4xq2r   1/1     Running   0          94s   10.130.2.7    ip-10-0-18-92.ap-south-1.compute.internal    <none>           <none>
router-default-5c7d9b8f6d-9hk7m   1/1     Running   0          61s   10.131.2.5    ip-10-0-49-176.ap-south-1.compute.internal   <none>           <none>
router-default-5c7d9b8f6d-t2wbn   1/1     Running   0          28s   10.128.4.9    ip-10-0-83-31.ap-south-1.compute.internal    <none>           <none>
```

On AWS the router sits behind a cloud load balancer. The operator keeps the Service the same, so the load balancer and your DNS records do not change when the pods move.

---

## 6. Moving the Registry and Monitoring

#### Internal image registry

```bash
oc patch configs.imageregistry.operator.openshift.io/cluster --type=merge \
  -p '{"spec":{"nodeSelector":{"node-role.kubernetes.io/infra":""},"tolerations":[{"key":"node-role.kubernetes.io/infra","value":"reserved","effect":"NoSchedule"}]}}'
```

*The registry operator redeploys the image-registry pods onto infra nodes.*

```plaintext
config.imageregistry.operator.openshift.io/cluster patched
```

#### Platform monitoring

Monitoring placement lives in one ConfigMap. If it already exists with settings such as retention, add these keys to it instead of replacing it.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-monitoring-config
  namespace: openshift-monitoring
data:
  config.yaml: |
    prometheusOperator:
      nodeSelector:
        node-role.kubernetes.io/infra: ""
      tolerations:
        - key: node-role.kubernetes.io/infra
          value: reserved
          effect: NoSchedule
    prometheusK8s:
      nodeSelector:
        node-role.kubernetes.io/infra: ""
      tolerations:
        - key: node-role.kubernetes.io/infra
          value: reserved
          effect: NoSchedule
    alertmanagerMain:
      nodeSelector:
        node-role.kubernetes.io/infra: ""
      tolerations:
        - key: node-role.kubernetes.io/infra
          value: reserved
          effect: NoSchedule
    thanosQuerier:
      nodeSelector:
        node-role.kubernetes.io/infra: ""
      tolerations:
        - key: node-role.kubernetes.io/infra
          value: reserved
          effect: NoSchedule
```

*Other components such as kubeStateMetrics, openshiftStateMetrics and telemeterClient take the same two keys.*

```bash
oc apply -f cluster-monitoring-config.yaml
oc get pods -n openshift-monitoring -o wide | grep -E 'prometheus-k8s|alertmanager-main'
```

```plaintext
alertmanager-main-0   6/6   Running   0   3m12s   10.130.2.14   ip-10-0-18-92.ap-south-1.compute.internal    <none>   <none>
alertmanager-main-1   6/6   Running   0   2m40s   10.131.2.11   ip-10-0-49-176.ap-south-1.compute.internal   <none>   <none>
prometheus-k8s-0      6/6   Running   0   2m51s   10.130.2.15   ip-10-0-18-92.ap-south-1.compute.internal    <none>   <none>
prometheus-k8s-1      6/6   Running   0   2m05s   10.131.2.12   ip-10-0-49-176.ap-south-1.compute.internal   <none>   <none>
```

> 💡 **Watch the zones of persistent volumes**
> 
> If Prometheus uses EBS backed persistent volumes, each volume lives in one availability zone. A prometheus-k8s pod can only start on an infra node in the same zone as its volume, which is one more reason to build one infra node per zone.

---

## 7. Aarav's Nights, Done Properly

Aarav did the move on a Sunday afternoon when driver traffic was lowest. The whole change took about 90 minutes, most of it waiting for machines and pod rollouts.

1. **Size the nodes:** three m5.2xlarge infra nodes, enough for two Prometheus pods at about 9 GiB each plus router and registry.
2. **Create the MachineSets:** one per zone, with the infra label and the reserved NoSchedule taint in the template.
3. **Move the router** and watch the error rate on the driver API during the rollout.
4. **Move the registry and monitoring**, checking that each Prometheus pod found a node in its volume's zone.
5. **Verify nothing else sneaked in:** list every pod on the infra nodes and confirm they all belong to openshift namespaces.

```bash
oc get pods -A -o wide --field-selector spec.nodeName=ip-10-0-18-92.ap-south-1.compute.internal --no-headers | awk '{print $1}' | sort | uniq -c
```

*Counts pods per namespace on one infra node. Only platform namespaces should appear.*

```plaintext
      1 openshift-cluster-csi-drivers
      1 openshift-cluster-node-tuning-operator
      1 openshift-dns
      2 openshift-image-registry
      1 openshift-ingress
      1 openshift-machine-config-operator
      5 openshift-monitoring
      3 openshift-multus
      1 openshift-network-diagnostics
      1 openshift-network-operator
      1 openshift-ovn-kubernetes
```

The next Tuesday the route optimiser started its 30 pods at 9 PM as usual. They filled the six workers, two pods waited a few minutes for room, and the router never noticed. Prometheus kept every graph from the night. The finance team got a clear split too: six workers for apps, three infra nodes for the platform.

---

## 8. Common Myths

**✅ Pros**

- Reality: an infra node is a normal worker machine with a label, usually a taint, and nothing else special.
- Reality: platform components move only when you set their node selectors and tolerations.
- Reality: one infra node per zone keeps the router and Prometheus highly available.
- Reality: an infra MachineConfigPool is optional; infra nodes can stay in the worker pool.

**❌ Cons**

- Myth: infra nodes need a special installer option or a different OS.
- Myth: labelling a node infra makes the router move there automatically.
- Myth: one big infra node is enough for the whole platform.
- Myth: every infra node must have its own MachineConfigPool.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Label but no taint | App pods drift onto infra nodes | Add the reserved NoSchedule taint in the MachineSet |
| Taint but no tolerations on platform pods | Router and Prometheus stay Pending | Patch each component with selector and toleration |
| Tainting nodes by hand | Replaced machines come back untainted | Put labels and taints in the MachineSet template |
| Infra nodes in only one zone | Prometheus cannot reach volumes in other zones | Build one infra node per zone |
| Replacing cluster-monitoring-config | Retention and other settings vanish | Merge new keys into the existing ConfigMap |
| Running your own apps on infra nodes | They may then count for subscriptions | Keep only supported platform components there |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an infra node? | A worker with the infra role label and a taint, running only platform components |
| Which components go on infra nodes? | Router, internal registry, monitoring, logging |
| How do you move the router? | IngressController nodePlacement selector and toleration, replicas per zone |
| Why use infra nodes at all? | Isolation from noisy apps, cleaner maintenance, subscription treatment |
| Prometheus is Pending after the move. Why? | Missing toleration, or no infra node in the volume's zone |

#### A weak answer and a strong one

> Infra nodes are nodes where we put infrastructure stuff so it does not disturb the apps.

> Infra nodes are RHCOS workers created from their own MachineSets with the node-role.kubernetes.io/infra label and a reserved NoSchedule taint in the template. I move the router through IngressController nodePlacement, the registry through its operator config, and monitoring through cluster-monitoring-config, each with a selector and toleration. I build one per zone because Prometheus volumes are zonal. In my last role this stopped nightly batch jobs from evicting our router.

The strong answer shows both halves, label and taint, names the exact place each component is configured, and ends with a real result.

---

## 11. Try This Today

You can practise the label and taint pattern for free on your laptop with **kind** in about 30 minutes.

- **Create a cluster:** write a kind config with one control plane and two worker nodes, then run `kind create cluster --config kind.yaml`.
- **Make an infra node:** run `kubectl label node kind-worker node-role.kubernetes.io/infra=""` and `kubectl taint node kind-worker node-role.kubernetes.io/infra=reserved:NoSchedule`.
- **Test the taint:** create a Deployment with 4 nginx replicas and check with `kubectl get pods -o wide` that none land on kind-worker.
- **Test the toleration:** add the infra nodeSelector and a matching toleration to a second Deployment and confirm all its pods land on kind-worker.
- **On OpenShift Local:** run `oc get ingresscontroller default -n openshift-ingress-operator -o yaml` and find the nodePlacement section.

---

## 12. Key Takeaways

- Infra nodes are workers with the node-role.kubernetes.io/infra label that run only platform components.
- The label pulls platform pods in, and a reserved NoSchedule taint keeps your apps out.
- Put labels and taints in the MachineSet template, one infra MachineSet per zone.
- Move the router, registry and monitoring through their own configs, each with a selector and toleration.
- Infra nodes protect the platform from noisy apps and can stay out of subscription counts under Red Hat's terms.
- Next up is **Control-plane nodes**, which looks at the machines running etcd and the API server and how to keep them healthy.
