# Custom API

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-custom-api

Saanvi was a platform engineer at a logistics company in Hyderabad. Around 180 developers shared one OpenShift cluster, and the platform team wanted a self service way to hand out environments. A developer would create a single `Tenant` object, and the platform would create the namespaces, quotas and RoleBindings behind it. A blog post suggested building a full extension API server for this, so the team spent six weeks writing one, with its own small etcd, its own certificates and its own Deployment.

It worked until a Friday evening when the extension server's pod crashed in a loop after a bad config change. Suddenly `oc api-resources` printed errors, and every namespace the CI system tried to delete stayed in *Terminating*. CI creates and deletes about 1,500 short lived namespaces a day, so within two hours 140 namespaces were stuck and 60 pipelines were queued. Nothing was wrong with the cluster itself. The team had picked the heavier of the two ways to build a custom API for a problem that needed the lighter one.

![Map of this topic. A black header node labelled Custom API points to six parts in two rows. Top row: two ways to extend, CRD or aggregation, in yellow; OpenShift uses both, the APIService list; and designing a CRD API with names, columns and status. Bottom row: choosing well, a simple decision, in yellow; REST and RBAC with paths, roles and can-i; and interview questions, what they ask, in grey.](../images/openshift-custom-api/1796024014170-687312407.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom API Is

> 💡 **In one line**
> 
> A custom API is a new set of resource types that you add to the cluster's API server, so tools like oc, the web console, RBAC and GitOps treat your objects exactly like built in ones such as Pods and Routes.

Kubernetes and OpenShift are built to be extended. Instead of running a separate REST service with its own login and its own CLI, you add your types to the cluster API. Your users then get `oc get tenants`, `oc explain`, watch, audit logging and role based access for free.

The CR topic showed what one custom object looks like. This topic steps back and looks at the API as a whole: how requests reach it, which URLs it exposes, who can call it and, most important, which of the two building methods to pick.

---

## 2. Two Ways to Extend the API

Every request goes to the kube-apiserver first. What happens next depends on how the API was registered.

![Request flow for a custom API. A black node, oc get tenants, the request arrives. It goes to the kube-apiserver, highlighted in yellow, which does authentication, RBAC and routing. From there two branches. The CRD branch goes to apiextensions, served in process, and then to etcd, the cluster store. The APIService branch is a proxy over TLS to a Service, which reaches an extension API server, in grey, with its own code and its own storage.](../images/openshift-custom-api/1796024015022-966408614.png)

*A CRD is served inside the main API server. An aggregated API is a separate server that the main one proxies to.*

- **CustomResourceDefinition (CRD):** you describe the type in YAML. The API server stores the objects in the cluster's own etcd and serves full CRUD and watch. No extra server to run.
- **API aggregation:** you write and run your own API server, then register it with an `APIService` object. The main API server authenticates the caller and proxies matching requests to your server, which can store or compute data however it likes.

Here is what registering an aggregated API looks like. Saanvi's team had this exact object in the cluster.

```yaml
apiVersion: apiregistration.k8s.io/v1
kind: APIService
metadata:
  name: v1.platform.example.com
  annotations:
    service.beta.openshift.io/inject-cabundle: "true"
spec:
  group: platform.example.com
  version: v1
  groupPriorityMinimum: 1000
  versionPriority: 15
  service:
    namespace: platform
    name: tenant-api
    port: 443
```

*An APIService named version.group. On OpenShift the service CA operator fills in caBundle when the inject-cabundle annotation is set.*

The catch is availability. If the Service behind an APIService has no healthy endpoints, discovery for that group fails. Clients that walk the full API list, including the namespace controller that must find every object in a namespace before deleting it, stop and wait. That is exactly why Saanvi's namespaces froze.

---

## 3. OpenShift Uses Both

OpenShift is a good place to see both methods side by side. The outputs below are from an OpenShift 4.18 cluster; your ages will differ.

```bash
oc get apiservices | grep -v Local
oc get crd | grep -c openshift.io
```

*APIServices marked Local are served inside kube-apiserver, which includes every CRD. The rest are aggregated.*

```plaintext
NAME                      SERVICE                         AVAILABLE   AGE
v1.apps.openshift.io      openshift-apiserver/api         True        212d
v1.build.openshift.io     openshift-apiserver/api         True        212d
v1.image.openshift.io     openshift-apiserver/api         True        212d
v1.oauth.openshift.io     openshift-oauth-apiserver/api   True        212d
v1.project.openshift.io   openshift-apiserver/api         True        212d
v1.route.openshift.io     openshift-apiserver/api         True        212d
v1.user.openshift.io      openshift-oauth-apiserver/api   True        212d
96
```

| API group | How it is served | Why that choice fits |
|---|---|---|
| project.openshift.io | Aggregated, openshift-apiserver | A Project list is computed per user from namespaces and RBAC, not just stored |
| route.openshift.io | Aggregated, openshift-apiserver | Older than CRDs and needs custom logic such as host checks |
| oauth.openshift.io, user.openshift.io | Aggregated, openshift-oauth-apiserver | Tokens and identities need special handling |
| config.openshift.io | CRDs | Plain cluster settings like ClusterVersion and Ingress, reconciled by operators |
| operator.openshift.io | CRDs | Operator settings such as IngressController, stored and reconciled |
| Your Tenant, Database, Backup kinds | CRDs | Store desired state, let a controller do the work |

Notice the pattern. Red Hat runs aggregated servers only where the API must compute answers or handle data in a special way. Everything that is just "store this and act on it" is a CRD.

---

## 4. Designing a Custom API With a CRD

Saanvi's second version of the Tenant API was a single CRD and a small controller. The CRD is the API design, so every line deserves a thought.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: tenants.platform.example.com
spec:
  group: platform.example.com
  scope: Cluster
  names:
    plural: tenants
    singular: tenant
    kind: Tenant
    shortNames:
      - tn
    categories:
      - platform
  versions:
    - name: v1
      served: true
      storage: true
      subresources:
        status: {}
      additionalPrinterColumns:
        - name: Team
          type: string
          jsonPath: .spec.team
        - name: Limit
          type: integer
          jsonPath: .spec.namespaceLimit
        - name: Ready
          type: string
          jsonPath: .status.conditions[?(@.type=="Ready")].status
        - name: Age
          type: date
          jsonPath: .metadata.creationTimestamp
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              required:
                - team
                - namespaceLimit
              properties:
                team:
                  type: string
                namespaceLimit:
                  type: integer
                  minimum: 1
                  maximum: 50
                admins:
                  type: array
                  items:
                    type: string
            status:
              type: object
              properties:
                namespaces:
                  type: integer
                conditions:
                  type: array
                  items:
                    type: object
                    properties:
                      type:
                        type: string
                      status:
                        type: string
                      reason:
                        type: string
                      message:
                        type: string
                      lastTransitionTime:
                        type: string
                        format: date-time
```

*A cluster scoped Tenant API with a short name, a category, printer columns, a status subresource and schema limits.*

| Design choice | What Saanvi picked | Why |
|---|---|---|
| Group | platform.example.com | A domain the company owns, so it never clashes |
| Scope | Cluster | A Tenant owns several namespaces, so it cannot live in one |
| Names | tenants, tenant, Tenant, tn | Plural lower case for URLs, CamelCase kind, a short name for typing |
| Categories | platform | `oc get platform` lists every platform kind at once |
| Status subresource | Enabled | Users write spec, only the controller writes status |
| Validation | Required fields, 1 to 50 limit | Bad requests fail at apply time, not in the controller |

> **Note**
> 
> Design the spec around what a user wants, such as "a team with up to 5 namespaces", not around how the controller builds it. Implementation details in the spec become a contract you cannot change later without a new version.

---

## 5. Your API as REST, and Who Can Call It

Every custom API is plain REST under `/apis/GROUP/VERSION`. oc only builds these URLs for you. You can call them directly to see the raw shape.

```bash
oc get --raw /apis/platform.example.com/v1 | jq -c '.resources[] | {name, namespaced, verbs}'
oc get --raw /apis/platform.example.com/v1/tenants/payments | jq '.status'
```

*The first call is discovery for the group. The second reads one cluster scoped Tenant.*

```plaintext
{"name":"tenants","namespaced":false,"verbs":["delete","deletecollection","get","list","patch","create","update","watch"]}
{"name":"tenants/status","namespaced":false,"verbs":["get","patch","update"]}
{
  "namespaces": 3,
  "conditions": [
    {
      "type": "Ready",
      "status": "True",
      "reason": "Reconciled",
      "message": "3 of 5 namespaces created",
      "lastTransitionTime": "2026-11-27T09:14:51Z"
    }
  ]
}
```

A namespaced kind adds `/namespaces/NAME` before the plural, for example `/apis/platform.example.com/v1/namespaces/claims/databases/claims-db`. Status has its own path, `.../tenants/payments/status`, which is why RBAC can treat it separately.

#### RBAC for the new API

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: tenant-requester
rules:
  - apiGroups: ["platform.example.com"]
    resources: ["tenants"]
    verbs: ["get", "list", "watch", "create"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: tenant-requester-developers
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: tenant-requester
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: developers
```

*Developers may request Tenants but not delete them or touch status. Cluster scoped kinds need a ClusterRoleBinding.*

```bash
oc auth can-i create tenants.platform.example.com --as=dev1 --as-group=developers
oc auth can-i update tenants.platform.example.com --subresource=status --as=dev1 --as-group=developers
```

```plaintext
yes
no
```

---

## 6. Choosing Between a CRD and Aggregation

![Decision flow for a new API. A black node, new API needed for the platform, leads to a yellow question: store and reconcile only? If yes, use a CRD plus a controller, shown in black. If no, a second yellow question: data outside etcd? If yes, use an aggregated API with an APIService and your own server, shown in grey. If no, use a CRD with rules, CEL validation or admission webhooks.](../images/openshift-custom-api/1796024015862-27995869.png)

*Most platform APIs end at the first yes. Aggregation is the rare branch.*

|  | CRD | Aggregated API server |
|---|---|---|
| Code you write | YAML, plus a controller | A full API server plus its controller |
| Storage | Cluster etcd, backed up with the cluster | Whatever you choose, and you back it up |
| Validation | OpenAPI schema, CEL rules, webhooks | Any logic you write |
| Availability risk | Same as the API server | If it is down, discovery for its group fails |
| Good fit | Desired state reconciled by an operator | Computed reads, external data, special verbs |
| OpenShift examples | ClusterVersion, IngressController | Project, Route, OAuth tokens |

---

## 7. Saanvi's API, Rebuilt Properly

First the fire had to go out, then the design had to change.

```bash
oc get apiservice v1.platform.example.com
oc get ns ci-4821 -o jsonpath='{.status.conditions[?(@.type=="NamespaceDeletionDiscoveryFailure")].message}{"\n"}'
```

```plaintext
NAME                      SERVICE              AVAILABLE                      AGE
v1.platform.example.com   platform/tenant-api  False (FailedDiscoveryCheck)   43d
Discovery failed for some groups, 1 failing: unable to retrieve the complete list of server APIs: platform.example.com/v1: the server is currently unable to handle the request
```

1. **Stop the freeze:** roll back the bad config so the extension server comes up; the 140 namespaces finish deleting within minutes.
2. **Export the data:** save all 46 Tenant objects with `oc get tenants -o yaml`.
3. **Remove the APIService:** delete `v1.platform.example.com` and scale the old server to zero.
4. **Apply the CRD:** same group, version and kind, so scripts and GitOps files keep working unchanged.
5. **Restore the objects:** strip the old server's metadata such as resourceVersion and uid, then apply the 46 Tenants.
6. **Run the controller:** it reconciles every Tenant and writes Ready conditions; `oc get tn` shows them all True.

> 💡 **What changed**
> 
> The Tenant API looked the same to developers before and after. What changed was where it lived. As a CRD it is served by the API server itself, stored in the etcd the cluster already backs up, and it can no longer freeze namespace deletion on its own.

The old server, its etcd and its certificates were deleted the next week. The new controller is about 400 lines of Go, and the team has not had a Tenant outage since.

---

## 8. Common Myths

**✅ Pros**

- Reality: a CRD covers most platform APIs, and aggregation is for special cases.
- Reality: custom APIs get the same RBAC, audit logs and watch support as built in ones.
- Reality: a down aggregated API can block discovery and namespace deletion.
- Reality: CRDs support strong validation through schemas, CEL rules and webhooks.

**❌ Cons**

- Myth: a serious API needs its own API server.
- Myth: custom APIs sit outside cluster security.
- Myth: if an extension server dies, only its own resources are affected.
- Myth: CRDs accept any YAML, so real validation needs aggregation.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building an aggregated server for plain data | Weeks of work and a new single point of failure | Start with a CRD and a controller |
| Using a group like example.io you do not own | Name clashes with other vendors' operators | Use a subdomain of your company's domain |
| Putting implementation details in spec | API breaks whenever the controller changes | Model what the user wants, keep how inside the controller |
| Binding a ClusterRole with a RoleBinding for a cluster scoped kind | Users still get forbidden | Use a ClusterRoleBinding for cluster scoped kinds |
| Ignoring APIService health | Namespaces stuck Terminating with no clear cause | Alert on APIServices with Available False |

---

## 10. Interview Questions on This Topic

Senior platform and operator interviews like this topic because it tests design judgement, not just commands.

| Question | What a strong answer includes |
|---|---|
| How can you extend the Kubernetes API? | CRDs served in process, and API aggregation through an APIService proxy |
| When would you choose aggregation? | Computed reads, data outside etcd, custom verbs or storage; example metrics or Projects |
| Why can a namespace get stuck Terminating? | Discovery failure from an unavailable APIService, or finalizers that never clear |
| What REST path does a namespaced custom resource use? | /apis/group/version/namespaces/ns/plural/name, plus /status |
| How do you secure a custom API? | RBAC on apiGroups and resources, separate rules for status, oc auth can-i |

#### A weak answer and a strong one

> You can make a custom API with a CRD or by writing your own API server. CRDs are easier.

> There are two ways. A CRD is served inside kube-apiserver and stored in the cluster's etcd, and an aggregated API is my own server registered with an APIService that the main server proxies to. I pick a CRD plus a controller whenever the job is store and reconcile, and aggregation only for computed or external data, which is why OpenShift serves Projects that way but ClusterVersion as a CRD. We once replaced an aggregated Tenant API with a CRD after its outage froze namespace deletion.

The strong answer names both mechanisms, gives a rule for choosing, uses real OpenShift examples and shows a lesson learned from production.

---

## 11. Try This Today

Use OpenShift Local with a free Red Hat developer account, or a kind cluster if your laptop is short on memory.

- **Look around:** run `oc get apiservices` and count how many are Local and how many point to a Service.
- **Build an API:** apply the Tenant CRD from this lesson, create two Tenants and try `oc get platform` and `oc get tn`.
- **Go raw:** call `oc get --raw /apis/platform.example.com/v1` and find the tenants/status entry.
- **Lock it down:** apply the ClusterRole and binding, then test with `oc auth can-i ... --as=dev1 --as-group=developers`.
- **Break discovery safely:** on your own local cluster only, create an APIService pointing at a Service with no pods and watch `oc api-resources` report the failing group, then delete it.

---

## 12. Key Takeaways

- A custom API adds your own resource types to the cluster API, with oc, RBAC and audit for free.
- CRDs are served inside kube-apiserver and stored in etcd; aggregated APIs are your own server behind an APIService.
- OpenShift uses aggregation for Projects, Routes and OAuth, and CRDs for config and operator settings.
- An unavailable aggregated API can break discovery and leave namespaces stuck Terminating.
- Pick a CRD plus a controller unless you truly need computed reads or storage outside etcd.
- Next up is **API groups**, which explains how the API is split into groups like apps, route.openshift.io and your own domain, and how RBAC and oc use them.
