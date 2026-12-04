# Autoscaling

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-autoscaling

Agent traffic rises and falls. Evenings are busy and nights are quiet and festivals bring sudden rushes. Running enough copies for the peak all day wastes money. Running too few turns users away. **Autoscaling** adds copies when load rises and removes them when it falls. The hard part is choosing what to measure. Agents spend most of their time waiting on model calls so CPU stays low even when every copy is full. Good signals for agents are busy run slots per copy and queue depth and waiting time. A good policy scales out quickly and in slowly. It keeps a minimum and a maximum. It starts copies early before known peaks because new copies take minutes to become ready.

![Measure busy slots or queue depth. Scale out fast when above target. Scale in slowly after a quiet spell. Stay between min and max. Warm up before known peaks](../images/aad-autoscaling/overview.png)

*Follow the work and not the CPU.*

This lesson covers what to scale on and how to set limits and timing. It also covers scheduled scaling for known peaks. A Python example then runs an evening rush through three scaling policies.

---

## 1. Understanding Autoscaling

These words describe how copies are added and removed.

- **Autoscaling:** Changing the number of copies based on load.
- **Scale out:** Adding copies.
- **Scale in:** Removing copies.
- **Target tracking:** Keeping a measure near a chosen value such as 70 percent busy.
- **Cooldown:** A wait after a change before the next one.
- **Scheduled scaling:** Changing the minimum at set times for known peaks.

> 💡 **Think of It Like This**
> 
> Think of a famous bakery in Thalassery in the week before Christmas. The owner does not judge the rush by how tired the bakers look. He counts the orders waiting on the board.
> 
> When the board fills he calls more bakers. They take an hour to arrive so on known busy days he calls them in the morning. After the rush he sends them home one at a time and not all at once.
> 
> **Counting orders is scaling on queue depth. Calling bakers early is scheduled scaling. Sending them home slowly is a gentle scale in.**

---

## 2. A Real Story: Low CPU and a Long Queue

Thalassery is a coastal town in Kannur district of Kerala. It is known for its bakeries and its biryani and as an early home of cricket in India.

### 2.1 The Setup

A bakery chain in Thalassery used an agent to take cake orders on chat during the Christmas season. Owner Mammu Haji wanted every order taken even in the evening rush. Developer Fathima Rinsha set the cloud default rule to add copies when CPU went above 70 percent.

### 2.2 What Went Wrong

Each agent run spent most of its time waiting for the model. CPU stayed near fifteen percent even when every run slot was full. The rule never fired during the evening rush. Requests waited and then failed and customers went to other bakeries.

Hundreds of cake orders were turned away on the busiest evenings.

![The scaling rule watched CPU. The agent waited on the model so CPU stayed low. No new copies came during the rush. Cake orders were turned away](../images/aad-autoscaling/cpu.png)

*CPU did not show how full the agent was.*

### 2.3 Scaling on the Right Signal

Fathima changed the rule.

> 💡 **Step by Step**
> 
> - Each copy reported how many of its run slots were busy.
> - The rule added copies when slots were over 70 percent busy.
> - It added several copies at once when the gap was large.
> - It removed one copy at a time after a quiet spell.
> - A maximum of twelve copies kept model rate limits safe.
> - On festival evenings the minimum rose to ten copies at five to six.

---

## 3. What to Scale On

Pick a signal that rises when users start to wait.

![A scaling signal can come from busy run slots per copy and queue depth and job age and response time of short requests and a schedule for known peaks](../images/aad-autoscaling/signals.png)

*Signals that track agent load.*

| Signal | Good For | Weak Spot |
|---|---|---|
| CPU | Number crunching services | Agents waiting on models |
| Busy run slots | Agent APIs | Needs the app to report it |
| Queue depth | Workers | Ignores job length |
| Oldest job age | Workers with mixed jobs | Reacts after delay starts |
| Schedule | Known peaks | Misses surprises |

> **Golden Rule**
> 
> Scale agents on busy run slots or queue depth and not on CPU. An agent can be completely full while its CPU sits idle waiting on the model.

---

## 4. Limits and Timing

Good timing keeps the system steady.

- **Minimum:** At least two copies in two zones.
- **Maximum:** Below what the model rate limit and database can take.
- **Out fast:** Add enough copies to close the gap in one step.
- **In slow:** Remove one at a time after a cooldown.
- **Drain on scale in:** Let open runs finish before a copy leaves.

On Kubernetes all of these rules fit in one HorizontalPodAutoscaler. This one scales the cake order agent on a custom per pod metric called `busy_run_slots_ratio` that each copy reports. Kubernetes reads it through a metrics adapter such as the Prometheus Adapter. The target `700m` means 0.7 or 70 percent busy.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: cake-agent
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: cake-agent
  minReplicas: 2
  maxReplicas: 12
  metrics:
    - type: Pods
      pods:
        metric:
          name: busy_run_slots_ratio
        target:
          type: AverageValue
          averageValue: "700m"
  behavior:
    scaleUp:
      stabilizationWindowSeconds: 0
      policies:
        - type: Percent
          value: 100
          periodSeconds: 60
    scaleDown:
      stabilizationWindowSeconds: 600
      policies:
        - type: Pods
          value: 1
          periodSeconds: 120
