# Tenant-Level Usage Quotas

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tenant-level-usage-quotas

Many agent products serve several customers from one system. Each customer is called a tenant. All tenants share the same model limits and the same servers. If one tenant sends a huge burst it can use the whole shared limit and every other tenant gets errors. This is called the noisy neighbour problem. It also matters for money. A tenant on a small plan can run up a model bill far above what they pay. **Tenant level usage quotas** meter every tenant separately. Each gets a fair share of the per minute limit and can borrow unused room from others. Each also has a monthly budget tied to the plan. Warnings go out before the budget runs out and a clear reply comes when it does.

![A request from a tenant is metered per tenant. The fair share for this minute is checked. Next comes the monthly budget. The request is served or gets an over quota reply](../images/aad-tenant-level-usage-quotas/overview.png)

*Each tenant within its own limits.*

This lesson covers the kinds of tenant quotas and how fair sharing works. It also covers how to handle a tenant who reaches a limit. A Python example then runs an hour of three hotel tenants with and without quotas.

---

## 1. Understanding Tenant Quotas

These words describe limits for each customer.

- **Tenant:** One customer organisation using a shared system.
- **Noisy neighbour:** A tenant whose heavy use hurts others.
- **Metering:** Counting each tenant's use of tokens and calls.
- **Fair share:** The part of a shared limit each tenant is promised.
- **Borrowing:** Using spare room that other tenants did not need.
- **Soft and hard limits:** A warning point and a stopping point.

> 💡 **Think of It Like This**
> 
> Think of a shared water tank for a group of homestays near Chiplun. Each homestay has a tap and a meter. During a dry week one large resort fills its pool and the tank runs dry for all the others.
> 
> The society then gives each place a daily share by its size. A place may take extra only when others are not using theirs. A meter reading near the limit gets a phone call.
> 
> **Each homestay is a tenant. The pool filling is the noisy neighbour. The daily share is the fair share quota.**

---

## 2. A Real Story: The Bulk Job

Chiplun is a town in Ratnagiri district in the Konkan region of Maharashtra. It sits on the Vashishti river and many travellers stop there on the way to Goa.

### 2.1 The Setup

A small software company in Chiplun sold a booking chat agent to hotels and homestays across the Konkan. Every tenant used one model account. Founder Amol Joshi priced plans by size but did not limit use. Developer Neha Sathe sent every tenant's requests to the model as they came.

### 2.2 What Went Wrong

One evening a large resort ran a bulk job to write offers for its entire guest list. The job used almost all of the shared tokens per minute for half an hour. Small homestays on the same system got errors and their guests got no replies to booking questions.

Two homestays cancelled their plans that week. The model bill for the resort was also far above its plan price.

![One resort ran a bulk job. It used the shared model limit. Small homestays got errors. Guests got no reply and tenants left](../images/aad-tenant-level-usage-quotas/neighbour.png)

*One tenant hurt all the others.*

### 2.3 Quotas for Each Tenant

Neha added metering and quotas.

> 💡 **Step by Step**
> 
> - Every call was metered by tenant id.
> - Each plan got a fair share of the per minute limit.
> - Tenants could borrow room that others did not use.
> - Each plan got a monthly token budget.
> - A warning went out at eighty percent of the budget.
> - At the budget limit the tenant got a clear message and a top up option.

---

## 3. Kinds of Quotas

Tenant quotas work at several levels.

![Tenant quotas include a fair share per minute and a daily or monthly token budget and calls in flight and feature limits](../images/aad-tenant-level-usage-quotas/levels.png)

*Several limits protect each tenant.*

| Quota | Protects Against |
|---|---|
| Fair share per minute | One tenant using the whole shared limit |
| Monthly token budget | Costs above the plan price |
| Calls in flight | One tenant filling all workers |
| Feature limits | Costly tools on cheap plans |
| Bulk job lane | Large jobs crowding out chat |

> **Golden Rule**
> 
> Meter every call by tenant from the very first day. Without per tenant numbers you cannot set fair quotas or price plans.

