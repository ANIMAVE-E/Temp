# RBAC

*AI Engineer › Security › Authentication & Authorization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/rbac

JWT in the previous lesson showed how a verified token tells every service who the user is. This lesson covers RBAC or Role Based Access Control which decides what that user may do. Instead of giving permissions to each person you give permissions to roles such as viewer and editor and admin and then give roles to people.

![A user assigned one clear role like admin editor or viewer RBAC granting access based entirely on that assigned role not the individual person consistent predictable access rules across every user sharing a role](../images/rbac/1785975702284-977468782.png)

*This is exactly what RBAC provides: consistent predictable access rules based on a user's assigned role not their individual identity.*

---

## 1. Introduction

### 1.1 What is it?

RBAC is an authorization model with three parts. Permissions are actions on resources such as docs:read or tools:refund. Roles are named bundles of permissions. Users or service accounts are assigned one or more roles. A request is allowed only if one of the caller's roles includes the needed permission.

The model was formalised by David Ferraiolo and Richard Kuhn at NIST in 1992 and became the ANSI INCITS 359 standard in 2004. It is the model behind Kubernetes RBAC and database roles in PostgreSQL and most admin panels you have used.

### 1.2 Why does it exist?

Giving permissions person by person does not scale. With 500 employees and 40 actions you would manage 20000 checkboxes and nobody could tell who can do what. People change teams and keep old access. RBAC groups permissions by job so you manage a handful of roles and reviewing access becomes a short list.

### 1.3 Why should you learn it?

AI products make access control more important. A RAG assistant can read every document in its index. An agent can call tools that send emails or issue refunds. If the assistant does not respect the user's role it becomes a way around every permission in the company. OWASP lists excessive agency and sensitive information disclosure among the top risks for LLM applications and both are often authorization failures.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> In a hospital a nurse can view and update charts on her ward. A doctor can also prescribe. A billing clerk sees invoices but not clinical notes. When a new nurse joins nobody configures twenty separate permissions. She is given the nurse role and gets exactly what nurses need.
> 
> RBAC gives software the same structure. Access follows the job and not the individual.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company builds an internal HR assistant on top of its policy documents and salary sheets. In the demo everyone asks "what is my leave balance" and it works well. A week later an intern asks "what does my manager earn" and the assistant answers because retrieval searched every document.
> 
> The fix is RBAC applied at retrieval time and at tool time. Chunks carry the roles that may read them and the retriever filters by the user's roles before anything reaches the model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Authentication and JWT answer "who is this". Authorization answers "may they do this" and RBAC is the most common way to organise that answer. Without it every endpoint and tool invents its own rules and gaps appear between them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Permission | An allowed action on a resource type written like docs:delete |
| Role | A named set of permissions that matches a job such as support_agent |
| Role assignment | Linking a user or service account to a role often called a role binding |
| Role hierarchy | A role that inherits all permissions of another such as admin inheriting editor |
| Least privilege | Giving each user and service only the permissions needed for their work |
| Separation of duties | Requiring different people for conflicting actions such as creating and approving a payment |
| Deny by default | If no rule allows an action it is refused |

### 3.2 Fundamental principles

- Deny by default. A missing role or unknown permission means no access.
- Check on the server for every request. Hiding a button in the UI is not access control.
- Least privilege for people and for AI agents and service accounts.
- Keep roles few and meaningful. Roles map to jobs and not to individuals.
- Authorise the resource as well as the action. An editor may edit documents in their own workspace and not in every workspace.

![JWT covered in the previous lesson proving who a user is cryptographically compared with RBAC deciding what that verified user is actually allowed to do](../images/rbac/1785975704397-631866371.png)

*This comparison shows exactly how RBAC builds on the identity JWT verifies deciding what that identity can actually do.*

### 3.3 Important components

- A permission catalogue listing every protected action.
- Role definitions that map roles to permissions and optional inheritance.
- Assignments that map users and service accounts to roles often per tenant or workspace.
- An enforcement point in code or in a gateway that runs the check on every request.
- Audit logs of decisions and of role changes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The request arrives with a verified identity such as the sub claim from a JWT.
> - The service finds the user's roles from the token or from its own role store.
> - It expands each role into permissions including inherited ones.
> - It checks whether the needed permission for this endpoint or tool is in that set and whether the resource belongs to the user's scope such as their tenant.
> - It returns 403 Forbidden if not and runs the action if yes. Both decisions are logged.

### 4.2 Internal processing

