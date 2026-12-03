# Severity Levels

*SRE › Incident Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-severity-levels

Samar was an SRE at an edtech company in Bengaluru that ran live classes for school students. In the week before board exams, at 7:04 PM on a Monday, students started failing to join live revision classes. About 22% of join attempts failed, roughly 18,000 students. The on call engineer saw the alert, checked that the class service was up and marked it SEV3: "only some users, will look after dinner". Real work began at 9:15 PM, when a founder forwarded angry posts from parents.

The week before, the same team had declared a SEV1 at 3 AM because a CSV export in an internal finance dashboard was broken. Four people were woken up for a report nobody needed until Thursday. The company ended up giving ₹14 lakh in class credits for the Monday outage, and the review found the real problem: every engineer had a different idea of what SEV1 and SEV3 meant. Samar was asked to fix that.

![Map of this topic. A black header node reads Severity Levels and points to six parts. What severity means, impact and not panic. The SEV1 to SEV4 scale, a shared matrix. Severity drives response, paging, IC and updates. Choosing a level, three quick questions. Severity in alerts, labels and routes. And interview questions, what they really ask.](../images/sre-severity-levels/1796025529459-354424587.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Severity Level Is

> 💡 **In one line**
> 
> A severity level is a short label, such as SEV1 to SEV4, that grades how badly an incident is hurting users or the business, and that label decides how big and how fast the response must be.

Severity is about **impact**: how many users, how important the broken thing is, and whether data or security is at risk. It is not about how scary the error looks, how hard the bug is or who noticed it. A one line config typo that stops all payments is SEV1. A complex memory leak in a nightly batch job with no user impact is not.

The point of a severity scale is to make one decision automatic. Once someone says "this is SEV2", everybody knows who gets paged, whether an incident commander is needed, how often updates go out and whether a postmortem is required. Nobody has to argue about it at 2 AM.

---

## 2. The SEV1 to SEV4 Scale

Companies name levels differently. Some start at SEV0, some use P1 to P5, some have three levels and some have five. The names matter less than having one written definition that every team uses. This is the matrix Samar wrote for the live classes platform.

| Level | Meaning | Examples on a live classes app | Typical share of users |
|---|---|---|---|
| SEV1 | Critical. Core product down or data and security at risk | Nobody can join classes, student data exposed, payments taken twice | Large share, or any data or security risk |
| SEV2 | Major. A core flow broken for a noticeable group | Joins failing in one region, payments failing for one bank | A few percent and above |
| SEV3 | Minor. Degraded or a non core feature broken | Class recordings slow to load, chat emoji missing | Small share, workaround exists |
| SEV4 | Low. No real user impact yet | One replica unhealthy behind a load balancer, internal report broken | Effectively none |

> **Note**
> 
> Write examples from your own product into the matrix. "Core flow" means nothing until the team agrees that joining a class, logging in and paying are core flows and changing a profile photo is not.

---

## 3. Choosing a Level in Under a Minute

During triage nobody wants to read a policy document. Samar reduced the matrix to three questions asked in order.

![Decision flow for choosing a severity. First yellow question: is there data loss or security risk, meaning something leaked, corrupted or lost? If yes, SEV1, all hands now, in black. If no, the second yellow question: is a core flow broken, such as login, pay or join class? If yes for many users, SEV1 or SEV2 depending on the share of users hit. If no, the third yellow question: is there any real user impact, such as slowness or a minor feature? If yes, SEV3, a working hours fix. If no, SEV4, a backlog ticket, in grey.](../images/sre-severity-levels/1796025530321-499517468.png)

*Three questions, always in the same order. Data and security first, then core flows, then everything else.*

The team also turned the questions into a tiny script that on call engineers can run, or that a chat bot can call, so the first suggestion is always consistent.

```python
import argparse


def classify(users_pct, core_flow, data_risk):
    if data_risk:
        return "SEV1", "data loss or security risk"
    if core_flow and users_pct >= 20:
        return "SEV1", f"core flow broken for {users_pct:g}% of users"
    if core_flow and users_pct >= 2:
        return "SEV2", f"core flow broken for {users_pct:g}% of users"
    if users_pct >= 1:
        return "SEV3", f"degraded or minor feature for {users_pct:g}% of users"
    return "SEV4", "no real user impact yet"


def main():
    parser = argparse.ArgumentParser(description="Suggest an incident severity")
    parser.add_argument("--users-pct", type=float, required=True)
    parser.add_argument("--core-flow", action="store_true")
    parser.add_argument("--data-risk", action="store_true")
    args = parser.parse_args()
    level, reason = classify(args.users_pct, args.core_flow, args.data_risk)
    print(f"suggested severity: {level} ({reason})")


if __name__ == "__main__":
    main()
```

*sev.py. The thresholds 20% and 2% are Samar's team's choices; pick your own and write them down.*

```bash
python3 sev.py --users-pct 22 --core-flow
python3 sev.py --users-pct 6 --core-flow
python3 sev.py --users-pct 3
```

*The Monday outage, a later payments issue and a slow recordings page.*

```plaintext
suggested severity: SEV1 (core flow broken for 22% of users)
suggested severity: SEV2 (core flow broken for 6% of users)
suggested severity: SEV3 (degraded or minor feature for 3% of users)
```

*Real output of the script.*

By this rule, the Monday class join failure was clearly SEV1, not SEV3. The script only suggests. The incident commander can always raise the level with a reason.

---

## 4. Severity Decides the Response

A level is useless unless it changes behaviour. Each level comes with a fixed response, so declaring the level is also declaring the plan.

|  | SEV1 | SEV2 | SEV3 | SEV4 |
|---|---|---|---|---|
| Page on call | Yes, any hour | Yes, any hour | No, working hours | No |
| Incident commander | Required, separate from ops lead | Required | Optional | No |
| Internal updates | Every 15 to 30 minutes | Every 30 to 60 minutes | At start and end | In the ticket |
| Status page | Yes | If customers notice | Usually no | No |
| Leadership told | Immediately | Within the hour | Weekly summary | No |
| Postmortem | Required | Required | If the team learns something | No |

This table is why the finance dashboard SEV1 hurt so much. Calling it SEV1 meant paging four people at 3 AM for something that deserved a SEV4 ticket. Over months, false SEV1s teach people that SEV1 does not really mean urgent, which is exactly how the real SEV1 on Monday got treated like a SEV3.

> 💡 **Severity is a promise**
> 
> Each level is a promise about how the team will behave. Inflate levels and people stop trusting them. Deflate them and users wait. The matrix keeps the promise the same no matter who is on call.

---

## 5. Putting Severity Into Alerts

Alerts cannot fully judge business impact, but they can carry a starting severity so the right route kicks in. Samar's team used SLO burn rate alerts with severity labels. The SLO for class joins is 99.5%, so the error budget is 0.5%.

```yaml
groups:
  - name: live-class-join-slo
    rules:
      - alert: ClassJoinFastBurn
        expr: |
          job:class_join_errors:ratio_rate1h > (14.4 * 0.005)
          and
          job:class_join_errors:ratio_rate5m > (14.4 * 0.005)
        for: 2m
        labels:
          severity: sev2
        annotations:
          summary: "Class joins failing fast, 2% of monthly budget per hour"
      - alert: ClassJoinSlowBurn
        expr: |
          job:class_join_errors:ratio_rate3d > (1 * 0.005)
          and
          job:class_join_errors:ratio_rate6h > (1 * 0.005)
        labels:
          severity: sev3
        annotations:
          summary: "Class join errors slowly eating the error budget"
```

*Prometheus alerting rules. The job:class_join_errors:ratio_rate* series come from recording rules that compute the error ratio over each window.*

- **Fast burn:** a high error ratio over both 1 hour and 5 minutes. Users are hurting now, so it starts as sev2 and pages.
- **Slow burn:** a small but steady leak over days. It is real, but it can wait for working hours, so it starts as sev3.
- **Why not sev1 in the alert:** SEV1 usually needs human judgement about scope, data and security. Triage raises the level when the facts support it.

```yaml
route:
  receiver: sev4-backlog
  group_by: ["alertname", "service"]
  routes:
    - matchers:
        - severity=~"sev1|sev2"
      receiver: oncall-pager
    - matchers:
        - severity="sev3"
      receiver: team-slack
receivers:
  - name: oncall-pager
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/pd-live-classes
  - name: team-slack
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-webhook
        channel: "#live-classes-alerts"
  - name: sev4-backlog
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-webhook
        channel: "#live-classes-backlog"
```

*Alertmanager routes by the severity label. The =~ matcher takes a regular expression, so one route covers both sev1 and sev2.*

![Two rows showing how severity flows into response. Top row from left to right: an alert fires with the label sev2. Alertmanager routes it by label. The on call engineer is paged and the phone rings, highlighted in yellow. An arrow drops to the second row: triage, where a human confirms the level, in yellow. Then the playbook, incident commander and updates. Then a black node, a postmortem for SEV1 and SEV2.](../images/sre-severity-levels/1796025531050-55467983.png)

*The alert proposes a level. A human confirms it at triage, and the level then drives everything that follows.*

---

## 6. Changing the Level, and Severity vs Priority

Severity is not fixed for the life of an incident. It should follow the facts.

- **Upgrade:** when impact spreads, for example joins failing in one region turn into failures everywhere, or you discover data was exposed.
- **Downgrade:** when mitigation reduces impact, for example a rollback brings failures from 22% to 0.3% while the fix is still pending.
- **When unsure, go higher:** downgrading a SEV1 to SEV2 costs a few minutes of extra attention. Underrating a real SEV1 costs users and money.

Every change of level is announced in the incident channel with a reason, so the timeline shows why the response grew or shrank.

**Severity** and **priority** are different. Severity measures impact on users right now. Priority measures the order in which work gets done. A spelling mistake on a launch banner has low severity but might be high priority before a marketing push. A slow memory leak can be SEV4 today and still deserve high priority because it will become a SEV1 in three weeks.

---

## 7. Samar's Next Incident

Three weeks after the matrix went live, payment failures appeared at 8:12 PM on a Saturday.

1. **8:14 PM:** the fast burn alert for payments fired with `severity: sev2` and paged the on call engineer.
2. **8:16 PM:** triage showed failures only for one bank's cards, about 6% of payments. `sev.py` suggested SEV2 and the engineer declared INC-412 as SEV2.
3. **8:17 PM:** the SEV2 playbook kicked in: an incident commander was named and support got the first update with a 30 minute cadence.
4. **8:31 PM:** the payment gateway's status page confirmed a problem with that bank. The team showed an in app banner suggesting UPI as a workaround.
5. **9:05 PM:** the bank recovered, failures dropped to normal and the IC downgraded to SEV3, then closed it after an hour of clean data.
6. **Monday:** a short postmortem, required for SEV2, added an automatic banner for bank specific failures.

Nobody argued about the level, nobody was woken up for nothing in the weeks before, and the response matched the impact. The finance team's broken export, meanwhile, became a SEV4 ticket fixed on a Tuesday afternoon.

---

## 8. Common Myths

**✅ Pros**

- Reality: severity measures user and business impact, not how bad the error looks.
- Reality: inflating every incident to SEV1 makes people ignore the real ones.
- Reality: the level should change as impact grows or shrinks.
- Reality: severity and priority answer different questions and can differ.

**❌ Cons**

- Myth: a scary stack trace or a crashed server is automatically SEV1.
- Myth: marking more incidents as SEV1 makes the team safer.
- Myth: once declared, the severity must never change.
- Myth: severity and priority are the same thing with two names.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No written definitions | Every engineer grades incidents differently | Publish a matrix with examples from your product |
| Grading by how scary it looks | Hard bugs with no impact get SEV1, quiet outages get SEV3 | Grade by users affected, core flow and data risk |
| Treating "service is up" as low impact | Partial failures for thousands of users are ignored | Check the share of failed user actions, not just uptime |
| Never downgrading | People stay on a call long after users are fine | Downgrade with a reason once impact drops |
| Levels with no fixed response | Declaring SEV2 changes nothing in practice | Attach paging, IC, update cadence and postmortem rules to each level |

---

## 10. Interview Questions on This Topic

Interviewers use severity questions to check whether you think about users and business impact rather than just technology.

| Question | What a strong answer includes |
|---|---|
| How do you decide the severity of an incident? | Data or security risk, core flow affected, share of users, written matrix |
| What is the difference between severity and priority? | Severity is current impact; priority is the order of work |
| Can severity change during an incident? | Yes, upgrade as impact spreads, downgrade after mitigation, with reasons |
| What happens if everything is SEV1? | Alert fatigue, real SEV1s ignored, burnout |
| How do alerts relate to severity? | Alerts carry a starting label for routing; humans confirm at triage |

#### A weak answer and a strong one

> SEV1 is when the server is down, SEV2 is when it is slow, and the rest are smaller bugs.

> We grade by impact using three questions: is there data or security risk, is a core flow like login or payment broken and for what share of users, and is there any real user impact at all. Each level has a fixed response, for example SEV1 and SEV2 page at any hour and need an IC and a postmortem. Alerts carry a starting level from burn rate, and triage confirms it. After we wrote the matrix, a 22% class join failure could never again be filed as SEV3.

The weak answer ties severity to servers. The strong one ties it to users, shows how the level drives action and includes a real result.

---

## 11. Try This Today

Build a severity matrix for a product you know, in about 30 minutes, with nothing but a text editor.

- **Pick a product:** your company's app, a college project or a public app you use every day, such as a food delivery app.
- **List core flows:** write the three to five actions that make the product useful, like login, search, order and pay.
- **Fill the matrix:** write SEV1 to SEV4 with two real examples each and the response rules from the table above.
- **Test it:** copy `sev.py`, change the thresholds to yours and run it on five made up incidents. Check whether you agree with each answer, and adjust.

---

## 12. Key Takeaways

- Severity grades impact on users and the business, not how scary the error looks.
- A written SEV1 to SEV4 matrix with product examples stops every engineer grading differently.
- Ask three questions in order: data or security risk, core flow broken for how many users, any real impact.
- Each level must come with a fixed response: paging, incident commander, update cadence and postmortem rules.
- Alerts can carry a starting severity; triage confirms it, and the level moves up or down as facts change.
- Next up is **On-Call**, which covers how to build a rotation and escalation policy that gets the right person to these incidents without burning the team out.
