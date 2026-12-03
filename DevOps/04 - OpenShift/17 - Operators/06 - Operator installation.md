# Operator installation

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-operator-installation

Pihu was a DevOps engineer at an edtech company in Hyderabad that ran live classes for about 80,000 students every evening. The live class chat and attendance events were moving to Kafka, and the platform lead asked Pihu to install the Streams for Apache Kafka operator on the dev, staging and production OpenShift clusters before the next sprint review.

On dev, Pihu clicked through the console and it worked in four minutes. On staging, Pihu wanted to be more disciplined and applied a Subscription YAML copied from a blog. Nothing happened. No error, no pod, just a Subscription sitting there for 45 minutes. A teammate then created an OperatorGroup in the same namespace without checking, Pihu created another one, and now the status said `TooManyOperatorGroups`. Meanwhile dev had quietly installed a different version from a different channel. Three clusters, three different states, and the sprint review was in two days.

![Map of this topic. A black header node, Operator installation, points to six parts: what install means, objects and not a download. Console install, the five choices. Objects behind it, from OperatorGroup to CSV. Installing with YAML, repeatable on every cluster. Verify and debug, CSV phase and reasons. Interview questions, what they really ask.](../images/openshift-operator-installation/1796023937800-937726996.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Installing an Operator Really Means

> 💡 **In one line**
> 
> Installing an operator on OpenShift means creating a Subscription, and usually an OperatorGroup, so that the Operator Lifecycle Manager resolves the right version from a catalog, creates its CRDs, permissions and deployment, and reports success through a ClusterServiceVersion.

You do not download anything yourself, and you do not run `oc apply` on a pile of operator manifests from GitHub. You declare what you want: *this package, from this catalog, on this channel, watching these namespaces*. OLM does the rest and keeps doing it, because the same Subscription later drives upgrades.

That is why the console and the YAML route end up in the same place. Clicking Install in OperatorHub simply creates these objects for you. Once you know the objects, you can install the same operator the same way on any number of clusters.

---

## 2. Installing from the Console: The Five Choices

Open the operator's tile in OperatorHub and click **Install**. The install page asks five things. Getting them right matters more than the click itself.

| Choice | Options | How to decide |
|---|---|---|
| Update channel | For example stable, latest or a versioned channel | Use the channel your team has tested; versioned channels move more slowly |
| Version | Defaults to the newest in the channel | Pin an older version only when you have a reason |
| Installation mode | All namespaces on the cluster, or a specific namespace | Shown only if the operator supports it; shared tools go cluster wide |
| Installed Namespace | openshift-operators, the operator recommended namespace, or your own | Cluster wide operators go in openshift-operators unless the docs say otherwise |
| Update approval | Automatic or Manual | Manual for production operators that run stateful workloads |

1. Search the tile, for example *Streams for Apache Kafka*, and read the provider and capability level.
2. Click **Install** and pick the channel and version.
3. Choose **A specific namespace** and select or create `kafka`.
4. Choose **Manual** or **Automatic** approval.
5. Click **Install** again and wait until Installed Operators shows *Succeeded*.

> **Note**
> 
> The console creates the OperatorGroup for you when you pick a specific namespace. The YAML route does not. That single difference explains most failed installs from YAML.

---

## 3. The Objects Behind Every Install

![Install chain from top to bottom: a Namespace where the operator runs. An OperatorGroup, highlighted in yellow, that sets which namespaces it watches. A Subscription, highlighted in yellow, naming the package, channel and catalog. An InstallPlan with the list of objects to create. A ClusterServiceVersion whose phase goes to Succeeded. At the bottom, in black, the operator pod is running and its CRDs are ready to use.](../images/openshift-operator-installation/1796023942321-235473540.png)

*The console and YAML routes both build exactly this chain.*

- **OperatorGroup:** says which namespaces the operator should watch. Exactly one per namespace. The `openshift-operators` namespace already has one called `global-operators` that targets all namespaces.
- **Subscription:** names the package, channel, catalog source and approval strategy. It is the request.
- **InstallPlan:** OLM's resolved list of CRDs, service accounts, roles and the CSV to create. With Manual approval it waits for a human.
- **ClusterServiceVersion (CSV):** describes one version of the operator. Its phase moves through Pending, InstallReady and Installing to Succeeded.

Every operator declares in its CSV which **install modes** it supports. The OperatorGroup you create must match one of them.

| Install mode | OperatorGroup looks like | Typical use |
|---|---|---|
| OwnNamespace | targetNamespaces lists only its own namespace | One team's operator in one project |
| SingleNamespace | targetNamespaces lists one other namespace | Operator in ops-tools watching app-prod |
| MultiNamespace | targetNamespaces lists several namespaces | Rare; many operators do not support it |
| AllNamespaces | no targetNamespaces, usually in openshift-operators | Shared platform operators like Pipelines and GitOps |

---

## 4. Installing with YAML

First check which channels and install modes the package supports. The output below is from an OpenShift 4.20 cluster; your channels and versions may differ.

```bash
oc get packagemanifest amq-streams -n openshift-marketplace \
  -o jsonpath='{.status.defaultChannel}{"\n"}{.status.channels[?(@.name=="stable")].currentCSVDesc.installModes}{"\n"}'
```

```plaintext
stable
[{"supported":true,"type":"OwnNamespace"},{"supported":true,"type":"SingleNamespace"},{"supported":false,"type":"MultiNamespace"},{"supported":true,"type":"AllNamespaces"}]
```

OwnNamespace is supported, so one file can hold the namespace, the OperatorGroup and the Subscription.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: kafka
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: kafka-og
  namespace: kafka
spec:
  targetNamespaces:
    - kafka
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: amq-streams
  namespace: kafka
spec:
  channel: stable
  name: amq-streams
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Automatic
```

*kafka-operator.yaml: the three objects for a namespace scoped install.*

```bash
oc apply -f kafka-operator.yaml
```

```plaintext
namespace/kafka created
operatorgroup.operators.coreos.com/kafka-og created
subscription.operators.coreos.com/amq-streams created
```

For a cluster wide operator you skip the Namespace and OperatorGroup, because `openshift-operators` and `global-operators` already exist. Only the Subscription is needed.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-pipelines-operator-rh
  namespace: openshift-operators
spec:
  channel: latest
  name: openshift-pipelines-operator-rh
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Automatic
```

*A cluster wide install of Red Hat OpenShift Pipelines.*

Keep these files in Git. The same files applied by Argo CD or a pipeline give every cluster the same operator, channel and approval setting, which is exactly what Pihu's three clusters were missing.

---

## 5. Verifying the Install, and Removing It Cleanly

```bash
oc get subscription,installplan,csv -n kafka
```

*One command shows the whole chain.*

```plaintext
NAME                                            PACKAGE       SOURCE             CHANNEL
subscription.operators.coreos.com/amq-streams   amq-streams   redhat-operators   stable

NAME                                             CSV                    APPROVAL    APPROVED
installplan.operators.coreos.com/install-7kq2x   amqstreams.v3.0.1-2   Automatic   true

NAME                                                              DISPLAY                    VERSION   REPLACES   PHASE
clusterserviceversion.operators.coreos.com/amqstreams.v3.0.1-2   Streams for Apache Kafka   3.0.1-2              Succeeded
```

In a pipeline you want the step to wait until the CSV succeeds, not just until `oc apply` returns. This small script does that.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:?usage: wait-operator.sh NAMESPACE SUBSCRIPTION}"
sub="${2:?usage: wait-operator.sh NAMESPACE SUBSCRIPTION}"
csv=""
for _ in $(seq 1 30); do
  csv=$(oc get subscription "$sub" -n "$ns" -o jsonpath='{.status.installedCSV}' 2>/dev/null || true)
  if [ -n "$csv" ]; then
    break
  fi
  sleep 10
