# Service Accounts

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-service-accounts

Nitya was an SRE at a fashion ecommerce company in Bengaluru. Six weeks before the Diwali sale, the company hired an outside firm for a penetration test of the OpenShift platform, which ran 31 services across four production projects. On day two the testers sent a one line message: "We have your payment gateway key."

The path was short. The reports service had a template injection bug that let the testers run commands inside its pod. The pod used the `default` service account, and eight months earlier someone had bound `default` to the `edit` role so a sidecar could read a ConfigMap. With the token sitting in every pod, the testers listed all Secrets in `orders-prod`. A count afterwards showed 48 pods running as `default`, plus a Jenkins token created in 2024 that never expired and had been pasted into four different places. Nitya had six weeks to shrink all of it.

![Map of this topic. A black header node reads Service Accounts. It points to six parts in two rows. Identity for workloads, not for people. Least privilege, one account per app. Built in accounts, default, builder and deployer. Tokens and SCCs, short lived and scoped. How pods get tokens, projected, bound and rotated. And Nitya's fix, 48 pods on default.](../images/openshift-service-accounts/1796024597880-225124946.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Service Account Is

> 💡 **In one line**
> 
> A service account is an identity for software, not for a person, that pods, pipelines and tools use to authenticate to the OpenShift API, and it can do exactly what its role bindings allow and nothing more.

When you log in with `oc login`, you are a user from the cluster's identity provider. A pod has no password and no browser, so it needs another kind of identity. That is the service account: a namespaced object with a name like `reports-api`, which the API server sees as the user `system:serviceaccount:orders-prod:reports-api`.

- **Namespaced:** it lives in one project, though role bindings can give it access elsewhere.
- **Grouped automatically:** every service account belongs to `system:serviceaccounts` and `system:serviceaccounts:<project>`, so binding a role to a group can quietly reach many accounts.
- **Powerless by default:** a fresh service account can do almost nothing until you bind a role to it.

The security idea is the same as for people: every identity should have only the rights it needs, and its credentials should be short lived.

---

## 2. The Built In Service Accounts

Every new OpenShift project gets service accounts and role bindings created for it. Here they are as Nitya saw them in `orders-prod`.

```bash
oc get serviceaccounts -n orders-prod
oc get rolebindings -n orders-prod -o wide
```

```plaintext
NAME          SECRETS   AGE
builder       1         412d
default       1         412d
deployer      1         412d
reports-api   1         203d

NAME                    ROLE                                 AGE    USERS   GROUPS                               SERVICEACCOUNTS
admin                   ClusterRole/admin                    412d   nitya
edit-default            ClusterRole/edit                     203d                                        orders-prod/default
system:deployers        ClusterRole/system:deployer          412d                                        orders-prod/deployer
system:image-builders   ClusterRole/system:image-builder     412d                                        orders-prod/builder
system:image-pullers    ClusterRole/system:image-puller      412d           system:serviceaccounts:orders-prod
```

The `SECRETS` column counts Secrets linked to each account, usually the image pull secret OpenShift creates so pods can pull from the internal registry. The line that should worry you is `edit-default`.

| Account | Used by | Default rights | Security note |
|---|---|---|---|
| default | Every pod that names no account | Almost none | Never bind roles to it; every pod inherits them |
| builder | Build pods | Push to the internal registry | Leave it alone unless builds need more |
| deployer | DeploymentConfig deployer pods | Manage pods and replication controllers | Only relevant if you still use DeploymentConfigs |
| Your own, for example reports-api | Pods that set serviceAccountName | Nothing until you bind a role | One per workload, rights matched to its job |

---

## 3. How a Pod Gets Its Token

Unless told otherwise, every pod gets a token for its service account mounted at `/var/run/secrets/kubernetes.io/serviceaccount/`. On current OpenShift 4 releases this is a **bound service account token**: the kubelet requests it from the API server through a projected volume. The token is tied to that pod, has an audience and an expiry, and the kubelet refreshes it before it runs out. When the pod is deleted, the token stops working.

![How a pod gets its token, top to bottom. A yellow node, the ServiceAccount named in the pod spec. Then a white node, the kubelet asks the API server for a token. Then a white node, bound token, tied to the pod and expiring. Then a white node, projected volume with token, ca.crt and namespace files. Finally a black node, the container reads the token file.](../images/openshift-service-accounts/1796024599224-635742942.png)

*Tokens are requested per pod and refreshed by the kubelet. No long lived Secret is involved.*

Older clusters created a long lived token Secret for every service account. Those tokens never expired and survived pod deletion, which is why they show up in breach reports. Newer OpenShift releases stopped generating them automatically. If you still find Secrets of type `kubernetes.io/service-account-token` in a project, check who created them and why.

```bash
oc get secrets -n orders-prod --field-selector type=kubernetes.io/service-account-token
```

```plaintext
NAME                  TYPE                                  DATA   AGE
jenkins-token-legacy  kubernetes.io/service-account-token   4      731d
```

---

## 4. What a Stolen Token Can Do

To understand the risk, look at it the way the testers did. From a shell inside a pod, the token file is all you need to call the API. On the fixed cluster, the sidecar pod runs as its own account, `sidecar-reader`, which may only read one ConfigMap. The result looks like this.

```bash
TOKEN=$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)
curl -s --cacert /var/run/secrets/kubernetes.io/serviceaccount/ca.crt \
  -H "Authorization: Bearer $TOKEN" \
  https://kubernetes.default.svc/api/v1/namespaces/orders-prod/secrets
```

*Run inside a pod that still mounts a token. The API server is always reachable at kubernetes.default.svc.*

```plaintext
{
  "kind": "Status",
  "apiVersion": "v1",
  "metadata": {},
  "status": "Failure",
  "message": "secrets is forbidden: User \"system:serviceaccount:orders-prod:sidecar-reader\" cannot list resource \"secrets\" in API group \"\" in the namespace \"orders-prod\"",
  "reason": "Forbidden",
  "details": {
    "kind": "secrets"
  },
  "code": 403
}
```

Before the fix, the same call returned every Secret in the project. The token was never the problem on its own. The role binding decided how far the damage could go.

![The blast radius of a stolen token, top to bottom. A grey node, a bug in the app lets an attacker run commands. Then a white node, the attacker looks for the token inside the pod. Then a white node, tries the API as the pod's account. This splits into two outcomes. A grey node, default bound to edit, reads every Secret. And a yellow node, its own account with no token mounted, nothing to steal, which leads to a black node, the blast radius stays inside the app.](../images/openshift-service-accounts/1796024600261-451110947.png)

*The same bug has two very different outcomes depending on the account the pod runs as.*

---

## 5. Least Privilege: One Account per Workload

The fix pattern is simple. Each workload gets its own service account. If the app never calls the API, it gets no token at all. If it does, it gets a Role with only the verbs it needs.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: reports-api
  namespace: orders-prod
automountServiceAccountToken: false
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: release-bot
  namespace: orders-prod
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: rollout-only
  namespace: orders-prod
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "patch"]
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: release-bot-rollout
  namespace: orders-prod
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: rollout-only
subjects:
  - kind: ServiceAccount
    name: release-bot
    namespace: orders-prod
```

*`reports-api` never talks to the API, so it gets no token. `release-bot` may only read and patch Deployments and read pods in one project.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reports-api
  namespace: orders-prod
spec:
  replicas: 2
  selector:
    matchLabels:
      app: reports-api
  template:
    metadata:
      labels:
        app: reports-api
    spec:
      serviceAccountName: reports-api
      automountServiceAccountToken: false
      containers:
        - name: reports-api
          image: quay.example.in/orders/reports-api:1.9.4
          ports:
            - containerPort: 8080
```

*The pod names its account and turns off the token mount. Setting it on both the account and the pod makes the intent clear.*

Always check the result instead of trusting the YAML.

```bash
oc auth can-i --list -n orders-prod --as=system:serviceaccount:orders-prod:release-bot | grep -E 'deployments|pods|secrets'
oc auth can-i get secrets -n orders-prod --as=system:serviceaccount:orders-prod:release-bot
```

```plaintext
deployments.apps   []   []   [get list patch]
pods               []   []   [get list]
no
```

> **Note**
> 
> A wildcard is the quickest way to undo all of this. A rule with resources set to "*" or verbs set to "*" quietly includes Secrets and role bindings. Write the list out, even when it is long.

---

## 6. Tokens for Tools Outside the Cluster

Jenkins, GitHub Actions or a script on a VM also need to call the cluster. Give them a service account too, but hand out short lived tokens instead of a Secret that lives forever.

```bash
oc create token release-bot -n orders-prod --duration=1h > /tmp/release-bot.token
jq -c -R 'split(".")[1] | gsub("-";"+") | gsub("_";"/") | @base64d | fromjson | {sub, aud, iss, expires: (.exp | todate)}' /tmp/release-bot.token
```

*`oc create token` uses the TokenRequest API. The second line decodes the token's payload, which is readable by anyone who holds it, so never treat it as private data.*

```plaintext
{"sub":"system:serviceaccount:orders-prod:release-bot","aud":["https://kubernetes.default.svc"],"iss":"https://kubernetes.default.svc","expires":"2026-11-30T11:42:10Z"}
```

| Option | Lifetime | Use it for | Risk |
|---|---|---|---|
| Projected token in a pod | Short, auto refreshed | Apps inside the cluster | Low, dies with the pod |
| oc create token | You choose, for example 1h | A pipeline run, a one off script | Low if the duration is short |
| Legacy token Secret | Never expires | Only tools that cannot refresh | High, must be rotated by hand |
| Personal user token | Ties work to one person | Nothing automated | Breaks when the person leaves |

---

## 7. Service Accounts and SCCs

In OpenShift, Security Context Constraints decide what a pod may do on the node: run as root, use host paths, add capabilities. Pods normally get `restricted-v2`. To allow more, you grant an SCC to the pod's service account, which is one more reason never to share accounts between apps.

```bash
oc adm policy add-scc-to-user anyuid -z legacy-billing -n orders-prod
oc get pod -n orders-prod -l app=legacy-billing -o jsonpath='{.items[0].metadata.annotations.openshift\.io/scc}{"\n"}'
```

*`-z` means a service account in the given project. The second command shows which SCC admitted the pod.*

```plaintext
clusterrole.rbac.authorization.k8s.io/system:openshift:scc:anyuid added: "legacy-billing"
anyuid
```

If that grant had gone to `default`, every pod in the project without its own account could run as root. Grant extra SCCs only to a dedicated account, and write down why.

---

## 8. Nitya's Fix, Step by Step

1. **Remove the dangerous binding:** `oc delete rolebinding edit-default -n orders-prod`, then rotate the payment gateway key, because the testers had read it.
2. **Give every workload its own account:** 31 services got 31 accounts, and the 48 pods on `default` moved over in two sprints.
3. **Turn off tokens where unused:** 26 of the 31 services never called the API, so they set `automountServiceAccountToken: false`.
4. **Scope the rest:** the five that needed the API got Roles listing exact verbs, checked with `oc auth can-i --list`.
5. **Retire the legacy token:** Jenkins switched to `oc create token release-bot --duration=1h` at the start of each job, and `jenkins-token-legacy` was deleted.
6. **Keep it fixed:** a weekly check listed any pod running as `default` and any binding to it.

```bash
oc get pods -A -o jsonpath='{range .items[?(@.spec.serviceAccountName=="default")]}{.metadata.namespace}{"/"}{.metadata.name}{"\n"}{end}' | grep -vE '^(openshift|kube)'
```

*Lists every application pod still running as the default account.*

> 💡 **What changed**
> 
> The testers came back for a retest a week before Diwali. They found the same template bug, which the developers had not fixed yet, and got a shell in the reports pod again. This time there was no token file to read and nothing to pivot to. The finding dropped from critical to medium, and the sale ran without a security incident.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a service account's power is whatever its role bindings say, and default is shared by every pod that names nothing.
- Reality: bound tokens expire and die with the pod, so stealing one is far less useful.
- Reality: most apps never call the API and should run with no token mounted.
- Reality: an SCC granted to an account applies to every pod that uses it.

**❌ Cons**

- Myth: the default service account is harmless, so binding a role to it is fine.
- Myth: a token is a token, so short lived ones are not worth the effort.
- Myth: every pod needs a service account token to run.
- Myth: granting anyuid to one account only affects one pod.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Binding edit to default | Every pod in the project gets edit | Create a dedicated account with a narrow Role |
| Sharing one account across apps | One bug exposes every app's rights | One account per workload |
| Using wildcards in Roles | Secrets and RBAC come along silently | List resources and verbs explicitly |
| Long lived token Secrets for CI | Leaked tokens work for years | oc create token with a short duration |
| Granting SCCs to default | Any pod can run as root | Grant only to a dedicated account |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a service account? | Identity for workloads, namespaced, system:serviceaccount:ns:name, rights only from bindings |
| How does a pod get its token? | Projected bound token, audience and expiry, refreshed by the kubelet |
| How do you limit a stolen token? | Own account per app, no token if unused, narrow Role |
| How should CI authenticate? | Dedicated account, oc create token with a short duration, no legacy Secret |
| How do SCCs relate to accounts? | SCCs are granted to accounts, so pods inherit them through serviceAccountName |

#### A weak answer and a strong one

> A service account is like a user for pods. You give it admin or edit so the app works and use its token in Jenkins.

> A service account is a namespaced identity for workloads. Pods get a bound token through a projected volume that expires and is tied to the pod. I give each app its own account, turn off the token when the app never calls the API, and bind a Role with exact verbs, then check it with oc auth can-i --list. For CI I issue a one hour token per run with oc create token instead of a long lived Secret. In a pentest I once saw default bound to edit, and that one binding exposed every Secret in the project.

The strong answer explains the mechanism, shows least privilege in practice and ties it to a real attack path.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **Look:** run `oc get sa` and `oc get rolebindings -o wide` in your project and note which accounts have roles.
- **Peek inside:** start a pod with `oc run probe --image=registry.access.redhat.com/ubi9/ubi-minimal --command -- sleep 3600`, then `oc exec probe -- ls /var/run/secrets/kubernetes.io/serviceaccount`.
- **Call the API:** from that pod, run the curl command from section 4 against `pods` and read the 403 message.
- **Scope it:** create an account with a Role that allows only `get` on pods, bind it and check with `oc auth can-i --list --token="$(oc create token <name>)"`, which needs no impersonation rights.
- **Short token:** run `oc create token <name> --duration=10m` and decode it with the jq command to see the expiry.

---

## 12. Key Takeaways

- A service account is the identity a pod or pipeline uses, and it can do only what its role bindings allow.
- Never bind roles or SCCs to default, because every pod without its own account inherits them.
- Pods get bound, expiring tokens through a projected volume; turn the mount off when the app never calls the API.
- Give CI short lived tokens with oc create token and delete legacy token Secrets.
- Check real rights with oc auth can-i --list instead of trusting YAML.
- Next up is **Image security**, which covers where your container images come from, how to scan them and how to stop untrusted images from running.
