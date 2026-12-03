# Config Connector

*Google Cloud › Infrastructure as Code*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-config-connector

Agastya ran the platform team at an edtech company in Pune that sold live coding classes to about 2 lakh students. Everything ran on GKE in the Mumbai region, and 38 product teams deployed their own services with Helm charts. But whenever a team needed a Cloud Storage bucket, a Pub/Sub topic or a service account, they had to raise a Jira ticket. Last quarter there were 164 such tickets, and each one took about two working days to close because the three platform engineers were always busy.

Then something worse happened. During a late night fix, someone opened the Cloud Console and turned off versioning on the bucket that stored fee receipts, meaning to switch it back later. Nobody did. Three weeks later a buggy cleanup job deleted 3,200 receipt PDFs, and there was no older version to restore. Finance had an audit coming in ten days. Agastya wanted two things: teams should create what they need without waiting, and nobody should be able to quietly change production in the console. Config Connector gave both.

![Map of this topic. At the top is Config Connector in a black box. Below it are six parts: what it is, cloud resources as Kubernetes YAML. How it reconciles, desired versus live state. Installing on GKE, the add-on. Buckets, topics and IAM, real YAML you apply. Platform at work, Agastya's ticket queue. And interview questions, what they really ask.](../images/gcp-config-connector/1796027037010-179824279.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Config Connector Actually Is

> 💡 **In one line**
> 
> Config Connector is an open source Kubernetes add-on from Google that lets you create and manage Google Cloud resources such as buckets, Pub/Sub topics, Cloud SQL instances and IAM bindings by applying Kubernetes YAML, and then keeps those resources matching the YAML.

Config Connector installs a set of **custom resource definitions** (CRDs) into your cluster, one for each supported Google Cloud resource type. A `StorageBucket`, a `PubSubTopic` or a `SQLInstance` becomes a Kubernetes object just like a Deployment. A controller running in the `cnrm-system` namespace watches those objects and calls the Google Cloud APIs to make the real resources match.

The name *cnrm* you will see everywhere stands for Cloud Native Resource Management. The API groups look like `storage.cnrm.cloud.google.com` and `pubsub.cnrm.cloud.google.com`. If your team already ships apps with `kubectl`, Helm or GitOps, Config Connector lets the same workflow manage the cloud resources those apps depend on.

> With Config Connector, a bucket is just another YAML file in the same repo as the app that uses it.

---

## 2. Where It Fits Next to Terraform and gcloud

Config Connector is one of three common ways to manage Google Cloud resources. They are not enemies. Most companies use more than one.

|  | Config Connector | Terraform | gcloud scripts |
|---|---|---|---|
| How you describe resources | Kubernetes YAML (KRM) | HCL files | Imperative commands |
| Where state lives | Kubernetes API objects plus the live cloud | A state file, usually in a GCS bucket | Nowhere, scripts do not track state |
| Who fixes drift | The controller, on its own, every reconcile | Only when someone runs plan and apply | Nobody |
| Needs a cluster | Yes, GKE or the hosted Config Controller | No | No |
| Best fit | Teams already on GKE and GitOps | Org foundations, multi cloud, networking | One off tasks and quick checks |

A common split is Terraform for the foundation (folders, projects, VPCs, shared networking) and Config Connector for the per team resources that live next to each application. Google also offers **Config Controller**, a hosted setup that bundles Config Connector with Config Sync and Policy Controller, so you do not run the management cluster yourself.

---

## 3. How It Works: Controllers and Reconciliation

When you apply a `StorageBucket` object, the Kubernetes API server stores it like any other object. The Config Connector controller notices the new object, uses its Google service account through Workload Identity, and calls the Cloud Storage API. When the bucket exists, it writes a status back onto the object.

![Request flow in two rows. Top row from left to right: a Git repo with team YAML files, then the Kubernetes API which stores the object, then Config Connector in the cnrm-system namespace, highlighted in yellow. Bottom row from left to right: Workload Identity, with no key files, then the Google Cloud APIs for Storage and Pub/Sub, then the real resources, a bucket and a topic, in a black box.](../images/gcp-config-connector/1796027038530-506295961.png)

*Your YAML never talks to Google Cloud directly. The controller does it on your behalf.*

The important part is that this is not a one time action. The controller runs a **reconcile loop**. It compares what the YAML says with what actually exists in Google Cloud and fixes any difference. By default it repeats this for every resource roughly every 10 minutes, even when nobody touches the YAML.

![The reconcile loop from top to bottom. Read desired state, the spec in your YAML. Read live state with a GET call to the Google Cloud API. A yellow decision asks do they differ. If yes, call the API to create or update the resource. If no, nothing to change, leave it alone, in grey. Both paths lead to write status, Ready True and UpToDate, in a black box. A dashed arrow labelled about every 10 minutes goes back to the start.](../images/gcp-config-connector/1796027039629-592845227.png)

*Drift gets corrected on the next loop, without anyone running a command.*

> **Note**
> 
> This is exactly what Agastya needed. If someone turns off bucket versioning in the console, the next reconcile sees that the YAML says versioning is enabled and turns it back on.

---

## 4. Installing It on GKE

The simplest path is the GKE add-on on a Standard cluster. Config Connector needs Workload Identity so the controller can act as a Google service account without any key file.

```bash
export PROJECT_ID=shiksha-platform-prod

gcloud container clusters create platform-gke \
  --location=asia-south1 \
  --workload-pool="${PROJECT_ID}.svc.id.goog" \
  --addons=ConfigConnector \
  --logging=SYSTEM \
  --monitoring=SYSTEM

gcloud iam service-accounts create kcc-controller --project="${PROJECT_ID}"

gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:kcc-controller@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role="roles/editor"

gcloud iam service-accounts add-iam-policy-binding \
  "kcc-controller@${PROJECT_ID}.iam.gserviceaccount.com" \
  --member="serviceAccount:${PROJECT_ID}.svc.id.goog[cnrm-system/cnrm-controller-manager]" \
  --role="roles/iam.workloadIdentityUser"
```

*Create the cluster with the add-on, create a Google service account for the controller, give it permissions, and let the cnrm-controller-manager Kubernetes service account act as it.*

Editor is what the quick start uses, and it cannot change IAM policies. If Config Connector must manage IAM bindings too, the account also needs a role such as Project IAM Admin. In production, give it only the roles for the resource types you actually manage.

Next, tell Config Connector which Google service account to use, and tell each namespace which project its resources belong to.

```yaml
apiVersion: core.cnrm.cloud.google.com/v1beta1
kind: ConfigConnector
metadata:
  name: configconnector.core.cnrm.cloud.google.com
spec:
  mode: cluster
  googleServiceAccount: "kcc-controller@shiksha-platform-prod.iam.gserviceaccount.com"
---
apiVersion: v1
kind: Namespace
metadata:
  name: team-payments
  annotations:
    cnrm.cloud.google.com/project-id: shiksha-platform-prod
```

*The ConfigConnector object must use exactly this name. The project-id annotation on a namespace decides where its resources are created.*

```bash
kubectl apply -f configconnector.yaml
kubectl get pods -n cnrm-system
```

On a fresh GKE cluster the output looks roughly like this; pod name suffixes will differ.

```plaintext
NAME                                            READY   STATUS    RESTARTS   AGE
cnrm-controller-manager-0                       2/2     Running   0          3m12s
cnrm-deletiondefender-0                         1/1     Running   0          3m40s
cnrm-resource-stats-recorder-6d8f7c9b5d-x2kqv   2/2     Running   0          3m40s
cnrm-webhook-manager-7b9c8d6f4-4hzlm            1/1     Running   0          3m40s
cnrm-webhook-manager-7b9c8d6f4-p8tqn            1/1     Running   0          3m40s
```

Config Connector also has a **namespaced mode**, where each namespace gets its own controller and its own Google service account through a `ConfigConnectorContext` object. That gives stronger isolation between teams, at the cost of more pods and more service accounts to look after.

---

## 5. Your First Resources: A Bucket, a Topic and a Subscription

Here is the YAML the payments team now keeps next to their Helm chart. Notice how the subscription points to the topic by name instead of hardcoding a full resource path.

```yaml
apiVersion: storage.cnrm.cloud.google.com/v1beta1
kind: StorageBucket
metadata:
  name: shiksha-payments-receipts
  namespace: team-payments
  annotations:
    cnrm.cloud.google.com/deletion-policy: abandon
spec:
  location: ASIA-SOUTH1
  uniformBucketLevelAccess: true
  versioning:
    enabled: true
  lifecycleRule:
    - action:
        type: Delete
      condition:
        age: 365
---
apiVersion: pubsub.cnrm.cloud.google.com/v1beta1
kind: PubSubTopic
metadata:
  name: payment-events
  namespace: team-payments
---
apiVersion: pubsub.cnrm.cloud.google.com/v1beta1
kind: PubSubSubscription
metadata:
  name: payment-events-ledger
  namespace: team-payments
spec:
  topicRef:
    name: payment-events
  ackDeadlineSeconds: 30
  messageRetentionDuration: 604800s
```

*metadata.name becomes the real bucket and topic name. topicRef links the subscription to the topic object in the same namespace.*

- **location:** ASIA-SOUTH1 keeps receipts in the Mumbai region.
- **versioning.enabled:** the exact setting that was switched off by hand. Now Git is the source of truth for it.
- **lifecycleRule:** deletes objects older than 365 days so the bucket does not grow forever.
- **deletion-policy: abandon:** if someone deletes this Kubernetes object, the real bucket and its data stay in Google Cloud.

```bash
kubectl apply -f payments-resources.yaml
kubectl get storagebucket,pubsubtopic,pubsubsubscription -n team-payments
```

About a minute later the output looks like this; ages will differ.

```plaintext
storagebucket.storage.cnrm.cloud.google.com/shiksha-payments-receipts created
pubsubtopic.pubsub.cnrm.cloud.google.com/payment-events created
pubsubsubscription.pubsub.cnrm.cloud.google.com/payment-events-ledger created

NAME                                                                    AGE   READY   STATUS     STATUS AGE
storagebucket.storage.cnrm.cloud.google.com/shiksha-payments-receipts   62s   True    UpToDate   55s

NAME                                                      AGE   READY   STATUS     STATUS AGE
pubsubtopic.pubsub.cnrm.cloud.google.com/payment-events   62s   True    UpToDate   58s

NAME                                                                    AGE   READY   STATUS     STATUS AGE
pubsubsubscription.pubsub.cnrm.cloud.google.com/payment-events-ledger   62s   True    UpToDate   51s
```

If something is wrong, READY shows False and STATUS gives the reason, such as `UpdateFailed` for a rejected API call or `DependencyNotReady` when the subscription is waiting for its topic. `kubectl describe` on the object shows the full error message from the Google Cloud API in its events.

---

## 6. IAM, References and Annotations That Matter

Resources rarely live alone. The ledger worker needs its own service account and read access to the receipts bucket. Both are just more objects.

```yaml
apiVersion: iam.cnrm.cloud.google.com/v1beta1
kind: IAMServiceAccount
metadata:
  name: ledger-worker
  namespace: team-payments
spec:
  displayName: Ledger worker
---
apiVersion: iam.cnrm.cloud.google.com/v1beta1
kind: IAMPolicyMember
metadata:
  name: ledger-worker-reads-receipts
  namespace: team-payments
spec:
  memberFrom:
    serviceAccountRef:
      name: ledger-worker
  role: roles/storage.objectViewer
  resourceRef:
    apiVersion: storage.cnrm.cloud.google.com/v1beta1
    kind: StorageBucket
    name: shiksha-payments-receipts
```

*IAMPolicyMember adds one binding without touching other bindings on the bucket.*

Config Connector has three IAM kinds and they behave very differently. `IAMPolicyMember` adds a single member. `IAMPartialPolicy` manages a set of bindings it owns. `IAMPolicy` replaces the whole policy on the resource, so it can wipe bindings someone else added. Beginners should start with IAMPolicyMember.

| Annotation | What it does |
|---|---|
| cnrm.cloud.google.com/project-id | Sets the project for a namespace or a single resource |
| cnrm.cloud.google.com/deletion-policy: abandon | Keeps the real resource when the Kubernetes object is deleted |
| cnrm.cloud.google.com/reconcile-interval-in-seconds | Changes how often this resource is re-checked; the default is about 600 |
| cnrm.cloud.google.com/force-destroy: "true" | On a StorageBucket, lets deletion remove a bucket that still has objects |

Config Connector can also **acquire** resources that already exist. If a bucket named `shiksha-payments-receipts` already exists and the controller has access to it, applying the YAML takes it under management instead of failing. When the Kubernetes name and the real name must differ, set `spec.resourceID` to the real name.

---

## 7. Agastya's Platform, Done Properly

Here is how Agastya rolled it out over two weeks, without a big bang migration.

1. **Enable the add-on** on the existing platform cluster and set up the kcc-controller service account with Workload Identity.
2. **One namespace per team**, each annotated with the right project ID, so the payments team cannot create resources in the search team's project.
3. **Acquire, do not recreate:** write YAML for the receipts bucket with the same name, add `deletion-policy: abandon`, and apply it. Config Connector took over the existing bucket and switched versioning back on.
4. **Put YAML in Git:** each team's resources live in their app repo, and Config Sync applies them to the cluster after a pull request is merged. Argo CD would work the same way.
5. **Review in pull requests:** platform engineers review only IAM changes, everything else is approved by the team itself.
6. **Lock the console:** developers get read only roles in production projects, so the YAML becomes the only way to change things.

> 💡 **What changed**
> 
> A new bucket or topic now takes about 10 minutes from pull request to READY True, instead of two days. When an engineer tested the old trick and switched versioning off in the console, the controller switched it back on at the next reconcile. The audit passed with a Git history of every change.

---

## 8. Common Myths

**✅ Pros**

- Reality: it covers hundreds of resource types across services like Storage, Pub/Sub, Cloud SQL, IAM, Compute and Redis.
- Reality: Terraform and Config Connector often run side by side, each for the layer it suits best.
- Reality: with deletion-policy abandon, deleting the YAML leaves the real resource safe.
- Reality: it only needs a cluster to run the controller; the resources it manages live outside Kubernetes.

**❌ Cons**

- Myth: Config Connector only handles a few basic resources like buckets.
- Myth: adopting Config Connector means throwing away all Terraform code.
- Myth: deleting a Kubernetes object always destroys production data.
- Myth: resources created by Config Connector run inside the GKE cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No project-id annotation on the namespace | Resources fail or land in the wrong project | Annotate every namespace with its project ID |
| Using IAMPolicy for one binding | It replaces the whole policy and removes other members | Use IAMPolicyMember or IAMPartialPolicy |
| Deleting a namespace with production resources | Every resource in it is deleted from Google Cloud | Set deletion-policy abandon on anything holding data |
| Fixing things in the console | The controller reverts the change on the next loop | Change the YAML and let it reconcile |
| Granting Owner to the controller | One bad YAML file can change anything in the project | Grant only the roles for the kinds you manage |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Config Connector? | Kubernetes add-on, CRDs per Google Cloud resource, controller calls the APIs |
| How does it handle drift? | Reconcile loop compares spec with live state and fixes it, about every 10 minutes |
| How does the controller authenticate? | Workload Identity mapping cnrm-controller-manager to a Google service account, no keys |
| What happens when you delete the object? | The real resource is deleted unless deletion-policy is abandon |
| Config Connector or Terraform? | Terraform for foundations and multi cloud, Config Connector for app level resources in GitOps |

#### A weak answer and a strong one

> Config Connector is a tool that creates Google Cloud resources from YAML instead of Terraform.

> Config Connector installs CRDs like StorageBucket and PubSubTopic into GKE, and a controller in cnrm-system calls Google Cloud APIs through Workload Identity. Because it reconciles continuously, a manual console change is reverted on the next loop. We kept Terraform for VPCs and projects, used Config Connector for per team buckets and topics through Config Sync, and set deletion-policy abandon on anything holding data.

The strong answer explains the mechanism, names the drift behaviour, and shows a real design choice with a safety setting. That is what separates someone who has run it from someone who has read about it.

---

## 11. Try This Today

This takes about 45 minutes. Use a new project on the Google Cloud free trial credit and delete everything at the end.

- **Create:** a small GKE Standard cluster with `--addons=ConfigConnector` and `--workload-pool`, then set up the service account and the ConfigConnector object from section 4.
- **Apply:** a namespace with the project-id annotation and the bucket YAML from section 5, then watch READY turn True with `kubectl get storagebucket -n NAMESPACE -w`.
- **Break it:** turn off versioning on the bucket in the Cloud Console, then add the annotation `cnrm.cloud.google.com/reconcile-interval-in-seconds: "60"` and watch it come back.
- **Clean up:** delete the bucket object without the abandon annotation, then delete the cluster with `gcloud container clusters delete`.

---

## 12. Key Takeaways

- Config Connector turns Google Cloud resources into Kubernetes objects managed with YAML.
- A controller in cnrm-system reconciles every resource about every 10 minutes, so console drift gets reverted.
- It authenticates through Workload Identity; no service account keys are needed.
- Use IAMPolicyMember for single bindings and deletion-policy abandon for anything holding data.
- Terraform for the foundation and Config Connector for per team resources is a common, healthy split.
- Next up is **gcloud CLI Scripting**, which shows how to write safe, repeatable shell scripts around gcloud for the tasks that do not need full infrastructure as code.
