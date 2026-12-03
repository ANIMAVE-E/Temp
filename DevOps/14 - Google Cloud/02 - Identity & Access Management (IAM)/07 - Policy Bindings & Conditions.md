# Policy Bindings & Conditions

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-policy-bindings-conditions

Sara ran the platform team at an insurtech company in Pune that settled about 18,000 motor claims a month. Claim photos, survey reports and garage invoices lived in Cloud Storage, roughly 2.1 TB of them. Over three years the company had worked with a long line of outside partners: a claims analytics vendor, two contract developer teams, a data labelling agency and several freelance auditors. Each one had been given access on Google Cloud with a quick `gcloud projects add-iam-policy-binding`, usually on a Friday evening, always with a promise to remove it later.

Later never came. An ISO 27001 audit in March found 37 bindings for people and groups who no longer worked with the company. The worst one was a vendor group that still had read access to every claims bucket, five months after its contract ended. Nobody had misused it, but the auditor did not care about luck. Sara had two weeks to clean up and, more importantly, to make sure temporary access would end on its own in future. The tool for that already sat inside every IAM policy: the **binding**, and its optional **condition**.

![Map of this topic. At the top is Policy Bindings and Conditions. Below it are six parts: binding anatomy, with role, members and condition. CEL expressions on time, names and tags. gcloud in practice, to add, read and remove bindings. Common patterns such as expiry, working hours and buckets. Sara's cleanup, access that ends itself. And interview questions, what they really ask.](../images/gcp-policy-bindings-conditions/1796026376480-793617978.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Binding and a Condition Are

> 💡 **In one line**
> 
> A binding is one entry in a Google Cloud allow policy that grants a single role to a list of members, and a condition is an optional rule attached to that binding, written in Common Expression Language (CEL), that decides on every request whether the grant applies right now.

Every project, folder, organization and many individual resources (a bucket, a Pub/Sub topic, a service account) carry an **allow policy**. The policy is just a list of bindings plus two bookkeeping fields: an `etag` for safe concurrent edits and a `version` number.

Without a condition, a binding is permanent and total. If `group:claims-vendor` has `roles/storage.objectViewer` on the project, it can read every object in every bucket in that project, today and three years from now. A condition changes that. It can say "only until 31 March 2027" or "only for the bucket named claims-vendor-share" or "only on weekdays between 9 and 7 IST". It never adds permissions. It only decides when the permissions of the role switch on.

> A role answers what someone can do. A condition answers when and where that grant counts.

---

## 2. Anatomy of a Binding

Here is the shape of a binding inside an allow policy. Each part has a fixed job.

![Structure of an allow policy from top to bottom. At the top, in black, is the allow policy with version 3, an etag and a list of bindings. Below it, in yellow, is one binding, a single grant inside the policy. The binding has three children: the role, for example roles/storage.objectViewer; the members, for example group:claims-vendor; and the condition, in yellow, which is optional and narrows the grant. Under the condition is a white box listing its three fields: title, description and expression, with the expression written in CEL.](../images/gcp-policy-bindings-conditions/1796026378023-915464386.png)

*A binding ties one role to its members. The condition is an optional rule that sits on top.*

- **role:** exactly one role per binding, such as `roles/storage.objectViewer` or a custom role like `projects/shieldcover-prod/roles/claimsReader`.
- **members:** one or more principals with a type prefix: `user:`, `group:`, `serviceAccount:`, `domain:`, or a principal identifier for workload and workforce identity federation.
- **condition.title:** a short required name. Keep it meaningful, like `vendor-expiry-2027-03-31`, because it shows up in audits and in gcloud prompts.
- **condition.description:** optional free text explaining why the rule exists.
- **condition.expression:** the CEL expression that must evaluate to true for the binding to apply.

The same role can appear in several bindings, each with a different condition. A member who appears in two bindings for the same role gets access whenever *either* binding applies. That detail matters later when you wonder why an expiry seems to do nothing.

---

## 3. Writing Conditions in CEL

Common Expression Language is a small, safe expression language. It has no loops and cannot call out to other systems, so it is cheap to evaluate on every API call. You mostly combine a few attributes with `&&`, `||` and `!`.

| Attribute or function | What it checks | Example |
|---|---|---|
| request.time | Time of the request, in UTC | request.time < timestamp("2027-04-01T00:00:00Z") |
| getHours(), getDayOfWeek() | Hour or weekday in a time zone (Sunday is 0) | request.time.getHours("Asia/Kolkata") >= 9 |
| resource.name | Full resource name of the target | resource.name.startsWith("projects/_/buckets/claims-vendor-share/") |
| resource.type | Kind of resource | resource.type == "storage.googleapis.com/Bucket" |
| resource.service | Google Cloud API being called | resource.service == "secretmanager.googleapis.com" |
| resource.matchTag() | Tag attached to the resource or inherited | resource.matchTag("123456789012/env", "dev") |

Two practical warnings. First, `request.time` works for any service that supports conditions, but resource attributes are only sent by services that support them, and resource name formats differ per service. A Cloud Storage object is `projects/_/buckets/BUCKET/objects/PATH`, while a Compute Engine VM is `projects/PROJECT/zones/ZONE/instances/NAME`. Check the format before you write a `startsWith`. Second, every timestamp is in UTC unless you pass a time zone, so midnight IST is `18:30:00Z` the day before.

---

## 4. Conditions in Practice with gcloud

Sara gave the claims vendor a fresh bucket called `claims-vendor-share` and wrote one condition that combined an expiry date with a bucket check. Keeping it in a file avoids quoting trouble on the command line.

```yaml
title: vendor-expiry-2027-03-31
description: Claims vendor access ends with the contract
expression: >-
  request.time < timestamp("2027-04-01T00:00:00Z") &&
  (resource.name == "projects/_/buckets/claims-vendor-share" ||
  resource.name.startsWith("projects/_/buckets/claims-vendor-share/"))
```

*cond.yaml. The equality covers the bucket itself (needed to list objects) and the prefix with a trailing slash covers its objects, so a bucket named claims-vendor-share-old does not match.*

```bash
gcloud projects add-iam-policy-binding shieldcover-prod \
  --member="group:claims-vendor@partner.example.com" \
  --role="roles/storage.objectViewer" \
  --condition-from-file=cond.yaml
```

*Grant the role on the project, limited by the condition. gcloud prints the updated policy.*

```plaintext
Updated IAM policy for project [shieldcover-prod].
bindings:
- condition:
    description: Claims vendor access ends with the contract
    expression: request.time < timestamp("2027-04-01T00:00:00Z") && (resource.name
      == "projects/_/buckets/claims-vendor-share" || resource.name.startsWith("projects/_/buckets/claims-vendor-share/"))
    title: vendor-expiry-2027-03-31
  members:
  - group:claims-vendor@partner.example.com
  role: roles/storage.objectViewer
- members:
  - group:platform-admins@shieldcover.example.com
  role: roles/owner
etag: BwYk3Xb2pQA=
version: 3
```

This is what the output looks like in Cloud Shell; your etag and other bindings will differ. Notice `version: 3`. Conditions only exist in policy version 3, and gcloud requests and writes version 3 for you. If you use the REST API or a client library yourself, you must ask for version 3 when reading with `getIamPolicy` and send it when writing. Older readers that ask for version 1 do not get the conditions back, and writing such a policy back can fail or confuse the next person.

#### Quick one liners for other cases

```bash
gcloud projects add-iam-policy-binding shieldcover-prod \
  --member="user:freelance.auditor@example.com" \
  --role="roles/viewer" \
  --condition=None

gcloud storage buckets add-iam-policy-binding gs://claims-vendor-share \
  --member="group:claims-vendor@partner.example.com" \
  --role="roles/storage.objectViewer" \
  --condition='expression=request.time < timestamp("2027-04-01T00:00:00Z"),title=vendor-expiry-2027-03-31'
```

*`--condition=None` says "no condition" explicitly. Once a policy has any conditional binding, gcloud asks for it in scripts. The second command puts a time condition directly on the bucket, which requires uniform bucket level access on that bucket.*

#### Listing every conditional binding

```bash
gcloud projects get-iam-policy shieldcover-prod \
  --flatten="bindings[].members" \
  --filter="bindings.condition:*" \
  --format="table(bindings.role, bindings.members, bindings.condition.title)"
```

```plaintext
ROLE                         MEMBERS                                      TITLE
roles/storage.objectViewer   group:claims-vendor@partner.example.com      vendor-expiry-2027-03-31
roles/logging.viewer         group:l1-support@shieldcover.example.com     support-business-hours
```

---

## 5. How a Conditional Binding Is Evaluated

The condition is not checked once when you save the policy. IAM evaluates it on every single request, which is exactly why an expiry date works without anyone touching the policy again.

![Evaluation flow for a conditional binding. First row, left to right: a request arrives, the vendor reads an object. IAM finds bindings whose role has the permission. IAM checks the condition, highlighted in yellow, fresh on every request. Second row: if the condition is true, shown in black, access is granted. If it is false, shown in grey, the binding is ignored.](../images/gcp-policy-bindings-conditions/1796026379170-603792993.png)

*A false condition does not deny anything. It simply makes that one binding invisible for that request.*

1. A principal calls an API, for example `storage.objects.get` on a claim photo.
2. IAM collects the allow policies on the resource and every ancestor: bucket, project, folders, organization.
3. It looks for bindings whose role contains the permission and whose members include the caller.
4. For each conditional binding it evaluates the CEL expression with the current request attributes.
5. If at least one matching binding applies (no condition, or condition true), and no deny policy blocks it, access is granted.

> **Note**
> 
> A condition that evaluates to false is not a deny. If the same vendor group also has an unconditional `roles/viewer` binding on the project, that second binding still grants object reads. Conditions narrow one binding; they never cancel another binding.

---

## 6. Common Patterns and Limits

| Need | Condition pattern | Watch out for |
|---|---|---|
| Contractor access for 90 days | request.time < timestamp(...) | Expired binding stays in the policy until you remove it |
| Support team in working hours | getDayOfWeek and getHours in Asia/Kolkata | Night on call staff need a separate binding |
| One bucket out of many | resource.name equality plus prefix with slash | Prefix without slash also matches similar names |
| Only dev resources | resource.matchTag on an env tag | Tags must be attached before the condition helps |
| Delegated admin who can grant only a few roles | api.getAttribute on modifiedGrantsByRole | Pair with roles/resourcemanager.projectIamAdmin |

Some things cannot be conditional at all. You cannot attach a condition to a binding for the basic roles `roles/owner`, `roles/editor` or `roles/viewer`, and conditional bindings cannot include `allUsers` or `allAuthenticatedUsers`. Google also caps how many conditional bindings one policy can hold, so a policy with hundreds of one off conditions is a sign you need groups or a just in time tool such as Privileged Access Manager instead.

---

## 7. Sara's Cleanup, Done Properly

With the basics clear, Sara worked through the audit list in one afternoon and then changed how access was handed out.

1. **Export:** `gcloud projects get-iam-policy shieldcover-prod --format=yaml > policy.yaml` as the record of what existed.
2. **Remove the stale grants:** `gcloud projects remove-iam-policy-binding` for each of the 37 bindings, using `--all` where one member had several conditional copies of the same role.
3. **Swap Editor for narrow roles:** the two contract dev teams lost `roles/editor` and got `roles/run.developer` and `roles/logging.viewer` with an expiry, because basic roles cannot carry conditions.
4. **Give vendors their own bucket:** claims data for the vendor is copied to `claims-vendor-share`, protected by the condition from section 4.
5. **Make expiry the default:** a small internal form now refuses any external grant without an end date, and writes the condition file itself.
6. **Clean up monthly:** a scheduled job lists conditional bindings whose titles carry a past date, so expired entries are removed and the policy stays readable.

> 💡 **What changed**
> 
> Sara did not stop trusting vendors. The default changed from "access lasts until someone remembers" to "access ends on a date written into the grant itself". When the next contract ended, the vendor lost access at midnight with nobody on the team doing anything.

---

## 8. Common Myths

**✅ Pros**

- Reality: a condition can only narrow a binding; it never grants more than the role holds.
- Reality: conditions are evaluated on every request, so expiry is enforced to the minute.
- Reality: other unconditional bindings still grant access, so check the whole policy hierarchy.
- Reality: expired bindings stay in the policy as dead entries until someone removes them.

**❌ Cons**

- Myth: a condition can add extra permissions in special situations.
- Myth: IAM checks the condition once and caches the answer for the day.
- Myth: a false condition blocks the member everywhere, like a deny rule.
- Myth: Google deletes a binding automatically once its time condition has passed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing IST times as if they were UTC | Access ends 5 hours 30 minutes late | Use Z timestamps converted correctly, or pass Asia/Kolkata to time functions |
| Prefix check without a trailing slash | claims-vendor-share-old also matches | Use equality for the bucket plus prefix ending in a slash |
| Matching only object names on Storage | Listing fails because list checks the bucket | Include the bucket resource name in the condition |
| Using the REST API with policy version 1 | Conditions disappear or the write fails | Always request and send version 3 |
| Leaving an old unconditional binding in place | The expiry seems to do nothing | Search the policy for every binding of that member |

---

## 10. Interview Questions on This Topic

Conditions come up in cloud security and platform interviews, usually right after a question on predefined and custom roles.

| Question | What a strong answer includes |
|---|---|
| What is inside an IAM binding? | One role, a list of members, an optional condition with title, description and CEL expression |
| How would you give a contractor 30 days of access? | Conditional binding on request.time, a narrow role, ideally on a group |
| Why might a condition seem ignored? | Another unconditional binding grants it, or the tool used policy version 1 |
| Can a condition broaden access? | No, it only limits when the binding applies |
| What cannot be conditional? | Basic roles, and allUsers or allAuthenticatedUsers members |

#### A weak answer and a strong one

> I would give the contractor access and then remove it after 30 days.

> I would add the contractor to a group, grant that group a narrow predefined role with a condition like request.time before the end date, and scope it with resource.name if they only need one bucket. Conditions are evaluated on every request, so access ends on time even if nobody remembers. I would also check there is no other unconditional binding for that group, and a monthly job would remove the expired entries so the policy stays clean.

The strong answer uses groups, a narrow role, the right attributes, and shows the candidate knows that a condition never overrides another binding.

---

## 11. Try This Today

This exercise costs nothing on a free trial or free tier project. Use Cloud Shell so you do not install anything.

- **Create a test bucket:** `gcloud storage buckets create gs://YOUR_PROJECT-cond-lab --location=asia-south1 --uniform-bucket-level-access`.
- **Grant with an expiry:** give a second Google account `roles/storage.objectViewer` on that bucket with a condition ending 15 minutes from now in UTC.
- **Test it:** sign in as the second account, read an object, wait for the time to pass and try again. The read now returns a 403.
- **Inspect:** run `gcloud storage buckets get-iam-policy gs://YOUR_PROJECT-cond-lab --format=yaml` and notice the expired binding is still listed.
- **Clean up:** remove the binding and delete the bucket with `gcloud storage rm -r gs://YOUR_PROJECT-cond-lab`.

---

## 12. Key Takeaways

- A binding grants one role to a list of members; a policy is a list of bindings plus an etag and a version.
- A condition is a CEL expression with a title that decides, on every request, whether the binding applies.
- Conditions only narrow access, and they need policy version 3.
- request.time handles expiry and working hours; resource.name, resource.type and tags scope access to specific resources.
- A false condition is not a deny; other bindings can still grant the same permission.
- Next up is **Resource Hierarchy (Org, Folder, Project)**, which shows how policies set at the organization and folder levels flow down to every project below them.
