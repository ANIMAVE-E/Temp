# RBAC

*Security (DevSecOps) › Identity & Access Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-rbac

Kriti was the only platform engineer on the security squad at a healthtech SaaS company in Pune. The product stored appointment and prescription records for about 4,200 clinics, so it had to pass an ISO 27001 surveillance audit every year. This year the auditor asked one simple question: *who can read production patient data, and why?*

Answering it took Kriti eleven working days. Access had been granted person by person for six years: 1,240 separate grants spread across 14 AWS accounts, two Kubernetes clusters, GitHub and a PostgreSQL database. The spreadsheet Kriti built showed 37 engineers with write access to production who only ever read logs, and four analysts who could query the full patients table from a laptop. Nobody had done anything wrong on purpose. Access had simply grown one Slack request at a time, and nobody could see the whole picture.

The fix was not a new tool. It was a different way of thinking about access, called **role based access control**, and this topic follows Kriti through it.

![Map of this topic. A black header node labelled RBAC points to six parts. The core model, users, roles and permissions. Roles as code, Terraform and YAML. Designing roles from real job functions. Access reviews, who has what, fast. RBAC everywhere, cloud, Kubernetes and databases. And interview questions, what they really ask.](../images/security-devsecops-rbac/1796026057074-434909646.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RBAC Actually Is

> 💡 **In one line**
> 
> RBAC is an access model where permissions are attached to roles that describe a job, and people or systems get access only by being assigned those roles, never by direct grants.

The previous topics covered users, groups, roles and policies one at a time. RBAC is the discipline that ties them together. Instead of asking "what should Arjun be allowed to do?", you ask "what does an on call SRE need to do?", write that down once as a role, and then put Arjun in it.

The model was formalised by researchers at the US National Institute of Standards and Technology in the 1990s and later became the ANSI INCITS 359 standard. Almost every system you will touch as a DevOps engineer implements some version of it: AWS, Azure, Google Cloud, Kubernetes, GitHub, Jenkins, Argo CD, PostgreSQL and Grafana all have roles.

> With RBAC, nobody asks for access to a server. They ask to join a role, and the role already has a reason.

---

## 2. How Access Flows Through Roles

In a healthy setup, access always flows in one direction, and every step is visible.

![Access flow from top to bottom. Users such as Kriti, Arjun and 158 more belong to groups in the identity provider such as sre-oncall and backend-devs. Groups are assigned roles such as ProdViewOnly and DevDeploy, highlighted in yellow. Roles carry permissions, the allowed actions on resources, also in yellow. Permissions apply to resources, AWS accounts, clusters and databases, shown in black.](../images/security-devsecops-rbac/1796026057761-329468350.png)

*People never touch resources directly. Every grant passes through a role with a name and a purpose.*

- **Subject:** who is asking: a person, a group or a machine identity such as a pipeline.
- **Role:** a named bundle of permissions that matches a job, for example `ProdViewOnly`.
- **Permission:** an allowed action on a resource, for example reading pod logs in the `payments` namespace.
- **Assignment:** the link that says this subject holds this role, ideally through a group.
- **Role hierarchy:** a senior role can include a junior one, so a lead SRE gets everything an on call SRE has plus a little more.
- **Separation of duties:** some roles must never sit with the same person, such as writing code and approving its release to production.

The big win is indirection. When the on call role needs one more permission, Kriti changes the role once and all 22 on call engineers get it. When Arjun moves to the data team, one group change removes every production permission at once.

---

## 3. Designing Roles From Real Jobs

Bad roles are named after people (`arjun-access`) or after systems (`s3-full`). Good roles are named after work. Kriti spent two days with team leads and built a role matrix before writing a single line of config.

| Role | AWS prod | Kubernetes prod | PostgreSQL prod | Who holds it |
|---|---|---|---|---|
| Developer | No access | No access | No access | All 118 engineers |
| OnCallSRE | View only, 4 hour sessions | view in app namespaces | None | 22 engineers on the rota |
| PlatformAdmin | Admin, 1 hour sessions with MFA | cluster-admin | Owner | 3 platform engineers |
| DataAnalyst | No access | No access | Read only on a masked replica | 6 analysts |
| DeployPipeline | Deploy role via OIDC | edit in app namespaces | Migrations only | GitHub Actions, no humans |

Notice that the Developer role has no production access at all. Deployments happen through the pipeline role, so developers ship code without holding production keys.

#### The steps Kriti followed

1. **List job functions**, not people: developer, on call, platform admin, analyst, pipeline.
2. **List the real tasks** each function does every week, by asking leads and reading CloudTrail and audit logs.
3. **Map tasks to the smallest permissions** in each system, starting from built in roles where they fit.
4. **Mark conflicts** for separation of duties, such as author and approver of the same release.
5. **Assign roles to groups** in the identity provider, never to individual users.
6. **Put everything in Git** so every change to a role is reviewed and recorded.

---

## 4. RBAC Across Your Stack

Each platform uses different words for the same idea. Once you see the pattern, a new system takes minutes to understand.

| System | Where roles live | Built in examples | How you assign |
|---|---|---|---|
| AWS (many accounts) | IAM Identity Center permission sets | ViewOnlyAccess, AdministratorAccess | Group plus account assignment |
| Azure | Azure RBAC role definitions | Reader, Contributor, Owner | Role assignment at a scope: management group, subscription, resource group or resource |
| Google Cloud | IAM roles | roles/viewer, roles/editor, predefined service roles | IAM policy binding on a project, folder or organisation |
| Kubernetes | Role and ClusterRole | view, edit, admin, cluster-admin | RoleBinding or ClusterRoleBinding |
| GitHub | Repository and organisation roles | Read, Triage, Write, Maintain, Admin | Team access on a repository |
| PostgreSQL | Database roles | pg_read_all_data, pg_monitor | GRANT role TO user |

> **Note**
> 
> Google Cloud's basic roles such as roles/editor are very broad. Google itself recommends predefined or custom roles for production, and the same advice applies to Owner on Azure and AdministratorAccess on AWS.

---

## 5. RBAC as Code With Terraform

Kriti put every AWS role in Terraform. This file creates the `ProdViewOnly` permission set, attaches the AWS managed `ViewOnlyAccess` job function policy, and assigns it to the `sre-oncall` group in the production account.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

data "aws_ssoadmin_instances" "this" {}

locals {
  instance_arn      = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  identity_store_id = tolist(data.aws_ssoadmin_instances.this.identity_store_ids)[0]
  prod_account_id   = "111122223333"
}

resource "aws_ssoadmin_permission_set" "prod_view_only" {
  name             = "ProdViewOnly"
  description      = "On call engineers can see prod resources but not read data"
  instance_arn     = local.instance_arn
  session_duration = "PT4H"
}

resource "aws_ssoadmin_managed_policy_attachment" "prod_view_only" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.prod_view_only.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
}

