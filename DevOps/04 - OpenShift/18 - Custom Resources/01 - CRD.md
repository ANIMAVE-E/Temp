# CRD

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-crd

Myra worked on the dispatch platform of a hyperlocal delivery company in Chennai. The company split each city into delivery zones, and every zone had settings: which PIN codes it covered, the minimum and maximum riders, whether surge pricing was allowed. All 200 zones lived as ConfigMaps on OpenShift, edited by hand by the operations team, and read by a dispatch service written in Go.

One Friday evening an operations lead updated the zone for south Chennai and typed `maxRiders: 4O0`, with a capital letter O instead of a zero. Kubernetes accepted it without a word, because a ConfigMap is just strings. The dispatch service failed to parse the value, fell back to zero, and stopped assigning riders in that zone. For two hours, 6,400 orders sat waiting before anyone traced it to one character. Myra's task on Monday was clear: make the cluster itself refuse bad zone data. The tool for that is a CustomResourceDefinition.

![Map of this topic. A black header node, CRD, points to six parts. What a CRD is, a new API type. Printer columns, plus names, discovery and RBAC. Anatomy, the group, names and versions. Myra's zones, where one typo delayed 6,400 orders. Schema and CEL, which reject bad data early. And interview questions, what they ask.](../images/openshift-crd/1796024220443-548876756.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CRD Actually Is

> 💡 **In one line**
> 
> A CustomResourceDefinition (CRD) teaches the Kubernetes API server a brand new resource type, with its own name, versions and validation schema, so you can create, list, watch and protect objects of that type exactly like Pods or Services.

Out of the box the API server knows built in kinds like Deployment and ConfigMap. When you apply a CRD, it adds a new REST endpoint, stores the new objects in etcd, and gives you `oc get`, `oc explain`, RBAC and watch support for free. The objects you then create are called **custom resources**. OpenShift itself is full of them: Routes are built in, but things like `MachineConfig`, `Subscription` and `ClusterServiceVersion` are all CRDs.

A CRD on its own does nothing except store and validate data. To make something happen when a custom resource changes, you add a controller, which is what an Operator is. But even without a controller, a CRD is far better than a ConfigMap for structured settings.

|  | ConfigMap | Custom resource with a CRD |
|---|---|---|
| Data types | Everything is a string | Integers, booleans, arrays, objects |
| Validation | None | Schema, enums, patterns, ranges, CEL rules |
| Discovery | Key names live only in your head | oc explain shows every field and description |
| RBAC | Shared with every ConfigMap | Separate permissions for this type |
| Status | No place for it | Status subresource written by a controller |

---

## 2. The Anatomy of a CRD

Every CRD answers four questions: which API group, what names, which scope and which versions.

| Field | Myra's value | What it controls |
|---|---|---|
| metadata.name | deliveryzones.logistics.example.com | Must be plural plus group, or the API server rejects it |
| spec.group | logistics.example.com | API group; use a domain you own |
| spec.names | deliveryzones, deliveryzone, DeliveryZone, dz | Plural, singular, kind and short names for oc |
| spec.scope | Namespaced | Namespaced or Cluster; cannot be changed later |
| spec.versions | v1, served and storage | Which versions the API serves and which one etcd stores |

- **served:** the API answers requests at this version. Several versions can be served at once.
- **storage:** exactly one version is marked as the one written to etcd.
- **categories:** lets `oc get logistics` list every type in that category in one command.

---

## 3. Writing the Schema

The schema is where CRDs earn their keep. It uses OpenAPI v3 and must be **structural**: every field has a type, and anything not described is pruned. Here is Myra's full CRD.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: deliveryzones.logistics.example.com
spec:
  group: logistics.example.com
  scope: Namespaced
  names:
    plural: deliveryzones
    singular: deliveryzone
    kind: DeliveryZone
    listKind: DeliveryZoneList
    shortNames:
      - dz
    categories:
      - logistics
  versions:
    - name: v1
      served: true
      storage: true
      subresources:
        status: {}
      additionalPrinterColumns:
        - name: City
          type: string
          jsonPath: .spec.city
        - name: Max Riders
          type: integer
          jsonPath: .spec.maxRiders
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
              required: ["city", "pincodes", "maxRiders"]
              x-kubernetes-validations:
                - rule: "!has(self.minRiders) || self.minRiders <= self.maxRiders"
                  message: "minRiders must not be more than maxRiders"
              properties:
                city:
                  type: string
                  description: City that owns this zone.
                  enum: ["chennai", "bengaluru", "hyderabad", "pune"]
                pincodes:
                  type: array
                  description: Six digit PIN codes served by this zone.
                  minItems: 1
                  maxItems: 50
                  items:
                    type: string
                    pattern: "^[1-9][0-9]{5}$"
                minRiders:
                  type: integer
                  minimum: 0
                  default: 2
                maxRiders:
                  type: integer
                  minimum: 1
                  maximum: 500
                surgePricing:
                  type: boolean
                  default: false
            status:
              type: object
              properties:
                observedGeneration:
                  type: integer
                activeRiders:
                  type: integer
                conditions:
                  type: array
                  x-kubernetes-list-type: map
                  x-kubernetes-list-map-keys: ["type"]
                  items:
                    type: object
                    required: ["type", "status"]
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

*deliveryzone-crd.yaml: types, required fields, an enum, a PIN code pattern, ranges, defaults, one CEL rule and a status block.*

- **required:** a zone without `city`, `pincodes` or `maxRiders` is rejected.
- **enum and pattern:** the city must be one of four values, and each PIN code must be six digits not starting with 0.
- **minimum and maximum:** `maxRiders` must be between 1 and 500, so neither 0 nor 4000 sneaks in.
- **default:** missing `minRiders` becomes 2 and missing `surgePricing` becomes false, written into the stored object.
- **x-kubernetes-validations:** a CEL rule that compares two fields, which plain OpenAPI cannot do. CEL validation is generally available since Kubernetes 1.29, so it works on OpenShift 4.16 and later.
- **maxItems:** bounds the list, which keeps CEL rule cost low and stops runaway objects.

---

## 4. Validation in Action

Every create or update of a custom resource passes the same checks in the API server, in this order.

![Validation path of a custom resource in two rows. First row: oc apply zone.yaml with a DeliveryZone. Decode, where unknown fields are caught. Defaults, where minRiders becomes 2. Second row: Schema check of types, enum and pattern, highlighted in yellow. CEL rules, such as min not above max, highlighted in yellow. Finally the black node, stored in etcd or rejected with a reason.](../images/openshift-crd/1796024223657-556713517.png)

*Bad data is stopped at the door, before it ever reaches etcd or the dispatch service.*

A correct zone looks like this.

```yaml
apiVersion: logistics.example.com/v1
kind: DeliveryZone
metadata:
  name: chennai-south
  namespace: dispatch
spec:
  city: chennai
  pincodes:
    - "600041"
    - "600096"
    - "600097"
  maxRiders: 400

```

*chennai-south.yaml covers Thiruvanmiyur, Perungudi and Thoraipakkam.*

Now replay Friday's typo with a short PIN code thrown in. The outputs below are from an OpenShift 4.16 cluster.

```bash
oc apply -f chennai-south-bad.yaml
```

```plaintext
The DeliveryZone "chennai-south" is invalid: 
* spec.maxRiders: Invalid value: "string": spec.maxRiders in body must be of type integer: "string"
* spec.pincodes[0]: Invalid value: "60004": spec.pincodes[0] in body should match '^[1-9][0-9]{5}$'
```

And a zone with `minRiders: 450` and `maxRiders: 400` trips the CEL rule.

```plaintext
The DeliveryZone "chennai-south" is invalid: spec: Invalid value: "object": minRiders must not be more than maxRiders
```

A misspelt field name such as `maxRider` is caught too. Recent `oc` and `kubectl` versions ask the server for strict field validation by default.

```plaintext
Error from server (BadRequest): error when creating "chennai-south-bad.yaml": DeliveryZone in version "v1" cannot be handled as a DeliveryZone: strict decoding error: unknown field "spec.maxRider"
```

> **Note**
> 
> If a client turns field validation off, unknown fields are not an error; they are silently pruned. That is why required fields matter: a misspelt required field still fails, because the real one is missing.

---

## 5. Registering the CRD and Finding It

![What happens when a CRD is applied, in two rows. First row: oc apply crd.yaml, which only cluster-admin can do. The API server checks the structural schema and names. The Established condition becomes True, highlighted in yellow. Second row: a new endpoint at /apis/logistics.example.com/v1, highlighted in yellow. Discovery, so oc get dz and oc explain work. Finally the black node, ready for CRs and controllers.](../images/openshift-crd/1796024222298-457011430.png)

*Within seconds of applying a CRD, the new type behaves like any built in one.*

On OpenShift, creating a CRD needs cluster-admin, because a CRD is a cluster scoped change to the API itself. Apply it and wait for it to be ready.

```bash
oc apply -f deliveryzone-crd.yaml
oc wait --for condition=established crd/deliveryzones.logistics.example.com --timeout=60s
oc api-resources --api-group=logistics.example.com
```

```plaintext
customresourcedefinition.apiextensions.k8s.io/deliveryzones.logistics.example.com created
customresourcedefinition.apiextensions.k8s.io/deliveryzones.logistics.example.com condition met
NAME            SHORTNAMES   APIVERSION                 NAMESPACED   KIND
deliveryzones   dz           logistics.example.com/v1   true         DeliveryZone
```

The printer columns and short name make daily work pleasant. The Ready column stays empty until a controller writes status.

```bash
oc get dz -n dispatch
oc explain deliveryzone.spec.pincodes
```

```plaintext
NAME            CITY      MAX RIDERS   READY   AGE
chennai-south   chennai   400                  12s

GROUP:      logistics.example.com
KIND:       DeliveryZone
VERSION:    v1

FIELD: pincodes <[]string>

DESCRIPTION:
    Six digit PIN codes served by this zone.
```

---

## 6. Status, Versions and RBAC

#### The status subresource

With `subresources.status` enabled, spec and status are written through different endpoints. Users and GitOps tools change spec; the controller writes status through `/status`. A spec change bumps `metadata.generation`, and a good controller copies it into `status.observedGeneration` so you can tell whether it has seen the latest change.

#### Versions

When the schema needs a breaking change, add `v2` as a new served version, keep one storage version, and add a conversion webhook if the shapes differ. With the default `None` strategy, the API server only rewrites the apiVersion field, so it only works when both versions have the same fields.

#### RBAC with aggregation

A new type gets no permissions by default, so even project admins cannot touch it. Aggregated ClusterRoles fix that by adding rules to the built in admin, edit and view roles.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: deliveryzones-edit
  labels:
    rbac.authorization.k8s.io/aggregate-to-admin: "true"
    rbac.authorization.k8s.io/aggregate-to-edit: "true"
rules:
  - apiGroups: ["logistics.example.com"]
    resources: ["deliveryzones"]
    verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: deliveryzones-view
  labels:
    rbac.authorization.k8s.io/aggregate-to-view: "true"
rules:
  - apiGroups: ["logistics.example.com"]
    resources: ["deliveryzones"]
    verbs: ["get", "list", "watch"]

```

*Labels make the built in admin, edit and view roles pick these rules up automatically.*

---

## 7. Myra's Zones, Replayed Properly

1. **Write the schema** from the real fields in the 200 ConfigMaps, with ranges agreed with operations.
2. **Apply the CRD** through the cluster GitOps repository, owned by the platform team.
3. **Convert the data**: a one off script turned each ConfigMap into a DeliveryZone, and 7 zones failed validation, each a hidden typo.
4. **Grant access** with the aggregated roles, so operations edits zones in the dispatch namespace only.
5. **Switch the reader**: the dispatch service now watches DeliveryZones instead of parsing ConfigMaps.
6. **Retire the ConfigMaps** once a week of traffic ran cleanly.

> 💡 **What changed**
> 
> The next time someone typed a letter into maxRiders, the edit was rejected in under a second with a message naming the exact field. No orders waited. The rule moved from a wiki page into the API server, where nobody can skip it.

---

## 8. Common Myths

**✅ Pros**

- Reality: a CRD is useful on its own for validated, discoverable configuration.
- Reality: CEL rules handle cross field checks without running any webhook.
- Reality: plain YAML and oc are enough to write and apply a CRD.
- Reality: CRDs are part of the core API and are how OpenShift itself is extended.

**❌ Cons**

- Myth: a CRD is pointless without an Operator behind it.
- Myth: any validation beyond types needs a validating webhook.
- Myth: you need Go and code generators to create a CRD.
- Myth: CRDs are an unstable add on you should avoid in production.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using x-kubernetes-preserve-unknown-fields on spec | No validation, typos are stored | Describe every field with a type |
| Deleting a CRD to fix it | Every custom resource of that type is deleted too | Edit and reapply the CRD instead |
| Changing scope after release | The API server refuses the change | Decide Namespaced or Cluster up front |
| Forgetting the status subresource | Users can overwrite status, and controllers fight | Enable subresources.status |
| No RBAC for the new type | Project admins get forbidden errors | Add aggregated ClusterRoles |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a CRD? | Extends the API with a new type, stored in etcd, works with oc, RBAC and watches |
| CRD versus ConfigMap? | Typed schema, validation, discovery, separate RBAC, status |
| What is a structural schema? | Every field typed; unknown fields pruned; required for v1 CRDs |
| How do you validate across fields? | x-kubernetes-validations with CEL rules, or a webhook for external checks |
| What do served and storage mean? | Served versions answer requests; exactly one storage version is written to etcd |

#### A weak answer and a strong one

> A CRD is a custom resource that you create in Kubernetes for your application.

> A CRD adds a new type to the API server, like DeliveryZone in the logistics.example.com group. Its structural OpenAPI schema validates every object, and CEL rules handle cross field checks. Objects created from it are custom resources, and a controller can act on them through the status subresource. We replaced 200 ConfigMaps with a CRD, and the migration alone caught 7 zones with bad values.

The strong answer separates the CRD from the custom resource, mentions validation and status, and gives a real result.

---

## 11. Try This Today

Creating a CRD needs cluster admin rights, so use a free local cluster: OpenShift Local, or kind or minikube with kubectl.

- **Apply the CRD:** copy Myra's CRD, change the group to your own domain, and apply it. Wait for the Established condition.
- **Create a zone:** apply the good example and run `get dz` to see the printer columns.
- **Break it:** try a letter in maxRiders, a five digit PIN code and minRiders above maxRiders, and read each error.
- **Explore:** run `explain deliveryzone.spec`, then add a description to a field and run it again.

---

## 12. Key Takeaways

- A CRD adds a new resource type to the API server; the objects you create from it are custom resources.
- The schema is the main benefit: types, required fields, enums, patterns, ranges and defaults.
- CEL rules in x-kubernetes-validations check relationships between fields without a webhook.
- Enable the status subresource, add printer columns and short names, and grant access with aggregated roles.
- Deleting a CRD deletes all of its custom resources, so change CRDs by reapplying, never by deleting.
- Next up is **CR**, which looks at custom resources themselves: creating, updating and reading them day to day.