Roles can come from a token claim or from a database lookup. Claims are fast but stale until the token expires. A lookup is always current but costs a query so many services cache it for a minute. For high risk actions such as payments or deleting data look up current roles at request time.

Remember the difference between 401 and 403. 401 Unauthorized means the caller is not authenticated. 403 Forbidden means the caller is known but lacks permission.

![A verified user requests access to a specific resource the system looking up the role assigned to that user directly checking if the user's assigned role includes permission for this specific action access getting granted based on the role's defined permissions if yes access getting denied regardless of who the individual user is if no](../images/rbac/1785975706067-851172031.png)

*This flow is exactly the practical process behind deciding access based on a user's assigned role.*

### 4.3 Data flow

Identity flows from the token into the request context. The enforcement point reads the required permission for the route or tool and asks the policy for a decision. In a RAG system the same roles flow into the retriever as a metadata filter so only allowed chunks are fetched. In an agent the roles decide which tools are even offered to the model so it cannot call a tool the user is not allowed to use.

![Why RBAC matters for manageable consistent permissions including managing permissions by role scaling far better than managing them per individual user giving clear auditable rules for who can do what across a whole organization and building directly on JWT covered in the previous lesson which often carries the role claim itself](../images/rbac/1785975707822-9105620.png)

*Recognizing these benefits together is exactly why RBAC scales far better than individually managed permissions.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An identity provider issues tokens. Role assignments live in a database or in the identity provider as groups. Each API route and agent tool declares the permission it needs. A shared authorization module or a policy engine decides and the decision is logged. The RAG retriever and the tool router call the same module so the chat path follows the same rules as the normal API.

