# IAM Policies

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-iam-policies

Advik was the only platform engineer at an edtech company in Hyderabad that ran online mock tests for about 1.2 lakh students. Everything lived in one Google Cloud project called `padhai-prod`. Over two years the project had collected access the way an old phone collects apps: a contractor here, a vendor there, a few people with Owner because it was quicker. An internal audit flagged 31 principals with access, and the CTO asked Advik to clean it up before the board meeting.

Advik wrote a neat Terraform change on a Thursday afternoon. It listed the nine bindings the team actually needed and used `google_project_iam_policy`, because the name sounded right. The plan looked short and harmless. The apply took eleven seconds. Within four minutes Cloud Build deploys were failing with `PERMISSION_DENIED`, a scheduled result publishing job could not start, and two engineers were locked out of the console. The Terraform change had not edited the policy. It had replaced it, and 23 bindings, including the ones Google's own service agents needed, were gone. Results reached students 52 minutes late. To understand what went wrong, you need to understand the thing every IAM grant quietly edits: the **IAM policy**.

![Map of this topic. At the top, in black, is IAM Policies. Below it are six parts: one policy per resource, made of bindings, an etag and a version. Inheritance from organization to folder to project. Reading policies with gcloud, flatten and filter. Safe changes using read, modify, write. Terraform IAM resources: policy, binding and member. And interview questions, what they really ask.](../images/gcp-iam-policies/1796034385616-465172052.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an IAM Policy Actually Is

> 💡 **In one line**
> 
> An IAM allow policy is a single document attached to one Google Cloud resource that lists every binding of a role to a set of principals on that resource, plus an etag for safe concurrent edits and a version number.

Every resource that supports IAM, such as an organization, a folder, a project, a Cloud Storage bucket, a Pub/Sub topic or a service account, has exactly one allow policy. When you click *Grant access* in the console or run `gcloud projects add-iam-policy-binding`, you are not creating a new policy. You are editing that one shared document.

Google Cloud also has two other policy kinds: **deny policies**, which block specific permissions no matter what the allow policy says, and **principal access boundary policies**, which limit which resources a principal can ever reach. In daily conversation "the IAM policy" means the allow policy, and that is what this topic covers.

> A role says what can be done. A binding says who gets it. The policy is the list of all bindings on one resource.

---

## 2. Anatomy of a Policy

The quickest way to understand a policy is to look at one. This reads the allow policy of a project. The output below is from a project like Advik's; your project number, members and etag will differ.

```bash
gcloud projects get-iam-policy padhai-prod
```

*Reads the full allow policy. gcloud prints YAML by default; add `--format=json` for JSON.*

```plaintext
bindings:
- members:
  - serviceAccount:482913775104@cloudbuild.gserviceaccount.com
  role: roles/cloudbuild.builds.builder
- members:
  - serviceAccount:service-482913775104@compute-system.iam.gserviceaccount.com
  role: roles/compute.serviceAgent
- members:
  - group:platform-team@padhai.in
  role: roles/editor
- members:
  - user:cto@padhai.in
  role: roles/owner
- condition:
    expression: request.time < timestamp("2027-01-01T00:00:00Z")
    title: contractor-expiry
  members:
  - user:ravi.contractor@padhai.in
  role: roles/viewer
etag: BwYqK3mT8aE=
version: 3
```

- **bindings:** the real content. Each binding has exactly one `role` and a list of `members`, written with a type prefix such as `user:`, `group:`, `serviceAccount:` or `domain:`.
- **condition:** optional, inside a single binding. It makes the grant apply only when an expression is true, like an expiry date. The next topics cover conditions in depth.
- **etag:** a fingerprint of this exact version of the policy. It changes on every write and protects against two people overwriting each other.
- **version:** `1` for policies with no conditions, `3` when any binding has a condition. A client that writes conditional bindings must send version 3.

Notice the two service accounts at the top. Nobody on Advik's team added them by hand. Google added them when the Cloud Build and Compute Engine APIs were turned on. They are part of the policy all the same, and replacing the policy deletes them too.

---

## 3. Inheritance: How Policies Combine

Policies sit at every level of the resource hierarchy. When someone tries to read an object in a bucket, IAM does not look only at the bucket. It collects the allow policies on the bucket, the project, every folder above it and the organization, and the principal gets access if *any* binding on that path grants the needed permission.

![How allow policies combine, from top to bottom. The organization policy gives the security team roles/viewer. The folder policy gives the platform team roles/editor. The project policy gives Cloud Build roles/cloudbuild.builds.builder. The bucket policy gives exam-ops roles/storage.objectViewer. All four feed into a yellow box: effective access on the bucket is the union of all four policies. At the bottom, in black: allowed if any binding matches, unless a deny policy blocks it.](../images/gcp-iam-policies/1796034386208-160854845.png)

*Allow policies only add up. A lower policy cannot take away a grant made higher in the hierarchy.*

This is the most misunderstood rule in Google Cloud IAM. If the platform team has Editor on the folder, removing them from the project policy changes nothing; they still inherit Editor. Allow policies never subtract. The only way to block an inherited grant is a deny policy, which is checked before allow policies.

```bash
gcloud projects get-ancestors-iam-policy padhai-prod
```

*Prints the allow policy of the project and of every folder and organization above it, so you can see inherited grants in one place.*

---

## 4. Reading Policies Like an Engineer

A real project policy can run to hundreds of lines. You rarely read it raw. You flatten it into one row per member and filter it.

```bash
gcloud projects get-iam-policy padhai-prod \
  --flatten="bindings[].members" \
  --format="table(bindings.role, bindings.members)" \
  --filter="bindings.members:platform-team@padhai.in"
```

*`--flatten` turns each member into its own row, `--format=table` picks the columns and `--filter` keeps only matching rows.*

```plaintext
ROLE          MEMBERS
roles/editor  group:platform-team@padhai.in
```

To answer "where does this person have access across the whole organization?", Cloud Asset Inventory searches every allow policy at once:

```bash
gcloud asset search-all-iam-policies \
  --scope=organizations/739201846615 \
  --query="policy:ravi.contractor@padhai.in" \
  --format="value(resource)"
```

*Lists every resource whose allow policy mentions this principal. You need the Cloud Asset Viewer role on the scope.*

```plaintext
//cloudresourcemanager.googleapis.com/projects/482913775104
//storage.googleapis.com/padhai-exam-papers
```

---

## 5. Changing Policies Safely: Read, Modify, Write

Every change to an allow policy, from any tool, follows the same three steps: read the current policy with its etag, change it in memory, then write the whole policy back with the etag you read. IAM accepts the write only if the etag still matches the stored policy.

![The read, modify, write cycle. Top row from left to right: getIamPolicy returns the policy and its etag. Edit in memory, changing a binding. setIamPolicy sends the same etag back. Below it, in yellow, IAM compares the etag sent with the stored one. If they match, the policy is saved and a new etag is issued, shown in black. If the etag changed because someone else wrote in between, the call is ABORTED and you must read again and retry, shown in grey.](../images/gcp-iam-policies/1796034386798-205480625.png)

*The etag turns a silent lost update into a loud, retryable error.*

#### The everyday way: add and remove a binding

```bash
gcloud projects add-iam-policy-binding padhai-prod \
  --member="group:exam-ops@padhai.in" \
  --role="roles/logging.viewer" \
  --condition=None
```

*gcloud does the whole read, modify, write cycle for you and retries on an etag conflict. `--condition=None` is needed once a policy has conditional bindings, otherwise gcloud asks interactively.*

```plaintext
Updated IAM policy for project [padhai-prod].
bindings:
- members:
  - serviceAccount:482913775104@cloudbuild.gserviceaccount.com
  role: roles/cloudbuild.builds.builder
...
etag: BwYqK5dN1cQ=
version: 3
```

#### The manual way: edit the whole file

```bash
gcloud projects get-iam-policy padhai-prod --format=json > policy.json
gcloud projects set-iam-policy padhai-prod policy.json
```

*Useful for bulk edits. Keep the `etag` field in the file so a concurrent change is caught instead of overwritten.*

If a teammate changed the policy between your two commands, the write fails like this:

```plaintext
ERROR: (gcloud.projects.set-iam-policy) ABORTED: There were concurrent policy changes. Please retry the whole read-modify-write with exponential backoff.
```

> **Note**
> 
> Policy changes usually take effect within about two minutes, and in some cases can take seven minutes or more to reach every service. If a new grant seems not to work, wait a few minutes before adding a broader role.

---

## 6. Terraform: Three Resources, Three Behaviours

This is where Advik's Thursday went wrong. The Google provider offers three ways to manage project IAM, and they differ in how much of the policy they own.

| Resource | What it owns | Effect of anything not in your code | When to use |
|---|---|---|---|
| google_project_iam_policy | The entire allow policy | Deleted on apply, including service agents | Almost never; only with a full, reviewed list |
| google_project_iam_binding | All members of one role | Other members of that role are removed | When one team owns a role completely |
| google_project_iam_member | One role for one member | Left alone | The safe default for most teams |

```hcl
data "google_iam_policy" "cleanup" {
  binding {
    role    = "roles/editor"
    members = ["group:platform-team@padhai.in"]
  }
}

resource "google_project_iam_policy" "prod" {
  project     = "padhai-prod"
  policy_data = data.google_iam_policy.cleanup.policy_data
}
```

*The dangerous pattern. Whatever this list does not mention is removed from the project, even bindings Google created.*

```hcl
resource "google_project_iam_member" "cloudbuild_builder" {
  project = "padhai-prod"
  role    = "roles/cloudbuild.builds.builder"
  member  = "serviceAccount:482913775104@cloudbuild.gserviceaccount.com"
}

resource "google_project_iam_member" "exam_ops_logs" {
  project = "padhai-prod"
  role    = "roles/logging.viewer"
  member  = "group:exam-ops@padhai.in"
}
```

*The additive pattern. Each resource adds one member to one role and never touches the rest of the policy.*

Never mix `google_project_iam_policy` with the other two for the same project, and never manage the same role with both `_binding` and `_member`. They fight on every apply.

---

## 7. Advik's Incident, Fixed Properly

Every `SetIamPolicy` call is written to Admin Activity audit logs, which are always on and kept for 400 days. That is how Advik found out exactly what the apply had removed. On the day it took 52 minutes of guessing. Written down as a runbook, the same recovery now takes under fifteen.

```bash
gcloud logging read \
  'protoPayload.methodName="SetIamPolicy" AND resource.type="project"' \
  --project=padhai-prod --freshness=1d --limit=1 \
  --flatten="protoPayload.serviceData.policyDelta.bindingDeltas[]" \
  --format="table(protoPayload.serviceData.policyDelta.bindingDeltas.action, protoPayload.serviceData.policyDelta.bindingDeltas.role, protoPayload.serviceData.policyDelta.bindingDeltas.member)"
```

*The audit entry holds a policy delta: every binding added or removed by that write.*

```plaintext
ACTION  ROLE                              MEMBER
REMOVE  roles/cloudbuild.builds.builder   serviceAccount:482913775104@cloudbuild.gserviceaccount.com
REMOVE  roles/compute.serviceAgent        serviceAccount:service-482913775104@compute-system.iam.gserviceaccount.com
REMOVE  roles/logging.viewer              group:exam-ops@padhai.in
...
```

1. **Stop the bleeding:** pause the Terraform pipeline so the next apply does not delete the restored bindings again.
2. **Find the delta:** read the `SetIamPolicy` audit entry and list every `REMOVE` action.
3. **Restore service agents first:** add back the Cloud Build and Compute Engine service agent bindings, since deploys depend on them.
4. **Restore people next:** re-add only the human bindings that the audit said were still needed.
5. **Rewrite the code:** replace `google_project_iam_policy` with one `google_project_iam_member` per real grant.
6. **Remove the extras deliberately:** remove the unwanted principals one by one, each in its own reviewed change.

> 💡 **What changed**
> 
> The goal was the same: fewer people with access. The difference was treating the policy as a shared document that other actors, including Google itself, also write to. Advik now changes only the bindings the team owns and lets the etag and audit logs do their job.

---

## 8. Common Myths

**✅ Pros**

- Reality: each resource has exactly one allow policy, and every grant edits it.
- Reality: allow policies only add up; blocking an inherited grant needs a deny policy.
- Reality: changes usually land within two minutes but can take seven or more.
- Reality: only the iam_member style of Terraform resource leaves other bindings alone.

**❌ Cons**

- Myth: every gcloud grant creates a new, separate policy.
- Myth: a stricter project policy overrides a broad folder grant.
- Myth: IAM changes apply everywhere the instant you click save.
- Myth: all Terraform IAM resources are just different spellings of the same thing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using google_project_iam_policy for a cleanup | Service agents and unlisted bindings are wiped | Use google_project_iam_member per grant |
| Stripping the etag before set-iam-policy | A teammate's change made a minute ago is lost | Keep the etag and retry on ABORTED |
| Removing a user from the project only | They still inherit access from the folder | Check get-ancestors-iam-policy first |
| Granting users one by one | The policy fills up; it allows at most 1,500 principals | Grant roles to Google groups |
| Deleting service agent bindings as clutter | Deploys and APIs fail with PERMISSION_DENIED | Leave bindings for service-NUMBER@ accounts alone |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an IAM policy in Google Cloud? | One allow policy per resource, a list of bindings, etag and version |
| How do policies at different levels combine? | Union down the hierarchy; allow never subtracts; deny policies block |
| What is the etag for? | Optimistic concurrency in read, modify, write; ABORTED on mismatch |
| When is policy version 3 needed? | Whenever any binding has a condition |
| iam_policy vs iam_binding vs iam_member? | Whole policy vs one role vs one member; member is the safe default |

#### A weak answer and a strong one

> An IAM policy is the set of permissions you give to users in a project.

> An allow policy is one document attached to a resource, made of bindings that each map one role to a list of principals, plus an etag and a version. Policies are inherited down the hierarchy and combine as a union, so to block access you need a deny policy. Every change is a read, modify, write guarded by the etag. In Terraform I use google_project_iam_member, because I once saw google_project_iam_policy delete service agent bindings and break Cloud Build.

The strong answer names the structure, the inheritance rule and the concurrency control, and it ends with a real lesson learned. That last line usually starts a good follow up conversation.

---

## 11. Try This Today

All of this works in a free project with Cloud Shell, and none of it costs money.

- **Read:** run `gcloud projects get-iam-policy YOUR_PROJECT` and find the service agent bindings Google added for you.
- **Flatten:** run the `--flatten` and `--format=table` command from section 4 to get one row per member.
- **Grant:** add a second Gmail account as `roles/viewer` with `add-iam-policy-binding` and note the new etag.
- **Collide:** save the policy to a file, add another binding with gcloud, then run `set-iam-policy` with the old file and read the ABORTED error.
- **Audit:** run the `gcloud logging read` command from section 7 and see your own ADD actions.
- **Clean up:** remove the test binding with `remove-iam-policy-binding`.

---

## 12. Key Takeaways

- Each Google Cloud resource has exactly one allow policy: a list of bindings, an etag and a version.
- A binding maps one role to many principals, optionally with a condition, which needs policy version 3.
- Allow policies are inherited and combine as a union; only deny policies can block an inherited grant.
- Every change is read, modify, write, and the etag turns a lost update into an ABORTED error you can retry.
- In Terraform, google_project_iam_member is additive; google_project_iam_policy replaces everything, service agents included.
- Next up is **Predefined vs Custom Roles**, which shows how to pick the right role to put inside each binding and when to build your own.
