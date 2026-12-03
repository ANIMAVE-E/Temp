# Tolerations

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-tolerations

Aarav was the platform engineer on call at a food delivery company in Hyderabad. The company ran OpenShift 4.16 on AWS: 3 control plane nodes, 3 infra nodes for the router, registry and monitoring, and 12 general worker nodes for about 140 application pods. For weeks the developers had been complaining that their pods kept landing on the infra nodes and pushing Prometheus out of memory. On a Friday at 7:40 PM, right at the start of the dinner rush, Aarav decided to fix it with one command that put a NoExecute taint on all 3 infra nodes.

The app pods left the infra nodes within seconds, exactly as planned. So did both router pods, the image registry and the Prometheus pods. The routers had a node selector that pointed them at infra nodes, but no toleration for the new taint, so they sat in Pending with nowhere to go. Every Route in the cluster returned errors for 11 minutes and about 9,000 orders failed before Aarav removed the taint. The missing piece had a name: **tolerations**. This lesson covers what they are and how to use them so the same change goes in without a single failed request.

![Map of this topic. A black header node labelled Tolerations points to six parts. Taint and toleration pair, the node repels and the pod accepts. NoExecute timing, tolerationSeconds and eviction. The five fields, key, operator, value and effect. Infra node placement, Aarav's router outage. Allow, not attract, pair with node selectors. And interview questions, what they really ask.](../images/openshift-tolerations/1796032168929-350312932.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Toleration Actually Is

> 💡 **In one line**
> 
> A toleration is a rule in a pod spec that says this pod may run on a node carrying a matching taint, so the scheduler stops filtering that node out and the kubelet does not evict the pod for that taint.

A **taint** lives on a node and pushes pods away. A **toleration** lives on a pod and lets it ignore one specific taint. On their own, taints keep every pod off a node. Tolerations open the door again, but only for the pods you choose.

OpenShift uses the same Kubernetes taint and toleration model, so everything here works with `oc` as well as `kubectl`. You already used taints in the previous topic. Now you learn the pod side of the deal.

> A taint is a lock on the node. A toleration is a key that only some pods carry.

---

## 2. How Taints and Tolerations Work Together

When a new pod is created, the scheduler runs a filter step called `TaintToleration`. For every node it lists the taints with effect `NoSchedule` or `NoExecute`. If the pod does not tolerate even one of them, that node is removed from the list. Taints with `PreferNoSchedule` are softer: the scheduler tries to avoid the node but can still use it if nothing else fits.

![Scheduling flow from top to bottom. A new pod that tolerates dedicated=analytics goes to the scheduler filter, highlighted in yellow, which compares the pod's tolerations with each node's taints. One branch goes to a node with a matching taint, where the pod is allowed. Another branch goes to a node with a different taint, shown in grey, where the pod is filtered out. The allowed node leads to the final black box: the pod is bound to the node and the kubelet starts the containers.](../images/openshift-tolerations/1796032170709-570709754.png)

*The scheduler checks every NoSchedule and NoExecute taint. One untolerated taint is enough to rule a node out.*

This is why a pod must tolerate *every* hard taint on a node, not just one. An infra node in OpenShift often carries two taints, one with `NoSchedule` and one with `NoExecute`. A pod that tolerates only the first is still kept off the node.

---

## 3. The Toleration Fields, One by One

A toleration is a small list entry under `spec.tolerations` in the pod template. These are the fields and how they match a taint.

| Field | What it does | Example |
|---|---|---|
| key | The taint key to match. Empty key with operator Exists matches every taint | dedicated |
| operator | Equal (the default) needs key and value to match. Exists ignores the value | Equal |
| value | The taint value to compare. Leave it out when the operator is Exists | analytics |
| effect | NoSchedule, PreferNoSchedule or NoExecute. Empty means every effect for that key | NoSchedule |
| tolerationSeconds | Only for NoExecute. How long the pod may stay after the taint appears | 300 |

You can read the same reference straight from the cluster, which is handy in an exam or on a locked down bastion host:

```bash
oc explain pod.spec.tolerations
```

*`oc explain` prints the API documentation for any field, matching the exact version your cluster runs.*

---

## 4. Writing Your First Toleration

Say the analytics team gets 4 high memory nodes. The platform team labels and taints them so only analytics pods run there.

```bash
oc label nodes -l node.kubernetes.io/instance-type=r6i.4xlarge workload=analytics
oc adm taint nodes -l workload=analytics dedicated=analytics:NoSchedule
```

*The first command labels the nodes, the second adds a NoSchedule taint with key dedicated and value analytics.*

Now the analytics Deployment needs a matching toleration. It also needs a node selector, for a reason you will see in section 6.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-builder
  namespace: analytics
spec:
  replicas: 3
  selector:
    matchLabels:
      app: report-builder
  template:
    metadata:
      labels:
        app: report-builder
    spec:
      nodeSelector:
        workload: analytics
      tolerations:
        - key: dedicated
          operator: Equal
          value: analytics
          effect: NoSchedule
      containers:
        - name: builder
          image: quay.io/acme/report-builder:2.4.1
          resources:
            requests:
              cpu: 500m
              memory: 2Gi
            limits:
              memory: 4Gi
```

*The toleration matches the taint exactly: same key, same value, same effect.*

```bash
oc apply -f report-builder.yaml
oc get pods -n analytics -o wide
```

On a cluster like the one above the output looks like this; your pod and node names will differ.

```plaintext
NAME                              READY   STATUS    RESTARTS   AGE   IP            NODE                                         NOMINATED NODE   READINESS GATES
report-builder-7c9f5d8b6d-4kxtn   1/1     Running   0          38s   10.131.2.14   ip-10-0-52-31.ap-south-1.compute.internal    <none>           <none>
report-builder-7c9f5d8b6d-9wq2z   1/1     Running   0          38s   10.128.4.9    ip-10-0-61-118.ap-south-1.compute.internal   <none>           <none>
report-builder-7c9f5d8b6d-lm7vp   1/1     Running   0          38s   10.129.6.21   ip-10-0-47-202.ap-south-1.compute.internal   <none>           <none>
```

#### When the toleration is missing

Remove the toleration and redeploy, and the pods stay Pending. The scheduler tells you exactly why in the events:

```bash
oc get events -n analytics --field-selector reason=FailedScheduling
```

```plaintext
LAST SEEN   TYPE      REASON             OBJECT                                MESSAGE
21s         Warning   FailedScheduling   pod/report-builder-5b7d9c6f4-qz8rk   0/22 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 3 node(s) had untolerated taint {node-role.kubernetes.io/infra: reserved}, 4 node(s) had untolerated taint {dedicated: analytics}, 12 node(s) didn't match Pod's node affinity/selector. preemption: 0/22 nodes are available: 22 Preemption is not helpful for scheduling.
```

> **Note**
> 
> Read the FailedScheduling message from left to right. It counts nodes per reason, so you can see at a glance whether the problem is a taint, a selector, or a lack of CPU and memory.

---

## 5. NoExecute and tolerationSeconds

`NoSchedule` only affects new pods. `NoExecute` also affects pods that are already running. When a NoExecute taint lands on a node, every pod on it is checked again. This is exactly what hit Aarav's routers.

![Eviction flow in two rows. Top row from left to right: a NoExecute taint is added, for example because a node is unreachable, highlighted in yellow. Then each running pod is checked to see whether it tolerates the taint. A pod with no toleration, shown in grey, is evicted at once. Bottom row: a pod with a toleration that sets tolerationSeconds stays for 300 seconds and is then evicted. A pod with a toleration and no seconds, shown in black as the final case, stays as long as the taint stays.](../images/openshift-tolerations/1796032172166-738762433.png)

*NoExecute is the only effect that evicts running pods. tolerationSeconds sets how long a tolerating pod may remain.*

You already have NoExecute tolerations on almost every pod without writing them. When a node stops reporting, the node controller adds `node.kubernetes.io/not-ready` or `node.kubernetes.io/unreachable` with effect NoExecute. An admission plugin adds a 300 second toleration for both to each pod, so pods wait five minutes before being moved off a dead node.

```bash
oc get pod report-builder-7c9f5d8b6d-4kxtn -n analytics -o yaml | grep -A15 'tolerations:'
```

```plaintext
  tolerations:
  - effect: NoSchedule
    key: dedicated
    operator: Equal
    value: analytics
  - effect: NoExecute
    key: node.kubernetes.io/not-ready
    operator: Exists
    tolerationSeconds: 300
  - effect: NoExecute
    key: node.kubernetes.io/unreachable
    operator: Exists
    tolerationSeconds: 300
  - effect: NoSchedule
    key: node.kubernetes.io/memory-pressure
    operator: Exists
```

For a cache warmer that is cheap to restart elsewhere, five minutes is too long. You can shorten it by writing the same tolerations yourself:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: cache-warmer
  namespace: analytics
spec:
  tolerations:
    - key: node.kubernetes.io/unreachable
      operator: Exists
      effect: NoExecute
      tolerationSeconds: 60
    - key: node.kubernetes.io/not-ready
      operator: Exists
      effect: NoExecute
      tolerationSeconds: 60
  containers:
    - name: warmer
      image: quay.io/acme/cache-warmer:1.0.3
```

*When you set these keys yourself, the admission plugin leaves them alone, so the pod moves after 60 seconds instead of 300.*

DaemonSet pods are different. They get NoExecute tolerations for not-ready and unreachable with no time limit, because a node agent such as a log collector should stay on its node no matter what.

---

## 6. Tolerations Allow, They Do Not Attract

This is the point most people miss. A toleration only *permits* a pod on a tainted node. It does not pull the pod there. A pod with the analytics toleration and no node selector can land on any normal worker, because untainted nodes accept everyone.

> 💡 **Remember the pairing**
> 
> To dedicate nodes to a workload you need both halves. The taint and toleration keep other pods out. The label and node selector or node affinity keep this workload in. Either half alone leaks.

| Tool | Lives on | Question it answers | Effect alone |
|---|---|---|---|
| Taint | Node | Which pods are kept away? | Repels every pod without a toleration |
| Toleration | Pod | Which taints can this pod ignore? | Allows, but never forces, placement |
| nodeSelector | Pod | Which labels must the node have? | Hard rule to pick nodes by label |
| Node affinity | Pod | Which nodes are required or preferred? | Richer rules with In, NotIn and weights |

That is why Aarav's routers broke. They had the selector half, which said run only on infra nodes, but not the toleration half. Once the taint arrived, the only nodes they were allowed to pick were the ones that now repelled them.

---

## 7. Aarav's Change, Done Properly

OpenShift platform components do not read tolerations from a Deployment you edit by hand, because their operators would overwrite your change. Each one has its own field. The ingress operator reads `spec.nodePlacement` on the IngressController, the image registry reads `spec.tolerations` on `configs.imageregistry.operator.openshift.io/cluster`, and cluster monitoring reads tolerations per component from the `cluster-monitoring-config` ConfigMap in `openshift-monitoring`.

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: default
  namespace: openshift-ingress-operator
spec:
  nodePlacement:
    nodeSelector:
      matchLabels:
        node-role.kubernetes.io/infra: ""
    tolerations:
      - key: node-role.kubernetes.io/infra
        operator: Equal
        value: reserved
        effect: NoSchedule
      - key: node-role.kubernetes.io/infra
        operator: Equal
        value: reserved
        effect: NoExecute
```

*The router keeps its infra node selector and gains tolerations for both infra taints.*

On the following Tuesday, during the quiet 3 PM window, Aarav ran the change again in this order:

1. **Tolerations first:** apply the IngressController change above, then the matching registry and monitoring settings, before any taint exists.
2. **Wait for rollouts:** `oc rollout status deployment/router-default -n openshift-ingress` until the new router pods are running.
3. **Check the pods:** `oc get pod -n openshift-ingress -o jsonpath='{.items[*].spec.tolerations}'` shows the infra tolerations on each router.
4. **Taint with NoSchedule only:** new app pods stop landing on infra nodes, and nothing running is touched.
5. **Add NoExecute:** `oc adm taint nodes -l node-role.kubernetes.io/infra node-role.kubernetes.io/infra=reserved:NoExecute` moves the leftover app pods out.
6. **Verify traffic:** watch the router pods stay Running and check a few Routes with `curl -I`.

```bash
oc describe node ip-10-0-41-17.ap-south-1.compute.internal | grep -A2 Taints
```

*Confirm both taints are present on an infra node.*

```plaintext
Taints:             node-role.kubernetes.io/infra=reserved:NoExecute
                    node-role.kubernetes.io/infra=reserved:NoSchedule
Unschedulable:      false
```

This time 31 app pods moved to workers, the routers did not restart, and Prometheus stopped running out of memory. Zero orders failed.

---

## 8. Common Myths

**✅ Pros**

- Reality: a toleration only permits a node. Add a node selector or affinity to steer the pod.
- Reality: the pod must tolerate every NoSchedule and NoExecute taint on the node.
- Reality: NoExecute also evicts pods that were running before the taint was added.
- Reality: tolerationSeconds only works with NoExecute and is ignored elsewhere.

**❌ Cons**

- Myth: adding a toleration makes the pod run on the tainted node.
- Myth: tolerating one taint on a node is enough to be scheduled there.
- Myth: taints only matter when new pods are created.
- Myth: tolerationSeconds delays scheduling on a NoSchedule node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tainting before adding tolerations | Platform or app pods get evicted or stuck in Pending | Add tolerations, wait for rollout, then taint |
| Using operator Exists with an empty key | The pod tolerates every taint, including control plane ones | Always name the key you mean to tolerate |
| Toleration without a node selector | Dedicated pods spill onto normal workers | Pair it with nodeSelector or node affinity |
| Value mismatch like reserve vs reserved | Equal does an exact match, so it silently fails | Copy the taint from oc describe node |
| Editing router or monitoring Deployments directly | The operator reverts your change within minutes | Use the operator's own nodePlacement or config fields |

---

## 10. Interview Questions on This Topic

Scheduling questions are common in OpenShift administrator interviews and the EX280 exam style tasks.

| Question | What a strong answer includes |
|---|---|
| What is the difference between a taint and a toleration? | Taint on node repels, toleration on pod allows, matched by key, value and effect |
| Does a toleration force a pod onto a node? | No. It permits only; use node selector or affinity to attract |
| What do the three effects do? | NoSchedule blocks new pods, PreferNoSchedule avoids, NoExecute also evicts running pods |
| What is tolerationSeconds? | Time a pod may stay after a NoExecute taint appears; default 300s for not-ready and unreachable |
| How do you move OpenShift routers to infra nodes? | IngressController nodePlacement with node selector and tolerations, not a direct Deployment edit |

#### A weak answer and a strong one

> A toleration lets a pod run on a tainted node. You add it in the YAML.

> A taint on a node repels pods, and a toleration on a pod lets it ignore a taint that matches by key, value and effect. It only allows placement, so for dedicated nodes I pair it with a node selector. NoExecute also evicts running pods, and tolerationSeconds sets the grace time. When we moved routers to infra nodes, I set tolerations through the IngressController nodePlacement first and only then applied the NoSchedule and NoExecute taints.

The strong answer covers the matching rule, the allow versus attract point, the NoExecute behaviour and a real change done in a safe order.

---

## 11. Try This Today

You can practise this on your laptop for free with Red Hat OpenShift Local, which needs a free Red Hat developer account. It runs a single node cluster, so use NoSchedule only and remove the taint at the end.

- **Start:** `crc start`, log in as kubeadmin, then `oc new-project taint-lab`.
- **Taint the node:** `oc adm taint nodes --all lab=demo:NoSchedule`.
- **Watch it fail:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24` and read the FailedScheduling event.
- **Fix it:** `oc edit deployment web` and add a toleration with key lab, value demo and effect NoSchedule, then watch the pod start.
- **Clean up:** `oc adm taint nodes --all lab=demo:NoSchedule-` removes the taint. The trailing minus is the remove syntax.

---

## 12. Key Takeaways

- A toleration in the pod spec lets that pod ignore a matching taint on a node.
- Matching uses key, operator, value and effect; a pod must tolerate every hard taint on a node.
- NoExecute evicts running pods, and tolerationSeconds decides how long a tolerating pod may stay.
- Tolerations allow but never attract, so pair them with a node selector or node affinity.
- For OpenShift platform components, set tolerations through the operator's config, and always before the taint.
- Next up is **Priority classes**, which decides which pods win when the cluster runs out of room and lower priority pods must make way.