done
if [ -z "$csv" ]; then
  echo "No CSV after 5 minutes. Run: oc describe subscription $sub -n $ns"
  exit 1
fi
oc wait --for=jsonpath='{.status.phase}'=Succeeded "csv/$csv" -n "$ns" --timeout=300s
echo "$csv is installed in $ns"
```

*wait-operator.sh: waits up to five minutes for a CSV to appear, then up to five more for it to reach Succeeded.*

```plaintext
clusterserviceversion.operators.coreos.com/amqstreams.v3.0.1-2 condition met
amqstreams.v3.0.1-2 is installed in kafka
```

#### Removing an operator

Delete your custom resources first, such as Kafka clusters, while the operator can still clean them up. Then delete the Subscription and the CSV. CRDs stay behind on purpose, so that data in other namespaces is not lost by accident.

```bash
oc delete subscription amq-streams -n kafka
oc delete csv amqstreams.v3.0.1-2 -n kafka
```

---

## 6. When the Install Does Not Work

Almost every stuck install falls into one of a few patterns, and the CSV status reason tells you which.

![Troubleshooting decision. First question, highlighted in yellow: is there a CSV in the namespace? If no, read the Subscription conditions for catalog health and resolution failures. If yes but not Succeeded, check the CSV status reason, also yellow. NoOperatorGroup means create one OperatorGroup. TooManyOperatorGroups means delete the extra OperatorGroup. UnsupportedOperatorGroup means match a supported install mode. All three fixes lead to the black outcome: CSV Succeeded and the operator running.](../images/openshift-operator-installation/1796023954706-899697919.png)

*Start at the CSV. Its reason field usually names the fix.*

```bash
oc get csv -n kafka -o jsonpath='{range .items[*]}{.metadata.name}{"  "}{.status.phase}{"  "}{.status.reason}{"\n"}{end}'
oc get operatorgroups -n kafka
```

```plaintext
amqstreams.v3.0.1-2  Failed  TooManyOperatorGroups
NAME       AGE
kafka-og   52m
streams    9m
```

If there is no CSV at all, run `oc describe subscription amq-streams -n kafka` and read the conditions. `CatalogSourcesUnhealthy` points at a broken catalog pod, and `ResolutionFailed` usually means a wrong package name, channel or source.

---

## 7. Pihu's Install, Done Properly

1. **Find the real cause on staging:** the blog YAML had no OperatorGroup, so OLM had nowhere to install. Then there were two.
2. **Clean up:** delete the extra OperatorGroup `streams`; the CSV moved to Succeeded within a minute.
3. **Write it down once:** one `kafka-operator.yaml` with Namespace, OperatorGroup and Subscription, channel `stable`, approval Manual for production.
4. **Reset dev:** remove the console installed operator from the wrong channel and apply the same file.
5. **Roll out with Git:** Argo CD applied the file to all three clusters, and the pipeline ran `wait-operator.sh`.
6. **Check:** `oc get csv -n kafka` showed the same version on all three clusters.

> 💡 **What changed**
> 
> Pihu stopped treating an operator install as a click and started treating it as three declared objects. Once the objects lived in Git, every cluster had the same operator, and a stuck install became a status reason to read instead of a mystery.

The sprint review demo ran Kafka on all three clusters, and the live class team created their first Kafka cluster the same afternoon.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Subscription on its own is not enough outside openshift-operators; it needs one OperatorGroup.
- Reality: console and YAML installs create the same objects, so YAML is just as supported.
- Reality: an operator is installed when its CSV says Succeeded, not when oc apply returns.
- Reality: deleting the Subscription leaves the CSV and the operator running.

**❌ Cons**

- Myth: applying a Subscription anywhere installs the operator.
- Myth: only console installs are supported by Red Hat.
- Myth: if oc apply printed created, the operator is ready.
- Myth: deleting the Subscription uninstalls the operator.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No OperatorGroup in a new namespace | CSV fails with NoOperatorGroup or nothing seems to happen | Create exactly one OperatorGroup with the Subscription |
| Two OperatorGroups in one namespace | CSV fails with TooManyOperatorGroups | Check oc get operatorgroups before adding one |
| Wrong install mode | CSV fails with UnsupportedOperatorGroup | Read installModes from the PackageManifest first |
| Different channels per cluster | Dev and prod run different operator versions | Keep the Subscription YAML in Git and apply it everywhere |
| Deleting the operator before its resources | Custom resources get stuck with finalizers | Delete custom resources first, then Subscription and CSV |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you install an operator without the console? | Namespace, OperatorGroup, Subscription, then wait for the CSV |
| What is an OperatorGroup for? | Sets target namespaces, one per namespace, must match a supported install mode |
| How do you know the install worked? | CSV phase Succeeded, operator pod running, CRDs present |
| The Subscription exists but nothing installs. Next step? | Describe the Subscription, check catalog health, check OperatorGroups |
| How do you uninstall properly? | Custom resources first, then Subscription and CSV, CRDs by choice |

#### A weak answer and a strong one

> I go to OperatorHub, search the operator and click Install. It gets installed automatically.

> Clicking Install creates an OperatorGroup and a Subscription, and OLM resolves an InstallPlan and a CSV. I keep those objects in Git so every cluster gets the same channel and approval mode, and I wait for the CSV to reach Succeeded in the pipeline. When an install hung on staging, the CSV reason was TooManyOperatorGroups, and deleting the extra one fixed it.

The strong answer shows the candidate knows what the click does and has debugged a real install, which is what interviewers want to hear.

---

## 11. Try This Today

Practise on Red Hat OpenShift Local, which is free with a Red Hat developer account.

- **Console install:** install the Web Terminal operator from OperatorHub with all the defaults, then run `oc get sub,csv -n openshift-operators` to see what the click created.
- **YAML install:** apply the Kafka file from section 4 and run `wait-operator.sh kafka amq-streams`.
- **Break it:** add a second OperatorGroup in `kafka`, recreate the Subscription and read the CSV reason.
- **Clean up:** delete the extra OperatorGroup, confirm Succeeded, then uninstall in the right order.

---

## 12. Key Takeaways

- Installing an operator means declaring an OperatorGroup and a Subscription; OLM does the rest.
- The console asks for channel, version, install mode, namespace and approval, and builds the same objects YAML would.
- One OperatorGroup per namespace, and it must match an install mode the operator supports.
- An install is done when the CSV phase is Succeeded.
- Keep operator YAML in Git so every cluster gets the same version and settings.
- Next up is **Operator subscriptions**, which looks at how a Subscription keeps tracking a channel after install and controls every upgrade that follows.
