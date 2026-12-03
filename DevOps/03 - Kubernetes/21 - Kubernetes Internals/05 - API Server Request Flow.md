# API Server Request Flow

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-api-server-request-flow

Esha was the SRE on call at a B2B SaaS company in Pune that ran 140 microservices on one production Kubernetes cluster. On a Tuesday at 11 AM, the weekly release started and every pipeline reported success. Deployments were updated, yet no new Pods appeared. Within ten minutes, customers saw stale invoices, and the support team had 60 open tickets.

Esha ran `kubectl get rs -n billing` and then described the newest ReplicaSet. The event said *failed calling webhook "validate.policy.example.com"* and *no endpoints available for service "policy-webhook"*. The security team had installed a policy engine the week before, and its two Pods had been evicted during a node upgrade. Now the API server refused to create any Pod in any namespace, including the policy engine's own Pods. The outage lasted 41 minutes. To fix it for good, Esha needed to understand exactly what happens inside the API server between a request arriving and an object being saved.

![Map of this topic. A black header node reads API Server Request Flow and points to six parts. The request pipeline: every call takes one path. Authentication: who is calling. Authorization: is this allowed. Admission control: mutate, then validate. Storing and responding: etcd and status codes. Interview questions, and Esha's outage.](../images/kubernetes-api-server-request-flow/1796029514142-255736946.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Happens When You Run kubectl apply

> 💡 **In one line**
> 
> Every change in Kubernetes is an HTTPS request to the kube-apiserver, which authenticates the caller, applies flow control, authorizes the action, runs admission control to mutate and validate the object, and only then stores it in etcd and tells watchers about it.

kubectl is just an HTTP client. It reads your YAML, converts it to JSON and calls REST endpoints on the API server, which listens on port `6443` by default. Controllers, the scheduler, the kubelet and your CI pipeline all use the same API. Nothing talks to etcd except the API server.

Add `-v=6` to any kubectl command to see the real HTTP calls. This output is from kubectl 1.31 against a kubeadm cluster; your addresses will differ.

```bash
kubectl apply -f invoice-api.yaml -v=6
```

```plaintext
I1130 11:02:14.201733   51234 loader.go:395] Config loaded from file:  /home/esha/.kube/config
I1130 11:02:14.256018   51234 round_trippers.go:553] GET https://10.20.0.10:6443/apis/apps/v1/namespaces/billing/deployments/invoice-api 200 OK in 41 milliseconds
I1130 11:02:14.301442   51234 round_trippers.go:553] PATCH https://10.20.0.10:6443/apis/apps/v1/namespaces/billing/deployments/invoice-api?fieldManager=kubectl-client-side-apply&fieldValidation=Strict 200 OK in 38 milliseconds
deployment.apps/invoice-api configured
```

Notice the URL shape: `/apis/<group>/<version>/namespaces/<ns>/<resource>/<name>`. Core resources like Pods and Services live under `/api/v1` instead, because they have no group.

---

## 2. The Request Pipeline Step by Step

Every request, whether a read or a write, enters the same chain of handlers. Reads stop after authorization and are often served from the API server's watch cache. Writes go further, through admission and into etcd.

![Request pipeline in two rows. First row, left to right: a client such as kubectl, a controller or CI sends the request. Authentication, highlighted yellow, checks a client certificate, token or OIDC. API Priority and Fairness decides whether the request runs now or waits in a queue. Second row: Authorization, highlighted yellow, checks Node and RBAC rules. Admission, highlighted yellow, mutates and then validates the object. Finally, in black, the object is stored in etcd and the response and watch events go out.](../images/kubernetes-api-server-request-flow/1796029514838-635240462.png)

*A write request passes every stage in this order. A failure at any stage stops it there.*

1. **TLS and authentication:** the API server works out who the caller is. If nothing recognises the credentials, the request fails with 401.
2. **API Priority and Fairness (APF):** the request is matched to a FlowSchema and a priority level. If that level is busy, the request waits in a fair queue or is rejected with 429.
3. **Authorization:** the caller's user, groups, verb, resource and namespace are checked against the authorizers. No allow means 403.
4. **Mutating admission:** built in plugins and mutating webhooks may change the object.
5. **Schema validation:** the object is checked against the resource's schema.
6. **Validating admission:** built in plugins, ValidatingAdmissionPolicies and validating webhooks may reject it, but cannot change it.
7. **Storage:** the object is written to etcd, gets a new `resourceVersion`, and every watcher is notified.

APF protects the API server from noisy clients. You can see its rules on any cluster.

```bash
kubectl get flowschemas | head -6
```

```plaintext
NAME                       PRIORITYLEVEL     MATCHINGPRECEDENCE   DISTINGUISHERMETHOD   AGE   MISSINGPL
exempt                     exempt            1                    <none>                64d   False
probes                     exempt            2                    <none>                64d   False
system-leader-election     leader-election   100                  ByUser                64d   False
endpoint-controller        workload-high     150                  ByUser                64d   False
workload-leader-election   leader-election   200                  ByUser                64d   False
```

---

## 3. Authentication: Who Is Calling

Kubernetes has no user database. It trusts whatever authenticators are configured, tries them in turn, and the first one that recognises the request sets the username and groups.

| Method | Who typically uses it | Where it comes from |
|---|---|---|
| X.509 client certificate | Admins on kubeadm clusters, control plane components | Common Name is the user, Organization fields are groups |
| Service account token | Pods, controllers, CI jobs inside the cluster | Short lived projected tokens signed by the API server |
| OIDC token | Humans through Microsoft Entra ID, Okta, Keycloak | Configured with --oidc-* flags or structured authentication config |
| Webhook token | Managed clouds such as EKS with IAM | The API server asks an external service to verify the token |
| Bootstrap token | New nodes joining with kubeadm join | Secrets in kube-system with a short expiry |

```bash
kubectl auth whoami
```

*Asks the API server who it thinks you are. Available since kubectl 1.28.*

```plaintext
ATTRIBUTE   VALUE
Username    kubernetes-admin
Groups      [kubeadm:cluster-admins system:authenticated]
```

---

## 4. Authorization: Is This Allowed

On a kubeadm cluster the API server runs with `--authorization-mode=Node,RBAC`. The Node authorizer limits each kubelet to its own node's objects. RBAC checks Roles and ClusterRoles bound to the user or its groups. Authorizers are tried in order and the first allow or deny wins.

```bash
kubectl auth can-i create deployments -n billing --as=system:serviceaccount:ci:deployer
kubectl get rolebindings -n billing -o wide
```

*can-i runs the real authorization check through the API server. Impersonating with --as needs impersonate permission. The RoleBinding list shows the deployer account was never bound.*

```plaintext
no
NAME              ROLE                AGE   USERS   GROUPS   SERVICEACCOUNTS
billing-readers   Role/view-billing   12d                    ci/reader
```

When a pipeline lacks permission, the error names the user, verb, resource and namespace, which is everything you need to write the missing RoleBinding.

```plaintext
Error from server (Forbidden): deployments.apps is forbidden: User "system:serviceaccount:ci:deployer" cannot create resource "deployments" in API group "apps" in the namespace "billing"
```

---

## 5. Admission Control: Mutate, Then Validate

Authorization asks whether this caller may create a Deployment. Admission asks whether this particular Deployment is acceptable. It runs in two phases with schema validation in between.

![Admission flow in three rows of two steps. First row: built in mutating plugins such as ServiceAccount add defaults, then mutating webhooks, highlighted yellow, inject sidecars and labels. Second row: schema validation checks fields and types, then built in validating plugins such as PodSecurity and ResourceQuota run. Third row: policies and webhooks, highlighted yellow, run CEL rules and webhook calls. Finally, in black, the object is allowed and goes to storage.](../images/kubernetes-api-server-request-flow/1796029515695-151454540.png)

*Mutation always happens before validation, so validators see the final object.*

- **Built in plugins:** compiled into the API server and turned on with `--enable-admission-plugins`. NamespaceLifecycle, LimitRanger, ServiceAccount, DefaultStorageClass, ResourceQuota and PodSecurity are typical.
- **Webhooks:** the API server sends an `AdmissionReview` to your HTTPS service and waits for allowed or denied. Kyverno and OPA Gatekeeper work this way.
- **ValidatingAdmissionPolicy:** rules written in CEL that run inside the API server, generally available since Kubernetes 1.30. No extra Pods, no network call, nothing to go down.

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata:
  name: company-registry-only
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
      - apiGroups: ["apps"]
        apiVersions: ["v1"]
        operations: ["CREATE", "UPDATE"]
        resources: ["deployments"]
  validations:
    - expression: "object.spec.template.spec.containers.all(c, c.image.startsWith('registry.example.com/'))"
      message: Images must come from registry.example.com
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata:
  name: company-registry-only-binding
spec:
  policyName: company-registry-only
  validationActions: [Deny]
  matchResources:
    namespaceSelector:
      matchLabels:
        team: billing
```

*A policy and its binding. The CEL expression runs in the API server for every Deployment create or update in namespaces labelled team=billing.*

> **Note**
> 
> Use `kubectl apply --dry-run=server -f file.yaml` to send a request through the full pipeline, admission included, without saving anything. It catches webhook and policy denials before a real deploy.

---

## 6. Storing the Object and Responding

Once admission allows the object, the API server converts it to its storage version, serialises it (protobuf for built in types), and writes it to etcd under a key like `/registry/deployments/billing/invoice-api`. etcd's revision number becomes the object's `resourceVersion`. Updates use optimistic concurrency: if your copy's resourceVersion is stale, the write is refused and you must read and retry.

After the write, every client watching that resource, such as the Deployment controller, receives an event. That is how one `kubectl apply` sets off a chain of controllers, the scheduler and kubelets. Knowing where a request stopped tells you where to look.

| Stage that failed | HTTP status | What the client sees |
|---|---|---|
| Authentication | 401 Unauthorized | You must be logged in to the server (Unauthorized) |
| Priority and Fairness | 429 Too Many Requests | the server has received too many requests and has asked us to try again later |
| Authorization | 403 Forbidden | cannot create resource "deployments" in API group "apps" |
| Webhook unreachable with failurePolicy Fail | 500 Internal Server Error | Internal error occurred: failed calling webhook |
| Webhook or policy denial | 4xx, set by the denial | admission webhook "..." denied the request |
| Schema validation | 422 Unprocessable Entity | The Deployment "invoice-api" is invalid |
| Stale resourceVersion | 409 Conflict | the object has been modified; please apply your changes to the latest version and try again |

---

## 7. Esha's Outage, Replayed Properly

With the pipeline in mind, the event message points straight at the validating admission phase. Here is what Esha did, and what changed afterwards.

1. **Locate the stage:** *failed calling webhook* means admission, not RBAC or the scheduler.
2. **Confirm the cause:** `kubectl get endpoints policy-webhook -n policy` showed no endpoints because both webhook Pods were gone.
3. **Break the deadlock:** back up the webhook configuration to Git, delete it, and let ReplicaSets create Pods again, including the policy engine's own.
4. **Scope the webhook:** match only Deployments, skip `kube-system` and the policy namespace, and cut the timeout to 5 seconds.
5. **Make it resilient:** run 3 webhook replicas spread across zones with a PodDisruptionBudget so node upgrades cannot remove them all.
6. **Move simple rules into the API server:** the registry rule became a ValidatingAdmissionPolicy, which has no Pods to lose.

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingWebhookConfiguration
metadata:
  name: policy-webhook
  annotations:
    cert-manager.io/inject-ca-from: policy/policy-webhook-cert
webhooks:
  - name: validate.policy.example.com
    admissionReviewVersions: ["v1"]
    sideEffects: None
    failurePolicy: Fail
    timeoutSeconds: 5
    clientConfig:
      service:
        name: policy-webhook
        namespace: policy
        path: /validate
        port: 443
    rules:
      - apiGroups: ["apps"]
        apiVersions: ["v1"]
        operations: ["CREATE", "UPDATE"]
        resources: ["deployments"]
        scope: Namespaced
    namespaceSelector:
      matchExpressions:
        - key: kubernetes.io/metadata.name
          operator: NotIn
          values: ["kube-system", "policy"]
```

*The fixed webhook. cert-manager fills in caBundle. Deployments are checked, Pods are not, and the webhook never guards its own namespace.*

> 💡 **What changed**
> 
> The policy engine stayed. What changed was its place in the pipeline: a narrow match, a short timeout, its own namespace excluded and enough replicas. The next node upgrade drained two nodes in the middle of a release and nobody noticed.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: every component, including the scheduler, goes through the API server.
- Reality: RBAC decides who may act; admission decides whether this object is acceptable.
- Reality: a down webhook with failurePolicy Fail blocks every request it matches.
- Reality: server side dry run runs admission without saving anything.

**❌ Cons**

- Myth: controllers write directly to etcd for speed.
- Myth: if RBAC allows it, the request will succeed.
- Myth: a webhook outage only affects the team that installed it.
- Myth: the only way to test a policy is a real deploy.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Webhook matching all Pods in all namespaces | It blocks its own recovery and kube-system | Exclude kube-system and its own namespace |
| One webhook replica | A drain or crash stops all matching writes | Run 3 replicas with a PodDisruptionBudget |
| Leaving timeoutSeconds at 10 or raising it to 30 | Every write hangs when the webhook is slow | Keep it short, around 5 seconds |
| Granting cluster-admin to make a 403 go away | CI can now delete anything anywhere | Add the exact verb and resource to a Role |
| Polling with LIST every few seconds | APF queues fill and other clients get 429 | Use watches or informers |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Walk me through kubectl apply. | HTTPS to 6443, authentication, APF, authorization, mutating and validating admission, etcd, watch |
| Authentication versus authorization? | Who you are versus what you may do; 401 versus 403; Node and RBAC authorizers |
| Mutating versus validating admission? | Mutation first and may change the object; validation after schema checks and only allows or denies |
| What is failurePolicy on a webhook? | Fail blocks requests when the webhook is unreachable; Ignore lets them through; trade safety for availability |
| How do you prevent a 409 Conflict? | Read the latest object and retry, or use server side apply with field managers |

#### A weak answer and a strong one

> kubectl sends the YAML to the API server, which saves it in etcd, and then the Pods get created.

> kubectl sends an HTTPS request to the API server on 6443. The server authenticates the caller, applies Priority and Fairness, authorizes with Node and RBAC, runs mutating admission, validates the schema, runs validating admission including CEL policies and webhooks, then writes to etcd and notifies watchers like the Deployment controller. I once traced a 41 minute outage to a validating webhook with no endpoints, and fixed it by narrowing its match and running three replicas.

The strong answer names each stage in order, uses the right terms and ends with a real incident tied to one specific stage.

---

## 10. Try This Today

A free kind cluster on your laptop is enough to see every stage fail on purpose in about 30 minutes.

- **Watch the calls:** run `kubectl get pods -v=8` and find the URL, status code and response size.
- **Trigger 403:** `kubectl create serviceaccount demo`, then `kubectl auth can-i list secrets --as=system:serviceaccount:default:demo`.
- **Trigger 422:** apply a Deployment with `replicas: "two"` and read the invalid field message.
- **Trigger an admission denial:** apply the ValidatingAdmissionPolicy from section 5, label a namespace `team=billing`, and deploy `nginx:1.27` there with `--dry-run=server`.

---

## 11. Key Takeaways

- Every read and write goes through the kube-apiserver; only the API server talks to etcd.
- The order is authentication, Priority and Fairness, authorization, mutating admission, schema validation, validating admission, then storage.
- The HTTP status tells you which stage stopped a request: 401, 429, 403, 422, 409 or a webhook error.
- Webhooks are powerful but sit on the write path, so scope them tightly and run them highly available.
- ValidatingAdmissionPolicy with CEL runs inside the API server and suits most simple rules.
- Next up is **etcd Data Storage**, which opens up how those objects are stored, versioned, compacted and backed up.
