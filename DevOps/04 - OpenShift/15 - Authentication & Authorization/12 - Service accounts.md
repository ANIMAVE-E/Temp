# Service accounts

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-service-accounts-2

Yash was a platform engineer at a logistics company in Pune that ran its rider app and warehouse systems on an OpenShift cluster. Every night at 1 AM a Jenkins job on a separate VM deployed 14 microservices to production. The job logged in to OpenShift with a token Yash had copied from the web console using *Copy login command*, and that token belonged to Yash's own account, which had cluster admin rights.

For three weeks things looked fine. Then the deploy started failing three nights out of five with `error: You must be logged in to the server (Unauthorized)`. Each failure pushed the morning release back by about six hours, and the operations team in the Pune office started their day without the fixes they had been promised. During the same week the security team pulled the audit logs and asked a simple question: why does every production change at 1 AM show up as Yash, a person who was asleep? The answer to both problems was the same Kubernetes object, the **service account**.

![Map of this topic. A black header node reading Service accounts points to six parts. What it is, an identity for software. Default accounts, builder, deployer and default. Tokens, short lived and projected. Giving it access, roles and SCCs. CI pipeline setup, Yash's Jenkins fix. Interview questions, what they really ask.](../images/openshift-service-accounts-2/1796024004796-92233756.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Service Account Is

> 💡 **In one line**
> 
> A service account is a namespaced identity for software, not for people, that pods and automation tools use to authenticate to the OpenShift API, and that you grant permissions to with normal RBAC roles.

OpenShift has two kinds of identities. **Users** are people who log in through an identity provider such as LDAP, GitHub or an OpenID Connect server. **Service accounts** are created inside a project, live as a `ServiceAccount` object in that namespace, and are meant for programs: a pod that reads ConfigMaps, an operator that creates resources, or a CI tool that rolls out a new image.

Every service account has a full username in a fixed format: `system:serviceaccount:<project>:<name>`. It is also a member of two groups automatically: `system:serviceaccounts` (every service account in the cluster) and `system:serviceaccounts:<project>` (every service account in that project). These names are what you see in audit logs and what you use with `--as` when you test permissions.

> A user answers the question "which person did this?" A service account answers "which program did this?"

---

## 2. The Default Service Accounts in Every Project

When you create a project, OpenShift creates service accounts for you. On a cluster with the Build and DeploymentConfig capabilities enabled, which is the usual setup, you get three.

| Service account | Used by | Permissions it gets | Should you use it for your app? |
|---|---|---|---|
| default | Every pod that does not name a service account | Pull images from the project in the internal registry | Only if the app never calls the API |
| builder | Build pods from BuildConfigs | Push images to the project's image streams (system:image-builder) | No, leave it for builds |
| deployer | Deployer pods of DeploymentConfigs | Manage replication controllers (system:deployer) | No, leave it for DeploymentConfigs |

The `default` account can pull images and little else. That is good, because any pod that forgets to set a service account lands on it. The common mistake is granting `edit` to `default` to make one app work, which silently gives the same rights to every other pod in the project.

---

## 3. Creating a Service Account and Giving It Access

Creating a service account takes one command. On its own it can do almost nothing; permissions come from role bindings. The outputs below are from an OpenShift 4.18 cluster; your ages and server name will differ.

```bash
oc project payments
oc create serviceaccount ci-deployer
oc get serviceaccounts
```

*`oc create serviceaccount` (short form `oc create sa`) creates the object in the current project.*

```plaintext
Now using project "payments" on server "https://api.prod.example.in:6443".
serviceaccount/ci-deployer created
NAME          SECRETS   AGE
builder       1         212d
ci-deployer   1         4s
default       1         212d
deployer      1         212d
```

The `SECRETS` column shows 1 because OpenShift adds an image pull secret for the internal registry to each service account. Since OpenShift 4.16 the cluster no longer creates a long lived API token secret for new service accounts, so do not go looking for one.

#### Bind a role with -z

```bash
oc policy add-role-to-user edit -z ci-deployer -n payments
oc auth can-i create deployments -n payments --as=system:serviceaccount:payments:ci-deployer
oc auth can-i delete namespaces --as=system:serviceaccount:payments:ci-deployer
```

*`-z` means "service account in this project". `oc auth can-i` with `--as` checks the result without needing the token.*

```plaintext
clusterrole.rbac.authorization.k8s.io/edit added: "ci-deployer"
yes
no
```

- **add-role-to-user edit -z:** creates a RoleBinding in `payments` binding the `edit` ClusterRole to the account. Edit manages deployments and config maps but cannot change RBAC.
- **--as:** impersonates the account so you test exactly what it may do.
- **The second check:** returns *no*. A deploy bot has no business deleting namespaces.

> **Note**
> 
> Use the narrowest role that works. If a pipeline only updates images and waits for rollouts, a custom Role with get, list, watch and patch on deployments is tighter than edit. RBAC, Roles and RoleBindings each have their own topic earlier in this module.

---

## 4. How a Pod Uses Its Service Account

Every pod runs as exactly one service account, set with `serviceAccountName`. The kubelet requests a token for it through the TokenRequest API and mounts it as a projected volume. The token is bound to the pod, has an expiry, and is refreshed by the kubelet. Delete the pod and the token stops working.

![How a pod uses its service account. Three rows of two steps. First row: the pod spec names the payment-api account, then the kubelet asks the TokenRequest API for a token. Second row, both yellow: the projected token is mounted and rotated hourly, then the API server verifies its signature. Third row: the RBAC check looks at roles bound to the account, and the result, shown in black, is allowed or 403, logged under the account's name.](../images/openshift-service-accounts-2/1796024005849-920744183.png)

*The token never sits in a Secret. It is minted for one pod, mounted and refreshed by the kubelet.*

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: payment-api
  namespace: payments
automountServiceAccountToken: false
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payment-api
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payment-api
  template:
    metadata:
      labels:
        app: payment-api
    spec:
      serviceAccountName: payment-api
      automountServiceAccountToken: true
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/payments/payment-api:2.4.1
          ports:
            - containerPort: 8080
```

*A dedicated account for the app. Token mounting is off by default on the account and switched on only in the pod that needs it.*

With `automountServiceAccountToken: false` on the ServiceAccount, pods get no token unless the pod spec turns it back on. Most web apps never call the Kubernetes API, so an attacker with a shell in such a container finds no token to steal.

```bash
oc exec deploy/payment-api -- ls /var/run/secrets/kubernetes.io/serviceaccount/
oc get pod -l app=payment-api -o jsonpath='{.items[0].metadata.annotations.openshift\.io/scc}{"\n"}'
```

*List what the kubelet mounted, then read which Security Context Constraint admitted the pod.*

```plaintext
ca.crt
namespace
service-ca.crt
token
restricted-v2
```

Besides the token you get the cluster CA, the namespace and `service-ca.crt`, which OpenShift adds so apps trust certificates from the cluster's service CA. The `restricted-v2` annotation matters too: Security Context Constraints are checked against the pod's service account. If an app truly needs another SCC, grant it to that one account, for example `oc adm policy add-scc-to-user nonroot-v2 -z payment-api`, never to `default`.

---

## 5. Tokens for Tools Outside the Cluster

Jenkins on a VM has no kubelet to mint tokens for it. Before picking a token type, decide who is calling.

![Decision diagram. A black header asks who needs API access. Three branches below it. An app inside the cluster, a pod talking to the API, leads to its own service account with a projected token and no secret. A CI tool outside, such as Jenkins on a VM, leads to a dedicated account with a scoped role and a rotated token. A human, an engineer at a laptop, leads to a personal login through the identity provider. The three outcomes are yellow.](../images/openshift-service-accounts-2/1796024007027-175110437.png)

*Service accounts are for programs. People always log in as themselves.*

#### Option 1: short lived tokens with oc create token

```bash
TOKEN=$(oc create token ci-deployer -n payments --duration=2h)
oc whoami --token="$TOKEN" --server=https://api.prod.example.in:6443
```

*Requests a token for the service account that expires in two hours, then checks who the token belongs to.*

```plaintext
system:serviceaccount:payments:ci-deployer
```

This is the safest choice when a trusted helper can run `oc create token` just before the job. The API server may cap the duration, so check the expiry you actually got.

#### Option 2: a token Secret you create on purpose

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: ci-deployer-token
  namespace: payments
  annotations:
    kubernetes.io/service-account.name: ci-deployer
type: kubernetes.io/service-account-token
```

*OpenShift fills in the token, CA and namespace keys after you create this Secret. The token does not expire until the Secret is deleted.*

This is a long lived credential, so treat it like a password. Store it only in your CI secret store, rotate it on a schedule by deleting and recreating the Secret, and keep the role bound to the account as small as possible.

> 💡 **Why not a user token?**
> 
> An OAuth token from *Copy login command* belongs to a person and, with default settings, expires 24 hours after it was issued. Yash's nightly job failed whenever the copied token was more than a day old. A service account token is tied to a program, has an expiry you choose, and shows the program's name in the audit log.

---

## 6. Yash's Pipeline, Fixed Properly

Here is what Yash changed. The whole rework took one afternoon.

1. **Create the identity:** `oc create sa ci-deployer -n payments`, plus the same in the two other projects Jenkins deploys to.
2. **Grant only what is needed:** bind `edit` in each of the three projects and nothing at cluster level.
3. **Verify before trusting it:** run `oc auth can-i` with `--as` for create deployments (yes) and delete namespaces (no).
4. **Issue the credential:** create the `ci-deployer-token` Secret, copy the token once into the Jenkins credentials store as `OCP_SA_TOKEN`, and set a 90 day rotation reminder.
5. **Update the job:** replace the copied user token with the service account token in the deploy script.
6. **Remove the old access:** log out the old session with `oc logout` and stop using a personal account anywhere in automation.

```bash
#!/usr/bin/env bash
set -euo pipefail

API="https://api.prod.example.in:6443"
NS="payments"
TAG="${1:?usage: deploy.sh <image-tag>}"

oc login --token="${OCP_SA_TOKEN:?missing token}" --server="$API" >/dev/null
oc project "$NS" >/dev/null

for svc in payment-api ledger-worker refund-api; do
  oc set image "deployment/$svc" "$svc=quay.io/acme-logistics/$svc:$TAG"
  oc rollout status "deployment/$svc" --timeout=300s
done

oc whoami
```

*The Jenkins deploy step. It fails fast if the token or tag is missing, and ends by printing the identity it used.*

```plaintext
deployment.apps/payment-api image updated
Waiting for deployment "payment-api" rollout to finish: 1 of 3 updated replicas are available...
deployment "payment-api" successfully rolled out
deployment.apps/ledger-worker image updated
deployment "ledger-worker" successfully rolled out
deployment.apps/refund-api image updated
deployment "refund-api" successfully rolled out
system:serviceaccount:payments:ci-deployer
```

The next 30 nightly runs all passed. When the security team pulled the audit logs again, every 1 AM change showed `system:serviceaccount:payments:ci-deployer`, and Yash's personal account no longer appeared at night at all.

---

## 7. Common Myths

**✅ Pros**

- Reality: a new service account can do almost nothing until you bind a role to it.
- Reality: since OpenShift 4.16 new accounts get no long lived API token secret; pods use short lived projected tokens.
- Reality: service accounts belong to one project, so the same name in two projects means two separate identities.
- Reality: SCC access is checked against the pod's service account, so the account choice affects security too.

**❌ Cons**

- Myth: creating a service account gives it access to its project.
- Myth: every service account comes with a token Secret you can copy.
- Myth: a service account named ci-deployer works across the whole cluster.
- Myth: service accounts only matter for API calls, not for pod security.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting edit or anyuid to the default account | Every pod in the project silently gets the same power | Create one account per app and grant to it |
| Using a personal OAuth token in CI | Job breaks after 24 hours and audit logs blame a person | Use a dedicated service account token |
| Binding cluster-admin to a deploy bot | One leaked token can change the whole cluster | Bind edit or a custom Role in specific projects |
| Leaving token automount on for every pod | A compromised container hands out an API credential | Set automountServiceAccountToken to false unless needed |
| Forgetting -z in oc policy commands | The role is given to a user named ci-deployer, not the account | Use -z or the full system:serviceaccount name |

---

## 9. Interview Questions on This Topic

Service accounts come up in almost every OpenShift or Kubernetes interview, usually right after RBAC.

| Question | What a strong answer includes |
|---|---|
| What is a service account? | Namespaced identity for programs, username format, automatic groups |
| Which service accounts exist by default? | default, builder and deployer and what each one can do |
| How does a pod get its token? | TokenRequest API, projected volume, bound to the pod, auto refreshed |
| How should Jenkins outside the cluster authenticate? | Dedicated account, narrow role, short lived or rotated token, never a user token |
| How do SCCs relate to service accounts? | SCC use is checked for the pod's account; grant SCCs per account, not to default |

#### A weak answer and a strong one

> A service account is like a user for pods. You create it and give it permissions so the pod can work.

> A service account is a namespaced identity for software, shown as system:serviceaccount:project:name. It gets no rights until I bind a role, and I test that with oc auth can-i using --as. Pods get short lived projected tokens from the TokenRequest API, and I turn automount off for apps that never call the API. For an external Jenkins I moved a pipeline off a personal 24 hour token onto a dedicated account with edit in three projects, which fixed nightly failures and cleaned up our audit trail.

The strong answer covers identity, permissions and tokens, then ends with a real fix.

---

## 10. Try This Today

You can do all of this for free on the Red Hat Developer Sandbox or on OpenShift Local on your laptop. In the sandbox you only have rights inside your own projects, which is enough.

- **Create:** `oc create sa reader` in your project and run `oc get sa` to see the default accounts next to it.
- **Test before granting:** run `oc auth can-i list pods --as=system:serviceaccount:$(oc project -q):reader` and note the *no*.
- **Grant:** `oc policy add-role-to-user view -z reader`, then run the same check again and see *yes*.
- **Use a token:** `oc whoami --token=$(oc create token reader --duration=10m)` and read the identity it prints.
- **Clean up:** `oc delete sa reader` and confirm the role binding no longer lets anything through.

---

## 11. Key Takeaways

- A service account is an identity for programs, named system:serviceaccount:project:name, and it lives in one project.
- Every project has default, builder and deployer accounts; keep your apps off them and leave them weak.
- A new account has no rights until you bind a role; check with oc auth can-i and --as.
- Pods get short lived projected tokens; turn automount off for apps that never call the API.
- External tools need a dedicated account with a narrow role and a rotated token, never a person's login token.
- Next up is **User management**, which covers the human side: how OpenShift creates users and identities, and how to add, inspect and safely remove them.