data "aws_identitystore_group" "sre_oncall" {
  identity_store_id = local.identity_store_id

  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = "sre-oncall"
    }
  }
}

resource "aws_ssoadmin_account_assignment" "sre_oncall_prod" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.prod_view_only.arn
  principal_type     = "GROUP"
  principal_id       = data.aws_identitystore_group.sre_oncall.group_id
  target_type        = "AWS_ACCOUNT"
  target_id          = local.prod_account_id
}
```

*rbac-prod.tf: one role, one policy, one group assignment. Validated with terraform validate.*

- **aws_ssoadmin_permission_set:** the role itself. `session_duration` uses ISO 8601, so `PT4H` means sessions expire after four hours.
- **ViewOnlyAccess:** lets on call engineers list and describe resources without reading object contents or table rows, which matters when the data is medical.
- **aws_identitystore_group:** looks up the group by name, so membership stays in the identity provider and not in Terraform.
- **aws_ssoadmin_account_assignment:** the binding. Behind the scenes AWS creates an IAM role named `AWSReservedSSO_ProdViewOnly_` plus a random suffix in the target account.

---

## 6. The Same Roles in Kubernetes and PostgreSQL

A role matrix only works if every system follows it. On the EKS cluster, an access entry maps the SSO role to the Kubernetes group `sre-oncall`, and one RoleBinding gives that group the built in `view` ClusterRole in the payments namespace.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: sre-oncall-view
  namespace: payments
subjects:
  - kind: Group
    name: sre-oncall
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: view
  apiGroup: rbac.authorization.k8s.io
```

