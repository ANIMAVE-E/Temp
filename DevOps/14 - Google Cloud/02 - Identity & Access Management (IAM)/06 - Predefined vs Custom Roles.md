# Predefined vs Custom Roles

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-predefined-vs-custom-roles

Aadhya was an SRE at a logistics company in Chennai that tracked about 4,000 delivery trucks in real time. GPS pings landed on a group of Compute Engine VMs in the `trucktrack-prod` project, and every few nights one of them would hang and need a reset. The 26 people on the night support rota could not wait for an SRE at 2 AM, so long ago someone had given them the basic **Editor** role on the whole project. It worked, and nobody thought about it again.

Then one Tuesday night a support engineer meant to reset `tracking-ingest-3` and clicked delete instead. Editor allowed it without a second question. For 22 minutes about a third of the fleet vanished from the dispatch map while Aadhya rebuilt the VM from a snapshot. The security lead asked a simple question the next morning: why could a person whose only job was to restart VMs also delete them, drop databases and change firewall rules? Aadhya's task was to give the rota exactly the power to start, stop and reset VMs, and nothing else. That meant choosing between a **predefined role** and a **custom role**.

![Map of this topic. At the top, in black, is Predefined vs Custom Roles. Below it are six parts: three kinds of roles, basic, predefined and custom. Reading a role with describe and its permissions. Choosing a role with a simple decision path. Building a custom role with YAML, gcloud and Terraform. Living with it: updates, delete and limits. And interview questions, what they really ask.](../images/gcp-predefined-vs-custom-roles/1796034543431-468623221.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Roles, Permissions and the Three Kinds

> 💡 **In one line**
> 
> A predefined role is a bundle of permissions that Google designs and keeps updated for a specific job on a service, while a custom role is a bundle of permissions you choose yourself, which gives exact control but makes you responsible for maintaining it.

In Google Cloud you never grant a permission directly. Permissions such as `compute.instances.reset` follow a `service.resource.verb` pattern, and they are grouped into roles. You put a role inside a binding in an allow policy. Roles come in three kinds:

- **Basic roles:** `roles/owner`, `roles/editor` and `roles/viewer`. They cover almost every service at once. Editor holds thousands of permissions. Fine for a personal sandbox, risky in production.
- **Predefined roles:** more than a thousand roles such as `roles/compute.instanceAdmin.v1` or `roles/storage.objectViewer`, each built by Google for one job on one service. Their IDs always start with `roles/`.
- **Custom roles:** roles you create in a project or an organization, with any list of supported permissions. Their IDs look like `projects/trucktrack-prod/roles/vmOperator` or `organizations/123456789012/roles/vmOperator`.

> Predefined roles are ready made clothes that Google keeps altering for you. Custom roles are tailored, and the tailor is you, forever.

---

## 2. Reading What a Role Really Contains

Before granting any role, look inside it. The output below is from Cloud Shell; Google adds permissions to predefined roles over time, so your list may be longer.

```bash
gcloud iam roles describe roles/storage.objectViewer
```

*Shows the title, launch stage and every permission in a predefined role.*

```plaintext
description: Grants access to view objects and their metadata, excluding ACLs. Can
  also list the objects in a bucket.
etag: AA==
includedPermissions:
- resourcemanager.projects.get
- resourcemanager.projects.list
- storage.folders.get
- storage.folders.list
- storage.managedFolders.get
- storage.managedFolders.list
- storage.objects.get
- storage.objects.list
name: roles/storage.objectViewer
stage: GA
title: Storage Object Viewer
```

Aadhya ran the same check on the role most people suggest for VM operators:

```bash
gcloud iam roles describe roles/compute.instanceAdmin.v1 \
  --flatten="includedPermissions[]" \
  --format="value(includedPermissions)" | grep -E 'instances\.(delete|setMetadata|setServiceAccount)$'
```

*Pulls out a few dangerous permissions from a large predefined role.*

```plaintext
compute.instances.delete
compute.instances.setMetadata
compute.instances.setServiceAccount
```

Compute Instance Admin can delete VMs, change startup scripts through metadata and swap the service account a VM runs as. For a night rota that only needs reset, that is the same accident waiting to happen. To search predefined roles by name, use `gcloud iam roles list --filter="name:roles/compute." --format="table(name, title)"`.

---

## 3. Predefined vs Custom, Side by Side

|  | Predefined role | Custom role |
|---|---|---|
| Who designs it | Google | Your team |
| Updates when a service adds features | Automatic | Never; you must edit it |
| Precision | Fixed bundle, often a little broad | Exactly the permissions you list |
| Where it exists | Everywhere, ID starts with roles/ | One project or one organization, not folders |
| Limits | None to manage | 300 per project, 300 per organization, up to 3,000 permissions each |
| Permissions allowed | Any | Only those supported in custom roles |
| Best for | Most day to day grants | Risky gaps no predefined role closes |

Every permission has a custom role support level: `SUPPORTED`, `TESTING` or `NOT_SUPPORTED`. Testing permissions may change or break without notice, and not supported ones cannot be added at all. You can check a permission with `gcloud iam list-testable-permissions //cloudresourcemanager.googleapis.com/projects/trucktrack-prod`.

---

## 4. Choosing the Right Role

The default answer is a predefined role. A custom role is the exception you reach for when the gap is real and the extra power is dangerous.

![Decision path for choosing a role. At the top, in black: a team needs access, so list the exact tasks. Next, in yellow: does a predefined role fit? Search roles for the service. If yes, close enough, use the predefined role, which Google keeps updated. If it is too broad, ask in yellow: is the extra power risky, such as delete, IAM or billing permissions? If no, use the predefined role. If yes, build a custom role with only the needed permissions, shown in black.](../images/gcp-predefined-vs-custom-roles/1796034544103-782861101.png)

*Start with predefined roles. Build a custom role only when the extra permissions are truly dangerous.*

A predefined role that gives a few harmless extra read permissions is fine. A predefined role that adds delete, IAM changes, metadata edits or anything touching billing is not, if the people holding it never need those powers. Aadhya's case sat clearly on the custom side.

---

## 5. Building a Custom Role with gcloud

The cleanest way is a small YAML file that lives in Git and goes through review.

```yaml
title: VM Operator
description: Start, stop and reset VMs and read serial logs. No delete.
stage: GA
includedPermissions:
- compute.instances.get
- compute.instances.list
- compute.instances.getSerialPortOutput
- compute.instances.reset
- compute.instances.start
- compute.instances.stop
- compute.zoneOperations.get
- compute.zones.list
- resourcemanager.projects.get
```

*vm-operator.yaml: the get and list permissions let the console show VMs, zoneOperations.get lets the caller watch the reset finish.*

```bash
gcloud iam roles create vmOperator \
  --project=trucktrack-prod \
  --file=vm-operator.yaml
```

*Creates the role in the project. Use `--organization=ORG_ID` instead to share it across every project.*

```plaintext
Created role [vmOperator].
description: Start, stop and reset VMs and read serial logs. No delete.
etag: BwYqL2xZ0aI=
includedPermissions:
- compute.instances.get
- compute.instances.getSerialPortOutput
- compute.instances.list
- compute.instances.reset
- compute.instances.start
- compute.instances.stop
- compute.zoneOperations.get
- compute.zones.list
- resourcemanager.projects.get
name: projects/trucktrack-prod/roles/vmOperator
stage: GA
title: VM Operator
```

```bash
gcloud projects add-iam-policy-binding trucktrack-prod \
  --member="group:oncall-support@trucktrack.in" \
  --role="projects/trucktrack-prod/roles/vmOperator" \
  --condition=None
```

*Grants the custom role to the rota's Google group, using its full name.*

Other useful commands: `gcloud iam roles copy` starts a custom role from a predefined one, and `gcloud iam roles update vmOperator --project=trucktrack-prod --add-permissions=PERMISSION` adds a permission later.

---

## 6. The Same Role in Terraform

```hcl
resource "google_project_iam_custom_role" "vm_operator" {
  project     = "trucktrack-prod"
  role_id     = "vmOperator"
  title       = "VM Operator"
  description = "Start, stop and reset VMs and read serial logs. No delete."
  stage       = "GA"
  permissions = [
    "compute.instances.get",
    "compute.instances.list",
    "compute.instances.getSerialPortOutput",
    "compute.instances.reset",
    "compute.instances.start",
    "compute.instances.stop",
    "compute.zoneOperations.get",
    "compute.zones.list",
    "resourcemanager.projects.get",
  ]
}

resource "google_project_iam_member" "oncall_vm_operator" {
  project = "trucktrack-prod"
  role    = google_project_iam_custom_role.vm_operator.name
  member  = "group:oncall-support@trucktrack.in"
}
```

*The `name` attribute gives the full role ID, so the grant always points at the role Terraform created.*

For an organization level role the resource is `google_organization_iam_custom_role`, with `org_id` instead of `project`.

---

## 7. Living with a Custom Role

![Lifecycle of a custom role. Top row from left to right: copy a predefined role. Trim it, keeping only what is needed. Create it in a project or organization, shown in yellow. Bottom row: grant it to a group. Review it against recommender suggestions and new releases. Retire it by disabling or deleting, shown in black, with a 7 day undelete window.](../images/gcp-predefined-vs-custom-roles/1796034544916-248208105.png)

*A custom role is a small piece of software. It needs an owner and regular review.*

- **No automatic updates:** when the Compute Engine team ships a new feature, the predefined roles gain the new permissions. Your custom role does not, so the rota may suddenly see permission errors on a new console page.
- **Launch stage:** set `stage` to `ALPHA` or `BETA` while testing and `GA` when stable. Setting it to `DISABLED` turns the role off without deleting its bindings.
- **Delete and undelete:** a deleted custom role stops granting access at once. You can undelete it within 7 days. After that it is gone for good, and its role ID cannot be reused until about 37 days after deletion.
- **Role recommender:** IAM recommender looks at permissions actually used over the last 90 days and suggests smaller roles. Run `gcloud recommender recommendations list --project=trucktrack-prod --location=global --recommender=google.iam.policy.Recommender`.

> **Note**
> 
> Custom roles cannot be created on folders. If many projects need the same role, create it once at the organization level and grant it wherever it is needed.

---

## 8. Aadhya's Fix, Done Properly

1. **List the real tasks:** start, stop and reset VMs, view serial port logs. Nothing more.
2. **Check predefined roles first:** Compute Viewer is too small; Compute Instance Admin includes delete and setServiceAccount.
3. **Write the role in Git:** the Terraform resource above, reviewed by the security lead.
4. **Test in staging:** grant it to two rota members and run a full reset drill; add `compute.zones.list` after the console complained.
5. **Grant to the group in production:** bind the role to `oncall-support@trucktrack.in`.
6. **Remove Editor:** only after the new role worked for a full week of night shifts.

> 💡 **What changed**
> 
> The rota still resets a hung VM in under a minute. What disappeared is everything else Editor allowed. When the same engineer later clicked the wrong button, the console showed a permission error instead of deleting a production VM, and the dispatch map never flickered.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: predefined roles should be the default; custom roles are for real, risky gaps.
- Reality: a custom role is frozen, so someone must own and review it.
- Reality: basic roles cover nearly every service and do not belong in production.
- Reality: DISABLED stage switches a role off while keeping its bindings in place.

**❌ Cons**

- Myth: custom roles are always more secure, so build one for every team.
- Myth: once created, a custom role keeps up with new Google Cloud features.
- Myth: Editor is fine for support staff because they are careful people.
- Myth: the only way to switch off a custom role is to delete it.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting Editor to save time | Anyone can delete VMs, databases and buckets | Use the smallest predefined role that fits |
| Building custom roles for everything | Dozens of frozen roles nobody maintains | Prefer predefined roles; keep custom ones few and owned |
| Using TESTING permissions in a custom role | The permission changes and access breaks | Check the support level first |
| Creating the same custom role in 40 projects | 40 copies drift apart and hit limits | Create it once at the organization level |
| Granting custom roles to individual users | Joiners and leavers are missed | Grant to a Google group |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Basic vs predefined vs custom roles? | Who builds them, scope, why basic roles are avoided in production |
| When would you create a custom role? | Only when predefined roles are too broad in a risky way |
| What is the cost of a custom role? | No automatic updates, limits, testing, ownership |
| Where can custom roles live? | Project or organization, never folders |
| How do you find a right sized role? | roles describe, IAM recommender, 90 days of usage |

#### A weak answer and a strong one

> Custom roles are better because you can give only the exact permissions, so I always use custom roles.

> I start with predefined roles because Google maintains them as services change. I create a custom role only when every predefined role adds dangerous power, like Compute Instance Admin adding delete for a team that only resets VMs. Then I keep it in Terraform, create it at the organization level if many projects need it, grant it to a group and review it with the IAM recommender.

The strong answer shows judgement. It knows the maintenance cost of custom roles and gives a concrete reason to accept that cost.

---

## 11. Try This Today

Everything here works in a free project from Cloud Shell, and IAM roles cost nothing.

- **Inspect:** run `gcloud iam roles describe roles/compute.instanceAdmin.v1` and count how many permissions it holds.
- **Build:** save the `vm-operator.yaml` file from section 5 and create the role in your project.
- **Grant:** bind it to a second Gmail account, sign in as that account and try to reset and then delete a small e2-micro VM.
- **Disable:** set the role stage to DISABLED with `gcloud iam roles update` and watch the reset fail too.
- **Clean up:** delete the role and the VM, and note the 7 day undelete window in the output.

---

## 12. Key Takeaways

- Basic roles are too broad for production; predefined roles are the everyday default.
- Predefined roles are maintained by Google and gain new permissions automatically.
- Custom roles give exact control but are frozen, limited to projects or organizations and need an owner.
- Always describe a role before granting it and look for delete, IAM and metadata permissions.
- Keep custom roles in Terraform, grant them to groups and review them with the IAM recommender.
- Next up is **Policy Bindings & Conditions**, which shows how to attach these roles to principals and make grants that expire or apply only to certain resources.
