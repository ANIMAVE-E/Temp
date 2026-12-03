# Toil

*SRE › SRE Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-toil

Dhruv was one of four SREs at a grocery delivery startup in Pune. The company ran about 70 services on Kubernetes and delivered around 1.8 lakh orders a day. On paper, Dhruv's job was to build SLO dashboards and move the clusters to a new Kubernetes version. In practice, the team's days disappeared into small jobs: restarting a stuck order consumer three or four times a day, granting database read access to developers, adding nodes by hand before every weekend sale, cleaning full disks on CI build agents.

None of these jobs was hard. Each took 15 to 45 minutes. But the cluster upgrade had now slipped for two quarters, and one engineer had quietly asked to move to a product team. When the engineering manager asked why the SRE team was always busy but never finished anything, nobody had a clear answer. Dhruv suspected the answer was a single word the SRE world uses for this kind of work: toil.

So Dhruv did something simple. For one week, every engineer on the team wrote down every manual task, how long it took and what triggered it. The number at the end of that week changed how the whole team planned its work.

![Map of this topic. A black header node, Toil, points to a dashed box of six parts. What toil is, work that never ends. The six signs, and what is not toil. Why it is dangerous, it grows with traffic. Measuring toil, with a log and a script. Reducing toil, by eliminating, automating or offering self service. And interview questions, what they really ask.](../images/sre-toil/1796026576529-761098958.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Toil Actually Is

> 💡 **In one line**
> 
> Toil is the manual, repetitive, automatable work of running a production service that leaves no lasting value behind and grows in step with the size of the service.

The word comes from Google's *Site Reliability Engineering* book, where a whole chapter is given to it. The key idea is that toil is not the same as "work I do not enjoy". Toil is a specific kind of operational work. If you do it today, you will have to do it again tomorrow, and the system is no better for it.

Restarting the stuck order consumer is the classic example. Dhruv restarts it, orders flow again, and tomorrow it gets stuck again. Nothing about the system has changed. Compare that with fixing the reason it gets stuck: that work is done once, and its value lasts.

> If a human has to touch the system during normal operations, treat that as a bug to be fixed.

That is a useful way to think about it, although it is a goal more than a rule. Some human work will always remain. The aim is to keep it small and keep it shrinking.

---

## 2. The Six Signs of Toil

The SRE book lists six traits. A task does not need all six to count, but the more it has, the more clearly it is toil.

| Sign | What it means | Example from Dhruv's team |
|---|---|---|
| Manual | A human runs it by hand | Typing kubectl rollout restart for the consumer |
| Repetitive | It comes back again and again | The same restart three or four times a day |
| Automatable | A machine could do it just as well | Detecting lag and restarting needs no judgement |
| Tactical | Interrupt driven and reactive, not planned | A page at 11 PM, a Slack ping mid meeting |
| No enduring value | The system is no better afterwards | The consumer gets stuck again tomorrow |
| Scales with growth | Twice the traffic means twice the work | Twice the orders, twice the stuck consumers |

![Decision flow from top to bottom. A task lands on you through a page, a ticket or a Slack ping. First question, highlighted in yellow: is it manual and repetitive, done by hand again and again? If no, it is not toil, it is project work or overhead. If yes, the second question, also in yellow: could a machine do it, and does its value end when it is done? If no, it is needed human work such as judgement, design or review. If yes, it is toil, shown in black: log it, rank it and reduce it.](../images/sre-toil/1796026577954-820411641.png)

*Two quick questions sort most tasks into toil or not toil.*

#### What is not toil

- **Overhead:** meetings, performance reviews, training and travel claims. Not engineering work, but not toil either.
- **Project work:** building the SLO dashboard or upgrading the cluster. It is done once and leaves the system better.
- **Judgement work:** running an incident, reviewing a design, writing a postmortem. A script cannot do these well.
- **Boring but valuable work:** cleaning up 200 noisy alert rules is tedious, but done once it pays off for months.

---

## 3. Why Toil Is Dangerous

A little toil is fine. Some of it is even useful, because it teaches new engineers how the system behaves. The danger is the growth curve. Toil grows with the service, while the team does not.

| Orders per day | Consumer restarts per week | Hours spent on restarts | Share of a 4 person team |
|---|---|---|---|
| 90,000 | 12 | about 5 | 3% |
| 1,80,000 | 25 | 21.5 | 13% |
| 3,60,000 (next year's plan) | 50 | about 43 | 27% |

One task alone would eat a quarter of the team next year. Add the other tasks and there is no time left for the projects that would remove the toil in the first place. This trap is why Google's SRE book describes a goal of keeping toil below 50% of each SRE's time. Above that, the team slowly turns into an operations team with a new title.

- **Career damage:** engineers who only restart things stop growing and start leaving.
- **More mistakes:** a tired person running the same command at 2 AM eventually runs it on the wrong cluster.
- **Slower progress:** every hour of toil is an hour not spent on the work that lasts.

---

## 4. Measuring Toil

You cannot reduce what you have not measured. Dhruv's team kept a plain CSV file in a shared repository. Every manual task got one line. It took about ten seconds per entry.

```plaintext
date,engineer,task,minutes,trigger
2026-11-02,arjun,restart-order-consumer,18,page
2026-11-02,meera,grant-db-access,25,ticket
2026-11-02,dhruv,clean-build-disk,40,slack
2026-11-03,kabir,scale-for-sale,55,ticket
```

*The first lines of toil.csv. Keep task names short and consistent so they group together.*

At the end of the week, a short script adds up the minutes per task and works out what share of the team's time went to toil.

```bash
#!/usr/bin/env bash
set -euo pipefail
file="${1:-toil.csv}"
week_hours="${2:-40}"

echo "Hours  Task"
awk -F, 'NR > 1 { task[$3] += $4 } END { for (t in task) printf "%5.1f  %s\n", task[t] / 60, t }' "$file" | sort -rn

awk -F, -v week="$week_hours" 'NR > 1 { total += $4; seen[$2] = 1 }
END {
  people = length(seen)
  printf "\nTotal toil : %.1f hours across %d engineers\n", total / 60, people
  printf "Toil share : %.0f%% of a %d hour week\n", total / 60 / (people * week) * 100, week
}' "$file"
```

*Saved as toil-report.sh and run as `bash toil-report.sh toil.csv 40`. The first awk groups minutes by task; the second counts engineers and the overall share.*

This was the output for the team's first full week of logging. Your tasks and numbers will differ.

```plaintext
Hours  Task
 21.5  restart-order-consumer
 14.0  grant-db-access
 12.5  scale-for-sale
 11.0  clean-build-disk
  9.5  rerun-failed-report
  5.1  renew-tls-cert

Total toil : 73.6 hours across 4 engineers
Toil share : 46% of a 40 hour week
```

Forty six percent. Almost half of the team's paid time went into work that left nothing behind. That single number did more in the next planning meeting than a month of complaints.

> **Note**
> 
> Log toil for at least two weeks before drawing conclusions. One week can be unusual because of a sale, a holiday or a single bad incident.

---

## 5. Finding Toil You Did Not Notice

Some toil hides because it feels too small to write down. Your shell history is a good place to look. Run this on the machine you use for daily operations.

```bash
history | awk '{ $1 = ""; print }' | sort | uniq -c | sort -rn | head -5
```

*Drops the line number from each history entry, then counts how often each exact command appears.*

```plaintext
     41  kubectl -n orders rollout restart deployment/order-consumer
     33  kubectl -n orders get pods -l app=order-consumer
     19  df -h /var/lib/docker
     12  kubectl config use-context prod-ap-south-1
      9  psql -h orders-db.internal -U admin -c "\du"
```

Forty one restarts of the same deployment is a loud signal. Dhruv also checked how the stuck consumer looked from the Kafka side, using the tool that ships with Kafka.

```bash
kafka-consumer-groups.sh --bootstrap-server kafka-1.internal:9092 --describe --group order-consumer
```

*Shows each partition's committed offset, the latest offset and the lag between them.*

```plaintext
Consumer group 'order-consumer' has no active members.

GROUP           TOPIC   PARTITION  CURRENT-OFFSET  LOG-END-OFFSET  LAG    CONSUMER-ID  HOST  CLIENT-ID
order-consumer  orders  0          8812004         8843920         31916  -            -     -
order-consumer  orders  1          8809117         8841002         31885  -            -     -
order-consumer  orders  2          8815530         8846871         31341  -            -     -
```

No consumer was attached to any partition and the lag was over 31,000 messages each. The group kept rebalancing. That pattern pointed at a root cause, not at a need for a faster restart.

---

## 6. Four Ways to Reduce Toil

Automation gets most of the attention, but it is not always the best fix. Look at the options in this order.

| Approach | What you do | Best for | Dhruv's example |
|---|---|---|---|
| Eliminate | Fix the cause so the task never comes back | Recurring failures | Fix the consumer config so it stops getting stuck |
| Automate | A machine runs the task, a human only reviews | Predictable tasks with clear steps | A scheduled job cleans old images on build agents |
| Self service | Let the requester do it safely without you | Access and setup requests | Developers request read access through a reviewed pull request |
| Reduce frequency | Do it less often or in batches | Tasks that cannot go yet | Certificates from an issuer that renews automatically |

![A loop in two rows. Top row from left to right: log toil, every task every week. Rank by hours, biggest cost first, in yellow. Pick a fix, eliminate, automate or self serve, in yellow. Bottom row: ship the fix as planned project work, then measure again, shown in black, and log the next week so the loop starts over.](../images/sre-toil/1796026579041-691657618.png)

*Toil reduction is a loop, not a one time clean up.*

The consumer turned out to be the clearest case for elimination. Some order batches took longer than five minutes to process, which is the Kafka default for `max.poll.interval.ms`. When a consumer exceeds it, Kafka assumes it is dead and starts a rebalance, and with 500 records per poll by default, the next batch was slow again. The fix was two lines in the Spring Boot config.

```yaml
spring:
  kafka:
    consumer:
      group-id: order-consumer
      max-poll-records: 100
      properties:
        max.poll.interval.ms: 600000
```

*Smaller batches finish well inside the poll interval, and the interval itself is raised to ten minutes as a safety margin.*

A restart script would have saved maybe 20 minutes per incident. The config fix removed the incident altogether. Always ask "why does this task exist?" before asking "how do I automate it?".

---

## 7. Dhruv's Quarter, Done Properly

With the numbers in hand, the team agreed to spend a fixed part of every sprint on toil reduction and to treat it as real project work with tickets and owners.

1. **Measure:** two weeks of logging gave a stable baseline of 46% toil.
2. **Rank:** the top three tasks made up 65% of all toil hours.
3. **Eliminate:** the consumer config fix removed 21.5 hours a week.
4. **Self service:** database read access moved to a reviewed pull request with a 7 day expiry, saving most of 14 hours.
5. **Automate:** scheduled scaling before sales and a nightly cleanup job on build agents took care of two more tasks.
6. **Measure again:** twelve weeks later, toil was down to 14% of team time.

> 💡 **What changed**
> 
> Dhruv's team did not work harder. They stopped treating toil as "just part of the job" and started treating it like any other cost: measured, ranked and paid down on purpose. The cluster upgrade shipped the following month.

---

## 8. Common Myths

**✅ Pros**

- Reality: toil is a specific kind of work, manual, repetitive and with no lasting value.
- Reality: some toil is normal; the aim is to keep it small and falling.
- Reality: the best fix often removes the task, so nothing needs automating.
- Reality: measuring takes ten seconds a task and pays back within weeks.

**❌ Cons**

- Myth: toil means any work engineers find boring.
- Myth: a good SRE team has zero toil.
- Myth: every toil problem needs an automation script.
- Myth: tracking toil is paperwork nobody has time for.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Guessing toil instead of logging it | The loudest task gets fixed, not the costliest | Log every task with minutes for two weeks |
| Automating a broken process | You now fail faster and more often | Ask why the task exists and fix the cause first |
| Treating toil work as a side task | It never gets prioritised over features | Give it tickets, owners and sprint time |
| Calling meetings toil | The numbers become meaningless | Count overhead separately from toil |
| Measuring once and stopping | New toil creeps back as the system grows | Re-measure every quarter |

---

## 10. Interview Questions on This Topic

Toil is one of the first SRE ideas interviewers check, because it shows whether you think like an operator or an engineer.

| Question | What a strong answer includes |
|---|---|
| What is toil? | Manual, repetitive, automatable, tactical, no enduring value, scales with growth |
| Is a meeting toil? | No, it is overhead; toil is operational work on the service |
| How do you measure toil? | Log tasks with minutes and triggers, sum per task, compute share of team time |
| What is a healthy level? | Google's SRE book describes keeping it under 50%, lower is better, trend matters |
| How do you reduce it? | Eliminate the cause first, then automate, self service or reduce frequency |

#### A weak answer and a strong one

> Toil is boring manual work, and we reduce it by writing scripts.

> Toil is manual, repetitive work on a production service that a machine could do, that leaves no lasting value and grows with traffic. At my last team we logged every manual task for two weeks and found toil was 46% of our time. The biggest item was restarting a stuck Kafka consumer. We did not script the restart; we fixed the poll settings so it stopped getting stuck, and toil dropped to 14% in a quarter.

The strong answer names the traits, shows measurement with a real number and proves the candidate fixed causes rather than symptoms.

---

## 11. Try This Today

This exercise is free and takes about 30 minutes to set up, then a few seconds a day.

- **Create the log:** make a `toil.csv` with the header `date,engineer,task,minutes,trigger` in a personal Git repository.
- **Log for one week:** add a line for every manual task at work, or for repeated chores in your own lab servers.
- **Run the report:** save the script from section 4 and run `bash toil-report.sh toil.csv 40`.
- **Check your history:** run the shell history command from section 5 and see which commands you repeat most.
- **Pick one task:** for your biggest item, write down whether you would eliminate, automate, offer self service or reduce frequency, and why.

---

## 12. Key Takeaways

- Toil is manual, repetitive, automatable operational work with no lasting value that grows with the service.
- Meetings, project work and judgement work are not toil.
- Measure toil with a simple log before deciding what to fix; the share of team time is the number that matters.
- Fix the cause first; automation is only one of four ways to reduce toil.
- Keep toil well below half of the team's time and re-measure every quarter.
- Next up is **Automation**, which shows how to turn the toil you have found into safe, reliable automated work.
