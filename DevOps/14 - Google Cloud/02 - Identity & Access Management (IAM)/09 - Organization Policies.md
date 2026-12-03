# Organization Policies

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-organization-policies

Mira was the only cloud security engineer at a healthtech startup in Chennai that stored lab reports and prescriptions for about 600 partner clinics. The company had 70 Google Cloud projects and around 45 engineers, most of them with Owner on the projects they worked on. IAM was reasonably tidy. The trouble was what people did with the access they rightly had.

In one bad month, three things happened. A developer created a test VM with an external IP and SSH open to the world, and it was hit by brute force attempts within 20 minutes. Someone made a bucket holding 3.2 lakh lab reports public for six hours to share a file with a vendor. And a service account key was committed to a public GitHub repository, where an automated scanner found it before the team did. Each person had the IAM permission to do what they did. Mira realised the question was no longer *who* can act, but *what* anyone, even an Owner, should be able to create. Google Cloud answers that with **organization policies**.

![Map of this topic. At the top is Organization Policies. Below it are six parts: constraints, boolean, list and custom. IAM versus org policy, who versus what. Policy YAML, to set, describe and dry run. Inheritance and tags, merge, override and exceptions. Mira's guardrails, no more public surprises. And interview questions, what they really ask.](../images/gcp-organization-policies/1796026700419-982784581.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Organization Policies Are

> 💡 **In one line**
> 
> An organization policy is a rule from the Organization Policy Service, set on an organization, folder or project, that enforces a constraint on how resources can be configured, such as which regions are allowed or whether VMs may have external IPs, no matter what IAM roles the person has.

IAM and organization policies work together but answer different questions. IAM says **who** can call an API. An organization policy says **what configurations** are allowed when anyone calls it. A project Owner can create VMs, but if the organization policy says no external IPs, the Owner's VM must be created without one.

Policies are inherited down the resource hierarchy you met in the previous topic. Set a rule once at the organization and every folder, project and future project follows it. Changing these policies needs the `roles/orgpolicy.policyAdmin` role, which project Owners do not get by default, so developers cannot quietly switch a guardrail off.

> IAM decides who holds the keys. Organization policy decides which doors exist.

---

## 2. How a Request Is Checked

![Request flow in two rows. First row, left to right: a project owner creates a VM with an external IP. The IAM check asks whether this caller is allowed. The organization policy check, highlighted in yellow, asks whether this configuration is allowed. Second row: if both pass, shown in black, the VM is created. If a constraint is violated, shown in grey, the request is rejected.](../images/gcp-organization-policies/1796026703098-285025420.png)

*Passing IAM is not enough. The configuration must also satisfy every constraint in force.*

Here is what Mira's developer sees today when trying the same VM again. This is the error from Cloud Shell after the policy is in place; your project number will differ.

```bash
gcloud compute instances create test-vm \
  --project=vk-records-prod --zone=asia-south1-a --machine-type=e2-small
```

```plaintext
ERROR: (gcloud.compute.instances.create) Could not fetch resource:
 - Constraint constraints/compute.vmExternalIpAccess violated for project 830412776519. Add instance projects/vk-records-prod/zones/asia-south1-a/instances/test-vm to the constraint to use external IP with it.
```

By default gcloud gives a new VM an ephemeral external IP, which is why the request fails. Adding `--no-address` creates the VM, and the developer reaches it through IAP TCP forwarding instead of the open internet.

---

## 3. Constraints: The Building Blocks

Every organization policy enforces one **constraint**. Google publishes a large catalogue of predefined constraints, and you can write your own.

- **Boolean constraints:** on or off. `iam.disableServiceAccountKeyCreation` set to enforced means nobody can create a service account key.
- **List constraints:** allow or deny a set of values. `gcp.resourceLocations` takes a list of allowed locations; `compute.vmExternalIpAccess` takes a list of VMs allowed an external IP, or deny all.
- **Managed constraints:** a newer generation of Google supplied constraints that also support dry run. Where Google offers a managed version of an older constraint, its docs recommend moving to it.
- **Custom constraints:** your own rule written in CEL against a resource's fields, for example "GKE clusters must have private nodes".

| Constraint | Type | What it stops |
|---|---|---|
| gcp.resourceLocations | List | Creating resources outside approved regions |
| compute.vmExternalIpAccess | List | VMs with external IPs |
| iam.disableServiceAccountKeyCreation | Boolean | Downloadable service account keys |
| storage.publicAccessPrevention | Boolean | Buckets and objects exposed to allUsers |
| iam.allowedPolicyMemberDomains | List | Granting roles to accounts outside your domains |
| compute.requireOsLogin | Boolean | SSH keys in metadata instead of IAM based OS Login |
| sql.restrictPublicIp | Boolean | Cloud SQL instances with public IPs |

> **Note**
> 
> Organizations created since May 2024 get a set of these enforced by default, including blocking service account key creation, public access prevention and domain restricted sharing. Older organizations like Mira's have to switch them on themselves.

---

## 4. Writing and Applying Policies

Policies are small YAML files applied with `gcloud org-policies`. Mira started with the three that would have stopped the bad month, plus data residency, because India health data was meant to stay in India.

```yaml
name: organizations/104857600123/policies/gcp.resourceLocations
spec:
  rules:
  - values:
      allowedValues:
      - in:asia-south1-locations
      - in:asia-south2-locations
```

*loc.yaml. Only Mumbai and Delhi. The in: value groups cover the region and its zones.*

```yaml
name: organizations/104857600123/policies/compute.vmExternalIpAccess
spec:
  rules:
  - denyAll: true
```

*ip.yaml. A list constraint set to deny every value.*

```bash
gcloud org-policies set-policy loc.yaml
gcloud org-policies set-policy ip.yaml
gcloud org-policies list --organization=104857600123
```

*Apply both, then list what is set on the organization.*

```plaintext
CONSTRAINT                            LIST_POLICY  BOOLEAN_POLICY  ETAG
gcp.resourceLocations                 SET          -               CPyAgsoGEOD2xLMC
compute.vmExternalIpAccess            SET          -               CPyAgsoGEKjDwZ0B
iam.disableServiceAccountKeyCreation  -            SET             CPyAgsoGELi8k7QD
storage.publicAccessPrevention        -            SET             CPyAgsoGEJCq1LgD
```

#### What is actually in force on a project?

```bash
gcloud org-policies describe gcp.resourceLocations \
  --project=vk-records-prod --effective
```

*`--effective` shows the result after inheritance, which is what matters when debugging.*

```plaintext
name: projects/830412776519/policies/gcp.resourceLocations
spec:
  rules:
  - values:
      allowedValues:
      - in:asia-south1-locations
      - in:asia-south2-locations
```

---

## 5. Inheritance, Exceptions and Tags

A policy on a folder or project can inherit, merge with or replace its parent's rule, depending on how it is written.

![Inheritance tree. At the top, in black, the organization enforces India regions and no external IPs. Below it are two folders. The Production folder inherits everything. The Sandbox folder, highlighted in yellow, turns the service account key rule off by tag. Under Production is the project vk-records-prod with all guardrails enforced. Under Sandbox is the project vk-sandbox-mira, where India regions are still enforced.](../images/gcp-organization-policies/1796026704265-560686020.png)

*Exceptions are made low and narrow, while the organization keeps the strict default.*

- **No policy set:** the resource inherits the effective policy of its parent.
- **inheritFromParent: true:** for list constraints, values in this policy are merged with the parent's values.
- **A new spec without inheriting:** the lower level replaces the parent's rule for that constraint.
- **reset: true:** go back to Google's default for the constraint, ignoring parents.

For exceptions Mira used tags rather than special projects. Engineers' sandbox projects carry the tag `env=sandbox`, and the key creation rule switches off only for them.

```yaml
name: folders/749312658201/policies/iam.disableServiceAccountKeyCreation
spec:
  rules:
  - condition:
      expression: "resource.matchTag('104857600123/env', 'sandbox')"
      title: sandbox-exception
    enforce: false
  - enforce: true
```

*A conditional boolean policy needs one rule with the condition and one unconditional rule for everything else.*

> 💡 **Why exceptions belong low in the tree**
> 
> An exception at the organization weakens every project at once. An exception on one folder, limited further by a tag, affects only the resources that truly need it, and the tag shows up in audits so nobody has to guess why.

---

## 6. Custom Constraints and Dry Run

When no predefined constraint fits, write one. Mira wanted every GKE cluster to use private nodes.

```yaml
name: organizations/104857600123/customConstraints/custom.gkeRequirePrivateNodes
resourceTypes:
- container.googleapis.com/Cluster
methodTypes:
- CREATE
- UPDATE
condition: "resource.privateClusterConfig.enablePrivateNodes == true"
actionType: ALLOW
displayName: GKE clusters must use private nodes
description: New and updated GKE clusters must keep nodes off the public internet.
```

*custom.yaml. Custom constraint names start with custom. and the condition is CEL on the resource's fields.*

```yaml
name: organizations/104857600123/policies/custom.gkeRequirePrivateNodes
dryRunSpec:
  rules:
  - enforce: true
```

*Enforce it in dry run first. Violations are logged to Cloud Audit Logs without blocking anything.*

```bash
gcloud org-policies set-custom-constraint custom.yaml
gcloud org-policies set-policy enforce-custom.yaml
```

After a week of clean logs, Mira moved the rule from `dryRunSpec` to `spec`. One thing to remember: most constraints are checked when a resource is created or updated. Existing resources that break a new rule are not deleted, so find them with Policy Analyzer or Security Command Center and fix them separately.

---

## 7. Mira's Rollout, Done Properly

1. **Pick the guardrails:** regions, external IPs, service account keys, public buckets, domain restricted sharing, OS Login.
2. **Find current violators:** Mira listed the 14 VMs with external IPs and 3 public buckets before enforcing anything.
3. **Fix or exempt:** 12 VMs moved behind a load balancer or IAP; two that genuinely needed IPs were added by name to the allowed list.
4. **Roll out top down:** policies went on the Non-production folder first, then the organization a week later.
5. **Tag the sandboxes:** sandbox projects got `env=sandbox`, with only the key rule relaxed for them.
6. **Keep it as code:** all policy YAML lives in a Git repo and is applied by a pipeline that only the platform team can approve.

Two months later a new developer tried to make a bucket public for a demo. The request failed with a clear constraint error, the developer used a signed URL instead, and Mira only heard about it at standup.

---

## 8. Common Myths

**✅ Pros**

- Reality: org policies limit configurations even for project Owners.
- Reality: most constraints check new creates and updates, so audit existing resources too.
- Reality: tags and folder level rules give narrow, visible exceptions.
- Reality: dry run lets you see the impact of custom and managed constraints first.

**❌ Cons**

- Myth: if someone has Owner, nothing can stop them creating a public resource.
- Myth: enforcing a constraint cleans up every resource that already breaks it.
- Myth: one team's special need means the rule must be removed for everyone.
- Myth: there is no safe way to test a new guardrail before enforcing it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Enforcing region limits at the org on day one | Pipelines break in regions nobody listed | Inventory locations, start on a non-production folder |
| Treating IAM as the only control | Owners create public or risky resources | Add org policies for the configurations you never want |
| Making exceptions at the organization | Every project loses the guardrail | Add a tagged or folder level exception |
| Assuming enforcement fixes old resources | Existing violations stay live | Scan with Policy Analyzer or Security Command Center |
| Changing policies by hand in the console | Nobody knows who changed what | Keep policy YAML in Git and apply through a pipeline |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How is an org policy different from IAM? | IAM controls who; org policy controls allowed configurations, even for Owners |
| How do you keep data in India? | gcp.resourceLocations with asia-south1 and asia-south2 value groups |
| How do you allow one exception? | Folder or tag conditioned policy, or a named value in a list constraint |
| How would you roll out a new guardrail safely? | Find violators, dry run, non-production folder first, then organization |
| What is a custom constraint? | CEL rule on resource fields, CREATE and UPDATE methods, enforced by a policy |

#### A weak answer and a strong one

> Organization policies are like IAM but for the whole organization.

> IAM decides who can call an API, and organization policies decide which configurations are allowed, even for project Owners. I set guardrails like resource locations, no external IPs and no service account keys at the organization, make narrow exceptions with tags on lower folders, and test custom constraints in dry run first. Since most constraints only check new changes, I also scan for resources that already violate them.

The strong answer separates IAM from org policy, names real constraints and shows a safe rollout.

---

## 11. Try This Today

Setting policies needs the Organization Policy Administrator role, which is granted on an organization. The free edition of Cloud Identity gives you one at no cost, as described in the previous topic.

- **Read first:** in Cloud Shell run `gcloud org-policies describe compute.vmExternalIpAccess --project=YOUR_PROJECT --effective` to see what is in force today.
- **Get the role:** as the organization admin, grant yourself `roles/orgpolicy.policyAdmin` on the organization.
- **Set a project policy:** write `ip.yaml` with `name: projects/YOUR_PROJECT/policies/compute.vmExternalIpAccess` and `denyAll: true`, then run `gcloud org-policies set-policy ip.yaml`.
- **Watch it work:** try creating an `e2-micro` VM without `--no-address` and read the error. Then create it with `--no-address`.
- **Clean up:** delete the VM and run `gcloud org-policies delete compute.vmExternalIpAccess --project=YOUR_PROJECT`.

---

## 12. Key Takeaways

- IAM controls who can act; organization policies control what configurations are allowed for everyone.
- Constraints are boolean, list, managed or custom, and each policy enforces one constraint.
- Policies inherit down the hierarchy; lower levels can merge, replace or reset them.
- Use tags and folder level rules for narrow exceptions, and dry run before enforcing.
- Enforcement mostly checks new changes, so scan for existing violations too.
- Next up is **Workload Identity Federation**, which lets GitHub Actions, AWS and other external workloads use Google Cloud without the service account keys this topic just blocked.
