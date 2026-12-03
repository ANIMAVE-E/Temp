# Resource Hierarchy (Org, Folder, Project)

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-resource-hierarchy-org-folder-project

Veer joined a B2B logistics startup in Gurugram as its first dedicated DevOps engineer. The company moved about 40,000 parcels a day for small online sellers, and its whole platform ran on Google Cloud. On day two Veer opened the console's project picker and counted 52 projects. They sat in one flat list with names like `test-final-2`, `rk-prod-new` and `arjun-sandbox`. Nine of them were not even inside the company's organization. They had been created from personal Gmail accounts years earlier, and one of those nine was quietly running the route optimisation service in production.

The problems showed up quickly. The security team needed read access everywhere for an audit, so someone had added the same binding 52 times. A project created last month had been missed, and nobody noticed. An engineer who had left the company still owned three projects through a personal account, with a monthly bill of about ₹1.8 lakh going to the company billing account. The CTO asked Veer for one thing: a structure where a rule is set once and every project, present and future, follows it. That structure is the **resource hierarchy**.

![Map of this topic. At the top is Resource Hierarchy. Below it are six parts: three levels, organization, folder and project. IDs and names, what never changes. gcloud and Terraform, folders and projects as code. Policy inheritance, grant once and it flows down. Veer's cleanup, 52 loose projects sorted. And interview questions, what they really ask.](../images/gcp-resource-hierarchy-org-folder-project/1796026535202-221763311.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Resource Hierarchy Is

> 💡 **In one line**
> 
> The Google Cloud resource hierarchy is a tree with one organization at the root, optional folders in the middle and projects below them, where every resource lives in exactly one project and policies set on any level are inherited by everything underneath.

Think of it like a company's office building. The organization is the building, folders are floors and departments, projects are individual rooms, and resources such as VMs and buckets are the furniture inside a room. A rule pasted at the building entrance applies to every room. A rule on the third floor applies to every room on that floor only.

The hierarchy does two jobs at once. It **organises** resources so people can find and own them, and it **controls access and guardrails** because IAM allow policies, deny policies, organization policies and tags all follow the tree downwards.

> If you set something 52 times, you are missing a level of the hierarchy.

---

## 2. The Three Levels

![Hierarchy tree from top to bottom. At the top, in black, is the organization routekart.example.com. Below it are two folders: Production, highlighted in yellow, with strict access, and Non-production, for dev and staging. Under Production is the project rk-payments-prod. Under Non-production is the project rk-payments-dev. Each project contains its own resources, shown in grey: VMs, buckets and Cloud SQL.](../images/gcp-resource-hierarchy-org-folder-project/1796026535994-124567273.png)

*One organization, folders for grouping, projects as the containers that actually hold resources.*

- **Organization:** the root node, tied to one Google Workspace or Cloud Identity account for your domain. It is created for you when someone from that domain first sets up Google Cloud. There is one organization per domain account, and it is where company wide rules live.
- **Folders:** optional grouping nodes. A folder can contain projects and other folders, up to 10 levels deep. Common patterns are one folder per environment, per business unit, or business unit first and environment inside it.
- **Projects:** the containers where resources, APIs, quotas and billing links live. Every VM, bucket, Cloud Run service and Pub/Sub topic belongs to exactly one project.
- **Resources:** the actual services. Some, like buckets, service accounts and secrets, can carry their own allow policies too, which makes them the lowest level of the tree.

> **Note**
> 
> The billing account is not part of this tree. It is a separate resource linked to projects. Moving a project to a new folder does not change who pays for it, and two projects in different folders can share one billing account.

---

## 3. IDs and Names: What Can Never Change

Each level has a numeric ID and a display name, and projects have one extra identifier. Mixing these up causes many broken scripts.

| Level | Identifier | Example | Can it change? |
|---|---|---|---|
| Organization | Numeric ID | organizations/104857600123 | No |
| Folder | Numeric ID plus display name | folders/281734559012, Production | Name yes, ID no |
| Project | Project ID, chosen by you | rk-payments-prod | No, fixed for life |
| Project | Project number, assigned by Google | 830412776519 | No |
| Project | Project name, a label for humans | Payments Prod | Yes, any time |

A project ID must be globally unique, 6 to 30 characters, lowercase letters, digits and hyphens, starting with a letter. Because it can never change, a short naming scheme decided on day one saves pain. Veer settled on `rk-<team>-<env>`, such as `rk-payments-prod`.

---

## 4. Looking at the Hierarchy with gcloud

These commands are read only and safe to run. The outputs are from Cloud Shell on an organization like Veer's; your IDs will differ.

#### Which organization do I belong to?

```bash
gcloud organizations list
```

```plaintext
DISPLAY_NAME            ID            DIRECTORY_CUSTOMER_ID
routekart.example.com   104857600123  C03k8x2pq
```

#### What folders exist under it?

```bash
gcloud resource-manager folders list --organization=104857600123 \
  --format="table(displayName, name)"
```

```plaintext
DISPLAY_NAME     NAME
Non-production   folders/749312658201
Production       folders/281734559012
```

#### Where does this project sit?

```bash
gcloud projects get-ancestors rk-payments-prod
```

*Walks the tree from the project up to the organization. Very useful when a permission appears from nowhere.*

```plaintext
ID                TYPE
rk-payments-prod  project
281734559012      folder
104857600123      organization
```

---

## 5. How Policies Flow Down

Inheritance is the whole point of the tree. When IAM checks a request on a bucket, it gathers the allow policies on the bucket, its project, every folder above and the organization, and combines them.

![Policy inheritance from top to bottom. An organization grant gives the security team the securityReviewer role. A folder grant gives the SRE group the viewer role. A project grant gives the payments team the run.developer role. Together they form the effective policy, highlighted in yellow, which is the union of all three grants. At the bottom, in black, a bucket in the project where all three groups have access.](../images/gcp-resource-hierarchy-org-folder-project/1796026536601-92245839.png)

*The effective policy on any resource is the union of its own policy and every policy above it.*

- **Allow policies add up:** a role granted at the organization or a folder cannot be taken away by a project's allow policy. Lower levels can only add more.
- **Deny policies subtract:** IAM deny policies, attached at organization, folder or project level, are the tool to block a permission that an inherited grant would otherwise give.
- **Organization policies constrain:** guardrails like "no public IPs" or "only India regions" are also set high and inherited. That is the next topic.
- **Tags inherit, labels do not:** a tag such as `env=prod` on a folder is inherited by projects and resources and can be used in IAM conditions. Labels are plain metadata for billing and filtering.

> 💡 **A handy way to remember it**
> 
> Grant broadly at the top only what everyone in that subtree truly needs, like read access for the security team. Grant powerful roles as low as possible, usually at the project, so a mistake stays inside one room instead of the whole building.

---

## 6. Building the Structure as Code

Veer created the folders and the first project with gcloud to learn the flow, then moved the setup into Terraform so the structure is reviewed like any other change.

```bash
ORG_ID="104857600123"
gcloud resource-manager folders create --display-name="Production" --organization="$ORG_ID"
gcloud resource-manager folders create --display-name="Non-production" --organization="$ORG_ID"
PROD_FOLDER=$(gcloud resource-manager folders list --organization="$ORG_ID" \
  --filter="displayName=Production" --format="value(name)")
gcloud projects create rk-payments-prod --name="Payments Prod" --folder="${PROD_FOLDER#folders/}"
gcloud resource-manager folders add-iam-policy-binding "${PROD_FOLDER#folders/}" \
  --member="group:sre@routekart.example.com" --role="roles/viewer"
```

*The folder name comes back as folders/NUMBER, and the shell strips the prefix because these flags expect only the number.*

```hcl
resource "google_folder" "production" {
  display_name = "Production"
  parent       = "organizations/104857600123"
}

resource "google_folder" "payments" {
  display_name = "Payments"
  parent       = google_folder.production.name
}

resource "google_project" "payments_prod" {
  name            = "Payments Prod"
  project_id      = "rk-payments-prod"
  folder_id       = google_folder.payments.name
  billing_account = "01ABCD-234567-89EFGH"
  deletion_policy = "PREVENT"
}

resource "google_folder_iam_member" "sre_viewer" {
  folder = google_folder.production.name
  role   = "roles/viewer"
  member = "group:sre@routekart.example.com"
}
```

*A nested Payments folder inside Production, a project inside it, and one folder level grant. deletion_policy = "PREVENT" stops Terraform from deleting the project by accident.*

Moving an existing project is a separate, careful operation: `gcloud beta projects move rk-routes-prod --folder=281734559012`. The caller needs move permissions on the project and on the destination, which the Project Mover role provides inside an organization. The moment the move finishes, the project loses the policies of its old parents and gains the new ones, so check both sides first.

---

## 7. Veer's Cleanup, Done Properly

Veer planned the change over a week and ran it over two evenings, with no downtime for the 40,000 daily parcels.

1. **Inventory:** listed all 52 projects with owners, monthly cost and whether each was inside the organization.
2. **Design the tree:** top level folders *Production*, *Non-production* and *Sandbox*, with a team folder inside each where needed.
3. **Bring in the outsiders:** the nine projects from personal accounts were migrated into the organization, starting with the route optimisation project, after a company account was made owner.
4. **Move the rest:** each project went under its folder, and the 52 copies of the security binding were replaced by one grant at the organization.
5. **Delete the dead:** 11 abandoned projects were shut down. Google keeps a deleted project recoverable for about 30 days before removing it.
6. **Lock creation:** the default Project Creator and Billing Account Creator grants to the whole domain were removed, so new projects come only through the Terraform pipeline.

The ₹1.8 lakh monthly bill dropped to about ₹40,000 once the abandoned projects were gone, and the next new project automatically got the right access because it inherited it from its folder.

---

## 8. Common Myths

**✅ Pros**

- Reality: a project level policy cannot remove access granted at the folder or organization.
- Reality: folders are optional, but any company with more than a handful of projects needs them.
- Reality: billing is linked separately, so moving a project does not change who pays.
- Reality: project IDs are permanent, so naming conventions matter from the first project.

**❌ Cons**

- Myth: you can override an organization grant by editing the project's policy.
- Myth: folders are just for tidiness and have no effect on security.
- Myth: putting a project in a new folder moves its billing to that department.
- Myth: you can rename a project ID later if the team changes its name.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating projects from personal accounts | Projects stay outside the org and leave with the person | Use the company domain and create projects in a folder |
| Granting Owner at the organization | One account controls every project at once | Grant powerful roles at project level only |
| One flat list of projects | Every rule must be repeated per project | Group projects into environment or team folders |
| Moving a project without checking policies | Access and guardrails change instantly after the move | Compare old and new inherited policies first |
| Leaving domain wide Project Creator on | Anyone in the company can spin up billable projects | Remove it and create projects through a pipeline |

---

## 10. Interview Questions on This Topic

Expect at least one of these in any Google Cloud platform or cloud security interview.

| Question | What a strong answer includes |
|---|---|
| What are the levels of the GCP resource hierarchy? | Organization, folders, projects, resources, and that billing is separate |
| How does IAM inheritance work? | Effective policy is the union of the resource and all ancestors |
| Can a project remove an org level role? | No with allow policies; use IAM deny policies or fix the higher grant |
| Project ID vs number vs name? | ID chosen and permanent, number assigned by Google, name editable |
| How would you design folders for a startup? | Environment folders, team folders inside, Terraform managed, minimal grants at top |

#### A weak answer and a strong one

> Google Cloud has organizations, folders and projects, and you put projects inside folders.

> The organization is the root tied to our Cloud Identity domain, folders group projects by environment or team, and every resource lives in exactly one project. Allow policies are inherited and combine as a union, so I grant read only roles like security review at the top and powerful roles at project level. To block something inherited I would use an IAM deny policy. In my last role I moved 52 flat projects into environment folders and replaced 52 duplicate bindings with one org level grant.

The strong answer explains inheritance, knows how to block access, and ends with a real piece of work.

---

## 11. Try This Today

Folders need an organization, which a personal Gmail account does not have. You can still practise for free.

- **Without an organization:** in Cloud Shell, run `gcloud projects list` and `gcloud projects get-ancestors YOUR_PROJECT_ID`. You will see only the project, which is exactly what "no organization" looks like.
- **Get a free organization:** sign up for the free edition of Cloud Identity with a domain you own. Google Cloud then creates an organization for that domain.
- **Build a tree:** create Production and Non-production folders, create one project in each, and grant a test account `roles/viewer` on one folder.
- **Watch inheritance:** open IAM on the project and notice the folder grant listed as inherited.
- **Clean up:** delete the projects with `gcloud projects delete`; empty folders can then be deleted too.

---

## 12. Key Takeaways

- The hierarchy is organization, folders, projects, then resources; every resource lives in exactly one project.
- Allow policies are inherited and combine as a union, so a lower level cannot remove an inherited grant.
- Project IDs are permanent and globally unique; project names can change.
- Billing accounts are linked to projects separately from the tree.
- Grant read only roles high, powerful roles low, and build the tree with Terraform.
- Next up is **Organization Policies**, which shows how to set guardrails like allowed regions and no public IPs on a folder and have every project below obey them.
