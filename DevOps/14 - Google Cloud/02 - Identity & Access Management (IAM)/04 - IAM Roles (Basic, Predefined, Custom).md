# IAM Roles (Basic, Predefined, Custom)

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-iam-roles-basic-predefined-custom

Imagine granting a new intern the Owner role on a production project just to let them view logs for a week. That single click hands them the power to delete the entire project change billing and remove every other person with access all because nobody paused to ask what role truly fit the task.

A role is simply a named bundle of permissions. Google Cloud gives you three kinds namely basic roles that are broad and old predefined roles scoped to one service and custom roles you build yourself for an exact need.

This topic introduces all three role types and when each one earns its place setting up the deeper predefined versus custom comparison covered later in this module.

| Role Type | Scope |
|---|---|
| Basic Roles | Broad whole project |
| Predefined Roles | Scoped to one service |
| Custom Roles | Exact fit permissions |

---

## 1. Core Concepts

A role is a container. Understanding what it contains explains the whole system.

### 1.1 A role is a bundle of permissions

IAM never grants a raw permission directly to a member. Every grant happens through a role and a role is just a named list of permissions like storage objects get or compute instances create.

### 1.2 Basic roles

Basic roles are Owner Editor and Viewer the oldest roles in Google Cloud predating the fine grained system. They apply broadly across an entire project which makes them convenient but risky.

### 1.2a The difference between the three basic roles

Viewer allows read only access across the project. Editor adds the ability to create and modify most resources. Owner adds full control including billing and removing other members entirely.

### 1.3 Predefined roles

Predefined roles are built and maintained by Google scoped to one specific service such as roles for Compute Engine Viewer or BigQuery Data Editor giving real precision without requiring you to build anything yourself.

### 1.3a Hundreds of predefined roles exist

Google publishes hundreds of predefined roles covering nearly every service which is exactly why checking the existing list first almost always beats jumping straight to building a custom role.

### 1.4 Custom roles

Custom roles let you hand pick the exact permissions a role contains when no predefined role fits perfectly trading Google's maintenance for total control over the permission list.

### 1.4a Marking a custom role's own launch stage

A custom role can itself be marked alpha beta or general availability letting a team signal how stable and trusted that role definition currently is to anyone else considering using it.

### 1.5 How scope narrows across the three types

Basic roles cover an entire project broadly. Predefined roles narrow to one service. Custom roles narrow further to the exact permission list you define nothing more and nothing less.

### 1.6 Why basic roles are also called primitive roles

Basic roles predate the fine grained IAM system entirely and an older term primitive roles still shows up in some documentation referring to this exact same Owner Editor Viewer trio.

### 1.7 How role identifiers are formatted

A predefined role identifier looks like roles/bigquery.dataViewer while a custom role identifier looks like projects/my-project/roles/myCustomRole since the prefix alone tells you which type of role you are looking at.

| Role Type | Maintained By | Typical Scope |
|---|---|---|
| Basic | Google fixed for decades | Whole project |
| Predefined | Google updated over time | One service |
| Custom | You | Exactly what you define |

---

## 2. How It Works

Picking a role type for a new grant follows a short repeatable check.

> 💡 **Choosing the right role type**
> 
> Check whether a predefined role already covers exactly what is needed.If yes use that predefined role since Google maintains it as services evolve.If no predefined role fits closely enough consider a custom role instead.Avoid basic roles for anything beyond a truly small personal project.Document why a custom role was needed for whoever reviews access later.

### 2.1 Why predefined roles should be the default choice

Google actively updates predefined roles as new permissions and services appear while a custom role instead requires your own team to notice and update it manually over time.

### 2.2 Checking a predefined role's launch stage

Some predefined roles are still marked beta rather than generally available which is worth checking before relying on one for a critical production grant.

---

## 3. Architecture

A well designed access setup usually blends predefined roles for common needs with a small number of custom roles for the truly unique cases.