*sre-oncall-view.yaml: the built in view role can read most objects but deliberately excludes Secrets.*

In PostgreSQL, roles and users are the same kind of object. A role with `NOLOGIN` acts as a group, and you grant it to login roles.

```bash
psql -h prod-db.internal -U dbadmin -d clinic <<'SQL'
CREATE ROLE app_readonly NOLOGIN;
GRANT CONNECT ON DATABASE clinic TO app_readonly;
GRANT USAGE ON SCHEMA public TO app_readonly;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_readonly;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO app_readonly;
GRANT app_readonly TO grafana_ro;
SQL
```

*The ALTER DEFAULT PRIVILEGES line makes sure tables created later are readable too, a step people often forget.*

---

## 7. RBAC, ACLs and ABAC Compared

RBAC is not the only model. Interviewers like to ask when you would pick something else.

|  | ACL | RBAC | ABAC |
|---|---|---|---|
| Grants attach to | Each resource lists who can use it | Roles that match a job | Rules over attributes such as tags or department |
| Example | Linux file permissions, S3 object ACLs | Azure Reader, Kubernetes view | AWS policies using aws:PrincipalTag and resource tags |
| Strength | Simple for a few resources | Easy to audit and explain | Scales to thousands of projects with few policies |
| Weakness | Impossible to review at scale | Role explosion if every exception becomes a role | Harder to answer who can access this |
| Best fit | Small, static setups | Most teams, most of the time | Large, tag disciplined environments |

The common failure of RBAC is **role explosion**: a new role for every exception until there are more roles than people. Kriti's rule was simple. A new role needs a new job function behind it. A one week exception is handled with temporary elevated access that expires on its own, not with a new role.

---

## 8. Kriti's Audit, Done Properly

Over six weeks Kriti replaced 1,240 direct grants with five roles and nine groups. The key change was that joining, moving and leaving now happen in one place: the identity provider.

![Joiner flow in two rows. Top row from left to right: HR onboards a new joiner. The joiner is added to the Entra ID group backend-devs, highlighted in yellow. SCIM sync copies the membership to IAM Identity Center. Bottom row: permission sets assigned per account, highlighted in yellow, apply automatically, and the engineer signs in with access on day one, shown in black.](../images/security-devsecops-rbac/1796026058405-935809353.png)

*Access follows group membership. Nobody files a ticket per system.*

When the auditor came back the next year with the same question, Kriti answered it with three commands. The outputs below are from the company's production account and cluster; IDs are shortened examples.

```bash
aws sso-admin list-account-assignments \
  --instance-arn arn:aws:sso:::instance/ssoins-7223a1b2c3d4e5f6 \
  --account-id 111122223333 \
  --permission-set-arn arn:aws:sso:::permissionSet/ssoins-7223a1b2c3d4e5f6/ps-0f1e2d3c4b5a6978
```

*Which groups hold the ProdViewOnly role in the production account?*

```plaintext
{
    "AccountAssignments": [
        {
            "AccountId": "111122223333",
            "PermissionSetArn": "arn:aws:sso:::permissionSet/ssoins-7223a1b2c3d4e5f6/ps-0f1e2d3c4b5a6978",
            "PrincipalType": "GROUP",
            "PrincipalId": "94482488-3041-7026-18f3-be45837cd0e4"
        }
    ]
}
```

