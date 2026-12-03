# Billing

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-billing

Aadhya was the cloud engineer at a payroll software company in Chennai with about 140 employees. The company had started on Azure five years earlier with one pay as you go subscription on the founder's credit card. By now there were nine subscriptions and a spend of about ₹4.8 lakh a month, still billed the same way. Nine separate invoices arrived on nine different dates, and finance spent two full days every month matching them to products.

Then two things went wrong in one quarter. The invoices carried the founder's name instead of the company's GSTIN, so the accountant could not claim about ₹86,000 a month of GST input credit. In March the founder's card expired, the payment failure emails went to a personal inbox, and the staging subscription was disabled for six hours on the morning of a client demo. The CFO asked Aadhya to fix billing properly, and that started with understanding how Azure billing actually works.

![Map of this topic. A black header node, Billing, points to six parts. What billing covers: invoices and payment. Invoices from the CLI, list and reconcile. Billing account types: MOSP, EA, MCA and MPA. Paying on time: GST, past due and limits. Hierarchy and roles, profiles and sections. And interview questions, what they really ask.](../images/azure-billing/1796034168796-670313583.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Azure Billing Covers

> 💡 **In one line**
> 
> Azure billing is the part of Cost Management + Billing that turns your usage and purchases into invoices: it holds your billing account and agreement with Microsoft, decides how invoices are grouped, who can see and pay them, which currency and tax details they carry, and how payment is made.

The previous topic was about *understanding* spend while the month runs. Billing is about the *paperwork and money* once the month closes. The two are linked: every cost record carries billing fields such as billing profile and invoice section, so the structure you choose in billing decides how easily costs can be split later.

Billing also sits outside normal Azure access. Being Owner on a subscription does not automatically let someone see or pay its invoice. Billing has its own roles, and that separation is deliberate, because the people who deploy resources and the people who pay for them are usually different.

> A subscription is where resources live. A billing account is who pays for them. Mixing up the two causes most billing confusion.

---

## 2. The Four Billing Account Types

Your billing account type depends on how your organisation bought Azure. Everything else in billing, from scopes to roles to invoice layout, follows from it.

| Account type | How you get it | Invoices | Typical customer |
|---|---|---|---|
| Microsoft Online Services Program (MOSP) | Sign up on azure.com with a card, pay as you go | One per subscription, on its own billing period | Individuals, early stage startups |
| Enterprise Agreement (EA) | Signed agreement with Microsoft, usually multi year | One per enrollment, against prepayment and overage | Large enterprises with existing EAs |
| Microsoft Customer Agreement (MCA) | Accepted directly with Microsoft, online or through sales | One per billing profile, for the calendar month | Growing companies and many enterprises |
| Microsoft Partner Agreement (MPA) | Buy through a Cloud Solution Provider partner | The partner bills you | Companies that want a local partner to manage billing |

Microsoft has been steering new direct customers towards the Microsoft Customer Agreement, so it is the model most engineers will meet in new setups. You can check which type you have in the portal under **Cost Management + Billing**, then **Properties** of the billing account.

---

## 3. The Customer Agreement Hierarchy

A Microsoft Customer Agreement has a clear tree. Once you understand it, invoices and permissions make sense.

![The Microsoft Customer Agreement billing hierarchy, top to bottom. A black node, the billing account, your agreement with Microsoft. Below it the yellow billing profile, which produces one invoice each month. The billing profile has three invoice sections: Payroll product, HR Analytics and Platform. Under Payroll sit the subscriptions payroll-prod and payroll-dev. Under HR Analytics sits analytics-prod. Under Platform, in grey, sit the hub and shared tools subscriptions.](../images/azure-billing/1796034169562-381184155.png)

*One billing profile means one invoice; invoice sections split that invoice by product or team.*

- **Billing account:** represents the agreement itself. Big decisions, like adding billing profiles, happen here.
- **Billing profile:** produces one monthly invoice. It holds the payment method, billing currency, sold to address and tax ID. Add a second profile only if you truly need a separate invoice, for example for a different legal entity.
- **Invoice section:** a group of costs on that invoice, usually one per product, team or cost centre. Subscriptions are created inside an invoice section.
- **Subscriptions:** where resources run. Moving a subscription between invoice sections changes where its cost appears, not where its resources live.

> **Note**
> 
> On an Enterprise Agreement the tree looks different: enrollment, then departments, then enrollment accounts, then subscriptions. The idea is the same, a tree that groups subscriptions for invoicing and access.

---

## 4. Billing Roles

Billing permissions are given on the billing tree, not through Azure RBAC on subscriptions. These are the roles you meet most often.

| Account type | Role | What it can do |
|---|---|---|
| MCA | Billing account owner | Manage everything on the billing account, including other billing roles |
| MCA | Billing profile owner or contributor | Manage invoices, payment methods and invoice sections on that profile |
| MCA | Invoice manager | View and pay invoices for a billing profile |
| MCA | Azure subscription creator | Create subscriptions inside one invoice section |
| EA | Enterprise administrator | Manage the enrollment, departments and accounts |
| MOSP | Account Administrator | The single billing owner of a pay as you go account |

A good default for a company: finance gets billing profile owner, the CFO gets billing account reader, platform engineers get Azure subscription creator on their invoice section, and nobody needs the founder's personal login.

---

## 5. Reading Invoices From the CLI

The portal shows invoices under **Cost Management + Billing**, then **Invoices**. For scripts, the Billing REST API works through `az rest`, which needs only a login with a billing role. First find the billing account and its agreement type.

```bash
az rest --method get \
  --url "https://management.azure.com/providers/Microsoft.Billing/billingAccounts?api-version=2024-04-01" \
  --query "value[].{Name:name, Agreement:properties.agreementType}" -o table
```

For a Customer Agreement the output looks like this. The name is a long ID made of two GUIDs and a date; yours will differ.

```plaintext
Name                                                                          Agreement
----------------------------------------------------------------------------  --------------------------
6b2f8c1e-4d7a-4e93-b0c2-9a1d5e7f3b28:c4e1a7d9-2b6f-4a83-91e5-7d3c8b2f6a14_2019-05-31  MicrosoftCustomerAgreement
```

Then list the invoices for a date range. The API needs both a start and an end date.

```bash
ACCOUNT="6b2f8c1e-4d7a-4e93-b0c2-9a1d5e7f3b28:c4e1a7d9-2b6f-4a83-91e5-7d3c8b2f6a14_2019-05-31"

az rest --method get \
  --url "https://management.azure.com/providers/Microsoft.Billing/billingAccounts/${ACCOUNT}/invoices?api-version=2024-04-01&periodStartDate=2026-08-01&periodEndDate=2026-10-31" \
  --query "value[].{Invoice:name, Date:properties.invoiceDate, Status:properties.status, Total:properties.totalAmount.value}" -o table
```

```plaintext
Invoice      Date                  Status    Total
-----------  --------------------  --------  ---------
G061482937   2026-09-06T00:00:00Z  Paid      566472.0
G064915208   2026-10-06T00:00:00Z  Paid      559184.0
G068337741   2026-11-06T00:00:00Z  Due       571238.0
```

#### Reconciling an invoice by section

For each invoice you can download a **cost details** file from the portal. On a Customer Agreement it has columns such as `invoiceSectionName` and `costInBillingCurrency`. Aadhya used this short script to total each section before finance booked the invoice.

```python
import csv
import sys
from collections import defaultdict

totals = defaultdict(float)
with open(sys.argv[1], newline="", encoding="utf-8-sig") as f:
    for row in csv.DictReader(f):
        totals[row["invoiceSectionName"]] += float(row["costInBillingCurrency"] or 0)

for section, cost in sorted(totals.items(), key=lambda x: -x[1]):
    print(f"{section:<16}{cost:>14,.2f}")
print(f"{'Total':<16}{sum(totals.values()):>14,.2f}")
```

*Run it as `python3 sections.py cost-details-oct.csv`.*

For the October invoice the output looked like this. The total is before tax, which is why it is lower than the invoice total above.

```plaintext
Payroll             262,418.55
HR Analytics        131,902.10
Platform             89,779.35
Total               484,100.00
```

₹4,84,100 plus 18% GST is ₹5,71,238, which matches the Due invoice total above exactly. That match is what reconciliation means.

---

## 6. Paying on Time and Staying Active

![The monthly billing cycle in two rows. Top row: the month closes with usage and purchases. An invoice is generated per billing profile, highlighted in yellow. Finance reconciles invoice sections against cost details. Bottom row: payment is made by card or wire transfer, leading to the black node, invoice paid and subscriptions stay active. A dotted line from payment leads to a grey node: if late, the invoice becomes past due and the subscriptions can then be disabled.](../images/azure-billing/1796034170512-554234895.png)

*Every month follows the same cycle; a missed payment is the only branch that hurts production.*

- **Payment methods:** pay as you go accounts pay by card. Customer Agreement accounts can also pay by wire transfer once Microsoft approves invoice payment.
- **Tax details:** for an Indian billing address, GST is added to the invoice. Put the company's legal name, address and GSTIN as the tax ID on the billing profile so the invoice supports input credit.
- **Past due:** if an invoice stays unpaid, Azure sends reminders and can disable the subscriptions. Resources stop, data is kept for a limited time, and paying the balance reactivates them.
- **Spending limit:** free accounts and credit based subscriptions, such as Visual Studio subscriptions, have a spending limit that disables the subscription when credit runs out. Pay as you go and Customer Agreement subscriptions do not.
- **Notifications:** billing emails go to the contacts on the account and billing profile. Use a shared finance mailbox, not a person's inbox.

---

## 7. Aadhya's Fix, Replayed Properly

1. **Set up a Customer Agreement billing account** in the company's legal name, with the Chennai office address and the company GSTIN on one billing profile.
2. **Create three invoice sections:** Payroll, HR Analytics and Platform, matching how finance already reported costs.
3. **Transfer billing ownership** of all nine subscriptions from the old account. Only the payer changes; resources do not move and nothing restarts.
4. **Assign billing roles:** finance as billing profile owner, the CFO as billing account reader, the founder's personal access removed.
5. **Switch payment** to wire transfer from the company account and route billing emails to `finance@`.
6. **Reconcile monthly** with the section script, then mark the invoice ready for payment.

> 💡 **What actually changed**
> 
> The Azure resources were exactly the same. What changed was who the agreement belonged to and how it was grouped: one company account, one invoice, three sections. Billing stopped depending on one person's card and inbox.

The next month finance received one invoice on the sixth, with the company GSTIN on it. Reconciliation took two hours instead of two days, the ₹86,000 of monthly input credit became claimable again, and no subscription has been disabled since.

---

## 8. Common Myths

**✅ Pros**

- Reality: subscription Owner and billing roles are separate; invoice access needs a billing role.
- Reality: transferring billing ownership changes only who pays; resources keep running.
- Reality: one billing profile with several invoice sections keeps one invoice and still splits costs.
- Reality: pay as you go subscriptions have no spending limit, so budgets and alerts matter.

**❌ Cons**

- Myth: if you own a subscription, you can see and pay its invoice.
- Myth: changing the billing account means migrating every resource.
- Myth: every team needs its own billing profile to see its costs.
- Myth: Azure will stop charging automatically once you hit some limit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Company Azure on a personal card | Expired card disables production | Use a company billing account and payment method |
| No tax ID on the billing profile | Invoices cannot support GST input credit | Add the legal name, address and GSTIN early |
| Billing emails to one person | Past due warnings go unread | Use a shared finance mailbox as the contact |
| A billing profile per team | Many invoices to pay and reconcile | One profile, one invoice section per team |
| Giving finance subscription Owner | Finance can delete resources but still cannot see invoices | Give billing roles, not Azure RBAC roles |

---

## 10. Interview Questions on This Topic

Billing questions come up for senior DevOps, cloud and FinOps roles, usually framed around a company that has outgrown its first setup.

| Question | What a strong answer includes |
|---|---|
| What billing account types does Azure have? | MOSP, EA, MCA and MPA, and how each one is bought |
| Billing profile versus invoice section? | Profile produces the invoice and holds payment; sections split it |
| Can a subscription Owner see invoices? | No, billing uses separate roles on the billing tree |
| What happens if an invoice is not paid? | Past due, reminders, then subscriptions can be disabled |
| How do you change who pays without downtime? | Transfer billing ownership; resources stay where they are |

#### A weak answer and a strong one

> Billing is where you see the invoice and pay with a credit card.

> Billing depends on the agreement. On a Microsoft Customer Agreement, the billing account holds billing profiles, each profile produces one invoice with its own payment method and tax ID, and invoice sections split that invoice by team. Billing roles are separate from Azure RBAC. I moved a company from nine pay as you go invoices to one profile with three sections, which cut reconciliation from two days to two hours.

The strong answer names the structure, separates billing roles from resource access and ends with a measured result from real work.

---

## 11. Try This Today

A free Azure account is enough, and nothing here costs money. Plan about 20 minutes.

- **Find your account type:** open Cost Management + Billing, choose your billing scope, and read the agreement type under Properties.
- **Check your roles:** look at Access control (IAM) on the billing scope and note who has which billing role.
- **Read an invoice:** open Invoices, download the PDF and the cost details file, and find the tax lines.
- **Run the CLI:** in Cloud Shell, run the `az rest` billing accounts command from section 5.
- **Reconcile:** run the Python script on your cost details file. On a pay as you go account the columns differ, so adjust the column names first.

---

## 12. Key Takeaways

- Billing turns usage into invoices, and its structure decides how easily costs can be split.
- There are four account types: MOSP, Enterprise Agreement, Microsoft Customer Agreement and Microsoft Partner Agreement.
- On a Customer Agreement, a billing profile produces one invoice and invoice sections split it.
- Billing roles are separate from Azure RBAC; subscription Owner alone cannot see invoices.
- Correct tax details, a company payment method and a shared mailbox keep invoices usable and subscriptions active.
- Next up is **Budgets**, which shows how to set spending lines for each scope so the next invoice holds no surprises.
