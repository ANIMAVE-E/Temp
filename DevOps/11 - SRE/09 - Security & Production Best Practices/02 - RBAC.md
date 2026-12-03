# RBAC

*SRE › Security & Production Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-rbac

Diya was an SRE at a logistics company in Bengaluru that ran three Amazon EKS clusters for 70 engineers. Access had grown the easy way. Every new joiner was added to one IAM role, and that role was mapped to `cluster-admin` on every cluster. Nobody minded, because things worked and nobody had broken anything yet.

Then one Thursday at 6:40 PM, an engineer finished testing in staging and ran `kubectl delete namespace notifications` to clean up. The terminal was still pointed at the production context. The namespace held the service that sent login OTPs by SMS and email. For 31 minutes about 18,000 users could not log in, and the support team got more than 2,000 complaints before the namespace was rebuilt from Git and the secrets were synced back.

In the review Diya ran one query. Of 70 engineers, 64 could delete any namespace in production, and the cluster had no way to tell a careful SRE from a tired developer. The engineer had made a small mistake. The access design had turned it into an outage.

![Map of this topic. A black header node, RBAC, points to six parts. Four building blocks: roles and bindings. Built in roles: view, edit and admin. Writing a Role: verbs on resources. On call elevation: Diya's deleted namespace. Testing access: kubectl auth can-i. Interview questions: what they really ask.](../images/sre-rbac/1796025541507-789079510.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RBAC Actually Is

> 💡 **In one line**
> 
> Role Based Access Control (RBAC) is a way of granting permissions to roles instead of to people, then binding people, groups or workloads to those roles, so every action on a system is allowed only if some role explicitly permits it.

Every RBAC system answers the same question: **can this subject do this verb on this resource?** A *subject* is a user, a group or a service account. A *verb* is an action such as get, list, create or delete. A *resource* is the thing being acted on, such as pods, deployments or secrets.

AWS IAM, Azure RBAC, Google Cloud IAM, Kubernetes and OpenShift all use this idea. This lesson focuses on Kubernetes, because that is where SREs most often feel the pain, but the thinking carries over to every cloud. Kubernetes RBAC is **allow only**: there are no deny rules, so anything not granted is refused.

---

## 2. How Kubernetes Decides: The Request Path

Every `kubectl` command becomes an HTTPS call to the API server. Before anything changes, the request passes through authentication and then authorization.

![Top to bottom request flow. A kubectl request to delete namespace notifications goes to authentication, which asks who is calling. Then RBAC authorization, highlighted in yellow, asks whether a binding allows this. If yes, the request is allowed and goes through admission and then to etcd. If no, the API server returns 403 Forbidden and nothing changes, shown in black.](../images/sre-rbac/1796025542216-434576703.png)

*Authentication says who you are. RBAC says what you may do.*

Kubernetes does not store users. Authentication comes from outside: client certificates, OIDC tokens from an identity provider, or cloud identities such as AWS IAM on EKS. RBAC only sees the resulting username and groups.

---

## 3. The Four Building Blocks

| Object | Scope | What it does | Typical use |
|---|---|---|---|
| Role | One namespace | Lists allowed verbs on resources | Developers on the payments namespace |
| ClusterRole | Whole cluster | Same, plus cluster wide resources like nodes | Read only for all namespaces, node access |
| RoleBinding | One namespace | Gives a Role or ClusterRole to subjects in that namespace | Bind the built in edit role to one team |
| ClusterRoleBinding | Whole cluster | Gives a ClusterRole to subjects everywhere | Platform admins, monitoring agents |

The useful trick is the third row. A RoleBinding can point to a ClusterRole, which lets you define a role once and grant it namespace by namespace. A ClusterRoleBinding is the risky one, because it applies to every namespace, including ones created next year.

---

## 4. Writing a Role and a RoleBinding

Diya's first new role was for developers on the notifications team. They needed to read pods and logs, and restart their own deployments during incidents. They did not need to delete anything.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: app-operator
  namespace: notifications
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log", "services", "configmaps"]
    verbs: ["get", "list", "watch"]
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "patch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: notifications-devs
  namespace: notifications
subjects:
  - kind: Group
    name: notifications-devs
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: app-operator
  apiGroup: rbac.authorization.k8s.io
```

*A Role with read access plus patch on deployments, bound to a group rather than to individual people.*

- **apiGroups:** the empty string means the core group (pods, services, configmaps). Deployments live in `apps`.
- **pods/log:** a subresource. Reading logs needs its own rule; access to pods alone is not enough.
- **patch on deployments:** this is what `kubectl rollout restart` uses, so the team can restart without being able to delete.
- **roleRef:** cannot be changed after the binding is created. To point at a different role, delete and recreate the binding.

---

## 5. Testing Access With kubectl auth can-i

Never assume a role works. Ask the API server. These commands run against any cluster; the outputs below are from an EKS 1.34 cluster after Diya's changes.

```bash
kubectl auth whoami
kubectl auth can-i delete namespaces
kubectl auth can-i patch deployments -n notifications
kubectl auth can-i delete deployments -n notifications
```

*whoami shows how the cluster sees you. can-i answers yes or no for one action.*

```plaintext
ATTRIBUTE                                           VALUE
Username                                            arn:aws:sts::123456789012:assumed-role/notifications-devs/riya
Groups                                              [notifications-devs system:authenticated]
Extra: arn                                          [arn:aws:sts::123456789012:assumed-role/notifications-devs/riya]
Extra: canonicalArn                                 [arn:aws:iam::123456789012:role/notifications-devs]
Extra: sessionName                                  [riya]
no
yes
no
```

Cluster admins can check someone else's access with impersonation, which is the fastest way to review a role before handing it out:

```bash
kubectl auth can-i --list -n notifications \
  --as=system:serviceaccount:notifications:deployer
```

*Lists every permission the deployer service account has in the namespace. Using --as needs the impersonate permission.*

```plaintext
Resources                                       Non-Resource URLs   Resource Names   Verbs
selfsubjectreviews.authentication.k8s.io        []                  []               [create]
selfsubjectaccessreviews.authorization.k8s.io   []                  []               [create]
selfsubjectrulesreviews.authorization.k8s.io    []                  []               [create]
deployments.apps                                []                  []               [get list watch patch]
configmaps                                      []                  []               [get list watch]
services                                        []                  []               [get list watch]
                                                [/api/*]            []               [get]
                                                [/healthz]          []               [get]
                                                [/version]          []               [get]
```

---

## 6. Built In Roles and Cloud Identities

Kubernetes ships four user facing ClusterRoles. Most teams should start with these before writing their own.

| ClusterRole | Can do | Cannot do |
|---|---|---|
| view | Read most objects in a namespace | Read Secrets, change anything |
| edit | Create, change and delete most objects, read Secrets | Change Roles or RoleBindings |
| admin | Everything in a namespace, including its RBAC | Change the namespace itself or its quotas |
| cluster-admin | Everything, everywhere | Nothing is off limits, which is the problem |

On EKS, Diya mapped IAM roles to Kubernetes access with **access entries**, which replace the old `aws-auth` ConfigMap. Access policies can be scoped to chosen namespaces:

```bash
aws eks create-access-entry \
  --cluster-name prod-ap-south-1 \
  --principal-arn arn:aws:iam::123456789012:role/notifications-devs \
  --kubernetes-groups notifications-devs

aws eks associate-access-policy \
  --cluster-name prod-ap-south-1 \
  --principal-arn arn:aws:iam::123456789012:role/notifications-devs \
  --policy-arn arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy \
  --access-scope type=namespace,namespaces=notifications
```

*The first command puts the IAM role in the notifications-devs group, which our RoleBinding uses. The second adds the AWS managed view policy, scoped to one namespace.*

AKS can use Microsoft Entra ID groups with Kubernetes RBAC or Azure RBAC, and GKE combines Google Cloud IAM with Kubernetes RBAC and Google Groups. OpenShift adds its own roles and `oc adm policy` commands on top of the same RBAC objects. The idea is always the same: identity comes from the company directory, and permissions come from roles.

---

## 7. On Call Elevation Without Standing Admin

Taking away `cluster-admin` raises a fair question: what happens at 3 AM when the on call SRE really needs more? The answer is **time bound elevation**. Access is granted for one incident, on one namespace, for a few hours, and removed automatically.

![Time bound elevation in two rows. First row: an incident is declared, SEV1 on payments. An elevation request, highlighted in yellow, asks for edit on one namespace. A binding is created that expires in 4 hours. Second row: Diya fixes the issue using edit rights. A cleanup job, highlighted in yellow, deletes the binding. Finally, in black, the audit log is reviewed in the postmortem.](../images/sre-rbac/1796025542857-446686964.png)

*Elevated access exists only while the incident does.*

1. **Declare the incident** in the incident tool, so the request has a ticket to point at.
2. **Request elevation** for one ClusterRole such as `edit` on the affected namespace only.
3. **Create the binding** with a label and an expiry annotation, approved by the incident commander.
4. **Fix the problem**. Every call is recorded in the Kubernetes audit log with the real username.
5. **Let the cleanup job remove it**, then review what was done during the postmortem.

```bash
kubectl create rolebinding oncall-diya-edit \
  --clusterrole=edit \
  --user=arn:aws:sts::123456789012:assumed-role/sre-oncall/diya \
  -n payments

kubectl label rolebinding oncall-diya-edit -n payments access=oncall-elevation
kubectl annotate rolebinding oncall-diya-edit -n payments \
  oncall/expires-at=2026-11-30T22:00:00Z
```

*Grants edit on one namespace and marks the binding with an expiry time.*

```bash
#!/bin/bash
set -euo pipefail
now=$(date -u +%s)
kubectl get rolebindings -A -l access=oncall-elevation -o json \
  | jq -r '.items[] | [.metadata.namespace, .metadata.name, .metadata.annotations["oncall/expires-at"]] | @tsv' \
  | while IFS=$'\t' read -r ns name expires; do
      if [ "$(date -u -d "$expires" +%s)" -le "$now" ]; then
        kubectl delete rolebinding "$name" -n "$ns"
      fi
    done
```

*A cleanup script that a CronJob runs every 5 minutes in a Linux container with kubectl and jq. Its service account only needs list and delete on RoleBindings.*

Two months later the same kind of mistake happened again. A developer ran a cleanup command against the production context. This time the terminal printed `Error from server (Forbidden)` and nothing broke. The engineer laughed, switched context and moved on. Nobody had to write a postmortem.

> 💡 **Why this works**
> 
> The goal of RBAC is not to block people. It is to make the safe action the default, so a tired engineer at 6:40 PM cannot turn a small slip into an outage, while the on call SRE still gets the power they need, exactly when they need it.

---

## 8. Common Myths

**✅ Pros**

- Reality: the built in view role cannot read Secrets, but edit and admin can, so pick roles with care.
- Reality: Kubernetes RBAC has no deny rules; anything not granted is refused.
- Reality: good RBAC speeds up incidents because on call access is planned instead of improvised.
- Reality: service accounts need RBAC review too, since a compromised pod uses its account's rights.

**❌ Cons**

- Myth: read only access is always safe to give everyone.
- Myth: you can grant broad access and then add deny rules for dangerous actions.
- Myth: strict RBAC slows down incident response.
- Myth: RBAC is only about human users.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Binding cluster-admin to a whole team | Any slip or stolen token can wreck the cluster | Use namespace scoped RoleBindings and elevation |
| Wildcards like resources: ["*"] | New resource types are granted silently | List resources and verbs explicitly |
| Granting list on Secrets as harmless | list returns full Secret values | Treat get, list and watch on Secrets as equal |
| Binding to individual users | Leavers keep access and reviews get messy | Bind to groups from the identity provider |
| Giving bind or escalate verbs freely | Users can grant themselves more power | Keep bind and escalate for platform admins only |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Role vs ClusterRole? | Namespace scope vs cluster scope; a RoleBinding can reuse a ClusterRole in one namespace |
| How do you check a user's permissions? | kubectl auth can-i, --list and --as impersonation |
| Can Kubernetes RBAC deny an action? | No, it is allow only; use admission policies for extra guardrails |
| How do engineers get access on EKS? | IAM roles mapped with access entries, policies scoped to namespaces |
| How do you handle on call needing more access? | Time bound, namespace scoped elevation with expiry and audit review |

#### A weak answer and a strong one

> RBAC means giving people roles. In our team everyone is admin so nobody gets blocked.

> RBAC grants verbs on resources through Roles and ClusterRoles, attached to groups with bindings. We use the built in view and edit roles per namespace, map IAM roles with EKS access entries and test with kubectl auth can-i. On call SREs get edit on one namespace for four hours, removed by a cleanup job. That design turned a namespace deletion outage into a harmless Forbidden error.

---

## 11. Try This Today

Practise on a free local cluster in about 30 minutes.

- **Create a cluster:** run `kind create cluster --name rbac-lab` and `kubectl create namespace notifications`.
- **Apply the Role:** save the Role and RoleBinding from section 4 and apply them with `kubectl apply -f`.
- **Test as a group member:** run `kubectl auth can-i delete deployments -n notifications --as=riya --as-group=notifications-devs`, then try patch.
- **Break it on purpose:** remove `pods/log` from the Role, re-apply it and see which can-i check flips to no.

---

## 12. Key Takeaways

- RBAC answers one question: can this subject do this verb on this resource?
- Kubernetes RBAC is allow only, built from Roles, ClusterRoles, RoleBindings and ClusterRoleBindings.
- Start with the built in view and edit roles, scoped to namespaces, and bind them to groups.
- Test every role with kubectl auth can-i before anyone depends on it.
- Replace standing cluster-admin with time bound, audited on call elevation.
- Next up is **Least Privilege**, which explains the principle behind every role here and how to shrink access for people, pipelines and service accounts.
