# Service Accounts

*Kubernetes › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-service-accounts

Vanya was the only platform engineer at a B2B logistics software company in Pune. About 40 microservices ran on an Amazon EKS cluster, and Vanya knew most of them by name. One Sunday morning the security alert came in: a container in the `reports` namespace was making calls to the Kubernetes API server that no app was supposed to make. It was listing Secrets.

The culprit was `invoice-pdf`, a small service that turned order data into PDF invoices. An old image library inside it had a remote code execution bug, and an attacker had used it to get a shell. The disaster was a RoleBinding someone had created a year earlier to unblock a migration Job. It gave the built in `edit` role to the `default` ServiceAccount in `reports`. Every Pod in that namespace silently ran as `default`, so the PDF service could read all 27 Secrets there, including the payment gateway keys used for settlement reports.

Rotating 27 Secrets and redeploying the services that used them took Vanya and two developers seven hours. Nobody had thought about which identity each Pod used, because Kubernetes had picked one for them. This lesson is about that identity.

![Map of this topic. A black header node reads Service Accounts and points to six parts. Identity for Pods, not for humans. The default account, one per namespace. Token in the Pod, projected and bound. Dedicated accounts, one per app. Outside Pods, CI and cloud identity. And interview questions, what they really ask.](../images/kubernetes-service-accounts/1796028879200-260943651.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ServiceAccount Actually Is

> 💡 **In one line**
> 
> A ServiceAccount is a namespaced Kubernetes object that gives a Pod (or any program) its own identity, so it can authenticate to the API server and receive only the permissions RBAC grants to that identity.

Kubernetes treats humans and workloads differently. There is no `User` object you can create with kubectl. Human users come from outside the cluster: client certificates, an OIDC provider such as Microsoft Entra ID or Google, or a cloud mapping such as EKS access entries. A **ServiceAccount** is different. It is a real API object that lives inside one namespace, and Kubernetes itself issues its credentials.

When a ServiceAccount authenticates, the API server sees it as a user with a fixed name format and some automatic groups:

- **Username:** `system:serviceaccount:<namespace>:<name>`, for example `system:serviceaccount:reports:report-reader`.
- **Groups:** `system:serviceaccounts` (every ServiceAccount in the cluster), `system:serviceaccounts:reports` (every one in that namespace) and `system:authenticated`.

This name is what you put in RBAC bindings and in `kubectl auth can-i --as`. Two ServiceAccounts called `deployer` in two namespaces are two completely separate identities.

---

## 2. The Default ServiceAccount in Every Namespace

A controller inside kube-controller-manager creates a ServiceAccount named `default` in every namespace, including new ones. If a Pod does not set `serviceAccountName`, the ServiceAccount admission controller fills in `default` for it. That is how all of Vanya's Pods ended up sharing one identity without anyone choosing it.

```bash
kubectl get serviceaccounts -n reports
kubectl get pod invoice-pdf-6d9c7b8f4-x2klp -n reports -o jsonpath='{.spec.serviceAccountName}{"\n"}'
```

*List the ServiceAccounts in a namespace, then check which one a Pod is running as.*

On a Kubernetes 1.31 cluster the output looks like this; names and ages will differ on yours.

```plaintext
NAME      SECRETS   AGE
default   0         412d
default
```

The `SECRETS` column shows 0. Since Kubernetes 1.24 the cluster no longer creates a long lived token Secret for each ServiceAccount, and newer versions clean up old unused ones. Tokens are now issued on demand, which the next section explains.

> **Note**
> 
> On its own, the default ServiceAccount has almost no permissions. It only becomes dangerous when someone binds a role to it, exactly like the migration shortcut in Vanya's cluster. Treat any binding that names `default` as a red flag.

---

## 3. How the Token Gets Into the Pod

When a Pod is created, the ServiceAccount admission controller adds a projected volume named `kube-api-access-xxxxx` and mounts it in every container at `/var/run/secrets/kubernetes.io/serviceaccount`. The kubelet on the node then fills it in.

![How a token reaches a Pod, in two rows. Top row: the Pod is created and names its ServiceAccount, then admission adds the token volume, then the kubelet starts the Pod. Bottom row, highlighted: the kubelet calls TokenRequest to ask for a token, the API server returns a signed JWT bound to the Pod, and the token file is mounted in the Pod, shown in black as the final outcome.](../images/kubernetes-service-accounts/1796028880308-322841491.png)

*The token is minted for this one Pod and written into it by the kubelet.*

```bash
kubectl get pod invoice-pdf-6d9c7b8f4-x2klp -n reports -o yaml
```

*Look for the volumes section of the Pod spec.*

```yaml
volumes:
  - name: kube-api-access-7xk2p
    projected:
      defaultMode: 420
      sources:
        - serviceAccountToken:
            expirationSeconds: 3607
            path: token
        - configMap:
            name: kube-root-ca.crt
            items:
              - key: ca.crt
                path: ca.crt
        - downwardAPI:
            items:
              - fieldRef:
                  apiVersion: v1
                  fieldPath: metadata.namespace
                path: namespace
```

*The volume that admission added. You never write this yourself.*

- **token:** a JWT signed by the API server. The kubelet requests it through the `TokenRequest` API with a lifetime of about an hour and replaces the file before it runs out. Official client libraries reread it automatically.
- **ca.crt:** the cluster CA certificate, so the app can verify it is really talking to the API server.
- **namespace:** the Pod's own namespace, handy for building API URLs.

The key word is **bound**. The token carries the Pod's name and UID inside it. Once that Pod is deleted, the API server rejects the token even if someone copied it out. The old Secret based tokens never expired and were not tied to any Pod, which is why they are now discouraged.

---

## 4. What the API Server Does With the Token

This is roughly what the attacker ran inside the compromised container. Any process in the Pod can do it.

```bash
SA=/var/run/secrets/kubernetes.io/serviceaccount
TOKEN=$(cat "$SA/token")
NS=$(cat "$SA/namespace")
curl -s --cacert "$SA/ca.crt" \
  -H "Authorization: Bearer $TOKEN" \
  "https://kubernetes.default.svc/api/v1/namespaces/$NS/secrets"
```

*Calling the API server from inside a Pod with the mounted token.*

![Path of one API request. Top row: the app reads the token file, sends an HTTPS request with a Bearer token header, and the authentication step checks that the token is valid and the Pod is still alive. Below that, highlighted, the RBAC check asks whether any binding allows the action. It leads to two outcomes side by side: allowed, a 200 OK with data, shown in black, or denied, a 403 Forbidden, shown in grey.](../images/kubernetes-service-accounts/1796028881806-396644170.png)

*Authentication proves who the Pod is. RBAC decides what it may do.*

After the fix, with a dedicated ServiceAccount and no extra bindings, the same request is refused. This is the real response body from the API server:

```plaintext
{
  "kind": "Status",
  "apiVersion": "v1",
  "metadata": {},
  "status": "Failure",
  "message": "secrets is forbidden: User \"system:serviceaccount:reports:report-reader\" cannot list resource \"secrets\" in API group \"\" in the namespace \"reports\"",
  "reason": "Forbidden",
  "details": {
    "kind": "secrets"
  },
  "code": 403
}
```

---

## 5. Creating a Dedicated ServiceAccount

The rule is simple: one ServiceAccount per application, with only the permissions that application needs. Most web apps need no API access at all.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: report-reader
  namespace: reports
automountServiceAccountToken: true
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-pdf
  namespace: reports
spec:
  replicas: 3
  selector:
    matchLabels:
      app: invoice-pdf
  template:
    metadata:
      labels:
        app: invoice-pdf
    spec:
      serviceAccountName: report-reader
      containers:
        - name: app
          image: registry.example.com/invoice-pdf:2.4.1
          ports:
            - containerPort: 8080
```

*serviceAccountName sits in the Pod template. Changing it rolls out new Pods, because a running Pod's ServiceAccount cannot be changed.*

The invoice service only needs to read one ConfigMap of report settings. So it gets a Role that names that single ConfigMap, and a RoleBinding that links the Role to the ServiceAccount. Roles and bindings get their own topics next; for now, notice how narrow this is.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: read-report-config
  namespace: reports
rules:
  - apiGroups: [""]
    resources: ["configmaps"]
    resourceNames: ["report-settings"]
    verbs: ["get", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: report-reader-config
  namespace: reports
subjects:
  - kind: ServiceAccount
    name: report-reader
    namespace: reports
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: read-report-config
```

#### Test before you trust it

```bash
kubectl auth can-i get configmaps/report-settings -n reports --as=system:serviceaccount:reports:report-reader
kubectl auth can-i list secrets -n reports --as=system:serviceaccount:reports:report-reader
```

*The --as flag impersonates the ServiceAccount. You need impersonation rights, which cluster admins have.*

```plaintext
yes
no
```

#### Switch the token off where it is not needed

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: default
  namespace: reports
automountServiceAccountToken: false
---
apiVersion: v1
kind: Pod
metadata:
  name: static-site
  namespace: reports
spec:
  automountServiceAccountToken: false
  containers:
    - name: web
      image: nginx:1.27
```

*The setting works on the ServiceAccount and on the Pod. If both are set, the Pod spec wins.*

---

## 6. Tokens Outside Pods and Cloud Identity

Sometimes a program outside the cluster needs a ServiceAccount token, such as a deploy step in a CI pipeline. Use a short lived token instead of a Secret that lives forever.

```bash
kubectl create serviceaccount ci-deployer -n reports
kubectl create token ci-deployer -n reports --duration=30m
```

*kubectl create token prints a fresh JWT. The cluster can cap the maximum duration.*

ServiceAccounts also carry two other useful things. `imagePullSecrets` on a ServiceAccount are added to every Pod that uses it, so private registry credentials are not repeated in every manifest. And on managed clouds, a ServiceAccount can be linked to a cloud identity, so a Pod gets cloud permissions with no access keys stored anywhere.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: report-reader
  namespace: reports
  annotations:
    eks.amazonaws.com/role-arn: arn:aws:iam::111122223333:role/reports-s3-reader
imagePullSecrets:
  - name: private-registry-creds
```

*IAM roles for service accounts (IRSA) on EKS, plus a registry pull secret.*

| Need | Use this | Notes |
|---|---|---|
| App calls the Kubernetes API | Dedicated ServiceAccount plus Role | Projected token, bound to the Pod |
| App never calls the API | automountServiceAccountToken: false | Removes the token file completely |
| CI job outside the cluster | kubectl create token with --duration | Better still, OIDC federation from the CI system |
| Pod needs AWS access on EKS | EKS Pod Identity or IRSA | IRSA uses the eks.amazonaws.com/role-arn annotation |
| Pod needs Google Cloud access on GKE | Workload Identity Federation for GKE | Grant IAM to the ServiceAccount principal |
| Pod needs Azure access on AKS | Microsoft Entra Workload ID | Annotation azure.workload.identity/client-id |
| Private registry images | imagePullSecrets on the ServiceAccount | Every Pod using it gets the pull secret |

---

## 7. Vanya's Incident, Fixed Properly

After the keys were rotated, Vanya wrote a small audit script to see how big the problem really was across the cluster. It needs kubectl and jq.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Pods running as the default ServiceAccount:"
kubectl get pods -A -o jsonpath='{range .items[*]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.spec.serviceAccountName}{"\n"}{end}' \
  | awk -F'\t' '$3 == "default"'

echo
echo "Bindings that grant anything to a default ServiceAccount:"
kubectl get rolebindings,clusterrolebindings -A -o json \
  | jq -r '.items[] | select(any(.subjects[]?; .kind == "ServiceAccount" and .name == "default")) | "\(.metadata.namespace // "cluster")\t\(.metadata.name)\t\(.roleRef.kind)/\(.roleRef.name)"'
```

*audit-sa.sh: which Pods share the default identity, and which bindings give it power.*

```plaintext
Pods running as the default ServiceAccount:
reports	invoice-pdf-6d9c7b8f4-x2klp	default
reports	settlement-sync-58f7d9c6b-q4wzn	default
orders	label-printer-7b9f5d6c8-m8tjr	default
...

Bindings that grant anything to a default ServiceAccount:
reports	default-edit	ClusterRole/edit
```

*A trimmed version of what Vanya saw: 118 Pods on default, and one dangerous binding.*

1. **Remove the shortcut:** delete the `default-edit` RoleBinding so the default ServiceAccount has no extra rights.
2. **Give each app its own identity:** create a ServiceAccount per Deployment and set `serviceAccountName` in every Pod template.
3. **Grant only what is used:** `report-reader` gets read access to one ConfigMap; the migration Job gets its own account with exactly what it needs.
4. **Switch tokens off by default:** set `automountServiceAccountToken: false` on every `default` ServiceAccount and on apps that never call the API.
5. **Verify:** run `kubectl auth can-i --list` with `--as` for each new ServiceAccount and keep the output in the pull request.
6. **Keep it fixed:** rerun the audit script in CI every night and fail the job if a binding to `default` appears.

> 💡 **What changed**
> 
> The next month a scanner found another library bug, this time in the label printer. The container was patched within the day, but even before that, there was no token in it to steal. The blast radius of one bad image went from 27 Secrets to zero API access.

---

## 8. Common Myths

**✅ Pros**

- Reality: every Pod has a ServiceAccount, and if you do not choose one, it gets default.
- Reality: a ServiceAccount has no rights until a RoleBinding or ClusterRoleBinding grants them.
- Reality: projected tokens are bound to the Pod and rejected once the Pod is deleted.
- Reality: ServiceAccounts can be used by CI jobs and scripts too, through kubectl create token.

**❌ Cons**

- Myth: a Pod without serviceAccountName has no identity.
- Myth: creating a ServiceAccount automatically gives it access to its namespace.
- Myth: a token copied out of a Pod works forever.
- Myth: ServiceAccounts are only for Pods running inside the cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Binding roles to the default ServiceAccount | Every Pod in the namespace inherits the rights | Create a dedicated ServiceAccount per app |
| Leaving the token mounted in every Pod | Any code execution bug hands out an API credential | Set automountServiceAccountToken: false unless needed |
| Creating legacy token Secrets for CI | A credential that never expires leaks into logs and laptops | Use kubectl create token or OIDC federation |
| Granting cluster-admin to make an error go away | One compromised Pod controls the whole cluster | Read the 403 message and grant that one verb |
| Storing cloud access keys as Secrets | Long lived keys to rotate and leak | Use IRSA, Pod Identity or Workload Identity |
| Assuming same name means same account | Bindings in one namespace do not apply in another | Always include the namespace in the subject |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a ServiceAccount? | Namespaced identity for workloads, username format, used as an RBAC subject |
| What happens if a Pod does not set one? | Admission assigns default, which should hold no extra rights |
| Where is the token and how long does it live? | Projected volume at /var/run/secrets/kubernetes.io/serviceaccount, short lived, refreshed by kubelet, bound to the Pod |
| How do you stop a Pod getting a token? | automountServiceAccountToken: false on the Pod or ServiceAccount, Pod wins |
| How does a Pod get AWS or GCP permissions safely? | Link the ServiceAccount to a cloud identity: IRSA or Pod Identity, Workload Identity Federation |

#### A weak answer and a strong one

> A ServiceAccount is like a user account for Pods. You create one and give it to the Pod so it can access things.

> A ServiceAccount is a namespaced identity for workloads, seen by the API server as system:serviceaccount:namespace:name. Pods that do not set one get default. The kubelet mounts a short lived token bound to the Pod, and RBAC decides what it can do. I give each app its own account, switch off automount where the API is not used, and use IRSA instead of AWS keys. In one cluster I found an edit binding on a default account and removed it after an incident.

Interviewers often follow up with "how would you find Pods using default?", so keep the jsonpath query from section 7 ready.

---

## 11. Try This Today

Use a free local cluster with kind or minikube. It takes about 20 minutes.

- **Create a cluster:** `kind create cluster`, then `kubectl create namespace lab`.
- **See the default:** `kubectl run probe -n lab --image=nginx:1.27`, then `kubectl get pod probe -n lab -o jsonpath='{.spec.serviceAccountName}'`.
- **Look inside:** `kubectl exec -n lab probe -- ls /var/run/secrets/kubernetes.io/serviceaccount` and find the three files.
- **Get a 403:** use the in Pod curl from section 4 and read the forbidden message with the full username.
- **Fix it properly:** create a ServiceAccount and a Role that allows `get` on one ConfigMap, bind them, and confirm with `kubectl auth can-i --as`.
- **Switch it off:** run a Pod with `automountServiceAccountToken: false` and check that the folder is gone.

---

## 12. Key Takeaways

- A ServiceAccount is a namespaced identity for workloads, named system:serviceaccount:namespace:name.
- Every namespace has a default ServiceAccount, and any Pod that does not choose one runs as it.
- The kubelet mounts a short lived, Pod bound token through a projected volume; old Secret tokens are legacy.
- Authentication proves who the Pod is, and RBAC bindings decide what it may do.
- Give each app its own ServiceAccount, grant the minimum, and turn off automount where the API is not used.
- Next up is **Roles**, which shows how to write the rules that say exactly which verbs a ServiceAccount or user may use on which resources.
