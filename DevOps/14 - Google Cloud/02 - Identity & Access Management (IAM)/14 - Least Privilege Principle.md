# Least Privilege Principle

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-least-privilege-principle

Rehan was a DevOps engineer at a logistics company in Hyderabad that handled about 40,000 parcel deliveries a day. Every delivery ended with a proof of delivery photo uploaded to a Cloud Storage bucket called `lx-pod-images`. A separate nightly job cleaned up temporary CSV exports from another bucket, `lx-exports-tmp`. When that job was first written, someone gave its service account the Editor role on the whole project, because "it just needs to delete some files".

One Tuesday a teammate changed the job's config and copied the wrong bucket name. At 1:30 AM the job did exactly what it was told and started deleting objects older than 30 days from `lx-pod-images`. By morning about 18 lakh photos, roughly 900 GB, were gone, and customer support was facing disputes from e-commerce clients asking for proof. Cloud Storage soft delete, which keeps deleted objects for 7 days by default, saved the day, and a bulk restore took about 6 hours. In the review, Rehan's manager asked one question: why could a cleanup job touch that bucket at all? The honest answer was that nobody had applied the least privilege principle.

![Map of this topic. At the top is Least Privilege Principle. Below it are six parts: the core idea, what, where and how long. Roles and permissions, granted versus used. Scoping it down with resource level grants and custom roles. Time bound access with conditions and PAM. Measuring the gap with the recommender and Policy Analyzer. And interview questions, what they really ask.](../images/gcp-least-privilege-principle/1796026597367-235456931.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Least Privilege Actually Means

> 💡 **In one line**
> 
> Least privilege means every identity, human or machine, gets only the permissions it needs, only on the resources it needs them for, and only for as long as it needs them.

The idea is decades old and not specific to Google Cloud, but IAM gives you three dials to apply it:

- **What:** the role. Pick the one with the fewest permissions that still does the job.
- **Where:** the resource. Grant on one bucket, secret or topic instead of the whole project.
- **How long:** the duration. Use time based conditions or just in time access for rare tasks.

Least privilege does not prevent mistakes. Rehan's teammate would still have typed the wrong bucket name. It limits the **blast radius**: the worst thing a bug, a leaked credential or a tired engineer can do. With a tightly scoped role, the cleanup job would simply have failed with a permission error on the photos bucket.

---

## 2. Permissions, Roles and the Gap Between Them

Every API call checks one specific **permission**, written as `service.resource.verb`, for example `storage.objects.delete`. You never grant permissions directly; you grant **roles** that contain them. So the first skill is knowing what is inside a role before you grant it.

```bash
gcloud iam roles describe roles/storage.objectViewer
```

*Shows the permissions inside a predefined role.*

```plaintext
description: Grants access to view objects and their metadata, excluding ACLs. Can
  also list the objects in a bucket.
etag: AA==
includedPermissions:
- resourcemanager.projects.get
- resourcemanager.projects.list
- storage.managedFolders.get
- storage.managedFolders.list
- storage.objects.get
- storage.objects.list
name: roles/storage.objectViewer
stage: GA
title: Storage Object Viewer
```

Output trimmed; Google adds permissions to predefined roles over time, so run it yourself for the current list. Compare that with the Editor role, which holds thousands of permissions across nearly every service. The difference between what an identity is *granted* and what it actually *uses* is the gap least privilege tries to close.

| Role | Can do on objects | Fits which job |
|---|---|---|
| roles/storage.objectViewer | Read and list | A report service that downloads files |
| roles/storage.objectCreator | Create only, no read or delete | A mobile upload backend |
| roles/storage.objectUser | Read, list, create, update, delete | An app that manages its own files |
| roles/storage.objectAdmin | Everything on objects, including object ACLs and holds | Storage admins |
| roles/storage.admin | Objects plus buckets and bucket settings | Platform team only |

---

## 3. Choosing the Smallest Role

Most real least privilege work starts with an error message. When a call fails, Google Cloud names the missing permission:

```plaintext
ERROR: (gcloud.storage.rm) HTTPError 403: cleanup-job@lx-prod-204.iam.gserviceaccount.com
does not have storage.objects.delete access to the Google Cloud Storage object.
Permission 'storage.objects.delete' denied on resource (or it may not exist).
```

That one line tells you exactly what to add. Do not jump to Editor. Follow a short decision path instead.

![Decision flow for a least privilege grant. It starts with a permission denied error, where you read the missing permission. A yellow decision asks whether a predefined role is small enough. If yes, grant that role on the single resource. If no, create a custom role with only the needed permissions. Both paths lead to a yellow question: is the access needed only briefly? If so, add a time condition. The flow ends in black with a least privilege grant that is small, scoped and expiring.](../images/gcp-least-privilege-principle/1796026598268-396418917.png)

*From error message to the smallest grant that works.*

#### When no predefined role fits: a custom role

The cleanup job needs only to list and delete objects. `roles/storage.objectUser` would also let it read and create, so Rehan wrote a custom role.

```yaml
title: Export Cleaner
description: List and delete objects only
stage: GA
includedPermissions:
  - storage.objects.list
  - storage.objects.delete
```

*Saved as `export-cleaner.yaml`.*

```bash
gcloud iam roles create exportCleaner \
  --project=lx-prod-204 \
  --file=export-cleaner.yaml
```

```plaintext
Created role [exportCleaner].
description: List and delete objects only
etag: BwYk3Xq8n2E=
includedPermissions:
- storage.objects.delete
- storage.objects.list
name: projects/lx-prod-204/roles/exportCleaner
stage: GA
title: Export Cleaner
```

> **Note**
> 
> Custom roles are yours to maintain. Google updates predefined roles when services change, but it never edits your custom roles. Use them when the gap is real, not as the first choice.

---

## 4. Scoping the Grant Down to One Resource

The right role at the wrong level is still too much. A project level grant of the custom role would let the job delete from every bucket in the project, including the photos. Grant it on the one bucket instead:

```bash
gcloud storage buckets add-iam-policy-binding gs://lx-exports-tmp \
  --member="serviceAccount:cleanup-job@lx-prod-204.iam.gserviceaccount.com" \
  --role="projects/lx-prod-204/roles/exportCleaner"
```

*A bucket level binding. Nothing in `lx-pod-images` is reachable by this account.*

Many services support resource level policies. A few common ones:

| Resource | Command to grant on it | Typical narrow role |
|---|---|---|
| Cloud Storage bucket | gcloud storage buckets add-iam-policy-binding | roles/storage.objectViewer |
| Secret Manager secret | gcloud secrets add-iam-policy-binding | roles/secretmanager.secretAccessor |
| Pub/Sub topic | gcloud pubsub topics add-iam-policy-binding | roles/pubsub.publisher |
| Service account | gcloud iam service-accounts add-iam-policy-binding | roles/iam.serviceAccountUser |
| Artifact Registry repository | gcloud artifacts repositories add-iam-policy-binding | roles/artifactregistry.reader |

Pair this with one service account per workload. If the report service and the cleanup job shared an identity, you would have to give that identity the union of both jobs' needs.

---

## 5. Access That Expires

Some access is needed only for a window, such as a database migration on Saturday night. **IAM Conditions** let a binding expire on its own.

```bash
gcloud projects add-iam-policy-binding lx-prod-204 \
  --member="group:db-oncall@example.in" \
  --role="roles/cloudsql.admin" \
  --condition='expression=request.time < timestamp("2026-12-06T18:30:00Z"),title=migration-window'
```

*After midnight IST on 7 December the binding stops granting anything, even if nobody removes it.*

For recurring sensitive tasks, **Privileged Access Manager** (PAM) goes further. An admin defines an *entitlement*, such as Cloud SQL Admin for up to 2 hours. Engineers request it with a justification, an approver accepts, and the grant is removed automatically when time runs out. Every step lands in the audit logs. Nobody holds the powerful role on an ordinary Tuesday.

---

## 6. Measuring the Gap

Least privilege is not a one time setup. Access grows back, so you measure it regularly.

![The least privilege cycle. First row: start with nothing, no roles yet. Grant the smallest role on one resource, in yellow. Run and watch for 403 errors and audit logs. Second row: the recommender trims unused permissions, in yellow, and a monthly review, in black, keeps access small. The flow then repeats.](../images/gcp-least-privilege-principle/1796026598871-767176224.png)

*Grant small, observe, trim, repeat.*

The **IAM role recommender** looks at the permissions each principal actually used over the last 90 days and suggests removing or shrinking roles.

```bash
gcloud recommender recommendations list \
  --project=lx-prod-204 \
  --location=global \
  --recommender=google.iam.policy.Recommender \
  --format="table(description, stateInfo.state)"
```

```plaintext
DESCRIPTION                                                                    STATE
Replace the current role with a smaller role to cover the permissions needed.  ACTIVE
This role has not been used during the observation window.                     ACTIVE
```

The descriptions above are typical; your list depends on real usage. To answer the opposite question, who can do something to a resource, use **Policy Analyzer** from Cloud Asset Inventory:

```bash
gcloud asset analyze-iam-policy \
  --organization=123456789012 \
  --full-resource-name="//storage.googleapis.com/projects/_/buckets/lx-pod-images" \
  --permissions="storage.objects.delete"
```

*Lists every principal that can delete objects in the photos bucket, including grants inherited from the project, folders and groups.*

---

## 7. Rehan's Fix, Done Properly

1. **Remove Editor** from the cleanup job's service account at project level.
2. **Create** the `exportCleaner` custom role with only list and delete.
3. **Bind** it on `gs://lx-exports-tmp` alone.
4. **Test** the job in staging, then point it at the photos bucket on purpose and confirm it fails with a 403.
5. **Run Policy Analyzer** on `lx-pod-images` and remove three other identities that could delete photos for no good reason.
6. **Schedule** a monthly look at recommender output for the whole project.

> 💡 **What changed**
> 
> A month later another config mistake pointed the job at the wrong bucket again. This time the run failed in seconds with a permission error, an alert fired, and not a single photo was touched. The bug still happened; the damage did not.

---

## 8. Common Myths

**✅ Pros**

- Reality: least privilege limits damage from honest mistakes as much as from attackers.
- Reality: an error message names the exact permission, so tight roles are quick to fix.
- Reality: usage changes, so access needs regular trimming with the recommender.
- Reality: service accounts often hold the broadest grants, so they need it most.

**❌ Cons**

- Myth: least privilege is only about stopping hackers.
- Myth: tight roles slow the team down with endless access tickets.
- Myth: once roles are set correctly, the work is done forever.
- Myth: least privilege is for human users; bots can have Editor.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting Editor to clear a 403 | One small need opens nearly every service | Read the missing permission and grant a role that has it |
| Right role at project level | It applies to every bucket or secret in the project | Bind on the single resource |
| Sharing one service account across jobs | Each job gets the union of all permissions | One service account per workload |
| Permanent grants for one off tasks | Admin access lingers for months | Use an expiring condition or PAM |
| Custom roles for everything | You maintain dozens of roles that drift | Prefer predefined roles; customise only real gaps |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is least privilege? | Only needed permissions, on needed resources, for needed time; limits blast radius |
| A job fails with a 403. What do you do? | Read the missing permission, pick the smallest role, grant at resource level |
| When do you create a custom role? | When no predefined role is narrow enough; note the maintenance cost |
| How do you give temporary admin access? | IAM Conditions on request.time, or Privileged Access Manager with approval |
| How do you find excess access? | IAM role recommender for unused permissions, Policy Analyzer for who can do what |

#### A weak answer and a strong one

> Least privilege means giving users minimum access. I follow it by not giving Owner to everyone.

> Least privilege means the smallest role, on the narrowest resource, for the shortest time. When a job hits a 403 I read the missing permission, use a predefined role if one is tight enough or a small custom role if not, and bind it on the bucket or secret rather than the project. For rare admin work I use expiring conditions or PAM, and every month I act on recommender output. That once turned a wrong bucket name from 900 GB of deleted photos into a harmless permission error.

The strong answer covers all three dials, names the tools and connects them to a real outcome.

---

## 11. Try This Today

Use a free trial or sandbox project; all of this is free.

- **Inspect roles:** run `gcloud iam roles describe` on `roles/storage.objectViewer` and `roles/storage.objectUser` and compare the lists.
- **Scope a grant:** create two buckets and a service account, then grant `roles/storage.objectViewer` on only one bucket.
- **Prove it:** impersonate the service account and run `gcloud storage ls` on both buckets; one should work and one should return 403.
- **Expire it:** add a conditional binding that ends in 10 minutes, wait, and confirm access disappears.

---

## 12. Key Takeaways

- Least privilege has three dials: the smallest role, the narrowest resource and the shortest time.
- Permission errors name the exact permission, so use them to choose a role instead of reaching for Editor.
- Prefer predefined roles; write a custom role only when no predefined role is narrow enough.
- Expiring conditions and Privileged Access Manager remove standing admin access.
- The recommender and Policy Analyzer show where granted access exceeds real use.
- Next up is **Compute Engine**, which introduces Google Cloud's virtual machines and how to create, connect to and secure them.
