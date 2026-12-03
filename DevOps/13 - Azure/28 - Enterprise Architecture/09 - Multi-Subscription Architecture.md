# Multi-Subscription Architecture

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-multi-subscription-architecture

Aarav ran the cloud platform at an edtech company in Gurugram. Nine product teams shared two Azure subscriptions, one called Prod and one called Dev, with about 1,100 resources between them. It had worked when the company had three teams. Now the monthly Azure bill was ₹38 lakh, and finance kept asking which team spent what. Tags were missing on 40% of resources, so nobody could answer.

Then came board exam results day. The exams team had autoscaling ready for 2 lakh students checking scores at 10 AM. At 9:52, the data team started a load test in the same Prod subscription and used up most of the subscription's vCPU quota in Central India. When traffic arrived, the exam VMs could not scale. For 22 minutes students saw errors, and the exams team spent the morning on social media apologising. The two teams had never spoken to each other, yet one subscription tied their fates together.

![Map of this topic. A black header node reads Multi-Subscription Architecture and points to six parts. Subscriptions as boundaries for billing, access and quota. Management groups, the tree above them. How to split, by workload and environment. Subscription vending, new subscriptions as code. Guardrails at the top: policy, RBAC and budgets. Interview questions, what they really ask.](../images/azure-multi-subscription-architecture/1796033776244-874236455.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-Subscription Architecture Means

> 💡 **In one line**
> 
> Multi-subscription architecture is the practice of splitting an Azure estate into many subscriptions, usually one per workload and environment, organised under management groups so that billing, access, quotas and policies are separated by design instead of by tags and hope.

A beginner sees a subscription as a payment method. In real platforms it is much more: a container with its own bill, its own access list, its own quotas and its own policy assignments. Two workloads in the same subscription share all of these, whether they want to or not.

The Azure landing zone guidance treats the subscription as the main unit of scale and isolation. Large companies often run hundreds of subscriptions. That sounds like a lot to manage, and it would be, without management groups and automation.

> Put two teams in one subscription and they share a bill, a quota and a blast radius.

---

## 2. What a Subscription Is Really a Boundary For

| Boundary | What it means in practice | What went wrong at Aarav's company |
|---|---|---|
| Billing | Cost Management shows spend per subscription with no tags needed | ₹38 lakh with no clear owner |
| Access | Role assignments at subscription scope cover everything inside | Data team engineers were Contributors on exam resources |
| Quotas and limits | vCPU quotas per region, 980 resource groups, 4,000 role assignments | A load test ate the exams team's vCPU headroom |
| Policy | Policies assigned to a subscription apply to all its resources | Dev rules and prod rules could not differ |
| Blast radius | A mistake or breach is contained to one subscription | One bad script could touch every team |

Resource groups help with organisation, but they do not have their own quotas or invoice lines. When teams need real isolation, the subscription is the tool.

---

## 3. Management Groups: The Tree Above Subscriptions

Once you have many subscriptions, you need a way to manage them together. **Management groups** form a tree above subscriptions. Policies and role assignments set on a group flow down to every subscription under it.

![Management group hierarchy from top to bottom. The Tenant Root Group, created by Azure, is shown in black at the top. Below it is mg-learnco, highlighted in yellow, which holds company wide policies. Under that are three groups: Platform for shared services; Landing zones for product apps; and Sandbox with a capped budget, shown in grey. Landing zones points to a dashed group of three subscriptions: sub-learn-prod for video courses, sub-exams-prod for online exams and sub-exams-dev for exam team testing.](../images/azure-multi-subscription-architecture/1796033777885-534448919.png)

*Settings flow down the tree. Put a rule high once instead of on every subscription.*

- **Tenant Root Group:** exists in every Entra ID tenant. Avoid assigning things there directly; use your own top group instead.
- **Depth:** a tree can have up to six levels below the root, not counting subscriptions. Three or four levels are plenty for most companies.
- **One parent:** each subscription and each group has exactly one parent.

```bash
az account management-group create --name mg-learnco --display-name "LearnCo"
az account management-group create --name mg-landingzones --display-name "Landing zones" --parent mg-learnco
az account management-group create --name mg-platform --display-name "Platform" --parent mg-learnco
az account management-group create --name mg-sandbox --display-name "Sandbox" --parent mg-learnco

az account management-group subscription add --name mg-landingzones --subscription sub-exams-prod
```

*Build the tree, then move a subscription into the right group by name or ID.*

```bash
az account list --query "[].{name:name, state:state, id:id}" -o table
```

*Shows every subscription you can see. The output below is from Aarav's tenant after the split; IDs are shortened.*

```plaintext
Name              State    Id
----------------  -------  ------------------------------------
sub-connectivity  Enabled  8a1f04c2-0000-0000-0000-00000000a001
sub-management    Enabled  8a1f04c2-0000-0000-0000-00000000a002
sub-learn-prod    Enabled  8a1f04c2-0000-0000-0000-00000000b001
sub-learn-dev     Enabled  8a1f04c2-0000-0000-0000-00000000b002
sub-exams-prod    Enabled  8a1f04c2-0000-0000-0000-00000000c001
sub-exams-dev     Enabled  8a1f04c2-0000-0000-0000-00000000c002
sub-data-prod     Enabled  8a1f04c2-0000-0000-0000-00000000d001
```

---

## 4. Choosing How to Split

There is no single right split, but some splits age much better than others.

| Split by | Example | Good for | Watch out for |
|---|---|---|---|
| Workload and environment | sub-exams-prod, sub-exams-dev | Clear cost, quota and access per app | More subscriptions to create, which vending solves |
| Environment only | Prod and Dev | Very small companies | Teams share quotas and blast radius |
| Team | sub-team-data | Clear ownership | Breaks when teams reorganise |
| Business unit | sub-k12, sub-college | Chargeback to divisions | Still mixes many apps inside |

Aarav picked *workload and environment*. Teams change names every year, but the exams app will still be the exams app. A dev and a prod subscription per workload also means dev experiments can never touch prod quota.

> **Note**
> 
> Platform subscriptions are separate from workload ones. The Azure landing zone design uses an identity subscription, a management subscription for logs, and a connectivity subscription that holds the network hub. Smaller companies often combine these into one platform subscription.

---

## 5. Subscription Vending: Creating Subscriptions as Code

If creating a subscription takes a two week ticket, teams will squeeze into existing ones again. **Subscription vending** means a pipeline creates a ready to use subscription from a short request.

![Subscription vending flow in two rows. First row from left to right: a team request as a pull request with a form, then the pipeline that creates the subscription, highlighted in yellow, then the subscription placed in a management group where it inherits policy. This leads down to the second row: the network step, where a spoke VNet is connected to the hub, then access and budget, with the team group and a monthly cap, highlighted in yellow, then ready to deploy in under an hour, shown in black.](../images/azure-multi-subscription-architecture/1796033778870-277094849.png)

*A new team gets the same safe starting point every time.*

The core call creates a subscription alias against a billing scope. It needs a billing role, such as enrollment account owner on an Enterprise Agreement or the Azure subscription creator role on an invoice section in a Microsoft Customer Agreement.

```bash
az account alias create \
  --name sub-exams-prod \
  --display-name sub-exams-prod \
  --workload Production \
  --billing-scope "$BILLING_SCOPE"
```

*BILLING_SCOPE is the full ID of the enrollment account or invoice section. The command comes from the account CLI extension.*

```plaintext
{
  "id": "/providers/Microsoft.Subscription/aliases/sub-exams-prod",
  "name": "sub-exams-prod",
  "properties": {
    "provisioningState": "Succeeded",
    "subscriptionId": "8a1f04c2-0000-0000-0000-00000000c001"
  },
  "type": "Microsoft.Subscription/aliases"
}
```

Most teams wrap this in Terraform so the subscription and its place in the tree live in one file.

```hcl
resource "azurerm_subscription" "exams_prod" {
  alias             = "sub-exams-prod"
  subscription_name = "sub-exams-prod"
  billing_scope_id  = var.billing_scope_id
  workload          = "Production"
}

resource "azurerm_management_group_subscription_association" "exams_prod" {
  management_group_id = var.landing_zones_mg_id
  subscription_id     = "/subscriptions/${azurerm_subscription.exams_prod.subscription_id}"
}
```

---

## 6. Guardrails and Access at the Right Level

The power of the tree is that you set rules once. Aarav assigned the built in *Allowed locations* policy at the top group, so every current and future subscription stays in Indian regions.

```bash
POLICY_NAME=$(az policy definition list --query "[?displayName=='Allowed locations'].name" -o tsv)

az policy assignment create \
  --name allowed-locations-india \
  --policy "$POLICY_NAME" \
  --scope /providers/Microsoft.Management/managementGroups/mg-learnco \
  --params '{"listOfAllowedLocations": {"value": ["centralindia", "southindia"]}}'
```

*Looking up the built in definition by display name avoids hard coding its ID.*

Access follows the same idea. The platform team gets Reader across everything from the top group, while each product team gets Contributor only on its own subscriptions.

```bash
az role assignment create \
  --assignee-object-id "$EXAMS_TEAM_GROUP_ID" \
  --assignee-principal-type Group \
  --role Contributor \
  --scope /subscriptions/8a1f04c2-0000-0000-0000-00000000c001

az consumption budget create \
  --subscription sub-exams-dev \
  --budget-name budget-exams-dev \
  --amount 150000 \
  --category cost \
  --time-grain monthly \
  --start-date 2026-12-01 \
  --end-date 2027-11-30
```

*Contributor for the exams team on its prod subscription, and a monthly budget of 1.5 lakh in the billing currency on its dev subscription.*

| Setting | Best scope | Reason |
|---|---|---|
| Allowed regions, required tags, security baseline | Top management group | Applies to all, including new subscriptions |
| Deny public IPs, require private endpoints | Landing zones group | Product workloads only, not the platform |
| Team Contributor access | That team's subscriptions | No reach into other teams |
| Budgets and alerts | Each subscription | Cost owner is obvious |

---

## 7. Aarav's Exam Day, Replayed Properly

The split took two months. This is the order Aarav followed.

1. **Design the tree:** mg-learnco with Platform, Landing zones and Sandbox under it.
2. **Set guardrails first:** allowed locations, a required owner tag and a policy that turns on Defender for Cloud plans, all at the top group.
3. **Build vending:** a pipeline that creates a subscription, places it in the tree, peers a spoke VNet and sets access and a budget.
4. **Create the new home:** a prod and a dev subscription for each of the nine workloads.
5. **Move resources:** `az resource move` where supported and redeploys from Terraform for the rest, one workload per weekend, exams first.
6. **Request quotas per workload:** the exams prod subscription got vCPU headroom sized for results day.

On the next results day, 2.4 lakh students arrived between 10 and 10:15 AM. The data team happened to run a large job that morning too, in sub-data-prod, with its own quota. The exams VMs scaled from 12 to 64 without a single failed request. At month end, finance opened Cost Management, grouped by subscription, and had a cost line for every product without chasing a single tag.

> 💡 **What changed**
> 
> Aarav did not buy more capacity or write stricter rules for sharing. Each workload got its own boundary, and the management group tree made those boundaries cheap to govern. Isolation became the default instead of an argument.

---

## 8. Common Myths

**✅ Pros**

- Reality: subscriptions cost nothing by themselves; you pay only for the resources inside.
- Reality: with management groups and vending, 50 subscriptions need less effort than two shared ones.
- Reality: tags help, but quota, access and blast radius need a real subscription boundary.
- Reality: resources can talk across subscriptions through peering and private endpoints.

**❌ Cons**

- Myth: every extra subscription adds a monthly fee.
- Myth: more subscriptions always means more admin work.
- Myth: good tagging gives the same isolation as separate subscriptions.
- Myth: apps in different subscriptions cannot connect to each other.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assigning policy to each subscription by hand | New subscriptions start with no rules | Assign at the management group so it is inherited |
| Using the Tenant Root Group for everything | Hard to test or roll back changes | Create your own top group under the root |
| Splitting by team name | Reorganisations force moves | Split by workload and environment |
| Manual subscription requests | Teams wait weeks and reuse old ones | Automate vending with a pipeline |
| Trees eight levels deep | Nobody knows where a rule comes from | Keep three or four levels |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use multiple subscriptions? | Billing, access, quota, policy and blast radius boundaries |
| What is a management group? | A tree above subscriptions where policy and RBAC are inherited; up to six levels |
| How would you split subscriptions? | Per workload and environment, plus platform subscriptions for identity, management and connectivity |
| What is subscription vending? | Automated creation with alias API or Terraform, placed in the tree with network, access and budget |
| Where do you assign an allowed locations policy? | High in the management group tree so new subscriptions inherit it |

#### A weak answer and a strong one

> We use different subscriptions for dev and prod so the bill is separate.

> A subscription is a boundary for billing, access, quotas and policy. I split per workload and environment under management groups, with platform subscriptions for identity, logs and the network hub. Guardrails like allowed locations sit on the top group, and a vending pipeline creates new subscriptions with networking, access and a budget. That stopped one team's load test eating another team's vCPU quota at my last job.

The strong answer names every boundary, the governance tree and a concrete failure it prevented.

---

## 11. Try This Today

Management groups are free, so you can practise the governance part on any Azure account in about 30 minutes.

- **Build a small tree:** create `mg-lab` with `mg-lab-prod` and `mg-lab-dev` under it using `az account management-group create`.
- **Move your subscription:** add your free subscription to `mg-lab-dev` with `az account management-group subscription add`.
- **Inherit a rule:** assign Allowed locations with only `centralindia` at `mg-lab`, then try to create a storage account in eastus and read the error.
- **Clean up:** delete the assignment, move the subscription back to the root group and delete the lab groups.

---

## 12. Key Takeaways

- A subscription is a boundary for billing, access, quotas, policy and blast radius, not just a payment method.
- Management groups form a tree above subscriptions, and policy and RBAC flow down it.
- Split by workload and environment, and keep platform subscriptions for identity, management and connectivity.
- Subscription vending makes new subscriptions fast, consistent and safe, so teams stop sharing.
- Set guardrails high in the tree and access low, at the team's own subscriptions.
- Next up is **Hub-Spoke Architecture**, which connects all these subscriptions through one shared network hub.
