# Cluster Operators

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-operators

Kartik was a site reliability engineer at a travel booking company in Gurugram. The booking site ran on an OpenShift 4.18 cluster with 3 control plane nodes and 9 workers, and every request came in through the two default router pods. On the Friday evening before a long Holi weekend, a flash sale pushed traffic to five times normal. The two routers sat at 95% CPU, and about 7% of booking requests were timing out.

The fix looked obvious. Kartik ran `oc scale deployment router-default --replicas=4 -n openshift-ingress`, saw four pods start, and relaxed. Twenty seconds later there were two again. Kartik tried again, then edited the deployment by hand, then raised its CPU limit. Every change vanished within a minute. Fifty minutes and a few thousand failed bookings later, a senior engineer on a call said one sentence: "You are fighting the ingress operator. Change what it reads, not what it writes."

![Map of this topic. A black header node called Cluster Operators points to a dashed box with six parts in two rows of three. What they are, operators that run OpenShift, in yellow. The four conditions, what each one means, in yellow. The full list, oc get co. Debugging one, describe, logs and inspect. Where config lives, edit the input, not pods. And interview questions, what they really ask, in grey.](../images/openshift-cluster-operators/1796032996298-583674712.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster Operators Are

> 💡 **In one line**
> 
> Cluster Operators are the built in operators that install, configure, heal and upgrade each part of the OpenShift platform, such as ingress, DNS, authentication and the API server, and each one reports its health through a ClusterOperator object.

In plain Kubernetes, you install an ingress controller, a DNS add on and a monitoring stack yourself, and you keep them running yourself. In OpenShift 4, every one of those platform parts comes with its own **operator**: a controller that knows how that part should look and keeps fixing it until it does.

Each operator publishes a cluster scoped object of kind `ClusterOperator` in the `config.openshift.io/v1` API. That object does not configure anything. It is a status report: is my component available, am I changing something, am I broken, is it safe to upgrade. The Cluster Version Operator installs all of them from the release image and waits on their reports during upgrades.

A typical cluster has around 30 to 35 of them, depending on the platform and which optional capabilities were enabled at install time.

---

## 2. The Full List

The short name for ClusterOperator is `co`. This is the first command many OpenShift admins run when they log in. The output is from Kartik's cluster, trimmed to ten rows; your list and ages will differ.

```bash
oc get co
```

```plaintext
NAME                                       VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication                             4.18.14   True        False         False      3d4h
console                                    4.18.14   True        False         False      41d
dns                                        4.18.14   True        False         False      41d
etcd                                       4.18.14   True        False         False      41d
image-registry                             4.18.14   True        False         False      41d
ingress                                    4.18.14   True        False         True       47m     The "default" ingress controller reports Degraded=True: ...
kube-apiserver                             4.18.14   True        False         False      41d
machine-config                             4.18.14   True        False         False      12d
monitoring                                 4.18.14   True        False         False      41d
network                                    4.18.14   True        False         False      41d
```

A healthy row reads **True, False, False**. During Kartik's incident the ingress row showed Degraded True, because the router deployment kept flipping between the wanted and unwanted replica counts. When the list is long, filter it so only the unhealthy ones remain.

```bash
oc get co | awk 'NR==1 || $3!="True" || $4!="False" || $5!="False"'
```

*Prints the header plus any operator that is not Available True, Progressing False and Degraded False.*

| Cluster operator | What it runs | Namespace of the operator |
|---|---|---|
| ingress | Router pods that serve every Route | openshift-ingress-operator |
| authentication | OAuth server and login flow | openshift-authentication-operator |
| dns | CoreDNS pods for service discovery | openshift-dns-operator |
| kube-apiserver | The Kubernetes API server pods | openshift-kube-apiserver-operator |
| image-registry | The internal image registry | openshift-image-registry |
| machine-config | OS config and updates on every node | openshift-machine-config-operator |

---

## 3. How One Cluster Operator Works

Every cluster operator runs the same loop. It reads an input, compares it with what is running, fixes the difference and reports the result.

![How the ingress cluster operator works, from top to bottom. The Cluster Version Operator, in grey, installs every operator, including the ingress-operator. A config resource, the IngressController named default, in yellow, is the input the ingress-operator reads. The ingress-operator compares wanted and actual state and manages its operands, the router-default pods and service. A dashed arrow labelled actual state goes from the operands back to the operator. At the bottom, in black, the operator writes the ClusterOperator ingress status with Available, Progressing and Degraded.](../images/openshift-cluster-operators/1796032997345-552928941.png)

*The config resource is the input, the operands are the output, and the ClusterOperator is only the status report.*

- **Input:** a config resource you are allowed to edit, such as `IngressController/default`, `oauth/cluster` or `dns.operator/default`.
- **Operator:** a deployment in its own namespace, for example `ingress-operator` in `openshift-ingress-operator`.
- **Operands:** what the operator creates and owns, such as the `router-default` deployment in `openshift-ingress`. Hand edits here are overwritten.
- **Status:** the ClusterOperator object, which you read but never edit.

This is exactly what Kartik ran into. The deployment was an operand. The IngressController still said two replicas, so the operator put two back, every time.

---

## 4. The Four Conditions

Each ClusterOperator carries conditions. Learn what each combination means and you can judge cluster health in ten seconds.

| Condition | True means | Worry when |
|---|---|---|
| Available | The component works and serves requests | It is False: users are affected right now |
| Progressing | The operator is rolling out a change | It stays True for hours outside an upgrade |
| Degraded | The component is not in the wanted state | It is True for more than a few minutes |
| Upgradeable | Safe to move to the next minor version | It is False before a planned upgrade |

Available True with Degraded True is common and means the service still works but something needs attention. Available False is an outage. **Upgradeable** is not shown in the default columns, but the Cluster Version Operator reads it and will refuse a minor version upgrade while any operator reports it as False.

```bash
oc get co -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.conditions[?(@.type=="Upgradeable")].status}{"\n"}{end}' | grep False
```

*Lists operators that are blocking a minor upgrade. On a cluster with one blocker the output looks like this.*

```plaintext
image-registry	False
```

---

## 5. Where Each Operator's Config Lives

The rule from Kartik's incident applies to every cluster operator: find the input resource and change that. The ClusterOperator itself tells you where to look in its `relatedObjects` list.

On a 4.18 cluster the list for ingress starts like this.

```bash
oc get co ingress -o jsonpath='{range .status.relatedObjects[*]}{.resource}{" "}{.namespace}{"/"}{.name}{"\n"}{end}'
```

```plaintext
namespaces /openshift-ingress-operator
ingresscontrollers openshift-ingress-operator/
namespaces /openshift-ingress
namespaces /openshift-ingress-canary
```

| To change | Edit this resource | Not this |
|---|---|---|
| Router replicas or placement | ingresscontroller/default in openshift-ingress-operator | deployment/router-default |
| Login providers | oauth/cluster | pods in openshift-authentication |
| Registry storage and replicas | configs.imageregistry.operator.openshift.io/cluster | deployment/image-registry |
| Monitoring retention and storage | configmap cluster-monitoring-config in openshift-monitoring | the prometheus-k8s statefulset |
| Cluster DNS forwarding | dns.operator/default | the dns-default daemonset |

Here is the change Kartik should have made, as a YAML file you can keep in Git.

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: default
  namespace: openshift-ingress-operator
spec:
  replicas: 4
  nodePlacement:
    nodeSelector:
      matchLabels:
        node-role.kubernetes.io/worker: ""
```

*Only the fields you want to set. Apply it with oc apply, or use oc patch for a quick change.*

> **Note**
> 
> Some operators, like the image registry operator, have a `managementState` field with values Managed, Unmanaged and Removed. Unmanaged tells the operator to stop reconciling. Use it only when Red Hat support asks, because nothing heals that component while it is set.

---

## 6. Debugging a Degraded Operator

When a row turns Degraded, work from the status report down to the cause. These steps work for any cluster operator.

1. **Find it:** `oc get co` or the awk filter above.
2. **Read the message:** `oc describe co ingress` and look at the Degraded condition's reason and message.
3. **Read the operator log:** the operator usually says exactly which input or operand it is unhappy with.
4. **Fix the input:** a config resource, a missing secret, a node selector that matches no nodes.
5. **Watch it settle:** Progressing goes True while it rolls out, then all three columns return to True, False, False.
6. **Collect data if stuck:** `oc adm inspect` gathers the operator, its namespaces and related objects into one folder for a support case.

```bash
oc describe co ingress | sed -n '/Conditions:/,/Extension:/p'
oc logs deployment/ingress-operator -c ingress-operator -n openshift-ingress-operator --since=15m
oc adm inspect clusteroperator/ingress --dest-dir=./inspect-ingress
```

```plaintext
Conditions:
  Last Transition Time:  2026-03-13T13:02:41Z
  Message:               The "default" ingress controller reports Degraded=True: DegradedConditions: One or more other status conditions indicate a degraded state: DeploymentReplicasAllAvailable=False (DeploymentReplicasNotAvailable: 2/4 of replicas are available)
  Reason:                IngressDegraded
  Status:                True
  Type:                  Degraded
```

That message is from a later moment on Kartik's cluster, right after the replica change, while two new router pods were still starting. It cleared on its own within two minutes. Degraded for a short time during a planned change is normal; Degraded for an hour is a ticket.

---

## 7. Kartik's Sale Night, Fixed Properly

Once Kartik stopped touching the deployment, the real fix took under five minutes.

```bash
oc patch ingresscontroller/default -n openshift-ingress-operator \
  --type=merge -p '{"spec":{"replicas":4}}'
oc get deployment router-default -n openshift-ingress
```

*Change the input. The operator updates the deployment for you.*

```plaintext
ingresscontroller.operator.openshift.io/default patched
NAME             READY   UP-TO-DATE   AVAILABLE   AGE
router-default   4/4     4            4           41d
```

Router CPU dropped to about 45% per pod, booking timeouts fell from 7% to almost zero, and the four routers stayed four through the whole weekend. On Tuesday Kartik put the same IngressController YAML in the team's GitOps repo with `replicas: 3` as the new normal.

![Two paths in two rows. First row, the wrong path, from left to right: oc scale deployment router-default to 4. The operator sees drift because the CR still says 2. In grey, the deployment is reverted to 2 seconds later. A dashed arrow labelled edit the input instead leads to the second row, the right path: oc patch the CR with spec.replicas 4, in yellow. The operator reconciles and updates the deployment. In black, 4 routers stay and the ClusterOperator settles.](../images/openshift-cluster-operators/1796032999298-922646398.png)

*Editing an operand starts a fight with the operator. Editing the input makes the operator do the work.*

> 💡 **What changed**
> 
> Kartik did not need more power or a new tool. The ingress operator had been doing its job perfectly the whole time. The only change was editing the resource the operator reads instead of the resource it writes.

---

## 8. Common Myths

**✅ Pros**

- Reality: ClusterOperator objects are status reports; the settings live in separate config resources.
- Reality: operand changes made by hand are overwritten, often within seconds.
- Reality: a short Degraded during a rollout is normal; a long one needs investigation.
- Reality: Upgradeable False on one operator can block a whole minor version upgrade.

**❌ Cons**

- Myth: you configure a component by editing its ClusterOperator object.
- Myth: oc edit on a platform deployment is a safe quick fix.
- Myth: any Degraded True means the cluster is down.
- Myth: cluster operators matter only to Red Hat support, not to daily admin work.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling or editing a platform deployment | The operator reverts it, sometimes mid incident | Find the config resource in relatedObjects and edit that |
| Setting managementState to Unmanaged as a shortcut | The component stops healing and may block upgrades | Change the supported config fields instead |
| Reading only the AVAILABLE column | Degraded and Upgradeable problems go unnoticed until upgrade night | Check all conditions and filter for anything unhealthy |
| Deleting operator pods to fix Degraded | The pod restarts with the same input and the same error | Read the condition message and operator log first |
| Starting an upgrade with operators Degraded | The upgrade stalls on the broken operator | Make every row True, False, False before you begin |

---

## 10. Interview Questions on This Topic

Questions about cluster operators separate people who have run OpenShift 4 from people who have only read about it.

| Question | What a strong answer includes |
|---|---|
| What is a cluster operator? | Built in operator per platform component, installed by the CVO, status in a ClusterOperator object |
| What do the conditions mean? | Available, Progressing, Degraded, Upgradeable, and which combinations are an outage |
| Your change to a platform deployment keeps reverting. Why? | It is an operand; edit the config resource the operator reads |
| How do you debug a Degraded operator? | describe co, operator logs, relatedObjects, oc adm inspect, fix the input |
| Why might an upgrade refuse to start? | An operator reports Upgradeable False, or operators are Degraded |

#### A weak answer and a strong one

> Cluster operators are operators in OpenShift. If one is degraded I restart its pods.

> Each platform component in OpenShift 4, like ingress or authentication, is run by its own operator, and the Cluster Version Operator installs them all. Each reports Available, Progressing, Degraded and Upgradeable in a ClusterOperator object. Settings live in a separate config resource, so on a sale night I scaled routers by patching IngressController default instead of the router deployment, which the operator kept reverting.

The strong answer explains who installs the operators, separates status from configuration and shows the candidate has learned the input versus operand rule the hard way.

---

## 11. Try This Today

You can explore cluster operators for free in about 30 minutes on OpenShift Local, which needs a free Red Hat developer account, or on any test cluster where you can read cluster scoped objects.

- **List them:** run `oc get co` and count how many there are on your cluster.
- **Pick one:** run `oc describe co dns` and read each condition's reason and message.
- **Follow the trail:** print its `relatedObjects` with the jsonpath command from section 5 and open each namespace.
- **See a revert:** on a lab cluster only, scale `deployment/router-default` in `openshift-ingress` by one, watch the count go back to what the IngressController says, then explain why in one sentence.

---

## 12. Key Takeaways

- Every part of the OpenShift platform is run by its own cluster operator, installed by the Cluster Version Operator.
- A ClusterOperator object is a status report with Available, Progressing, Degraded and Upgradeable conditions.
- Healthy reads True, False, False; Available False is an outage, and Upgradeable False blocks minor upgrades.
- Change the config resource an operator reads, never the operands it writes, or your edit will be reverted.
- Debug with oc describe co, the operator log, relatedObjects and oc adm inspect.
- Next up is **Cluster Version Operator**, which explains the operator that installs all the others and drives every cluster upgrade.