```

- **minReplicas and maxReplicas:** The floor of two and the ceiling of twelve from the story.
- **scaleUp:** No waiting window and up to double the copies every minute. This is out fast.
- **scaleDown:** Load must stay low for ten minutes and then only one copy goes every two minutes. This is in slow.
- **Scheduled warm up:** The HPA has no clock. Teams raise the floor before known peaks with a KEDA cron trigger or a scheduled job that patches `minReplicas`. On AWS ECS and EC2 the same idea is a scheduled scaling action.

---

## 5. Start Up Time

New copies are not ready at once.

- **Measure it:** Image pull and start and warm up together.
- **Shrink the image:** Smaller images start faster.
- **Warm pools:** Keep a few stopped copies ready to start.
- **Schedule peaks:** Raise the minimum before festivals and evening rush hours.

---

## 6. Scaling Policies in Python

This example simulates three hours minute by minute. Demand is about eight runs a minute and jumps to about sixty from minute 60 to 120. Each run takes about a minute and each copy runs six at once and new copies take three minutes to start. Three policies are compared. One scales on CPU. One scales on busy slots. One also raises the minimum to ten at minute 55.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. CPU is modelled as one fifth of slot use because the agent mostly waits.

```python
import math
import random

MINUTES = 180
SLOTS_PER_COPY = 6
START_DELAY = 3
MIN_COPIES = 2
MAX_COPIES = 12


def demand(minute, rng):
    base = 60 if 60 <= minute < 120 else 8
    return max(0, int(rng.gauss(base, base * 0.15)))


def floor_at(minute, scheduled):
    if scheduled and 55 <= minute < 120:
        return 10
    return MIN_COPIES


def simulate(policy, scheduled=False):
    rng = random.Random(21)
    copies = MIN_COPIES
    starting = []
    turned_away = 0
    copy_minutes = 0
    events = 0
    peak = copies
    for minute in range(MINUTES):
        copies += sum(1 for s in starting if s == minute)
        starting = [s for s in starting if s > minute]
        arriving = demand(minute, rng)
        capacity = copies * SLOTS_PER_COPY
        served = min(arriving, capacity)
        turned_away += arriving - served
        copy_minutes += copies
        busy = served / capacity
        if policy == "cpu":
            high, low = busy * 0.2 > 0.7, busy * 0.2 < 0.3
        else:
            high, low = busy > 0.7 or served < arriving, busy < 0.3
        planned = copies + len(starting)
        target = floor_at(minute, scheduled)
        if high and planned < MAX_COPIES:
            want = min(MAX_COPIES, max(math.ceil(arriving / (SLOTS_PER_COPY * 0.7)), planned + 1))
            starting += [minute + START_DELAY] * (want - planned)
            events += 1
        elif planned < target:
            starting += [minute + START_DELAY] * (target - planned)
            events += 1
        elif low and copies > target and not starting:
            copies -= 1
            events += 1
        peak = max(peak, copies)
    return turned_away, copy_minutes, events, peak


def main():
    print("Quiet at about 8 runs a minute then about 60 a minute from minute 60 to 120")
    print(f"New copies take {START_DELAY} minutes to start. Each copy runs {SLOTS_PER_COPY} at once. Max {MAX_COPIES} copies.")
    print(f"{'policy':<32}{'turned away':>12}{'copy-min':>10}{'events':>8}{'peak':>6}")
    for label, policy, scheduled in (
        ("CPU above 70 percent", "cpu", False),
        ("busy slots above 70 percent", "busy", False),
        ("busy slots plus warm up at 55", "busy", True),
    ):
        away, cm, events, peak = simulate(policy, scheduled)
        print(f"{label:<32}{away:>12}{cm:>10}{events:>8}{peak:>6}")


main()
```

### 6.2 What You Will See

Save the file as autoscaling.py and run `python autoscaling.py`.

```text
Quiet at about 8 runs a minute then about 60 a minute from minute 60 to 120
New copies take 3 minutes to start. Each copy runs 6 at once. Max 12 copies.
policy                           turned away  copy-min  events  peak
CPU above 70 percent                    2845       360       0     2
busy slots above 70 percent              158      1076      21    12
busy slots plus warm up at 55             38      1111      22    12
```

### 6.3 How the Code Works

1. **demand.** Runs arriving each minute with a rush in the middle hour.
2. **floor_at.** The minimum copies with or without the scheduled warm up.
3. **simulate.** Serves what fits and turns away the rest and applies the rule.
4. **scale out.** Starts enough copies to bring slots under 70 percent.
5. **scale in.** Removes one copy at a time when slots are under 30 percent busy.

Look at the CPU rule. It never fired and 2845 runs were turned away. Scaling on busy slots cut that to 158 because new copies came within minutes. Raising the minimum before the rush cut it to 38 for a small extra cost in copy minutes.

### 6.4 Try These Changes Yourself

1. Set the start delay to ten minutes and compare the policies.
2. Lower the maximum to eight copies and count runs turned away.
3. Remove two copies at a time on scale in and watch the events.

---

## 7. Common Mistakes

These mistakes leave agents too small or too costly.

### 7.1 Mistakes Teams Make

- Scaling agents on CPU.
- No maximum so the model rate limit breaks.
- Scaling in as fast as scaling out.
- Ignoring start up time.
- No scheduled warm up for known peaks.
- Removing copies without draining.

> **Golden Rule**
> 
> Set a maximum below what your model provider allows. More copies cannot help when the model refuses the extra calls.

---

## 8. Interview Questions

These questions check whether you understand autoscaling for agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is CPU a poor signal for agents? | Agents mostly wait on models so CPU stays low. |
| What signals work better? | Busy run slots and queue depth and wait time. |
| Why scale out fast and in slow? | To avoid turning users away and flapping. |
| Why set a maximum? | To stay within model and database limits. |
| What is scheduled scaling? | Raising the minimum before known peaks. |
| Why does start up time matter? | New copies help only once they are ready. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Scale on busy run slots or waiting jobs.
- Out fast and in slow.
- Keep a minimum and a maximum.
- Warm up before known peaks.
- Drain copies on scale in.

### 9.2 What Comes Next

Removing a copy should never cut a run in half. The next lesson **Graceful Shutdown** covers stopping agents cleanly.

