# Custom Resource Definitions

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-custom-resource-definitions

Aarav worked on the platform team of a logistics company in Pune that tracked about 2 lakh shipments a day on an OpenShift 4 cluster. The team had written a small in house controller that read a custom resource called `AppConfig` and turned it into log retention rules and autoscaling limits for each application. To ship it quickly, the CRD had no real schema. It accepted any YAML at all.

On a Thursday afternoon a developer on the orders team changed one line: `retentionDays: "thirty"`, a word instead of a number. OpenShift accepted it happily. The controller tried to read an integer, panicked, and crash looped. For 35 minutes no other team could change their config, autoscaling limits stopped updating, and around 9,000 shipment updates were delayed during the evening peak. The fix was one character, but finding it took half an hour of reading controller logs.

The real bug was not in the controller. It was in the Custom Resource Definition, which should have refused that YAML at the door. This topic is about writing CRDs that do exactly that.

![Map of this topic. A black header node, Custom Resource Definitions, points to six parts. What a CRD is, a new kind for the API. Validation that bites, types, enums and CEL. Anatomy of a CRD, group, names and versions. Aarav's crash loop, 35 minutes lost. Columns and status, a friendlier oc get. And interview questions, what they ask.](../images/openshift-custom-resource-definitions/1796023717769-975316486.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom Resource Definition Is

> 💡 **In one line**
> 
> A Custom Resource Definition (CRD) is a cluster scoped object that teaches the OpenShift API server a brand new resource type, with its own name, versions and validation schema, so you can create, list, watch and protect objects of that type exactly like Pods or Deployments.

OpenShift ships with built in types such as Pod, Service and Route. A CRD adds another one without changing or recompiling the API server. After you create it, the API server serves a new REST path, stores the objects in etcd, applies RBAC and admission, and lets clients watch for changes. It does not do any work with those objects. That is the job of a controller, usually inside an Operator.

On OpenShift you rarely write CRDs by hand at first. Every Operator you install from OperatorHub brings its own CRDs, listed as owned CRDs in its ClusterServiceVersion, and OLM creates them for you. OpenShift itself is built on them too: `ClusterVersion`, `MachineConfig` and `IngressController` are all custom resources.

```bash
oc get crd | wc -l
oc get crd | grep -E 'machineconfigs|ingresscontrollers|subscriptions'
oc api-resources --api-group=operators.coreos.com
```

*Count the CRDs, find a few famous ones, and list the resources one API group serves.*

On a fresh OpenShift 4.17 cluster with a couple of Operators installed the output looks roughly like this; your count and dates will differ.

```plaintext
214
ingresscontrollers.operator.openshift.io                   2026-09-14T06:21:47Z
machineconfigs.machineconfiguration.openshift.io           2026-09-14T06:20:58Z
subscriptions.operators.coreos.com                         2026-09-14T06:22:31Z
NAME                    SHORTNAMES          APIVERSION                     NAMESPACED   KIND
catalogsources          catsrc              operators.coreos.com/v1alpha1  true         CatalogSource
clusterserviceversions  csv,csvs            operators.coreos.com/v1alpha1  true         ClusterServiceVersion
installplans            ip                  operators.coreos.com/v1alpha1  true         InstallPlan
olmconfigs                                  operators.coreos.com/v1        false        OLMConfig
operatorconditions      condition           operators.coreos.com/v2        true         OperatorCondition
operatorgroups          og                  operators.coreos.com/v1        true         OperatorGroup
operators                                   operators.coreos.com/v1        false        Operator
subscriptions           sub,subs            operators.coreos.com/v1alpha1  true         Subscription
```

---

## 2. Anatomy of a CRD

Here is the CRD Aarav's team first shipped. It is legal, and it is dangerous.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: appconfigs.platform.example.com
spec:
  group: platform.example.com
  scope: Namespaced
  names:
    plural: appconfigs
    singular: appconfig
    kind: AppConfig
  versions:
    - name: v1
      served: true
      storage: true
      schema:
        openAPIV3Schema:
          type: object
          x-kubernetes-preserve-unknown-fields: true
```

*The original AppConfig CRD. The schema is just an object that keeps any unknown field, so nothing is validated.*

Every CRD, loose or strict, is built from the same fields.

| Field | Example | What it controls |
|---|---|---|
| metadata.name | appconfigs.platform.example.com | Must be exactly plural plus a dot plus group |
| spec.group | platform.example.com | The API group, so apiVersion becomes platform.example.com/v1 |
| spec.scope | Namespaced or Cluster | Whether objects live inside a project or across the cluster |
| spec.names | kind, plural, singular, shortNames | What you type after oc get and what kind: says in YAML |
| spec.versions[] | v1 with served and storage | Which versions the API answers for, and which one is saved in etcd |
| versions[].schema | openAPIV3Schema | The structural schema used for validation, defaults and pruning |
| versions[].subresources | status, scale | A separate /status endpoint and optional scale support |

Use a group you own, such as a domain of your company, never a Kubernetes or OpenShift group. Names like `*.k8s.io` and `*.openshift.io` are reserved for the projects that own them, and Kubernetes asks for an approval annotation before it accepts a CRD in its own groups.

---

## 3. What Happens When You Create a CRD

A CRD is itself an object of type `CustomResourceDefinition` in the `apiextensions.k8s.io/v1` group. It is cluster scoped, so by default only cluster admins can create one. A project admin can never add a new API type on their own.

![What happens after a CRD is applied, in two rows. Top row from left: oc apply of the CRD, cluster admin only. The API server checks that the schema is structural. The NamesAccepted condition confirms the plural and kind are free. Bottom row from left, highlighted in yellow: the Established condition, the new REST path is served. Then oc get appconfigs works in every project. Finally, in black, a controller can watch the new kind.](../images/openshift-custom-resource-definitions/1796023718559-435197250.png)

*A CRD becomes usable only after the API server marks it Established.*

```bash
oc apply -f appconfig-crd.yaml
oc wait --for=condition=Established crd/appconfigs.platform.example.com --timeout=60s
oc get --raw /apis/platform.example.com/v1 | python3 -m json.tool | head -12
```

```plaintext
customresourcedefinition.apiextensions.k8s.io/appconfigs.platform.example.com created
customresourcedefinition.apiextensions.k8s.io/appconfigs.platform.example.com condition met
{
    "kind": "APIResourceList",
    "apiVersion": "v1",
    "groupVersion": "platform.example.com/v1",
    "resources": [
        {
            "name": "appconfigs",
            "singularName": "appconfig",
            "namespaced": true,
            "kind": "AppConfig",
            "verbs": [
```

Always wait for `Established` in scripts and pipelines. If you apply a CRD and a custom resource in the same breath, the second apply can fail with *no matches for kind "AppConfig"* because the new path is not served yet.

---

## 4. Validation That Actually Bites

This is the version Aarav wrote after the incident. Read it slowly, every block earns its place.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: appconfigs.platform.example.com
spec:
  group: platform.example.com
  scope: Namespaced
  names:
    plural: appconfigs
    singular: appconfig
    kind: AppConfig
    listKind: AppConfigList
    shortNames: ["acfg"]
    categories: ["platform"]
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
        - name: Retention
          type: integer
          jsonPath: .spec.retentionDays
        - name: LogLevel
          type: string
          jsonPath: .spec.logLevel
        - name: Age
          type: date
          jsonPath: .metadata.creationTimestamp
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              required: ["team", "retentionDays"]
              properties:
                team:
                  type: string
                  pattern: "^[a-z][a-z0-9-]{1,30}$"
                retentionDays:
                  type: integer
                  minimum: 1
                  maximum: 90
                logLevel:
                  type: string
                  enum: ["debug", "info", "warn", "error"]
                  default: info
                minReplicas:
                  type: integer
                  minimum: 1
                maxReplicas:
                  type: integer
                  maximum: 20
              x-kubernetes-validations:
                - rule: "!has(self.minReplicas) || !has(self.maxReplicas) || self.minReplicas <= self.maxReplicas"
                  message: "minReplicas must not exceed maxReplicas"
            status:
              type: object
              properties:
                observedGeneration:
                  type: integer
                conditions:
                  type: array
                  items:
                    type: object
                    x-kubernetes-preserve-unknown-fields: true
```

*The strict AppConfig CRD: required fields, types, a regex, a range, an enum with a default, one CEL rule, the status subresource and printer columns.*

- **required:** `team` and `retentionDays` must be present, or the object is refused.
- **type, minimum, maximum:** `retentionDays` must be an integer from 1 to 90. The word "thirty" can no longer get in.
- **pattern:** team names must look like lowercase project names.
- **enum and default:** `logLevel` can only be one of four values, and the API server fills in `info` when it is missing.
- **x-kubernetes-validations:** CEL rules that compare fields. This one stops `minReplicas` from being larger than `maxReplicas`. CEL validation is generally available since Kubernetes 1.29, which is OpenShift 4.16.
- **Structural schema:** every field has a type, so the API server can also *prune* fields that are not in the schema instead of storing them.

Now the same bad YAML from that Thursday, applied against the strict CRD.

```yaml
apiVersion: platform.example.com/v1
kind: AppConfig
metadata:
  name: orders-config
  namespace: orders-prod
spec:
  team: orders
  retentionDays: "thirty"
  logLevel: verbose
```

*The developer's change, with a word for a number and an unsupported log level.*

```bash
oc apply -f orders-config.yaml
```

```plaintext
The AppConfig "orders-config" is invalid: 
* spec.retentionDays: Invalid value: "string": spec.retentionDays in body must be of type integer: "string"
* spec.logLevel: Unsupported value: "verbose": supported values: "debug", "info", "warn", "error"
```

The developer sees the mistake in their terminal within a second, and the controller never sees the object at all.

![Path of a custom resource write against a strict CRD, top to bottom. oc apply AppConfig sends a developer's YAML. Unknown fields are pruned, typos dropped with a warning shown. In yellow, the schema check tests types, enums and ranges. Then, also in yellow, the CEL rules run cross field checks. If both pass, the object is stored in etcd, shown in black, and the controller reconciles. If either check fails, an arrow labelled fails leads to a grey Rejected node: clear error, nothing stored.](../images/openshift-custom-resource-definitions/1796023719272-184205976.png)

*Every write passes the schema and the CEL rules before it reaches etcd or the controller.*

> **Note**
> 
> Pruning is quiet. If someone types `retentiondays` in lowercase, recent `oc` versions print *Warning: unknown field "spec.retentiondays"* and the field is dropped. Add `--validate=strict` in CI so that warning becomes a hard error.

---

## 5. Printer Columns and the Status Subresource

A good CRD is also pleasant to use. `additionalPrinterColumns` decide what `oc get` prints, and the status subresource keeps users and controllers from overwriting each other.

```bash
oc get acfg -n orders-prod
oc get appconfigs -A
```

*The short name works in one project, and the full plural lists every project. Both print the custom columns.*

```plaintext
NAME            TEAM     RETENTION   LOGLEVEL   AGE
orders-config   orders   30          info       2m
NAMESPACE       NAME            TEAM       RETENTION   LOGLEVEL   AGE
orders-prod     orders-config   orders     30          info       2m
payments-prod   pay-config      payments   14          warn       6d
```

The schema also powers built in documentation. `oc explain appconfig.spec` lists every field with its type, and the category in `names.categories` lets `oc get platform -A` show all platform kinds in one go.

With `subresources.status` turned on, writes to the main object ignore `status`, and writes to `/status` ignore `spec`. Users can only change what they want, the controller only reports what it saw, and `metadata.generation` increases only when the spec changes. Add a `description` to each schema field and `oc explain` stops saying *empty*.

---

## 6. Aarav's AppConfig, Fixed Properly

Here is what Aarav's team did the week after the incident. The whole change shipped in one afternoon.

1. **Export what exists:** `oc get appconfigs -A -o yaml > current.yaml`, all 63 objects across 41 projects.
2. **Write the strict schema:** types, required fields, the regex, the range and the enum shown above.
3. **Dry run every object:** `oc apply --dry-run=server -f current.yaml` against a test cluster that has the new CRD. Two objects failed and were fixed first.
4. **Apply the new CRD:** validation applies to new writes, so existing objects keep working until someone edits them.
5. **Fail fast in CI:** the GitOps pipeline runs `oc apply --dry-run=server --validate=strict` on every pull request.
6. **Harden the controller too:** a bad value now sets a `Ready=False` condition instead of panicking.

```yaml
apiVersion: platform.example.com/v1
kind: AppConfig
metadata:
  name: orders-config
  namespace: orders-prod
spec:
  team: orders
  retentionDays: 30
  minReplicas: 2
  maxReplicas: 6
```

*The corrected orders-config, which now passes every check.*

> 💡 **What changed**
> 
> Nothing in the controller logic had to be clever. The CRD now rejects bad input with a clear message before it is stored, so a typo costs the developer ten seconds instead of costing 41 teams 35 minutes.

---

## 7. Common Myths

**✅ Pros**

- Reality: a CRD only adds an API type. Without a controller, objects are stored and nothing else happens.
- Reality: the schema is the cheapest safety net you have, and it runs before any code you write.
- Reality: deleting a CRD deletes every object of that kind in every project.
- Reality: CEL rules handle most cross field checks without running a webhook server.

**❌ Cons**

- Myth: creating a CRD makes something run in the cluster.
- Myth: validation belongs in the controller, the CRD can accept anything.
- Myth: deleting a CRD is harmless because the objects stay in etcd.
- Myth: any rule more complex than a type check needs an admission webhook.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using x-kubernetes-preserve-unknown-fields on the whole spec | Any typo or wrong type is stored and breaks the controller | Write a full structural schema and preserve unknown fields only where truly needed |
| Applying a CRD and its CRs together | No matches for kind errors in the pipeline | Wait for the Established condition first |
| Inventing a group like apps.openshift.io | Clashes with real OpenShift APIs | Use a domain your company owns |
| Deleting a CRD to clean up an Operator | Every custom resource of that kind is deleted cluster wide | Back up CRs with oc get -o yaml and confirm nothing uses them |
| Skipping the status subresource | Users and controllers overwrite each other's fields | Enable subresources.status from version one |

---

## 9. Interview Questions on This Topic

CRDs come up in nearly every Kubernetes or OpenShift interview that touches Operators.

| Question | What a strong answer includes |
|---|---|
| What is a CRD? | A cluster scoped object that adds a new API type served by the existing API server |
| CRD versus custom resource? | The CRD is the type definition; a CR is one object of that type |
| CRD versus controller? | The CRD stores and validates data; the controller acts on it |
| How do you validate input? | Structural OpenAPI v3 schema, enums and ranges, CEL rules, webhooks only when needed |
| What does the status subresource do? | Separates spec and status writes and makes generation change only on spec changes |
| How do CRDs reach an OpenShift cluster? | Usually OLM creates the owned CRDs listed in an Operator's CSV |

#### A weak answer and a strong one

> A CRD is a way to create your own Kubernetes objects, and Operators use them.

> A CRD is a cluster scoped object that registers a new API type with the existing API server, with a group, names, versions and an OpenAPI schema. The server then stores, validates and serves those objects, but a controller does the actual work. After a typo crash looped our controller, I added types, enums, ranges and a CEL rule to our CRD, so the same mistake now fails at oc apply with a clear message.

The strong answer separates storage from behaviour, names the validation tools and ends with a real fix. That invites follow up questions about CEL or versions, which you can now answer.

---

## 10. Try This Today

You can do all of this for free on OpenShift Local (formerly CodeReady Containers) on your laptop, or in the Developer Sandbox if your account there has CRD rights. On the Sandbox you can read and explain CRDs, but creating one needs cluster admin, so OpenShift Local or a kind cluster is the better choice.

- **Explore:** run `oc get crd | wc -l` and `oc explain subscription.spec` to read a real CRD's schema.
- **Create:** save the strict AppConfig CRD from this lesson, apply it and wait for Established.
- **Break it:** apply the bad orders-config YAML and read both validation errors.
- **Test CEL:** set `minReplicas: 8` and `maxReplicas: 4` and confirm the CEL message appears.
- **Clean up:** `oc delete crd appconfigs.platform.example.com` and watch every AppConfig disappear with it.

---

## 11. Key Takeaways

- A CRD adds a new resource type to the OpenShift API without touching the API server code.
- Its name must be plural dot group, and it is cluster scoped, so only cluster admins create it.
- A structural schema with types, required fields, enums, ranges and CEL rules stops bad input before it is stored.
- Printer columns, short names and the status subresource make a CRD pleasant and safe to use.
- Deleting a CRD deletes every object of its kind, so treat it like dropping a database table.
- Next up is **Custom Resources**, which looks at the objects themselves: how to create, read, update and own them day to day.