![Roles getting defined once with a clear set of associated permissions users getting assigned to one or more roles based on their real responsibilities every access request getting checked against the requesting user's assigned role matching permissions granting access missing permissions denying it consistently](../images/rbac/1785975709478-938780567.png)

*This end-to-end view is exactly how RBAC translates a small set of defined roles into consistent manageable access decisions.*

### 5.2 Component interaction

- JWT from the previous lesson carries the user id and often the role claim.
- Authorization earlier in this module introduced allow and deny decisions. RBAC is one concrete model for them.
- Access Control in the Security & Abuse Prevention module of AI Safety & Evaluation applied the same ideas to LLM features.
- Tool Permission Sandboxing and RAG Security in Module 6 of this course apply roles to agent tools and retrieved documents.
- This completes Module 1. The next module Application Security starts with Input Validation.

### 5.3 Scalability considerations

Role explosion is the main scaling problem. Teams create roles like editor_mumbai_finance_readonly until there are more roles than people. When rules depend on attributes such as department or region or document owner move those conditions into ABAC policies or relationship based ReBAC and keep RBAC for the broad job roles.

### 5.4 Where it fits in production

Most apps keep coarse roles in the identity provider as groups and fine permissions in the app. A shared authorization library or a service such as OPA or Cerbos or OpenFGA keeps rules in one place. Quarterly access reviews remove roles people no longer need.

---

## 6. Examples

### 6.1 Beginner example

A blog app has viewer and author and admin roles. Viewers read. Authors also create and edit their own posts. Admins also delete any post and manage users. One dictionary maps roles to permissions and every route checks it.

### 6.2 Intermediate example

An internal AI assistant tags every document chunk with allowed roles such as all_staff or hr or finance. At query time the retriever adds a metadata filter so only chunks matching the user's roles are searched. The refund tool is registered only for the support_lead role so other users never see it in the tool list sent to the model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Kubernetes uses RBAC to protect its own API. A Role lists verbs such as get and list and create on resources such as pods in one namespace. A ClusterRole does the same across the cluster. RoleBindings attach them to users or service accounts. Many cluster security incidents trace back to a service account bound to cluster-admin when it needed only read access to one namespace.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below defines roles with inheritance and enforces them on FastAPI routes through a dependency. For the demo the user name comes from an x-user header. In a real app it comes from a verified JWT as in the previous lesson. FastAPI's TestClient calls the routes so you can run it without starting a server.

```python
from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.testclient import TestClient

ROLE_PERMISSIONS = {
    "viewer": {"chat:ask", "docs:read"},
    "editor": {"docs:upload", "docs:update"},
    "admin": {"docs:delete", "users:manage", "tools:refund"},
}
ROLE_PARENTS = {"editor": ["viewer"], "admin": ["editor"]}
USER_ROLES = {"asha": ["viewer"], "ravi": ["editor"], "meera": ["admin"]}


def permissions_for(role):
    perms = set(ROLE_PERMISSIONS.get(role, set()))
    for parent in ROLE_PARENTS.get(role, []):
        perms |= permissions_for(parent)
    return perms


def is_allowed(user, permission):
    return any(permission in permissions_for(r) for r in USER_ROLES.get(user, []))


def require(permission):
    def checker(x_user: str = Header()):
        if x_user not in USER_ROLES:
            raise HTTPException(status_code=401, detail="unknown user")
        if not is_allowed(x_user, permission):
            raise HTTPException(status_code=403, detail=f"missing {permission}")
        return x_user
    return checker


app = FastAPI()


@app.get("/docs/{doc_id}")
def read_doc(doc_id: str, user: str = Depends(require("docs:read"))):
    return {"doc": doc_id, "by": user}


@app.delete("/docs/{doc_id}")
def delete_doc(doc_id: str, user: str = Depends(require("docs:delete"))):
    return {"deleted": doc_id, "by": user}


if __name__ == "__main__":
    print("editor perms:", sorted(permissions_for("editor")))
    client = TestClient(app)
    for user in ["asha", "ravi", "meera", "kiran"]:
        r1 = client.get("/docs/policy-7", headers={"x-user": user})
        r2 = client.delete("/docs/policy-7", headers={"x-user": user})
        print(f"{user:<6} read {r1.status_code}  delete {r2.status_code}")
```

Output:

```text
editor perms: ['chat:ask', 'docs:read', 'docs:update', 'docs:upload']
asha   read 200  delete 403
ravi   read 200  delete 403
meera  read 200  delete 200
kiran  read 401  delete 401
```

### 7.2 Code explanation

- ROLE_PERMISSIONS holds only the permissions each role adds. ROLE_PARENTS lets editor inherit viewer and admin inherit editor.
- permissions_for expands a role recursively so editor gets chat:ask and docs:read from viewer.
- is_allowed returns True if any of the user's roles grants the permission. Unknown users and unknown permissions are denied by default.
- require builds a FastAPI dependency per permission. It returns 401 for an unknown user and 403 for a known user without permission.
- Each route declares its permission in one line so a reviewer can see the rule next to the code.

### 7.3 Best coding practices

- Name permissions as resource:action and keep the full list in one file.
- Check permissions in a shared dependency or middleware and never only in the frontend.
- Also check resource ownership or tenant so an editor in one workspace cannot edit another.
- Write tests for every role against every protected route.
- Give agents and service accounts their own roles with the smallest permission set.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Casbin with its Python package pycasbin supports RBAC and ABAC models defined in a config file.
- Open Policy Agent evaluates policies written in Rego and is common in Kubernetes and API gateways.
- Cerbos is a policy decision service with YAML policies for roles and conditions.
- OpenFGA and SpiceDB implement relationship based access inspired by Google Zanzibar for document sharing style rules.

### 8.2 Frameworks

Django has built in groups and permissions. FastAPI uses dependencies as shown above and supports OAuth2 scopes through Security. Identity providers such as Auth0 and Microsoft Entra ID and AWS Cognito let you define roles or groups that appear as claims in tokens.

### 8.3 Tools

Cloud platforms have their own role systems such as AWS IAM and Google Cloud IAM and Azure RBAC. Vector databases such as Qdrant and Weaviate and pgvector with Postgres row level security support the metadata filters needed for role aware retrieval.

### 8.4 When to use each

Use a simple dictionary like the example for a small app. Use Casbin or Cerbos when rules grow and non developers need to review them. Use OPA when the same policies must run in many services and gateways. Use OpenFGA or SpiceDB when access depends on relationships such as "shared with" or "member of this folder".

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Easy to understand and explain to auditors and managers.
- Onboarding and offboarding become one role change.
- Access reviews are short because you review roles and their members.
- Works well with token claims and identity provider groups.

### 9.2 Drawbacks

- Cannot express rules based on attributes such as "only during office hours" or "only their own documents" without extra checks.
- Roles multiply over time if every special case becomes a new role.
- Role claims in tokens can be stale until the token expires.

### 9.3 Trade-offs

RBAC is simple but coarse. ABAC is flexible but harder to reason about and test. ReBAC fits sharing models but needs a dedicated service. Most real systems combine them with RBAC for job roles plus ownership or tenant checks and sometimes ReBAC for sharing.

### 9.4 Common mistakes

- Checking roles only in the UI and leaving the API open.
- Giving the AI agent an admin service account so it can do anything any user asks.
- Retrieving all documents and asking the model to hide restricted ones instead of filtering before retrieval.
- Forgetting tenant checks so one customer's admin can read another customer's data.
- Never removing roles when people change jobs.

---

## 10. Best Practices

### 10.1 Industry standards

The NIST RBAC model and ANSI INCITS 359 define the core ideas. OWASP lists Broken Access Control as the top risk in its 2021 Top 10 for web apps. The OWASP Authorization Cheat Sheet recommends deny by default and least privilege and checking on every request.

### 10.2 Optimization techniques

Precompute each role's full permission set at startup since role definitions rarely change. Cache each user's roles for a short time. Push role filters into the vector database query so filtering does not waste retrieval results.

### 10.3 Performance recommendations

A role check should be an in memory set lookup taking microseconds. If a policy service is used run it close to your app such as a sidecar and cache decisions that are safe to cache.

---

## 11. Real Company Usage

### 11.1 Kubernetes

Kubernetes protects its API with Role and ClusterRole objects bound to users and service accounts through RoleBinding and ClusterRoleBinding.

### 11.2 GitHub

GitHub repositories in organisations use fixed roles Read and Triage and Write and Maintain and Admin and enterprise plans can add custom roles.

### 11.3 PostgreSQL

PostgreSQL manages access through roles and GRANT statements and adds row level security for per row rules.

### 11.4 Google Cloud

Google Cloud IAM uses basic roles such as Viewer and Editor and Owner plus many predefined roles granted on projects and resources.

### 11.5 Microsoft Azure

Azure RBAC assigns built in roles such as Reader and Contributor and Owner at subscription or resource group or resource scope.

### 11.6 Production architecture

A typical AI product keeps job roles as identity provider groups that appear in tokens. Each API route and agent tool declares a permission. A shared authorization module checks role and tenant and logs the decision. The retriever applies the same roles as metadata filters so the assistant can never read more than the user could.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add RBAC to a small company knowledge assistant with roles employee and hr and admin. HR documents must never reach employees through chat and only admins may re-index documents.

### 12.2 Step-by-step implementation

1. List permissions such as chat:ask and docs:read_hr and index:rebuild.
2. Define the three roles with inheritance from employee to hr to admin.
3. Tag each chunk with allowed roles when you index it.
4. Read the user from a verified JWT and filter retrieval by their roles.
5. Protect the re-index route with require("index:rebuild").
6. Write tests where an employee asks about salaries and confirm no HR chunk is retrieved.

### 12.3 Production-ready approach

In production keep roles in the identity provider and permissions in code under review. Log every decision. Run quarterly access reviews. Give the agent a service identity with the smallest permissions and always act on behalf of the user's roles rather than the agent's own.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include a new route added without any permission dependency and a role check that uses the role from a request body instead of the verified token and an inheritance loop between two roles.

### 13.2 Debugging techniques

When access is wrongly allowed or denied print the user's roles and the expanded permission set and the permission the route required. A small "explain" endpoint for admins that shows this for any user saves a lot of time.

### 13.3 Monitoring

Track 403 counts per route and per user. A sudden spike can mean a broken deploy or someone probing for access. Alert on new assignments of admin roles.

### 13.4 Logging

Log who did what and which permission allowed it and every role change with who made it. These logs feed Audit Trails later in this course.

### 13.5 Security

Protect the role assignment screen itself with the strongest checks because whoever can assign roles controls everything. Require approval from a second person for admin grants. Never let users or the model choose their own role.

### 13.6 Cost optimization

Role filters in retrieval also cut cost because fewer chunks are searched and sent to the model. Clean role design reduces support tickets about access.

---

## 14. Summary

### 14.1 Key takeaways

- RBAC maps users to roles and roles to permissions.
- Deny by default and check on the server for every request.
- In AI apps apply roles to retrieval and to tool access and not only to API routes.
- Combine RBAC with tenant and ownership checks and move complex rules to ABAC or ReBAC.

### 14.2 Important points to remember

- 401 means not authenticated and 403 means not permitted.
- Role claims in tokens can be stale so look up roles for risky actions.
- Agents act with the user's permissions and never an admin account.
- The next module covers Application Security starting with Input Validation.

### 14.3 Quick revision

RBAC gives permissions to roles and roles to users so access follows the job. Every request and tool call checks the needed permission and denies by default. AI systems must apply the same roles to retrieval and tools. This completes Module 1 and the next module Application Security starts with Input Validation.

