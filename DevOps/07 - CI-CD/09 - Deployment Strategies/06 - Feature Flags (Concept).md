# Feature Flags (Concept)

*CI/CD › Deployment Strategies*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-feature-flags-concept

Samar was a DevOps engineer at an edtech company in Pune with about 2 lakh paying students. The payments team spent three weeks building a new checkout with UPI Autopay for monthly plans. The work lived on a long branch, and merging it back into main took two full days of conflict fixing. It went live on a Thursday at 8 PM, the busiest hour for renewals.

Within ten minutes, iOS users on an older app version could not finish payment. The only way back was a rollback, and the pipeline had to rebuild, test and redeploy the previous version. That took 22 minutes. About 3,100 renewals failed, and the support team spent the weekend answering angry emails. In the review meeting the CTO asked a simple question: why does turning off one screen need a full deployment? Samar did not have a good answer that night.

![Map of this topic. A black header node reads Feature Flags (Concept) and points to a dashed box with six parts. The core idea, deploy is not release. OpenFeature and flagd, flags you can run. Four kinds of flags, release, ops and experiment. Flag debt, remove old flags. How evaluation works, rules, buckets and defaults. Interview questions, what they really ask.](../images/ci-cd-feature-flags-concept/1796034439545-684465904.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Feature Flags Actually Are

> 💡 **In one line**
> 
> A feature flag is a runtime switch around a piece of code, so the code can be deployed to production switched off and then turned on or off for chosen users at any time, without a new deployment.

At its simplest, a flag is an `if` statement whose condition comes from outside the code: a config file, an environment variable or, most often, a flag service the app asks at runtime. Flags are also called feature toggles or feature switches.

- **Flag key:** the name the code checks, such as `new-checkout`.
- **Variant:** a possible value, often on and off, sometimes a string or number.
- **Targeting rule:** who gets which variant, based on user id, email, country, plan or app version.
- **Default value:** what the code uses if the flag service cannot be reached.
- **Kill switch:** a flag whose job is to turn a feature off fast during an incident.

---

## 2. Deploying Is Not Releasing

Flags split two things that pipelines usually tie together. **Deploying** means the new code is running on production servers. **Releasing** means users actually get the new behaviour. With a flag, deploy happens many times a day through CI/CD, and release becomes a business decision made later.

![Deploy versus release with a flag. Merge to main, with new code behind a flag, leads to deploy to production, where the code is there but dark. The deployment connects to a yellow flag service holding rules and percentages. A grey node, product or on call, flips the flag. From the flag service an arrow labelled on goes to a black node, new checkout for staff and then 10 percent of users. An arrow labelled off goes to old checkout for everyone else.](../images/ci-cd-feature-flags-concept/1796034440255-507727997.png)

*The pipeline ships code. The flag decides who sees it.*

This is what makes trunk based development work. Developers merge small changes into main every day, even when the feature is half done, because the half done code sits behind a flag that is off in production. No long branches, no two day merges.

---

## 3. Four Kinds of Flags

Not every flag is the same. How long a flag should live depends on why it exists.

| Kind | Purpose | Typical lifetime | Example |
|---|---|---|---|
| Release flag | Hide unfinished or new work until it is ready | Days to a few weeks | new-checkout |
| Ops flag or kill switch | Turn off a costly or risky path during incidents | Long lived, reviewed often | disable-recommendations |
| Experiment flag | Show variant A or B and measure results | Length of the experiment | pricing-page-layout |
| Permission flag | Turn features on for a plan or customer | Long lived | bulk-export-for-enterprise |

Release flags are the ones teams forget. They should be deleted soon after the feature reaches 100%, or the code fills up with dead branches.

---

## 4. How a Flag Gets Evaluated

When the app asks for a flag, it sends an **evaluation context**: the user id plus attributes like email or plan. The flag engine walks through the rules and returns a variant.

![Flag evaluation flow from top to bottom. A request with context, user id, email and plan, reaches a yellow decision: is the flag found and enabled? If no, the code uses the default value, a safe fallback in code. If yes, a second yellow decision asks whether a targeting rule matches, such as a staff email. If yes, the result is the black node variant on, the new code path. If no, the user id is hashed into a bucket from 0 to 99. A bucket below 10 also goes to variant on. A bucket of 10 or more goes to variant off, the old code path.](../images/ci-cd-feature-flags-concept/1796034441035-711448859.png)

*Targeting rules first, then a stable percentage bucket, with a safe default if anything fails.*

Percentage rollouts must be **sticky**: the same user should get the same answer on every request, or they will see the new checkout, then the old one, then the new one again. Flag engines do this by hashing the flag key and user id into a bucket. Here is the idea in plain Python.

```python
import hashlib


def bucket(flag_key, user_id):
    digest = hashlib.sha256(f"{flag_key}:{user_id}".encode()).hexdigest()
    return int(digest[:8], 16) % 100


def is_enabled(flag_key, user_id, percent, allow_list=()):
    if user_id in allow_list:
        return True
    return bucket(flag_key, user_id) < percent


staff = {"staff-07"}
for uid in ["staff-07", "user-1004", "user-1005", "user-1014", "user-1020", "user-1031"]:
    print(f"{uid:<10} bucket={bucket('new-checkout', uid):>2} on={is_enabled('new-checkout', uid, 10, staff)}")
```

*bucket.py: hashes flag key plus user id into a number from 0 to 99, then compares it with the rollout percentage.*

```bash
python3 bucket.py
```

Running it with Python 3.12 prints this. The buckets are fixed for these ids, so you will see the same numbers.

```plaintext
staff-07   bucket=14 on=True
user-1004  bucket= 0 on=True
user-1005  bucket=51 on=False
user-1014  bucket= 5 on=True
user-1020  bucket=53 on=False
user-1031  bucket=35 on=False
```

Notice that `staff-07` is on even though its bucket is 14, because the allow list wins first. When the rollout goes from 10% to 25%, everyone who already had the feature keeps it, because their bucket never changes.

---

## 5. Hands On with OpenFeature and flagd

**OpenFeature** is a CNCF project that defines one vendor neutral API for flags, with SDKs for Java, Go, Python, JavaScript, .NET and more. **flagd** is its open source flag engine, which reads flag definitions from a file, a URL or a Kubernetes resource. Samar's team started with these to avoid locking into one vendor.

#### Define the flag

```json
{
  "$schema": "https://flagd.dev/schema/v0/flags.json",
  "flags": {
    "new-checkout": {
      "state": "ENABLED",
      "variants": {
        "on": true,
        "off": false
      },
      "defaultVariant": "off",
      "targeting": {
        "if": [
          { "ends_with": [{ "var": "email" }, "@staff.example.com"] },
          "on",
          { "fractional": [["on", 10], ["off", 90]] }
        ]
      }
    }
  }
}
```

*flags.json: staff emails always get the new checkout; everyone else is split 10% on and 90% off.*

#### Run flagd and ask it

```bash
docker run --rm -it --name flagd -p 8013:8013 -v "$PWD":/etc/flagd ghcr.io/open-feature/flagd:latest start --uri file:./etc/flagd/flags.json
```

*Starts flagd on port 8013 and loads the flag file from the current folder.*

```bash
curl -X POST "http://localhost:8013/flagd.evaluation.v1.Service/ResolveBoolean" \
  -H "Content-Type: application/json" \
  -d '{"flagKey":"new-checkout","context":{"targetingKey":"staff-07","email":"dev@staff.example.com"}}'
```

Because the email matches the staff rule, flagd returns the on variant with the reason `TARGETING_MATCH`.

```plaintext
{"value":true,"reason":"TARGETING_MATCH","variant":"on","metadata":{}}
```

#### Check the flag from the app

```python
from openfeature import api
from openfeature.contrib.provider.flagd import FlagdProvider
from openfeature.evaluation_context import EvaluationContext

api.set_provider(FlagdProvider(host="localhost", port=8013))
client = api.get_client()


def checkout_page(user_id, email):
    ctx = EvaluationContext(targeting_key=user_id, attributes={"email": email})
    if client.get_boolean_value("new-checkout", False, ctx):
        return "new UPI Autopay checkout"
    return "old card checkout"
```

*The app uses the OpenFeature SDK with the flagd provider. False is the default if flagd cannot be reached.*

If the team later moves to a commercial service, only the provider line changes. The `get_boolean_value` calls stay the same.

---

## 6. Choosing a Tool and Paying Off Flag Debt

| Tool | What it is | Good fit |
|---|---|---|
| flagd with OpenFeature | Open source engine and standard SDKs | Teams that want files in Git and no vendor lock in |
| Unleash | Open source flag platform, self hosted or managed | Teams that want a UI and self hosting |
| Flagsmith | Open source flags and remote config, self hosted or SaaS | Web and mobile apps |
| LaunchDarkly | Commercial SaaS flag platform | Large teams needing approvals and audit trails |
| AWS AppConfig | Feature flags and config inside AWS Systems Manager | Workloads already on AWS |
| Azure App Configuration | Feature manager inside an Azure config store | Workloads already on Azure |

Every flag is technical debt from the day it is created. Two code paths mean two paths to test, and an old flag nobody remembers can be flipped by mistake. Good habits:

- Give every release flag an owner and an expiry date when it is created.
- Add a cleanup ticket the moment a flag reaches 100%.
- Search the codebase for the flag key before deleting it in the flag service.
- Keep a limit, such as no more than 20 active release flags per service.

---

## 7. Samar's Release, Done Properly

1. **Merge small:** the payments team merges the new checkout into main daily, wrapped in `new-checkout`, default off.
2. **Deploy dark:** the normal pipeline ships it to production five times that week. No user sees any change.
3. **Staff first:** a targeting rule turns it on for staff emails. The team pays real renewals for two days.
4. **Ramp up:** 5%, then 10%, then 25%, watching payment success rate on a Grafana panel split by variant.
5. **Incident:** at 25%, users on an old Android app version start failing. Samar turns the flag off in about 10 seconds. Only 40 payments failed.
6. **Fix and finish:** a rule excludes old app versions until the fix ships, the rollout reaches 100%, and the flag is deleted two weeks later.

> 💡 **What changed**
> 
> The bug was just as real as last time. The difference was that turning the feature off was a switch, not a 22 minute rollback, and the bug only ever reached a quarter of users.

---

## 8. Common Myths

**✅ Pros**

- Reality: flags complement CI/CD; the pipeline still tests and deploys every change.
- Reality: a flag can be a simple config value; a platform helps once you have many flags.
- Reality: both code paths need tests until the old one is deleted.
- Reality: flags are for behaviour; secrets and connection strings stay in a secrets manager.

**❌ Cons**

- Myth: with feature flags you no longer need careful deployments.
- Myth: you must buy an expensive flag platform before using flags.
- Myth: code behind an off flag does not need testing.
- Myth: flags are a good place to store API keys and passwords.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never deleting release flags | Hundreds of dead branches and confusing behaviour | Set an owner and expiry, remove at 100% |
| Random percentage per request | Users flip between old and new screens | Hash a stable user id into a bucket |
| Unsafe default value | Flag service outage turns an unfinished feature on | Default to the old, safe behaviour |
| Flags for database schema changes | Turning the flag off cannot undo a migration | Use expand and contract migrations |
| Anyone can flip production flags | A wrong click affects every user | Use roles, approvals and an audit log |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a feature flag? | Runtime switch, deploy separated from release, no redeploy needed |
| How do percentage rollouts stay consistent? | Hash flag key and user id into a fixed bucket |
| What kinds of flags exist? | Release, ops or kill switch, experiment, permission, and their lifetimes |
| What are the risks? | Flag debt, untested paths, unsafe defaults, uncontrolled access |
| Flags vs canary? | Canary splits by deployed version; flags split by user inside one version |

#### A weak answer and a strong one

> Feature flags are if conditions that let us turn features on and off.

> A feature flag separates deploying code from releasing it. We merged a new checkout daily behind a flag that defaulted to off, released it to staff by email rule, then to 5, 10 and 25 percent using a stable hash of the user id. When old Android versions failed, we turned it off in seconds instead of rolling back. We used OpenFeature with flagd so the code was not tied to one vendor, and we deleted the flag two weeks after it reached 100 percent.

The second answer covers why flags exist, how rollouts stay sticky, how they help in incidents, a real tool choice and the cleanup that most candidates forget.

---

## 11. Try This Today

This takes about 20 minutes and needs only Docker and curl.

- **Create the file:** save the flags.json above in an empty folder.
- **Start flagd:** run the docker command from that folder.
- **Ask for the flag:** send the curl request with a staff email, then again with a normal email and different targetingKey values. Note which ones get true.
- **Change the rule:** edit flags.json to use 50 and 50; flagd watches the file, so request again without restarting and see more users get true.
- **Bonus:** run bucket.py and change the percentage from 10 to 25 to confirm that users who were on stay on.

---

## 12. Key Takeaways

- A feature flag lets you deploy code switched off and release it later without a new deployment.
- Release, ops, experiment and permission flags have very different lifetimes.
- Percentage rollouts hash a stable user id, so each user always gets the same answer.
- Always use a safe default, because the flag service can be unreachable.
- OpenFeature gives one API across vendors, and flagd is a free engine to start with.
- Next up is **Rollback Strategy**, which covers what to do when a release goes wrong and a flag alone cannot save you.