---

## 4. Fair Share With Borrowing

Strict shares waste room when some tenants are quiet. The usual fix is weighted max min fairness. Every tenant first gets its guaranteed share or its full demand if that is smaller. Whatever is left is split again among tenants that still want more. The `with_quotas` function in the example below does exactly this.

- **Guaranteed share:** Each tenant always gets its part when it needs it.
- **Spare room:** Unused shares are pooled.
- **Borrowing:** Busy tenants split the spare room.
- **Give back:** Borrowed room returns when the owner needs it.
- **Weights:** Bigger plans get bigger guaranteed shares.

In a real system the counters live in a shared store such as Redis so every server sees the same numbers. Each key holds one tenant and one minute or one month. An LLM gateway can also do this for you. The open source LiteLLM proxy for example lets you give each team or key its own tokens per minute limit and spend budget. Provider dashboards often let you set limits and budget alerts per project too. That protects your bill but it does not split a shared limit fairly between your own customers. That part stays in your code.

---

## 5. When a Tenant Hits a Limit

Reaching a quota should never feel like a crash.

- **Warn early:** Send a notice at a soft limit such as eighty percent.
- **Clear message:** Say which limit was reached and when it resets.
- **Offer a path:** Top up or upgrade or wait.
- **Protect live chat:** Bulk jobs should reach their limits before live replies are touched.
- **Show usage:** Give tenants a page with their own numbers.

---

## 6. Tenant Quotas in Python

This example runs one hour of traffic from three hotel tenants sharing a limit of 100000 tokens per minute. The large resort runs a bulk job from minute 10 to 40. With no quotas the biggest requests take what they can first. With quotas each tenant gets its fair share and spare room is split among busy tenants. The code counts tokens asked and served and minutes in which a tenant got less than ninety percent of its need. It ends with a monthly budget check on sample month to date totals for each tenant.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The tenants and numbers are made up for teaching.

```python
import random

SHARED_TPM = 100_000
TENANTS = {
    "Sea View Resort": {"plan": "large", "share": 0.5, "monthly": 3_000_000},
    "Vashishti Homestay": {"plan": "small", "share": 0.25, "monthly": 600_000},
    "Parshuram Lodge": {"plan": "small", "share": 0.25, "monthly": 600_000},
}


def demand(rng, minute):
    d = {
        "Sea View Resort": rng.randint(20_000, 30_000),
        "Vashishti Homestay": rng.randint(8_000, 14_000),
        "Parshuram Lodge": rng.randint(6_000, 12_000),
    }
    if 10 <= minute < 40:
        d["Sea View Resort"] += 150_000
    return d


def first_come(d):
    order = sorted(d, key=lambda t: -d[t])
    left = SHARED_TPM
    got = {}
    for t in order:
        got[t] = min(d[t], left)
        left -= got[t]
    return got


def with_quotas(d):
    got = {t: min(d[t], int(SHARED_TPM * TENANTS[t]["share"])) for t in d}
    spare = SHARED_TPM - sum(got.values())
    hungry = [t for t in d if d[t] > got[t]]
    while spare > 0 and hungry:
        each = spare // len(hungry)
        if each == 0:
            break
        for t in hungry:
            extra = min(each, d[t] - got[t])
            got[t] += extra
            spare -= extra
        hungry = [t for t in hungry if d[t] > got[t]]
    return got


def run(policy):
    rng = random.Random(1)
    asked = {t: 0 for t in TENANTS}
    served = {t: 0 for t in TENANTS}
    bad_minutes = {t: 0 for t in TENANTS}
    for m in range(60):
        d = demand(rng, m)
        got = policy(d)
        for t in TENANTS:
            asked[t] += d[t]
            served[t] += got[t]
            if got[t] < d[t] * 0.9:
                bad_minutes[t] += 1
    return asked, served, bad_minutes


def main():
    print(f"Shared model limit {SHARED_TPM:,} tokens per minute  one hour with a bulk job from Sea View at minutes 10 to 40")
    for name, policy in (("No quotas", first_come), ("Quotas with fair share", with_quotas)):
        asked, served, bad = run(policy)
        print()
        print(name)
        print("  tenant                   asked      served  share served  minutes short")
        for t in TENANTS:
            print(f"  {t:<19} {asked[t]:>10,}  {served[t]:>10,}  {served[t] / asked[t]:>12.0%}  {bad[t]:>13}")
    print()
    print("Monthly budget check")
    used = {"Sea View Resort": 2_520_000, "Vashishti Homestay": 610_000, "Parshuram Lodge": 210_000}
    for t, u in used.items():
        limit = TENANTS[t]["monthly"]
        share = u / limit
        status = "blocked until renewal or top up" if share >= 1 else "warning sent" if share >= 0.8 else "ok"
        print(f"  {t:<19} {share:>5.0%} of {limit:>9,}  {status}")


main()
```