![One engineer holding both a predefined role and a purpose built custom role for a specific pipeline need](../images/gcp-iam-roles-basic-predefined-custom/1786790011402-401291637.png)

*One engineer holding both a predefined role and a purpose built custom role for a specific pipeline need*

### 3.1 Mixing role types on the same member is normal

There is nothing wrong with one person or service account holding a predefined role for common access and a custom role for one specific narrow need at the same time.

### 3.1a Multiple roles stack together

When a member holds more than one role the effective access is the union of every permission across all of them which means understanding total access requires looking at every role a member holds not just the newest grant.

### 3.2 Watching for basic roles creeping back in

A team that starts with careful predefined and custom roles can slowly drift back toward basic roles during a rushed incident which is worth catching during any later access review.

### 3.2a Placing this back in the earlier diagram

Both the predefined storage viewer role and the custom deploy role in the diagram above sit on the exact same engineer at once which is a normal everyday pattern rather than an edge case.

### 3.3 Roles inherit down the resource hierarchy too

A role granted at the organization or folder level applies down through every project underneath it just like the member level inheritance covered in the earlier members topic which is worth remembering when a role grant feels broader than expected.

---

## 4. Key Features

- Predefined roles update automatically as Google adds new permissions to a service
- Custom roles give exact control when no predefined role fits closely enough
- Basic roles remain available mainly for backward compatibility and small projects
- Every role type grants through the exact same IAM binding mechanism underneath

### 4.1 Policy Simulator works identically for every role type

Policy Simulator lets you test what a basic predefined or custom role would really allow before granting it for real which removes the guesswork from picking the right role.

### 4.2 Role Recommender suggests a narrower fit

Role Recommender analyzes actual usage and can suggest swapping an overly broad role for a narrower predefined role that still covers everything the member has really used.

---

## 5. Hands-on / CLI

Working with each role type from the CLI follows a consistent pattern once you know the role naming convention.

### 5.1 Granting a basic role

```bash
# Grants the broad Viewer basic role across the whole project
gcloud projects add-iam-policy-binding my-project-id \
  --member="user:intern@example.com" \
  --role="roles/viewer"
```

### 5.2 Granting a predefined role

```bash
# Grants a predefined role scoped only to BigQuery data
gcloud projects add-iam-policy-binding my-project-id \
  --member="user:analyst@example.com" \
  --role="roles/bigquery.dataViewer"
```

### 5.3 Creating a custom role

```bash
# Creates a custom role with an exact hand picked permission list
gcloud iam roles create deployOnlyRole \
  --project=my-project-id \
  --title="Deploy Only" \
  --permissions=run.services.update,run.revisions.get
```

### 5.4 Checking exactly what a role includes

```bash
# Lists every permission bundled inside a specific role
gcloud iam roles describe roles/bigquery.dataViewer
```

### 5.5 Testing a role with Policy Simulator

```bash
# Simulates the effect of a role change before applying it for real
gcloud policy-intelligence simulate-orgpolicy-update \
  --organization=ORG_ID \
  --policy-file=proposed-policy.yaml
```

---

## 6. IAM & Security

Role choice is one of the single biggest levers on real security posture across an entire organization.

### 6.1 Treating basic roles as an audit red flag

Any Owner or Editor grant found during a security review deserves a direct question about whether that broad access is truly required or a predefined role would work instead.

### 6.1a Blocking basic roles with an organization policy

An organization policy constraint can restrict which basic roles are allowed to be granted at all giving a company wide guardrail rather than relying purely on manual review to catch every case.

### 6.1b Handling a real exception request

The rare truly justified need for a basic role should go through a documented exception process rather than a quiet one off grant nobody else on the team knows happened.

### 6.2 Reviewing the permission list inside a custom role

A custom role deserves a periodic review of its exact permission list since it is easy for a role to accumulate extra permissions added during a rushed fix and never removed afterward.

### 6.2a Least privilege connects directly to role choice

The least privilege principle covered elsewhere in this course is really just role selection applied consistently by picking the narrowest role that still lets someone do their job.

