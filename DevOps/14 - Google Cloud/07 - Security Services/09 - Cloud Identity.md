# Cloud Identity

*Google Cloud › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-identity

Ishaan joined a health tech startup in Hyderabad as its first platform engineer. The company had 85 engineers, 32 Google Cloud projects and patient appointment data for about 6 lakh people. On day three Ishaan opened the IAM page of the production project and found 41 principals with the Owner role. Almost all of them were personal Gmail addresses. One belonged to a developer who had left four months earlier and could still delete the production database from a phone.

The company used Microsoft 365 for email, not Google Workspace, so nobody had ever set up company accounts on Google's side. There was no organization resource, no way to apply a policy across projects, and no way to take back a personal Gmail account. An ISO 27001 audit was due in six weeks, and the auditor's first request was a list of who could access production and how that access was removed when people left. Ishaan needed company controlled identities on Google Cloud without buying Workspace licences for 85 people.

![Map of this topic. A black header node, Cloud Identity, points to six parts. What it is, users, groups and devices. Link to Google Cloud, the organization. Editions, Free, Premium and Workspace. Groups for IAM, with gcloud and Terraform. Federation with Entra ID, Okta and Active Directory. And interview questions, what they really ask.](../images/gcp-cloud-identity/1796027251149-288244869.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Identity Actually Is

> 💡 **In one line**
> 
> Cloud Identity is Google's identity as a service product that lets a company create and manage its own user accounts, groups and devices on its own domain, with single sign on and 2-step verification, without paying for Google Workspace apps like Gmail and Docs.

A personal Gmail account belongs to the person. A **managed account** such as `ishaan@healsync.in` created in Cloud Identity belongs to the company. Admins can reset its password, enforce 2-step verification, see its sign in activity and suspend it the minute someone leaves.

Cloud Identity and Google Workspace share the same Admin console at `admin.google.com` and the same directory. Workspace is essentially Cloud Identity plus the productivity apps. If your company already pays for Workspace, you already have everything in this lesson and do not need a separate Cloud Identity sign up.

---

## 2. How Cloud Identity Connects to Google Cloud

The big reason DevOps teams care is the **organization resource**. Google Cloud creates the organization, the root of the resource hierarchy, only for a company that has a Cloud Identity or Workspace account with a verified domain.

![How Cloud Identity connects to Google Cloud, top to bottom. Verify the domain with a TXT record in DNS. This creates the Cloud Identity account with users, groups and devices, highlighted in yellow. The Cloud Identity account leads to two things: the organization resource healsync.in, and groups such as gcp-developers. The organization contains folders and projects, all 32 moved under it. Both the projects and the groups meet at the black final node, IAM bindings where roles are granted to groups.](../images/gcp-cloud-identity/1796027252532-244992800.png)

*The verified domain gives you the organization. Groups from the same directory are what you grant IAM roles to.*

- **Organization:** appears automatically once the Cloud Identity account is ready and someone from the domain signs in to the Google Cloud console. Every project created by domain users lands under it.
- **Groups:** Cloud Identity groups like `gcp-developers@healsync.in` become IAM principals. You grant roles to the group, then manage people by changing membership.
- **Policies:** with an organization you can use Organization Policy Service, which you will meet in the next topic, to set rules for every project at once.

---

## 3. Cloud Identity Free, Premium and Workspace

|  | Cloud Identity Free | Cloud Identity Premium | Google Workspace |
|---|---|---|---|
| Cost | No charge | Per user per month | Per user per month, higher |
| Users | Starts capped at 50, can be raised on request | Licensed per user | Licensed per user |
| Gmail, Docs, Drive, Meet | No | No | Yes |
| Groups, 2SV, SSO, organization | Yes | Yes | Yes |
| Extra features | Basic device management | Advanced device management, Secure LDAP, more security controls | Depends on the Workspace edition |
| Typical use | Google Cloud access for a company on Microsoft 365 | Companies that need deeper device and security controls | Companies that use Google for email and documents |

Ishaan's company only needed accounts for Google Cloud, so the Free edition was enough. The team asked Google to raise the user cap above 50 for the 85 engineers, which is a routine request.

---

## 4. Setting Up the Account Safely

Setup happens in a browser, but the order of steps matters for security.

1. **Sign up** for Cloud Identity Free with the company domain, `healsync.in`. The person who signs up becomes the first super admin.
2. **Verify the domain** by adding the TXT record Google shows you at your DNS provider.
3. **Create a second super admin** so one lost phone cannot lock the company out, and protect both with hardware security keys.
4. **Stop using super admin daily.** Give the team everyday admin roles such as Groups Admin or User Management Admin instead.
5. **Enforce 2-step verification** under Security, Authentication, with a short enrolment period for new users.
6. **Create the Google Cloud admin groups** such as `gcp-organization-admins@` and `gcp-billing-admins@` and grant roles on the organization to them.

```bash
dig +short TXT healsync.in
```

*Check that the verification record is visible before clicking Verify in the Admin console.*

```plaintext
"v=spf1 include:spf.protection.outlook.com -all"
"google-site-verification=Xb7kQ2mPz9LrT4vWc1NhYs6aJd3eFg8uKo5iRt0qBlE"
```

The SPF line belongs to Microsoft 365 email and stays untouched. Adding Cloud Identity does not change where email goes, because Cloud Identity Free has no mailboxes.

> **Note**
> 
> Many employees may already have personal Google accounts that use their work address, created years ago to try a Google service. Google calls these **unmanaged** or conflicting accounts. Use the transfer tool in the Admin console to invite them into the managed account instead of creating a new user with the same email, or the person ends up with two confusing accounts.

---

## 5. Groups from the Command Line and in Terraform

Once the directory exists, groups can be managed with `gcloud` through the Cloud Identity API. The caller needs the Groups Admin role in the Admin console or an equivalent permission.

```bash
gcloud services enable cloudidentity.googleapis.com

gcloud organizations list

gcloud identity groups create gcp-developers@healsync.in \
  --organization=418274950163 \
  --display-name="GCP developers"

gcloud identity groups memberships add \
  --group-email=gcp-developers@healsync.in \
  --member-email=ishaan@healsync.in
```

*Creates a group and adds the first member.*

The organizations list shows the organization ID and the directory customer ID; your values will differ.

```plaintext
DISPLAY_NAME  ID            DIRECTORY_CUSTOMER_ID
healsync.in   418274950163  C02x7kq9b
```

Ishaan wanted every group reviewed in pull requests, so the team moved group definitions into Terraform. The parent is the directory customer ID from the output above.

```hcl
resource "google_cloud_identity_group" "developers" {
  display_name = "GCP developers"
  parent       = "customers/C02x7kq9b"

  group_key {
    id = "gcp-developers@healsync.in"
  }

  labels = {
    "cloudidentity.googleapis.com/groups.discussion_forum" = ""
  }
}

resource "google_cloud_identity_group_membership" "ishaan" {
  group = google_cloud_identity_group.developers.id

  preferred_member_key {
    id = "ishaan@healsync.in"
  }

  roles {
    name = "MEMBER"
  }
}

resource "google_organization_iam_member" "developers_browser" {
  org_id = "418274950163"
  role   = "roles/browser"
  member = "group:gcp-developers@healsync.in"
}
```

*The discussion_forum label marks it as a normal Google group. The last resource grants the group a role on the organization.*

---

## 6. Federation: Bringing Your Existing Directory

Most companies already have a directory. Ishaan's used Microsoft Entra ID (formerly Azure AD) for Microsoft 365. Nobody wanted a second password, so Cloud Identity was set up to **federate** with Entra ID: Entra stays the source of truth and Google trusts it for sign in.

![Federation with Microsoft Entra ID in two rows. Top row: Entra ID is the source of truth, then provisioning syncs users, then Cloud Identity holds the managed accounts, highlighted in yellow. This leads to the bottom row: the user signs in with a work account, gets a SAML redirect where MFA happens in Entra, highlighted in yellow, and finally gets console access decided by IAM, in black.](../images/gcp-cloud-identity/1796027253706-714437574.png)

*Provisioning keeps accounts in step. SAML single sign on means the password and MFA stay in Entra ID.*

| Your directory | How users and groups get to Cloud Identity | How people sign in |
|---|---|---|
| Microsoft Entra ID | Automatic provisioning from the Google Cloud or Workspace gallery app | SAML single sign on through Entra ID |
| On premises Active Directory | Google Cloud Directory Sync (GCDS), a one way sync tool | SAML through AD FS or Entra ID |
| Okta and similar | Provisioning from the identity provider | SAML single sign on |
| No directory | Create users in the Admin console or by CSV upload | Google password and 2SV |

> 💡 **Two ways to federate, and when to pick each**
> 
> Syncing users into Cloud Identity, as Ishaan did, gives every person a real Google identity that works across Google Cloud, Google groups and Google services. Workforce Identity Federation is the other option: users from an external identity provider reach Google Cloud without being copied into Cloud Identity at all. It suits large or regulated companies that cannot sync users, but some services and console features have limits with it, so check support for the services you need first.

---

## 7. Ishaan's Cleanup, Done Properly

With Cloud Identity in place, the six week audit deadline became a plan the whole team could follow.

- **Week 1:** signed up for Cloud Identity Free, verified the domain, created two super admins with security keys, and connected Entra ID provisioning and SAML sign in.
- **Week 2:** transferred 23 conflicting personal accounts that used work addresses, and moved all 32 projects under the new organization.
- **Week 3:** created groups for developers, SREs, data and billing, and granted roles to groups instead of people.
- **Week 4:** removed every Gmail address from IAM. Production Owner went from 41 principals to one break glass group with two members.
- **Week 5:** tested offboarding: disabling a test user in Entra ID removed Google Cloud access within the provisioning cycle.

The auditor's question now had a short answer. Access to production comes from three groups, groups come from Entra ID, and leaving the company disables the account everywhere. The audit passed, and the Workspace licences Ishaan had feared buying were never needed.

---

## 8. Common Myths

**✅ Pros**

- Reality: Cloud Identity Free gives managed accounts and an organization at no charge.
- Reality: Cloud Identity works alongside Microsoft 365; email stays where it is.
- Reality: personal Gmail accounts cannot be controlled or taken back by the company.
- Reality: with federation, passwords and MFA can stay in your existing directory.

**❌ Cons**

- Myth: you must buy Google Workspace to get a Google Cloud organization.
- Myth: setting up Cloud Identity moves the company's email to Gmail.
- Myth: personal Gmail accounts are fine for production access.
- Myth: using Google Cloud means every employee needs another password.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only one super admin | One lost phone or a resignation locks everyone out | Keep two to four super admins with security keys |
| Using super admin for daily work | A phished session controls the whole company | Use narrower admin roles day to day |
| Granting IAM roles to individuals | Offboarding misses people, IAM becomes unreadable | Grant roles to Cloud Identity groups |
| Creating users over conflicting accounts | People end up with two accounts and lost data | Use the transfer tool for unmanaged accounts |
| Leaving Gmail principals in IAM | Ex employees keep access forever | Remove them and add an allowed domains policy |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Cloud Identity? | Google's IDaaS for managed users, groups, devices, SSO and 2SV, without Workspace apps |
| How do you get an organization resource? | Cloud Identity or Workspace with a verified domain |
| Cloud Identity vs Workspace? | Same directory and Admin console; Workspace adds Gmail, Docs and other apps |
| How do you connect Entra ID or AD? | Provisioning or GCDS for users and groups, SAML for sign in |
| Why grant roles to groups? | Offboarding and audits become a membership change, not an IAM hunt |

#### A weak answer and a strong one

> Cloud Identity is the Google login that you use to sign in to Google Cloud.

> Cloud Identity is Google's identity service for company managed accounts, groups and devices on your own domain. Verifying the domain gives you the Google Cloud organization, and groups become IAM principals. At my last company we used the Free edition with Microsoft 365, provisioned users from Entra ID, used SAML so passwords and MFA stayed in Entra, and granted every role to groups, so offboarding was just disabling the Entra account.

---

## 11. Try This Today

- **If you own a domain:** sign up for Cloud Identity Free, which costs nothing, verify the domain with a TXT record, create a second super admin and turn on 2-step verification.
- **Then:** create a group `gcp-learners@yourdomain`, add a test user, and grant the group Viewer on a free tier project. Sign in as the test user and confirm what it can see.
- **If you do not own a domain:** copy the Terraform group and membership resources from section 5 into a folder and run `terraform init` and `terraform validate`, which is free and needs no credentials.
- **Clean up:** remove the test user and group, or suspend the test user, when you finish.

---

## 12. Key Takeaways

- Cloud Identity gives a company managed accounts, groups and devices on its own domain without Workspace apps.
- A verified Cloud Identity or Workspace domain is what creates the Google Cloud organization resource.
- The Free edition is enough for most teams that only need Google Cloud access.
- Federate with Entra ID, Active Directory or Okta so passwords and MFA stay in one place.
- Grant IAM roles to groups and keep two or more protected super admins.
- Next up is **Organization Policy Service**, which uses the organization you just created to set guardrails, such as allowed domains and regions, for every project at once.