### 6.2 What You Will See

Save the file as tenant_quotas.py and run `python tenant_quotas.py`.

```text
Shared model limit 100,000 tokens per minute  one hour with a bulk job from Sea View at minutes 10 to 40

No quotas
  tenant                   asked      served  share served  minutes short
  Sea View Resort      6,012,351   3,745,129           62%             30
  Vashishti Homestay     657,851     322,622           49%             30
  Parshuram Lodge        553,170     276,540           50%             30

Quotas with fair share
  tenant                   asked      served  share served  minutes short
  Sea View Resort      6,012,351   3,133,270           52%             30
  Vashishti Homestay     657,851     657,851          100%              0
  Parshuram Lodge        553,170     553,170          100%              0

Monthly budget check
  Sea View Resort       84% of 3,000,000  warning sent
  Vashishti Homestay   102% of   600,000  blocked until renewal or top up
  Parshuram Lodge       35% of   600,000  ok
```

### 6.3 How the Code Works

1. **TENANTS.** Each tenant has a plan and a share and a monthly budget.
2. **demand.** Tokens each tenant wants in a minute with the bulk job added.
3. **first_come.** Serves the biggest demand first until the limit runs out.
4. **with_quotas.** Gives each tenant its share and then splits spare room.
5. **main.** Prints served share and short minutes and the budget check.

Look at the two tables. With no quotas the small homestays got only about half of what they asked for and were short for thirty minutes. With quotas they got everything they asked for and were never short. The resort was slowed only during its bulk job. The budget check warned the resort at 84 percent and blocked one homestay that had passed its monthly budget.

### 6.4 Try These Changes Yourself

1. Give the resort a share of 0.7 and see how the homestays fare.
2. Turn off borrowing and see the resort's served share.
3. Add a fourth tenant and change the shares.

---

## 7. Common Mistakes

These mistakes let one tenant harm others or the business.

### 7.1 Mistakes Teams Make

- One shared limit with no per tenant control.
- No metering by tenant.
- Plans with no usage budgets.
- Hard stops with no warning.
- Bulk jobs in the same lane as live chat.
- Strict shares that waste unused room.

> **Golden Rule**
> 
> Warn tenants before they reach a hard limit. A surprise block feels like an outage even when it follows the rules.

---

## 8. Interview Questions

These questions check whether you understand tenant quotas.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a noisy neighbour? | A tenant whose heavy use hurts others. |
| What is metering? | Counting use per tenant. |
| What does a fair share promise? | A part of the shared limit when needed. |
| Why allow borrowing? | So spare room is not wasted. |
| What should happen at eighty percent of budget? | Send a warning. |
| How do you protect live chat? | Put bulk jobs in a separate lane with their own limits. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Meter every call by tenant.
- Give each tenant a fair share.
- Let tenants borrow spare room.
- Set budgets per plan with early warnings.
- Keep bulk jobs away from live work.

### 9.2 What Comes Next

Cost per call does not show the full picture. The next lesson **Cost per Successful Task** covers measuring what each finished job really costs.