- Review every basic role grant on a fixed recurring schedule
- Document the reasoning behind every custom role for future reviewers

---

## 7. Networking

Role type choice affects networking access the same way it affects any other resource category.

### 7.1 Predefined networking roles exist for exactly this

Roles like Compute Network Admin scope access to networking resources specifically letting a network team hold real control without touching compute or storage permissions at all.

### 7.2 A custom role for a narrow networking need

A team needing only to view firewall rules without any broader networking access could build a custom role bundling just that one read permission rather than granting the full predefined network viewer role.

---

## 8. Scaling & Availability

Role choice becomes more important rather than less as an organization scales past a handful of engineers.

### 8.1 Standardizing role choices across teams

A larger organization benefits from a shared list of approved predefined and custom roles rather than each team inventing its own pattern independently which keeps access consistent and reviewable.

### 8.2 Custom roles need real ongoing ownership at scale

A custom role created once and never revisited can quietly fall out of date as services evolve so someone on the team needs to own keeping it current.

### 8.3 Organization level custom roles reduce duplication

Defining a custom role once at the organization level rather than separately inside every project avoids dozens of near identical custom roles drifting slightly apart from each other over time.

### 8.3a Building a shared role catalog

A documented catalog of approved organization level custom roles gives every team a starting point to check before reaching for a basic role or building yet another near duplicate custom role.

---

## 9. Pricing & Cost Optimization

Roles themselves carry no direct cost since the real cost consideration is what an overly broad role could allow someone to spend.

### 9.1 A basic role widens the cost blast radius too

An Editor role lets someone create and resize almost any billed resource in the project while a narrower predefined or custom role limits how much unplanned spend a mistake or compromise could trigger.

---

## 10. Monitoring & Troubleshooting

Diagnosing an access problem usually starts with checking exactly which permissions a granted role really includes.

### 10.1 Debugging a permission denied error

Describing the exact role a member holds and comparing it against the permission the failing API call requires is the fastest way to confirm whether the role truly covers that action.

### 10.1a Checking effective permissions across every held role

Policy Analyzer can show the full effective set of permissions a member holds across every role combined which is far faster than manually cross referencing several role descriptions by hand.

- Keep a running list of custom roles and what each one is meant to cover
- Alert whenever a basic role gets granted on a production project

> **Common beginner mistake**
> 
> Granting the Editor basic role as a quick fix for a permission denied error instead of finding the correct narrow predefined role is a very common early mistake.

### 10.2 Tracking changes to a custom role over time

Keeping a custom role definition in version control alongside infrastructure code gives a clear history of exactly when and why its permission list changed rather than relying on memory or scattered notes.

---

## 11. Real-World Use Cases

Large enterprises typically maintain a curated internal catalog of approved predefined and custom roles that every team is expected to choose from rather than inventing new grants ad hoc.

Startups often start with basic roles during their earliest days then migrate to predefined and custom roles once the team and the real access risk both grow large enough to justify the extra care.

Platform teams building internal deployment tooling commonly create a small set of custom roles matching exactly what their CI pipeline needs and nothing more.

Financial companies running strict compliance programs often forbid basic roles entirely on production projects requiring every grant to come from an approved predefined or custom role list.

Consulting firms helping clients migrate to Google Cloud frequently start an engagement by auditing existing basic role grants as one of the first concrete security improvements they deliver.

---

## 12. Common Mistakes

A few mistakes repeat often around role selection.

- Reaching for a basic role as a quick fix instead of finding the right predefined role
- Creating a custom role when a predefined role already covered the exact need
- Never revisiting an old custom role as the services it touches evolve
- Granting Owner for convenience rather than the specific access truly required

Understanding what each role type really contains turns role selection from a guess into a deliberate precise decision.

> **Common beginner mistake**
> 
> Assuming a predefined role name describes exactly what it grants without ever checking its real permission list has led more than one team to grant broader access than they intended.
