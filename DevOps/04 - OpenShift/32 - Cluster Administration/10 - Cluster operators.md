# Cluster operators

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-operators-3

Aadhya ran the OpenShift platform at an edtech company in Noida. The cluster had 3 control plane nodes, 2 infra nodes for routers and monitoring, and 8 workers that served live classes and online tests. For nine days the web console had shown a small yellow note: *1 cluster operator degraded*. Everyone on the team had seen it. Everyone assumed it was noise, because every app was still working.

On a Thursday at 10:05 AM, during a mock exam for about 30,000 students, infra-0 hit a kernel panic and rebooted. Every route in the cluster started returning errors. For 14 minutes no student could submit an answer, and the support team received more than 2,000 messages. The degraded operator had been `ingress`, and its message had said it plainly for nine days: only one of the two router pods was running. The second router could not start because infra-1 had been cordoned for a disk check and never uncordoned. When infra-0 went down, there was no router left anywhere.

![Map of this topic. A black header node, Cluster operators, points to six parts in a dashed box. What they are, the operators that run the platform. Triage a degraded one, using the message, pods and events. Reading oc get co, the four conditions. Exam morning, Aadhya's ignored warning. Configuring them, config resources and managementState. Interview questions, what they really ask.](../images/openshift-cluster-operators-3/1796030363029-329954090.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster Operators Are

> 💡 **In one line**
> 
> Cluster operators are the built in operators that install, configure and heal each part of the OpenShift platform, such as ingress, DNS, the API server, etcd and monitoring, and each one reports its health through a ClusterOperator resource that you read with oc get co.

In OpenShift 4 almost nothing in the platform is managed by hand. The **Cluster Version Operator** (CVO) installs a set of operators from the release image. Each operator owns one area. The ingress operator runs the routers, the DNS operator runs CoreDNS, the machine config operator manages node configuration, and so on. An operator keeps comparing what you asked for with what is running, and corrects any drift.

Every one of them publishes a cluster scoped `ClusterOperator` object with the same small set of conditions. That shared format is what lets you check the health of the whole platform with a single command.

![How a cluster operator works, in two rows. Top row from left to right: the CVO, shown in black, installs every operator. The operator pod, for example ingress-operator. The config resource, highlighted in yellow, for example IngressController default. An arrow goes down to the second row: the operand, the router pods. The ClusterOperator resource, highlighted in yellow, with Available and Degraded conditions. Finally, in black, the console and alerts, which is what you see.](../images/openshift-cluster-operators-3/1796030370655-378471397.png)

*The operator watches its config and its operand, then reports health on the ClusterOperator object.*

---

## 2. Reading oc get co

This output is from Aadhya's OpenShift 4.20 cluster on bare metal, trimmed to fit. A 4.20 cluster lists more than 30 operators; your list depends on the platform and the enabled capabilities.

```bash
oc get co
```

```plaintext
NAME                         VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication               4.20.6    True        False         False      12d
console                      4.20.6    True        False         False      12d
dns                          4.20.6    True        False         False      41d
etcd                         4.20.6    True        False         False      41d
image-registry               4.20.6    True        False         False      12d
ingress                      4.20.6    True        False         True       9d      The "default" ingress controller reports Degraded=True: DegradedConditions: One or more other status conditions indicate a degraded state: DeploymentReplicasAllAvailable=False (DeploymentReplicasNotAvailable: 1/2 of replicas are available)
kube-apiserver               4.20.6    True        False         False      41d
machine-config               4.20.6    True        False         False      12d
monitoring                   4.20.6    True        False         False      12d
network                      4.20.6    True        False         False      41d
operator-lifecycle-manager   4.20.6    True        False         False      41d
```

Healthy is always the same pattern: **True, False, False**. The `SINCE` column tells you how long the current state has lasted, which is how Aadhya later found the nine days.

| Condition | Healthy value | What it means when it is not |
|---|---|---|
| Available | True | The component is down or not serving; this is an outage signal |
| Progressing | False | The operator is rolling out a change, normal during updates and config changes |
| Degraded | False | The component works but not as desired, often reduced redundancy |
| Upgradeable | True or not set | False blocks minor version updates until you fix the reason |

> **Note**
> 
> Degraded with Available True is the most dangerous state to ignore. The platform still works, so nobody complains, but one more failure turns it into an outage. That is exactly what happened on exam morning.

---

## 3. The Operators You Will Meet Most

You do not need to know all of them on day one. These cover most of the tickets an OpenShift admin sees.

| Cluster operator | What it runs | Operator namespace | Where you configure it |
|---|---|---|---|
| ingress | HAProxy router pods for routes | openshift-ingress-operator | IngressController default |
| authentication | OAuth server and login | openshift-authentication-operator | OAuth cluster |
| dns | CoreDNS for service discovery | openshift-dns-operator | DNS default |
| image-registry | The internal image registry | openshift-image-registry | configs.imageregistry.operator.openshift.io cluster |
| monitoring | Prometheus, Alertmanager, Thanos | openshift-monitoring | ConfigMap cluster-monitoring-config |
| machine-config | Node OS and configuration | openshift-machine-config-operator | MachineConfig and MachineConfigPool |
| etcd and kube-apiserver | The control plane itself | openshift-etcd-operator, openshift-kube-apiserver-operator | Mostly managed for you |

Notice the split. The operator usually lives in a namespace ending in `-operator`, while the thing it runs, the *operand*, lives elsewhere. The ingress operator runs in `openshift-ingress-operator`, but the router pods run in `openshift-ingress`. Troubleshooting nearly always means checking both.

---

## 4. Triage a Degraded Operator

The same five steps work for almost every operator. Here they are with the ingress case from exam morning.

![Triage flow in two rows. Top row from left to right: oc get co, find the odd one. Read the message, highlighted in yellow, with describe or yaml. The operator namespace, check its pods and logs. An arrow goes down to the second row: the operand, its pods, events and nodes. Fix the cause, highlighted in yellow, not the operator. Finally, in black, healthy again with True, False, False.](../images/openshift-cluster-operators-3/1796030371651-683511925.png)

*The operator is usually the messenger. The real cause sits in the operand or the nodes under it.*

#### Read the full conditions

```bash
oc get co ingress -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\n"}{end}'
oc describe co ingress | grep -A3 'Related Objects'
```

*jsonpath prints each condition on one line. Related Objects lists every namespace and resource the operator considers its own.*

```plaintext
Degraded	True
Progressing	False
Available	True
Upgradeable	True
  Related Objects:
    Group:
    Name:      openshift-ingress-operator
    Resource:  namespaces
```

#### Check the operator and the operand

```bash
oc get pods -n openshift-ingress-operator
oc get pods -n openshift-ingress -o wide
```

```plaintext
NAME                                READY   STATUS    RESTARTS   AGE
ingress-operator-6c9b8d7f54-q8wzt   2/2     Running   0          12d
NAME                              READY   STATUS    RESTARTS   AGE   IP            NODE      NOMINATED NODE   READINESS GATES
router-default-5f8d6b9c7d-7kq2m   1/1     Running   0          9d    10.20.4.11    infra-0   <none>           <none>
router-default-5f8d6b9c7d-tnv8x   0/1     Pending   0          9d    <none>        <none>    <none>           <none>
```

The operator itself is fine. One router pod has been Pending for nine days. The pod events say why:

```bash
oc describe pod router-default-5f8d6b9c7d-tnv8x -n openshift-ingress | tail -3
```

```plaintext
Events:
  Type     Reason            Age                  From               Message
  Warning  FailedScheduling  2m (x2601 over 9d)   default-scheduler  0/13 nodes are available: 1 node(s) didn't have free ports for the requested pod ports, 1 node(s) were unschedulable, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 8 node(s) didn't match Pod's node affinity/selector.
```

Read it piece by piece. The routers may only run on the 2 infra nodes. infra-0 already has a router holding ports 80 and 443 on the host, and infra-1 is cordoned. There is nowhere left to go. The fix is not in the operator at all; it is a forgotten cordon.

---

## 5. Configuring Cluster Operators

You never edit an operator's Deployment directly; the CVO would put it back. You change the operator's config resource and let it reconcile. After exam morning Aadhya added a third infra node and changed the ingress controller to run three routers there:

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: default
  namespace: openshift-ingress-operator
spec:
  replicas: 3
  nodePlacement:
    nodeSelector:
      matchLabels:
        node-role.kubernetes.io/infra: ""
    tolerations:
      - key: node-role.kubernetes.io/infra
        operator: Exists
        effect: NoSchedule
```

*Three routers on infra nodes. Losing any one node still leaves two routers serving traffic.*

```bash
oc apply -f ingresscontroller-default.yaml
oc get co ingress -w
```

*Apply, then watch the operator go Progressing True and settle back at True, False, False.*

#### managementState

Some operators accept a `managementState` field: **Managed** (the operator maintains the component), **Unmanaged** (it stops reconciling, used briefly for debugging) and **Removed** (the component is removed). On bare metal and other platforms without default storage, the image registry starts as Removed until you give it storage and set it to Managed:

```bash
oc patch configs.imageregistry.operator.openshift.io cluster --type merge -p '{"spec":{"managementState":"Managed"}}'
```

There is also a cluster wide escape hatch, `spec.overrides` on ClusterVersion, which tells the CVO to stop managing a specific resource. Red Hat treats a cluster with overrides as unsupported, and the CVO blocks minor updates while they are set. Use it only on a support engineer's advice and remove it straight after.

---

## 6. Alerts and Evidence

The cluster already ships alerts for cluster operators. The problem on exam morning was that nobody routed them anywhere.

| Alert | Fires when | Severity |
|---|---|---|
| ClusterOperatorDown | Available has been False for a while | critical |
| ClusterOperatorDegraded | Degraded has been True for a while | warning |
| ClusterOperatorFlapping | Status keeps changing back and forth | warning |

Route at least these three to the on call channel through Alertmanager. When you need to open a support case, collect the operator's state in one go:

```bash
oc adm inspect co/ingress --dest-dir=inspect-ingress
oc adm must-gather
```

*inspect gathers the ClusterOperator, its related namespaces, pod logs and events. must-gather collects the whole cluster and takes longer.*

---

## 7. Aadhya's Morning, Replayed Properly

Here is how the same nine days look when cluster operator status is treated as a real signal.

1. **Day 1, 9:00 AM:** ClusterOperatorDegraded for ingress reaches the on call channel instead of a console nobody watches.
2. **Read the message:** `oc get co ingress` shows 1/2 replicas available.
3. **Follow it down:** the Pending router pod's events show infra-1 is unschedulable.
4. **Fix the cause:** the disk check on infra-1 finished weeks ago, so Aadhya runs `oc adm uncordon infra-1` and the router starts within a minute.
5. **Remove the single point of failure:** add a third infra node and set the IngressController to 3 replicas.
6. **Verify:** `oc get co` shows True, False, False for every operator, and a weekly check lists anything that is not.

> 💡 **What changed**
> 
> The cluster told the truth for nine days. The fix was not a new tool. It was reading a Degraded condition as reduced redundancy, following it from the operator to the operand to the node, and routing the alert to a human.

---

## 8. Common Myths

**✅ Pros**

- Reality: Degraded often means lost redundancy, one failure away from an outage.
- Reality: the operator is usually healthy; the cause is in the operand or nodes.
- Reality: change the config resource and let the operator reconcile.
- Reality: Progressing True is normal during updates and config changes.

**❌ Cons**

- Myth: Degraded is cosmetic as long as apps still work.
- Myth: restarting the operator pod fixes a degraded operator.
- Myth: you can edit operator managed Deployments directly.
- Myth: Progressing True always means something is broken.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Ignoring a Degraded operator | Lost redundancy stays hidden until the next failure | Treat Degraded as a ticket with an owner |
| Only reading the operator logs | The real cause in the operand is missed | Check the operand pods, events and nodes too |
| Editing an operator managed resource by hand | The operator reverts it within minutes | Change the operator's config resource |
| Leaving managementState Unmanaged | Fixes and updates stop for that component | Set it back to Managed after debugging |
| Using ClusterVersion overrides casually | Unsupported cluster and blocked updates | Only with Red Hat support, then remove them |

---

## 10. Interview Questions on This Topic

Cluster operator questions test whether you understand how OpenShift 4 manages itself.

| Question | What a strong answer includes |
|---|---|
| What is a cluster operator? | Platform operator installed by the CVO, owns one component, reports via ClusterOperator |
| What do Available, Progressing and Degraded mean? | Serving, rolling out a change, working but not as desired; healthy is True, False, False |
| An operator is Degraded. How do you troubleshoot? | Read the message, related objects, operator pods, then operand pods, events and nodes |
| How do you change router replicas? | Edit IngressController default in openshift-ingress-operator, not the Deployment |
| What does Upgradeable=False do? | Blocks minor version updates until the reported reason is fixed |

#### A weak answer and a strong one

> If an operator is degraded I restart its pod and check if it comes back.

> I start with oc get co and read the message and the SINCE column. Then I check the operator namespace and, more importantly, the operand. Once the ingress operator showed 1/2 replicas available; the second router was Pending because an infra node was still cordoned. I uncordoned it, raised the IngressController to three replicas on three infra nodes and routed ClusterOperatorDegraded to on call.

The strong answer follows the signal down to the real cause and ends with a fix that prevents the next outage.

---

## 11. Try This Today

You can explore cluster operators for free in about 30 minutes.

- **Get a cluster:** start OpenShift Local with `crc start` and log in as kubeadmin.
- **List them:** run `oc get co` and count how many operators your cluster has.
- **Pick three:** for ingress, dns and console, find the operator namespace and the operand namespace with `oc describe co NAME`.
- **Watch a reconcile:** delete one pod in `openshift-console` and watch `oc get co console -w` until it settles.
- **Read the config:** run `oc get ingresscontroller default -n openshift-ingress-operator -o yaml` and find the replicas and endpoint publishing strategy.

---

## 12. Key Takeaways

- Cluster operators install, configure and heal each part of the OpenShift platform.
- Healthy is Available True, Progressing False, Degraded False; read the SINCE column too.
- Degraded with Available True usually means lost redundancy, so treat it as urgent.
- Follow the signal from the operator to its operand and the nodes under it.
- Configure operators through their config resources, never by editing what they manage.
- Next up is **Certificates**, which explains the certificates OpenShift creates and rotates for the API, routes and nodes, and how to replace the default ones with your own.
