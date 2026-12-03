# Schema validation

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-schema-validation

Krishna was a platform engineer at an edtech company in Noida. The OpenShift 4.20 cluster ran a small database operator built in house: teams created an `AppDatabase` custom resource, and the operator provisioned PostgreSQL with storage, replicas and nightly backups. It was popular. About 60 AppDatabase objects existed, and nobody needed a ticket anymore.

Then came results week. One team typed `storageGB: 5000` instead of `500`, and the operator dutifully created a 5 TB volume that would cost about ₹34,000 a month. Another team wrote `backups:` instead of `backup:`. The cluster accepted both without a word, because the CRD schema said only *spec is an object, keep whatever is inside*. The operator never saw a backup setting, so that database had no backups for 19 days. Krishna found out only when a student data restore was requested and there was nothing to restore from.

![Map of this topic. A black header node, Schema validation, points to six parts. What it checks, shape, types and limits. CEL rules, cross field and immutable checks. Where it runs, inside the API server. Testing it, Krishna's dry run CI. OpenAPI keywords such as enum, minimum and pattern. And interview questions, what they really ask.](../images/openshift-schema-validation/1796023885451-320593442.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Schema Validation Means

> 💡 **In one line**
> 
> Schema validation is the API server checking every custom resource against the OpenAPI v3 schema and CEL rules in its CRD, so a wrong type, an out of range number or an unknown field is rejected before it is stored or seen by any controller.

In the last topic each CRD version carried a schema under `openAPIV3Schema`. That schema is not documentation. The API server enforces it on every create, update and patch. A good schema turns your CRD into a typed API: users get instant, clear errors, and your controller can trust the data it reads.

Krishna's original CRD had the loosest schema possible. It is still common in early operators because it gets a demo working quickly.

```yaml
schema:
  openAPIV3Schema:
    type: object
    properties:
      spec:
        type: object
        x-kubernetes-preserve-unknown-fields: true
```

*The loose schema. Anything under spec is accepted and kept, typos included.*

> If the API server does not reject bad input, your controller has to, and by then the object is already saved.

---

## 2. Where Validation Happens in a Request

Validation is one stage in the API server's request path. Knowing the order explains which errors you see and when.

![Request path in two rows. Top row: oc apply sends the AppDatabase YAML. Decode, which prunes unknown fields and applies defaults. Mutating admission, where webhooks may change the object. Bottom row: schema and CEL, the OpenAPI checks plus rules, highlighted in yellow. Validating admission, policies and webhooks. Finally, in black, etcd, which holds only valid objects.](../images/openshift-schema-validation/1796023886828-373359718.png)

*Schema and CEL checks run inside the API server, after defaults and mutation and before the object is saved.*

- **Decode:** the body is parsed. Unknown fields are pruned, or rejected when the client asks for strict field validation, which `oc apply` does by default.
- **Defaulting:** fields with a `default` in the schema are filled in when missing.
- **Schema and CEL:** types, ranges, patterns, required fields and `x-kubernetes-validations` rules are checked.
- **Admission:** ValidatingAdmissionPolicy objects and admission webhooks get a final say. The next topic covers webhooks.

---

## 3. The OpenAPI Keywords You Will Use

A CRD schema is a structural subset of OpenAPI v3. Every field needs a `type`, and these keywords do most of the work.

| Keyword | Example | What it rejects or does |
|---|---|---|
| type | integer, string, boolean, object, array | Wrong types, like "500" as a string for an integer |
| required | [engine, version, storageGB] | Objects missing those fields |
| enum | [postgresql, mysql] | Any value outside the list, like postgres |
| minimum and maximum | 10 and 500 | Numbers out of range, like 5000 |
| pattern | ^[0-9]+(\.[0-9]+)?$ | Strings that do not match the regular expression |
| maxLength and maxItems | 18 and 10 | Oversized strings and lists; also keeps CEL cost low |
| default | silver, 1, 7 | Nothing; it fills the value in when missing |
| description | Disk size in GB | Nothing; it appears in oc explain |

> **Note**
> 
> Leaving out `x-kubernetes-preserve-unknown-fields` turns on pruning, which drops unknown fields silently for clients that do not ask for strict validation. Keep that marker only on fields that truly hold free form data, such as embedded raw configuration.

---

## 4. A Tight Schema for AppDatabase

Here is the CRD Krishna rewrote. Every field has a type, the risky numbers have limits, and three CEL rules cover what plain OpenAPI cannot express.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: appdatabases.platform.example.in
spec:
  group: platform.example.in
  scope: Namespaced
  names:
    kind: AppDatabase
    plural: appdatabases
    singular: appdatabase
    shortNames:
      - adb
  versions:
    - name: v1
      served: true
      storage: true
      subresources:
        status: {}
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              required:
                - engine
                - version
                - storageGB
              x-kubernetes-validations:
                - rule: "self.tier != 'gold' || self.replicas >= 3"
                  message: "gold tier needs at least 3 replicas"
              properties:
                engine:
                  type: string
                  enum:
                    - postgresql
                    - mysql
                  x-kubernetes-validations:
                    - rule: "self == oldSelf"
                      message: "engine cannot be changed after creation"
                version:
                  type: string
                  pattern: '^[0-9]+(\.[0-9]+)?$'
                storageGB:
                  type: integer
                  description: Disk size in GB, between 10 and 500.
                  minimum: 10
                  maximum: 500
                  x-kubernetes-validations:
                    - rule: "self >= oldSelf"
                      message: "storageGB can only grow"
                tier:
                  type: string
                  enum:
                    - bronze
                    - silver
                    - gold
                  default: silver
                replicas:
                  type: integer
                  minimum: 1
                  maximum: 5
                  default: 1
                backup:
                  type: object
                  default: {}
                  properties:
                    enabled:
                      type: boolean
                      default: true
                    retentionDays:
                      type: integer
                      minimum: 1
                      maximum: 35
                      default: 7
                allowedCIDRs:
                  type: array
                  maxItems: 10
                  items:
                    type: string
                    maxLength: 18
            status:
              type: object
              properties:
                phase:
                  type: string
```

*Types, ranges, enums, defaults and CEL rules on one CRD. The storageGB limit alone would have stopped the 5 TB volume.*

Read it top to bottom. `required` forces the three fields every database needs. `enum` fixes the engine and tier to known values. `minimum` and `maximum` cap storage at 500 GB. `backup` has `default: {}`, so even if a team leaves it out, the nested defaults switch backups on with 7 days of retention.

Once applied, the schema also powers documentation. `oc explain` reads the description straight from the CRD. The output below is from an OpenShift 4.20 cluster.

```bash
oc explain appdatabase.spec.storageGB
```

```plaintext
GROUP:      platform.example.in
KIND:       AppDatabase
VERSION:    v1

FIELD: storageGB <integer>

DESCRIPTION:
    Disk size in GB, between 10 and 500.
```

---

## 5. CEL Rules for What OpenAPI Cannot Say

OpenAPI checks one field at a time. Real rules often involve two fields, or the difference between the old and new object. For that, CRDs support **CEL**, the Common Expression Language, through `x-kubernetes-validations`. It has been GA in Kubernetes since 1.29, so every current OpenShift 4 release supports it.

| Rule in Krishna's CRD | Placed on | What it means |
|---|---|---|
| self.tier != 'gold' \|\| self.replicas >= 3 | spec | A gold database must run at least 3 replicas |
| self == oldSelf | spec.engine | The engine cannot change after creation |
| self >= oldSelf | spec.storageGB | Storage can grow but never shrink |

`self` is the value at the place the rule sits. `oldSelf` is the previous value, and a rule that uses it is a **transition rule**: it runs only on updates, never on create. That matches reality, because a cloud volume can be expanded but not shrunk, and switching PostgreSQL to MySQL in place is not a thing.

![Decision for one transition rule. An update arrives that changes storageGB from 200 to 100. The CEL rule self >= oldSelf, highlighted in yellow, evaluates it. If true, the update is accepted and saved to etcd, shown in black. If false, the update is rejected with a 422 error and the message storageGB can only grow.](../images/openshift-schema-validation/1796023890125-260856546.png)

*A transition rule compares the new value with the old one on every update.*

> 💡 **Why CEL beats a webhook here**
> 
> CEL rules run inside the API server. There is no extra service to deploy, no TLS certificate to rotate and no outage when a pod is down. Reach for a webhook only when a check needs data outside the object, such as calling another system.

---

## 6. Seeing the Errors Teams Will See

Test the schema with `--dry-run=server`. The request goes through every stage, including validation and admission, but nothing is saved. The outputs below come from an OpenShift 4.20 cluster with the new CRD.

```yaml
apiVersion: platform.example.in/v1
kind: AppDatabase
metadata:
  name: results-db
  namespace: exams
spec:
  engine: postgresql
  version: "16"
  storageGB: 5000
  tier: gold
  replicas: 3
  backups:
    enabled: true
```

*results-db.yaml, with the two mistakes from results week.*

```bash
oc apply --dry-run=server -f results-db.yaml
```

```plaintext
Error from server (BadRequest): error when creating "results-db.yaml": AppDatabase in version "v1" cannot be handled as a AppDatabase: strict decoding error: unknown field "spec.backups"
```

Fix the typo to `backup` and run it again. Now the number is caught.

```plaintext
The AppDatabase "results-db" is invalid: spec.storageGB: Invalid value: 5000: spec.storageGB in body should be less than or equal to 500
```

Set `replicas: 1` on a gold database, or try to shrink storage on an existing one, and the CEL messages appear exactly as written in the CRD.

```plaintext
The AppDatabase "results-db" is invalid: spec: Invalid value: "object": gold tier needs at least 3 replicas
The AppDatabase "results-db" is invalid: spec.storageGB: Invalid value: "integer": storageGB can only grow
```

---

## 7. Krishna's Fix, Replayed Properly

Krishna rolled out the tight schema over one week without breaking any of the 60 existing databases.

1. **Audit what exists:** export every AppDatabase with `oc get appdatabases -A -o yaml` and list the fields teams actually use.
2. **Write the schema:** types, required fields, ranges, enums, defaults and the three CEL rules.
3. **Check old objects:** run each exported object through `oc apply --dry-run=server` against a test cluster with the new CRD. Four failed and were fixed with their teams first.
4. **Apply the CRD:** existing objects stay as they are; the rules apply on their next update.
5. **Gate pull requests:** a CI job runs server side dry run on every changed manifest.
6. **Fix the incident:** the 5 TB database was still empty, so the team deleted it and recreated it at 500 GB, and the database that missed backups got a corrected `backup` block.

```bash
#!/usr/bin/env bash
set -euo pipefail
status=0
for f in databases/*.yaml; do
  if ! oc apply --dry-run=server -f "$f" > /dev/null; then
    echo "rejected: $f"
    status=1
  fi
done
exit "$status"
```

*The CI step. A non zero exit fails the pull request and prints which file was rejected.*

In the first month the CI job rejected 41 manifests, mostly typos and storage sizes over the limit. None of them reached the cluster, the operator stopped seeing garbage, and the next results week passed with every database backed up.

---

## 8. Common Myths

**✅ Pros**

- Reality: the API server enforces the schema on every write.
- Reality: CEL rules can compare two fields and old with new values.
- Reality: preserve unknown fields hides typos; use it only for free form data.
- Reality: existing objects are checked again on their next update, so audit them first.

**❌ Cons**

- Myth: the CRD schema is just documentation for oc explain.
- Myth: cross field checks always need a validating webhook.
- Myth: preserve unknown fields is a harmless way to stay flexible.
- Myth: a new schema only affects objects created after it is applied.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving spec as preserve unknown fields | Typos are stored and silently ignored | Give every field a type and drop the marker |
| No limits on sizes and counts | One typo provisions 5 TB or 500 replicas | Add minimum, maximum and maxItems |
| Checking cross field rules in the controller | Bad objects are already saved and retried forever | Use CEL rules in the CRD |
| Unbounded lists and strings in CEL rules | The CRD is rejected for exceeding the rule cost budget | Set maxItems and maxLength |
| Tightening the schema without an audit | Old objects fail on their next update | Dry run existing objects first |

---

## 10. Interview Questions on This Topic

Operator and platform interviews test whether you push validation into the API or leave it to the controller.

| Question | What a strong answer includes |
|---|---|
| What is a structural schema? | Every field typed; required for pruning and defaulting in apiextensions.k8s.io/v1 |
| What is pruning? | Unknown fields dropped at decode unless preserve unknown fields is set |
| How do you validate two fields together? | x-kubernetes-validations with a CEL rule on the parent object |
| How do you make a field immutable? | A transition rule self == oldSelf on that field |
| How do you test validation in CI? | oc apply --dry-run=server against a cluster with the CRD |

#### A weak answer and a strong one

> The operator checks the values when it reconciles and logs an error if something is wrong.

> I make the CRD reject bad input before it is saved. Every field gets a type and limits, enums cover fixed values, defaults fill the rest, and CEL rules handle cross field checks and immutability with oldSelf. Teams test with server side dry run in CI. The controller can then trust its input, and a webhook is only needed when a check depends on outside data.

The strong answer places validation at the API, names the exact mechanisms and explains when a webhook is still worth its cost.

---

## 11. Try This Today

Build and break a validated CRD in about 30 minutes on a free local cluster.

- **Get a cluster:** OpenShift Local with `crc start` (free with a Red Hat developer account) or `kind create cluster`; on kind, use `kubectl` in place of `oc`.
- **Apply the CRD:** save the AppDatabase CRD from section 4 and apply it. Run `oc explain appdatabase.spec`.
- **Break it:** dry run the results-db example, then try `engine: postgres`, `storageGB: 5` and a missing `version`. Note each error.
- **Test a transition rule:** create a valid object with 200 GB, then run `oc patch appdatabase results-db -n exams --type=merge -p '{"spec":{"storageGB":100}}'` and read the CEL message.
- **Check defaults:** create an object without `backup` and look at it with `oc get -o yaml` to see the defaults filled in.

---

## 12. Key Takeaways

- The API server enforces a CRD's OpenAPI schema on every write; it is not just documentation.
- Types, required, enum, ranges, patterns and defaults catch most bad input.
- Pruning drops unknown fields; preserve unknown fields hides typos, so use it rarely.
- CEL rules handle cross field checks, and transition rules with oldSelf handle immutability.
- Server side dry run in CI shows teams the exact errors before anything reaches the cluster.
- Next up is **Webhooks**, which covers the admission and conversion webhooks you need when a check or change depends on more than the object itself.