```bash
kubectl auth can-i list pods -n payments --as=kriti --as-group=sre-oncall
kubectl auth can-i get secrets -n payments --as=kriti --as-group=sre-oncall
```

*Impersonation lets an admin test a role without logging in as someone else.*

```plaintext
yes
no
```

One group, one role, one reason. The PostgreSQL side was a single query on `pg_auth_members` that listed three members of the read only role, all service accounts for dashboards. The answer that took eleven days now took twenty minutes.

> 💡 **What changed**
> 
> The tools were the same AWS accounts, clusters and database. What changed was that access stopped being a list of favours and became a short list of roles, each tied to a job, stored in Git and granted only through groups. The 37 engineers with needless write access lost it in one pull request, and nobody noticed except the auditor.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: RBAC is a model, and every major cloud, Kubernetes and most databases already support it.
- Reality: five to fifteen well named roles cover most companies with a few hundred engineers.
- Reality: roles need a yearly review, because jobs and systems change.
- Reality: RBAC and ABAC work together, with roles for the shape of access and tags for scope.

**❌ Cons**

- Myth: RBAC is a product you buy and install.
- Myth: every team and every exception needs its own role.
- Myth: once roles are defined, access is solved forever.
- Myth: you must pick either RBAC or ABAC and never mix them.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assigning roles to individual users | Leavers keep access and reviews take days | Assign roles only to groups from the identity provider |
| Naming roles after people | Nobody knows what arjun-access is for | Name roles after the job they support |
| Starting from admin and removing | Hidden permissions survive for years | Start from nothing or a built in read role and add |
| A role for every exception | Role explosion, more roles than people | Use time bound elevated access for one off needs |
| Roles edited by hand in the console | No history and no review | Keep roles in Terraform or YAML in Git |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is RBAC? | Permissions attached to roles, subjects assigned roles, never direct grants |
| RBAC vs ABAC? | Roles versus attribute rules, role explosion versus auditability, using both |
| How do you design roles? | Job functions, real tasks from logs, least privilege, separation of duties |
| How do you handle a leaver? | Remove from the identity provider and every role goes with the groups |
| How do you prove who can access prod? | Query assignments, impersonation tests, roles stored in Git |

#### A weak answer and a strong one

> RBAC means we give people roles like admin or developer so they can access things.

> RBAC means permissions live on roles that match real jobs, and people get them only through identity provider groups. At my last company we had five roles across AWS, EKS and PostgreSQL, all in Terraform. On call engineers got ViewOnlyAccess with four hour sessions, deploys went through a pipeline role, and an audit question that once took eleven days took twenty minutes.

The strong answer explains the model, shows that roles were designed and not just named, and ends with a measurable result.

---

## 11. Try This Today

About 30 minutes on a laptop, at no cost.

- **Draw your matrix:** list three job functions in your team and the systems they touch, then fill a role matrix like Kriti's.
- **Start a local cluster:** run `kind create cluster`, then `kubectl create namespace payments`.
- **Bind a group:** apply the `sre-oncall-view` RoleBinding from section 6.
- **Test it:** run `kubectl auth can-i list pods -n payments --as=test --as-group=sre-oncall` and the same for `get secrets`. Explain why one says yes and the other says no.

---

## 12. Key Takeaways

- RBAC attaches permissions to roles that describe jobs, and subjects get access only through role assignments.
- Assign roles to identity provider groups, so joiners, movers and leavers are handled in one place.
- Design roles from real tasks, start small, and watch for separation of duties conflicts.
- AWS permission sets, Azure role assignments, Kubernetes RoleBindings and PostgreSQL GRANT are the same idea in different words.
- Keep roles in Git and fight role explosion with time bound access, not new roles.
- Next up is **Service Accounts**, which covers the non human identities that run your pipelines, pods and scripts, and how to keep them from becoming the weakest link.
