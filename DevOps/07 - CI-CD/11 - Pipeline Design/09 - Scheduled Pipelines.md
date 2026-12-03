# Scheduled Pipelines

*CI/CD › Pipeline Design*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-scheduled-pipelines

A scheduled pipeline runs automatically at defined times based on a cron expression without any human or code change actually triggering it.

This closing topic of the module covers one specific common trigger type in dedicated depth building directly on the previous topic.

It enables genuinely time based automation like a nightly build or a periodic dependency scan that no other trigger type naturally supports.

This wraps up the pipeline design module before the next module moves into a specific platform GitHub Actions in dedicated depth.

---

## 1. What is It?

A scheduled pipeline runs automatically at times defined by a cron expression independent of any push pull request or manual action.

- Runs on a defined time based schedule not in response to any code or repository event
- Uses a cron expression to define exactly when it should actually run

![A cron expression defines exactly when a scheduled pipeline actually runs](../images/ci-cd-scheduled-pipelines/1785625614106-219170123.png)

*The mechanism controlling this kind of trigger*

---

## 2. Why Do We Need It?

Some genuinely important work like a nightly build or a periodic scan needs to happen regularly regardless of whether any code actually changed.

- Enables genuinely time based automation independent of any actual code change
- Ensures a regularly needed task actually happens without relying on someone remembering

---

## 3. Real-World Use Case

A team runs a full dependency vulnerability scan every night at 2 AM catching a newly disclosed issue even without any code change.

```yaml
on:
  schedule:
    - cron: '0 2 * * *'
```

---

## 4. How It Works

![A scheduled pipeline runs without any human actually triggering it manually at that moment](../images/ci-cd-scheduled-pipelines/1785625615555-751735786.png)

*The automated nature this trigger type provides*

1. The platform evaluates the defined cron expression continuously in the background
2. When the current time matches that expression it starts the pipeline automatically
3. The pipeline runs through its defined stages and jobs exactly as any other trigger would

---

## 5. Syntax

![Nightly builds dependency scans and cleanup jobs are all common typical uses for this trigger type](../images/ci-cd-scheduled-pipelines/1785625617044-683653038.png)

*A few representative examples of this pattern*

```yaml
on:
  schedule:
    - cron: '0 0 * * 0'  # every Sunday at midnight
```

- A cron expression follows the standard minute hour day month weekday format
- Most platforms evaluate a scheduled trigger in UTC worth confirming explicitly

---

## 6. Hands-On Example

- Configure a pipeline to run on a short frequent schedule for testing purposes
- Confirm it actually starts automatically at the expected defined times
- Adjust the cron expression to a more realistic production appropriate schedule

```bash
$ gh run list --workflow=nightly.yml
```

---

## 7. Output and its Explanation

```bash
nightly.yml   scheduled   completed   2026-01-15T02:00:03Z
```

- This confirms the pipeline actually ran automatically at its defined scheduled time
- No push pull request or manual action was involved in starting this particular run

---

## 8. Production Example

Production teams commonly schedule a resource cleanup job during low traffic hours avoiding any interference with genuine real production activity.

```yaml
on:
  schedule:
    - cron: '0 4 * * *'  # 4 AM, low traffic window
```

Scheduling during a genuinely low traffic window minimizes any risk of this job interfering with real ongoing production activity.

---

## 9. Best Practices

- Confirm the platform's time zone assumption explicitly avoiding an unexpected scheduling mistake
- Schedule a resource intensive job during a genuinely low traffic window where practical
- Document the purpose of a scheduled pipeline clearly since it runs with no obvious human trigger

---

## 10. Common Mistakes

- Assuming a schedule uses local time when the platform actually evaluates it in UTC
- Scheduling a resource intensive job during genuine peak production hours

| Mistake | Consequence |
|---|---|
| Time zone assumption incorrect | Pipeline runs at an unexpected genuinely wrong actual time |
| Resource intensive job scheduled at peak hours | Risk of interfering with real ongoing production activity |

---

## 11. Security Performance & Cost Optimization

A scheduled dependency or vulnerability scan catches a newly disclosed issue promptly even without any actual code change triggering it.

---

## 12. Limitations

A scheduled pipeline can drift from its intended purpose if left unreviewed quietly running long after it is genuinely still needed.

It also consumes runner resources on every scheduled occurrence regardless of whether anything actually changed since the last run.

---

## 13. Debugging & Troubleshooting

![A scheduled pipeline never actually running should prompt checking the cron expression and the platform's time zone](../images/ci-cd-scheduled-pipelines/1785625618505-336558130.png)

*The most common cause of this specific confusing issue*

| Symptom | Fix |
|---|---|
| Scheduled pipeline never actually runs | check the cron expression syntax and the platform's assumed time zone |
| Scheduled pipeline runs at an unexpected time | confirm whether the schedule is evaluated in UTC or local time |

---

## 14. Key Takeaways

- A scheduled pipeline runs automatically based on a cron expression independent of any code change
- It enables genuinely time based automation like a nightly build or a periodic scan
- Confirming the platform's time zone assumption avoids a common confusing scheduling mistake
- A pipeline that never runs on schedule usually traces back to the cron expression or time zone
