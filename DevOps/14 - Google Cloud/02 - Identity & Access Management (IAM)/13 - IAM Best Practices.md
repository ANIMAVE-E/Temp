# IAM Best Practices

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-iam-best-practices

Siya joined an edtech startup in Pune as its first platform engineer. The company ran its video lessons and test engine on Google Cloud for about 3 lakh students, and access had grown the way it does in small teams. Whenever someone was blocked, a founder gave them Owner on the production project. By the time Siya arrived, 23 people had Owner on `edu-prod-381`, including two interns who had left months ago, and the project had 41 service account key files spread across laptops, CI settings and a shared drive.

Three weeks later, one of those JSON keys turned up in a public GitHub repository that an ex intern had pushed for a portfolio. Within hours someone used it to start 24 large VMs for crypto mining. A budget alert fired on Sunday morning, but the bill had already jumped by about ₹2.6 lakh. Nobody could say quickly who had which access, or why. The CTO asked Siya for one thing: make sure this can never happen the same way again. The answer was not one setting. It was a set of IAM habits, and this topic walks through them.

![Map of this topic. At the top is IAM Best Practices. Below it are six parts: grant at the right level, organization, folder, project or resource. Groups, not people, and predefined rather than basic roles. IAM as code with Terraform reviewed in Git. Keyless service accounts using impersonation and federation. Guardrails and visibility through org policies and audit logs. And interview questions, what they really ask.](../images/gcp-iam-best-practices/1796026447658-924001687.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What IAM Best Practices Really Mean

> 💡 **In one line**
> 
> IAM best practices are the habits that keep Google Cloud access small, visible and easy to remove: grant roles to groups, use the narrowest predefined roles at the lowest sensible level, keep service accounts keyless, enforce guardrails with organization policies, and manage every binding as reviewed code.

Quick recap of the model. An **allow policy** on a resource is a list of **bindings**. Each binding joins one **role**, which is a bundle of permissions such as `storage.objects.get`, to one or more **principals**, such as a user, a group or a service account. Policies are inherited downward, and the effective access on any resource is the union of everything granted on it and above it.

That last point is why best practices matter. Because allow policies only add, a careless grant high up quietly reaches thousands of resources below. Google Cloud does offer **IAM deny policies** to block specific permissions, but they are a safety net, not the main tool. The main tool is not granting too much in the first place.

---

## 2. Grant at the Right Level of the Hierarchy

Every resource sits in a tree: organization, folders, projects, then individual resources such as buckets, secrets and VMs. Where you place a binding decides how far it spreads.

![Resource hierarchy from top to bottom. The organization example.in, in black, has two folders: Production, which holds the platform team baseline, and Non production, which allows wider developer access. Under the Production folder is the project edu-prod-381, where app team roles are granted. Under the project are two resources highlighted in yellow: the bucket student-uploads and the secret db-password, each granted to one service account only.](../images/gcp-iam-best-practices/1796026448376-13889895.png)

*Grant broad roles high only for small trusted groups. Push app access down to the project or the single resource.*

- **Organization:** only a handful of admin groups, such as organization administrators and security reviewers.
- **Folders:** baselines for an environment, for example read only monitoring for every production project.
- **Projects:** team roles for the app that lives there.
- **Resources:** the tightest grants, such as one service account reading one bucket or one secret.

Keep production and non production in separate projects, ideally in separate folders. Then a developer can have Editor style freedom in a sandbox without a single permission spilling into production.

---

## 3. Groups Instead of People, Predefined Instead of Basic

Bind roles to Google groups, never to individual users. When someone joins, add them to `backend-devs@example.in`. When they leave, remove them from the group and every grant disappears at once. Offboarding becomes one step instead of a hunt across 30 projects.

```bash
gcloud projects add-iam-policy-binding edu-prod-381 \
  --member="group:backend-devs@example.in" \
  --role="roles/logging.viewer" \
  --condition=None
```

*Grant a predefined read only role to a group. `--condition=None` avoids an interactive prompt when the project already has conditional bindings.*

Next, find who holds the most dangerous role. The `--flatten` and `--filter` flags turn the policy into one row per member.

```bash
gcloud projects get-iam-policy edu-prod-381 \
  --flatten="bindings[].members" \
  --filter="bindings.role=roles/owner" \
  --format="table(bindings.members)"
```

```plaintext
MEMBERS
user:founder@example.in
user:rahul.k@example.in
user:intern.dev2@gmail.com
serviceAccount:etl-runner@edu-prod-381.iam.gserviceaccount.com
...
```

This is roughly what Siya saw on the first day; your list will differ. A personal Gmail address and a service account with Owner are both red flags.

| Role type | Example | When to use it |
|---|---|---|
| Basic | roles/owner, roles/editor, roles/viewer | Almost never in production; thousands of permissions across every service |
| Predefined | roles/run.developer, roles/storage.objectViewer | The default choice; Google maintains them as services change |
| Custom | projects/edu-prod-381/roles/logReaderLite | Only when no predefined role is narrow enough; you maintain it |

---

## 4. Service Accounts Without Keys

A service account is an identity for code, not a person. Three rules cover most of the risk:

- **One service account per workload:** the video transcoder and the billing API should not share an identity, so one compromise does not open both.
- **No user managed keys:** a downloaded JSON key never expires by default and works from anywhere on the internet. That is exactly what leaked from the intern's repo.
- **Humans impersonate, they do not download:** grant `roles/iam.serviceAccountTokenCreator` on one service account to a group, and people run commands as it with short lived tokens.

```bash
gcloud storage ls gs://student-uploads \
  --impersonate-service-account=media-worker@edu-prod-381.iam.gserviceaccount.com
```

*Run one command as the service account. gcloud fetches a short lived token, and Cloud Audit Logs record both your identity and the service account.*

Code running inside Google Cloud, such as a VM, Cloud Run or GKE with Workload Identity Federation for GKE, gets tokens from the metadata server automatically. Code running outside, such as a CI pipeline, uses **Workload Identity Federation** to swap its own identity token for a Google one.

![Keyless deployment flow. First row: a GitHub Actions job asks for an OIDC token. The workload identity pool, in yellow, checks the repository condition. The Security Token Service swaps the GitHub token for a Google token. Second row: the job impersonates the deployer service account and receives a short lived access token, in yellow. Finally it deploys to Cloud Run, shown in black, with no key file anywhere.](../images/gcp-iam-best-practices/1796026449035-896220927.png)

*The pipeline proves who it is with a token GitHub signs. No secret is stored in the repository.*

```yaml
name: deploy
on:
  push:
    branches: [main]
permissions:
  contents: read
  id-token: write
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: google-github-actions/auth@v2
        with:
          workload_identity_provider: projects/123456789012/locations/global/workloadIdentityPools/github-pool/providers/github
          service_account: deployer@edu-prod-381.iam.gserviceaccount.com
      - uses: google-github-actions/setup-gcloud@v2
      - run: gcloud run deploy api --image=asia-south1-docker.pkg.dev/edu-prod-381/apps/api:${{ github.sha }} --region=asia-south1
```

*`id-token: write` lets the job request a signed OIDC token. The auth step exchanges it, so no JSON key lives in GitHub secrets.*

To find old keys that still need removing, list only the user managed ones:

```bash
gcloud iam service-accounts keys list \
  --iam-account=etl-runner@edu-prod-381.iam.gserviceaccount.com \
  --managed-by=user
```

```plaintext
KEY_ID                                    CREATED_AT            EXPIRES_AT            DISABLED
8d2f0c41a7e95b3364c1d0f2e7a9b8c5d4e3f201  2025-03-11T07:42:19Z  9999-12-31T23:59:59Z  False
```

An expiry date in the year 9999 means the key never expires. That is the kind of key Siya deleted first.

---

## 5. Guardrails and Visibility

Good habits break when people are in a hurry. **Organization policies** turn the most important habits into rules nobody below the organization can bypass. Organizations created since 2024 get some of these enforced by default, but older ones, like Siya's, usually need them set by hand.

```yaml
name: organizations/123456789012/policies/iam.disableServiceAccountKeyCreation
spec:
  rules:
    - enforce: true
```

*Saved as `no-sa-keys.yaml` and applied with `gcloud org-policies set-policy no-sa-keys.yaml`. New service account keys can no longer be created anywhere in the organization.*

| Constraint | What it stops |
|---|---|
| iam.disableServiceAccountKeyCreation | Anyone creating new JSON keys for service accounts |
| iam.allowedPolicyMemberDomains | Granting roles to accounts outside your Google Workspace or Cloud Identity customer, such as personal Gmail |
| iam.automaticIamGrantsForDefaultServiceAccounts | Default service accounts getting the Editor role automatically |

Visibility comes next. **Admin Activity audit logs** are always on and record every IAM change. You can query them like this:

```bash
gcloud logging read 'protoPayload.methodName="SetIamPolicy"' \
  --project=edu-prod-381 --freshness=7d --limit=3 \
  --format="table(timestamp, protoPayload.authenticationInfo.principalEmail)"
```

```plaintext
TIMESTAMP                    PRINCIPAL_EMAIL
2026-11-27T10:14:52.381Z     siya@example.in
2026-11-25T16:03:09.927Z     terraform-ci@edu-prod-381.iam.gserviceaccount.com
2026-11-21T08:47:33.115Z     founder@example.in
```

Finally, the **IAM role recommender** in Active Assist compares granted permissions with what each principal actually used over the last 90 days and suggests smaller roles. The next topic shows how to act on it; for now, make checking it a monthly habit.

---

## 6. Manage IAM as Code

Clicking in the console leaves no review and no history of why. Keeping bindings in Terraform means every change is a pull request someone approves, and the Git log explains who asked and why.

```hcl
locals {
  backend_roles = [
    "roles/logging.viewer",
    "roles/monitoring.viewer",
    "roles/run.developer",
  ]
}

resource "google_project_iam_member" "backend_devs" {
  for_each = toset(local.backend_roles)
  project  = "edu-prod-381"
  role     = each.value
  member   = "group:backend-devs@example.in"
}
```

*Three predefined roles for one group, each its own non authoritative binding.*

| Terraform resource | Behaviour | Risk |
|---|---|---|
| google_project_iam_member | Adds one member to one role, leaves others alone | Lowest; safe to mix with other tools |
| google_project_iam_binding | Owns the full member list for one role | Removes members added outside Terraform for that role |
| google_project_iam_policy | Owns the whole project policy | Can lock everyone out, including you, if it is wrong |

---

## 7. Siya's Cleanup, Done Properly

Here is the plan Siya ran over two weeks, in order, so that nothing broke for students during exams.

1. **Contain:** disable and then delete the leaked key, stop the mining VMs and rotate any secrets the key could read.
2. **Inventory:** export the policy of every project and list every user managed key.
3. **Create groups:** backend devs, data team, on call and platform admins, with members managed in Cloud Identity.
4. **Replace Owner:** give each group predefined roles, then remove individual Owner grants, keeping one break glass account locked away.
5. **Go keyless:** move CI to Workload Identity Federation and workloads to attached service accounts, then delete the remaining 40 keys.
6. **Lock it in:** enforce the three org policy constraints and move all bindings into Terraform.
7. **Review monthly:** check recommender suggestions and the SetIamPolicy audit log on the first Monday of every month.

> 💡 **What changed**
> 
> The project went from 23 Owners and 41 keys to 2 break glass Owners and zero keys. A leaked laptop or repo now exposes nothing that works from outside, and any new grant shows up as a reviewed pull request.

---

## 8. Common Myths

**✅ Pros**

- Reality: Owner on production should be limited to a sealed break glass account or two.
- Reality: groups make access faster to grant and much faster to remove.
- Reality: impersonation and federation replace almost every reason to download a key.
- Reality: allow policies only add, so a deny policy is a backstop, not a substitute for small grants.

**❌ Cons**

- Myth: giving the whole team Owner saves time and is fine in a startup.
- Myth: groups are extra admin work for small teams.
- Myth: CI pipelines need a JSON key to talk to Google Cloud.
- Myth: a deny policy lets you grant broad roles safely.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting Editor to fix a permission error | The user gets write access to almost every service | Read the missing permission in the error and grant a predefined role that has it |
| Binding roles to individual emails | Leavers keep access in projects nobody remembers | Bind to groups and manage membership in one place |
| Committing a service account key to Git | Anyone who finds it can act as that account | Use Workload Identity Federation or impersonation |
| Granting at organization level for one app | Every project in the org inherits the access | Grant on the project or the single resource |
| Using google_project_iam_policy casually | One bad apply removes every other binding | Prefer google_project_iam_member |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why avoid basic roles? | Thousands of permissions across all services; use predefined or custom roles instead |
| How do you give CI access to GCP without keys? | Workload Identity Federation with an attribute condition, then service account impersonation |
| How is access inherited? | Organization to folders to projects to resources; allow policies are additive |
| How do you offboard someone quickly? | Remove them from groups; no individual bindings to chase |
| How do you prevent key creation org wide? | The iam.disableServiceAccountKeyCreation organization policy constraint |

#### A weak answer and a strong one

> I give people the roles they need and make sure service accounts are secure.

> I bind predefined roles to groups at the lowest level that works, keep production in its own folder, and block service account keys with an org policy. CI uses Workload Identity Federation with a repository condition, humans impersonate service accounts, and every binding lives in Terraform as google_project_iam_member. Each month I review recommender output and SetIamPolicy audit logs. At my last job that took us from 23 Owners to 2 break glass accounts.

The strong answer names concrete mechanisms, explains why each exists, and ends with a measurable result.

---

## 11. Try This Today

Use a free trial or a personal sandbox project. Everything below costs nothing.

- **Audit:** run the `get-iam-policy` command from section 3 with `roles/owner` and `roles/editor` and note every individual user.
- **Find keys:** run `gcloud iam service-accounts list`, then the keys list command for each account.
- **Impersonate:** create a service account, grant yourself Token Creator on it, and run `gcloud storage ls` with `--impersonate-service-account`.
- **Check the log:** open Logs Explorer and filter on `protoPayload.methodName="SetIamPolicy"` to see your own changes.

---

## 12. Key Takeaways

- Allow policies are inherited and additive, so grant at the lowest level that works.
- Bind predefined roles to groups; keep basic roles out of production.
- Use one service account per workload, and replace keys with impersonation and Workload Identity Federation.
- Organization policies turn habits into rules, and audit logs plus the recommender keep access visible.
- Manage bindings in Terraform so every change is reviewed.
- Next up is **Least Privilege Principle**, which goes deeper into choosing the smallest role, scoping it tightly and proving it is enough.
