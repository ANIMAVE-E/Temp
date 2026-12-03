# Operators

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-operators

Harsh was an SRE at a general insurance company in Chennai. Every March the company ran its biggest campaign of the year: policy renewals before the financial year ends. Traffic on the customer portal, which ran on OpenShift, would jump from about 20,000 users a day to over 3 lakh. The night before, Harsh checked the two router pods that carried all incoming traffic and decided two was not enough.

Harsh ran `oc scale deployment router-default -n openshift-ingress --replicas=4`. Four pods started. Thirty seconds later two of them were terminating. Harsh tried again, then tried `oc edit`, and each time the count went back to 2. Assuming it was a glitch, Harsh went to sleep. At 10:15 the next morning the two routers hit their CPU limits and the portal returned 502 errors for 40 minutes, right at peak.

Nothing was broken. Something in the cluster was doing its job perfectly: putting the router back to the state it had been told to keep. That something was an **operator**, and once you understand operators, OpenShift stops feeling like it is fighting you.

![Map of this topic. A black header node reads Operators and points to six parts. The reconcile loop: desired versus actual. Two kinds in OpenShift: CVO and OLM. Reading their health with oc get clusteroperators. Change it the right way: edit the CR, not pods. Add-on operators: Harsh's reverting router. Interview questions: what they really ask.](../images/openshift-operators/1796033031574-494320011.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Operator Is

> 💡 **In one line**
> 
> An operator is a program running inside the cluster that watches a custom resource describing what you want, and keeps changing the real cluster until it matches, packing the knowledge of a human operator into code.

Kubernetes already has controllers: a Deployment controller keeps the right number of pods running. An operator applies the same idea to a whole application or platform component. It brings its own **custom resource definition** (CRD), such as `IngressController`, and a controller that knows how to install, configure, upgrade and repair that component.

The pattern was introduced by CoreOS in 2016, and OpenShift 4 is built on it. Almost every part of the platform, from the API server and etcd to DNS, the router and monitoring, is installed and looked after by an operator. That is why OpenShift can upgrade itself and heal itself without a person running scripts.

- **Custom resource (CR):** the object you edit. It says what you want, for example `replicas: 4`.
- **Operator:** the controller pod that reads the CR and does the work.
- **Operand:** what the operator manages, such as the router Deployment and its pods.

---

## 2. The Reconcile Loop

Every operator runs the same loop again and again. It does not follow a script of steps. It compares and corrects.

![The reconcile loop. At the top, a black node for the custom resource with spec.replicas set to 4. It feeds a chain of steps from top to bottom: watch, where the operator sees a change. Compare, want 4 and have 2, highlighted in yellow. Act, update the Deployment, highlighted in yellow. Then report status, where the operator writes conditions on the CR. A dashed arrow labelled next event or resync goes back to watch.](../images/openshift-operators/1796033032519-825776617.png)

*An operator never runs once. It keeps comparing the desired state with reality and fixes any gap.*

1. **Watch:** the operator watches its CRs and the objects it owns through the API server.
2. **Compare:** on any change, it works out the desired state from the CR and reads the actual state.
3. **Act:** it creates, updates or deletes objects to close the gap.
4. **Report:** it writes conditions such as Available or Degraded into the status of its resources.

Now Harsh's night makes sense. The router Deployment was an operand owned by the **ingress operator**. When Harsh changed the Deployment directly, the operator saw a difference from its CR, which still said 2, and corrected it. The operator was right. Harsh was editing the wrong object.

---

## 3. Two Kinds of Operators in OpenShift

Operators in OpenShift arrive in two different ways, and they are managed differently.

![Two ways operators arrive, shown as two rows. First row: the CVO, the Cluster Version Operator, reads the release payload, then cluster operators such as ingress, DNS and network, highlighted in yellow, then their operands such as router pods and CoreDNS. Second row: a Subscription with a channel and catalog, then OLM, which creates an InstallPlan and a CSV, highlighted in yellow, then the add-on operator, such as GitOps.](../images/openshift-operators/1796033033479-765371612.png)

*Platform operators come with the OpenShift release. Add-on operators are installed by OLM from a catalog.*

|  | Cluster operators | Add-on (OLM) operators |
|---|---|---|
| Who installs them | Cluster Version Operator, from the release payload | Operator Lifecycle Manager, from a catalog |
| Examples | ingress, dns, network, etcd, monitoring | OpenShift GitOps, Pipelines, logging, databases |
| How they are upgraded | Together, when you upgrade OpenShift | Separately, by their own Subscription channel |
| How you see them | oc get clusteroperators | oc get csv -n NAMESPACE |
| Can you remove them | No, they are part of the platform | Yes, delete the Subscription and CSV |

Both kinds follow the same reconcile pattern. The difference is who delivers and upgrades them. You will study the Cluster Version Operator and OLM in detail later in this course.

---

## 4. Reading Operator Health

The first command any OpenShift admin runs in an incident or before an upgrade is this one. The output below is trimmed from an OpenShift 4.18 cluster; your versions and ages will differ.

```bash
oc get clusteroperators
```

```plaintext
NAME                    VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication          4.18.21   True        False         False      12d
console                 4.18.21   True        False         False      12d
dns                     4.18.21   True        False         False      40d
etcd                    4.18.21   True        False         False      40d
ingress                 4.18.21   True        False         False      12d
kube-apiserver          4.18.21   True        False         False      40d
machine-config          4.18.21   True        False         False      12d
monitoring              4.18.21   True        False         False      3d
network                 4.18.21   True        False         False      40d
```

- **AVAILABLE True:** the component works.
- **PROGRESSING True:** the operator is rolling out a change, which is normal during upgrades.
- **DEGRADED True:** the operator cannot reach the desired state. Start investigating here.

```bash
oc describe clusteroperator ingress | sed -n '/Conditions:/,/Extension:/p'
```

*The conditions section explains what the operator is unhappy about, in plain words.*

Every operator also runs as ordinary pods in its own namespace. If a cluster operator is degraded, read the operator's logs next.

```bash
oc get pods -n openshift-ingress-operator
oc logs -n openshift-ingress-operator deployment/ingress-operator -c ingress-operator --since=10m
```

```plaintext
NAME                                READY   STATUS    RESTARTS   AGE
ingress-operator-6c9d8b7f5-q4xkp    2/2     Running   0          12d
```

---

## 5. Changing Things the Right Way

The rule is simple: **change the custom resource, never the operand**. For the router, the CR is the `IngressController` named `default` in the `openshift-ingress-operator` namespace.

```bash
oc get ingresscontroller default -n openshift-ingress-operator -o jsonpath='{.spec.replicas}{"\n"}'
oc patch ingresscontroller default -n openshift-ingress-operator --type=merge -p '{"spec":{"replicas":4}}'
```

```plaintext
2
ingresscontroller.operator.openshift.io/default patched
```

Within seconds the ingress operator updates `router-default`, and this time the 4 pods stay. The same change as a file you can keep in Git looks like this:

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
        node-role.kubernetes.io/infra: ""
    tolerations:
      - key: node-role.kubernetes.io/infra
        operator: Exists
        effect: NoSchedule
```

*The default IngressController with 4 routers placed on infra nodes. The ingress operator turns this into the router-default Deployment.*

> **Note**
> 
> Look for the owner before editing anything in an openshift-* namespace. `oc get deployment router-default -n openshift-ingress -o jsonpath='{.metadata.ownerReferences[0].kind}'` prints `IngressController`, which tells you where the real setting lives.

---

## 6. Add-on Operators With OLM

Add-on operators come from catalogs such as `redhat-operators` in the `openshift-marketplace` namespace. You can install them from OperatorHub in the web console, but teams that use GitOps write the objects as YAML. This installs Red Hat OpenShift GitOps.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-gitops-operator
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: openshift-gitops-operator
  namespace: openshift-gitops-operator
spec:
  upgradeStrategy: Default
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-gitops-operator
  namespace: openshift-gitops-operator
spec:
  channel: latest
  installPlanApproval: Manual
  name: openshift-gitops-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*installPlanApproval Manual means OLM waits for an admin before installing or upgrading the operator.*

- **OperatorGroup:** decides which namespaces the operator watches. An empty target list means all namespaces.
- **Subscription:** names the package, the channel to follow and the catalog it comes from.
- **InstallPlan:** the list of objects OLM will create. With Manual approval it waits for you.
- **ClusterServiceVersion (CSV):** the installed operator version, its permissions and its Deployment.

```bash
oc get installplan -n openshift-gitops-operator
oc patch installplan install-7xk2p -n openshift-gitops-operator --type=merge -p '{"spec":{"approved":true}}'
oc get csv -n openshift-gitops-operator
```

```plaintext
NAME            CSV                                 APPROVAL   APPROVED
install-7xk2p   openshift-gitops-operator.v1.18.1   Manual     false
installplan.operators.coreos.com/install-7xk2p patched
NAME                                DISPLAY                    VERSION   REPLACES                            PHASE
openshift-gitops-operator.v1.18.1   Red Hat OpenShift GitOps   1.18.1    openshift-gitops-operator.v1.18.0   Succeeded
```

A CSV in phase `Succeeded` means the operator is running. Your version numbers will differ, because the catalog moves on.

---

## 7. Harsh's Campaign Day, Replayed Properly

This is how the night before the renewal campaign goes once Harsh thinks in operators.

1. **Find the owner:** check the ownerReferences on `router-default` and see it belongs to the IngressController.
2. **Change the CR:** patch `ingresscontroller/default` to 4 replicas, placed on the infra nodes.
3. **Watch it reconcile:** `oc get pods -n openshift-ingress -w` shows 4 router pods Running and staying.
4. **Check operator health:** `oc get co ingress` shows Available True and Degraded False.
5. **Make it permanent:** commit the IngressController YAML to the cluster config repo so the next rebuild keeps it.

On campaign day the 4 routers stayed under 55% CPU at peak and the portal returned no 502 errors. The whole change took 5 minutes, and none of it fought the platform.

> 💡 **What changed**
> 
> Harsh stopped treating operator managed objects as things to edit and started treating them as outputs. In OpenShift you tell the operator what you want through its custom resource, and the operator does the editing for you, again and again.

---

## 8. Common Myths

**✅ Pros**

- Reality: operators are ordinary pods running controllers; you can read their logs like any app.
- Reality: OpenShift itself is run by dozens of cluster operators, so you use operators from day one.
- Reality: an operator undoing your edit is a sign it works, and a hint to edit its CR instead.
- Reality: cluster operators upgrade with OpenShift; only add-on operators have their own channels.

**❌ Cons**

- Myth: operators are a black box you cannot debug.
- Myth: operators are only for databases you install from OperatorHub.
- Myth: if an operator reverts a change, the operator is broken.
- Myth: every operator must be upgraded by hand, one by one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing operator owned Deployments | The operator reverts the change within seconds | Find the owner CR and change that |
| Ignoring a Degraded cluster operator | Upgrades stall and the next incident is worse | Check oc get co daily and before upgrades |
| Using Automatic approval in production | An operator upgrades itself in business hours | Use Manual approval and plan the window |
| Deleting a Subscription and stopping there | The CSV and operator keep running | Delete the CSV too, then clean up CRDs carefully |
| Scaling an operator to zero to stop it | The CVO scales it back, and while it is down nothing heals | Change settings through the operator's own CR |

---

## 10. Interview Questions on This Topic

Operators come up in nearly every OpenShift interview, because the whole platform depends on them.

| Question | What a strong answer includes |
|---|---|
| What is an operator? | CRD plus controller, reconcile loop, operational knowledge in code |
| Cluster operators vs OLM operators? | CVO and release payload vs Subscription, catalog and CSV |
| Your change to a router Deployment keeps reverting. Why? | Operator owns it; change the IngressController CR |
| How do you check platform health? | oc get clusteroperators and the Available, Progressing, Degraded conditions |
| What is a CSV? | The installed operator version, its permissions and its Deployment |

#### A weak answer and a strong one

> An operator is used to install applications on OpenShift from OperatorHub.

> An operator is a controller plus custom resources. It runs a reconcile loop: watch the CR, compare desired with actual, act and report status. OpenShift itself is run by cluster operators that the Cluster Version Operator manages, and add-on operators come through OLM with a Subscription and a CSV. I once saw router replicas keep reverting; the fix was patching the IngressController, not the Deployment.

The strong answer explains the loop, separates the two kinds and ends with a story that proves the candidate has hit this in real life.

---

## 11. Try This Today

Use OpenShift Local (CRC) on a laptop with 16 GB of RAM or more, which is free with a Red Hat developer account.

- **Read health:** run `oc get clusteroperators` and pick one operator to `oc describe`.
- **See reconciliation:** scale `router-default` in `openshift-ingress` to 3 and watch the operator put it back to the value in its IngressController.
- **Do it properly:** patch `ingresscontroller/default` instead and confirm the change stays.
- **Install an add-on:** apply the GitOps Namespace, OperatorGroup and Subscription above, approve the InstallPlan and wait for the CSV to show Succeeded.

---

## 12. Key Takeaways

- An operator is a controller plus custom resources that keeps the cluster matching what you declared.
- Every operator runs a watch, compare, act and report loop, forever.
- Cluster operators come from the release and the CVO; add-on operators come from catalogs through OLM.
- Change the custom resource, never the Deployment or pods an operator owns.
- oc get clusteroperators is the first health check before any upgrade or incident.
- Next up is **OpenShift API**, which explains the API groups and resources that every operator, oc command and console page talks to.
