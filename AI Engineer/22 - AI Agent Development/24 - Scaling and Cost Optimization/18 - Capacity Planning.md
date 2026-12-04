# Capacity Planning

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-capacity-planning

An agent that works well today may fail next month because demand grew or a festival brought a rush. Model quotas and workers and outside service limits cannot be raised in a minute. Providers may take days to approve a higher limit. **Capacity planning** means working out in advance how much of each resource the agent will need at its busiest. You forecast tasks with growth. Then find the busiest minute and not the average one. Multiply it by what each task uses in tokens and tool calls and worker time. Compare the result with current limits plus some headroom. Any shortfall is fixed before the rush. The same numbers give the budget for the months ahead.

![Forecast tasks with growth. Find the busiest minute. Multiply by what each task uses. Compare with limits plus headroom. Raise limits before the rush](../images/aad-capacity-planning/overview.png)

*Plan for the peak and not the average.*

This lesson covers the inputs to a capacity plan and why peaks matter more than averages. It also covers how to turn the plan into actions. A Python example then plans a travel booking agent from the average hour and from a festival peak.

---

## 1. Understanding Capacity Planning

These words describe planning resources ahead of time.

- **Capacity:** The most work a system can handle in a period.
- **Demand forecast:** Expected tasks in the coming months.
- **Peak factor:** How much busier the busiest day is than an average one.
- **Headroom:** Extra capacity kept for surprises.
- **Use per task:** Tokens and calls and worker time for one task.
- **Lead time:** How long it takes to get more capacity.

> 💡 **Think of It Like This**
> 
> Think of a wooden toy maker in Sawantwadi before the Diwali season. Sales triple in October. The owner does not wait for the orders to arrive before buying wood and hiring hands.
> 
> In August he looks at last year's peak and this year's growth. He orders enough wood and books extra carvers with some spare.
> 
> **Last year's peak is the peak factor. Spare wood is headroom. Booking carvers in August respects the lead time.**

---

## 2. A Real Story: Festival Week

Sawantwadi is a town in Sindhudurg district of Maharashtra near the Goa border. It is famous for its painted wooden toys and the Moti Talao lake.

### 2.1 The Setup

A travel company in Sawantwadi ran an agent that booked homestays and cabs for tourists heading to the Sindhudurg coast and Goa. Owner Vinayak Sawant expected strong growth. Developer Prajakta Naik sized the model quota and workers from an average day with some spare.

### 2.2 What Went Wrong

In the Diwali and year end weeks bookings came at four times the average. In the busiest hours the agent passed the tokens per minute limit and ran out of workers. Bookings failed with errors. A request for a higher quota took the provider five days to approve and the rush was over by then.

Tourists booked with other companies during the most valuable week of the year.

![The plan was built from an average day. Festival week brought four times the load. The token limit and workers ran out. Bookings failed on the busiest days](../images/aad-capacity-planning/festival.png)

*Average plans fail on peak days.*

### 2.3 Planning for the Peak

Prajakta built a capacity plan.

> 💡 **Step by Step**
> 
> - Task counts were forecast three months ahead with monthly growth.
> - Last year's festival peak gave a peak day factor of four.
> - The busiest hour's share of a day gave the busiest minute.
> - Tokens and tool calls and worker seconds per task were measured.
> - Needs with thirty percent headroom were compared with limits.
> - Quota increases were requested six weeks before the season.

---

## 3. Inputs to a Plan

A capacity plan joins four sets of numbers.

![A capacity plan uses a demand forecast and what each task consumes and current limits and budget](../images/aad-capacity-planning/inputs.png)

*Four inputs and one answer.*

| Input | Example | Where It Comes From |
|---|---|---|
| Tasks per day now | 4000 | Logs |
| Monthly growth | 15 percent | Recent trend |
| Peak day factor | 4 | Last year's busiest days |
| Busiest hour share | 18 percent of a day | Hourly logs |
| Tokens per task | 9000 | Trace data |
| Headroom | 30 percent | Team choice |

> **Golden Rule**
> 
> Plan from the busiest minute of the busiest day. Limits are per minute so an average day hides the moment the system breaks.

---

## 4. Turning the Plan Into Action

A plan is useful only if it leads to changes in time.

- **Request quotas early:** Weeks before the peak.
- **Add workers or machines:** Test them before the rush.
- **Cut use per task:** Fewer tokens lowers every need.
- **Move work off peak:** Batch reports at night.
- **Set the budget:** Agree on spend for the busy months.

---

## 5. Keeping the Plan Current

Numbers change as the product changes.

- **Measure task needs monthly:** New features change it.
- **Compare forecast with actual:** Fix the growth number.
- **Watch limit use:** Alert at seventy percent of any limit.
- **Test at peak load:** Run a load test before the season.
- **Write down lead times:** Know how long each increase takes.

---

## 6. Capacity Planning in Python

This example plans three months ahead for a booking agent with 4000 tasks a day today and 15 percent monthly growth. Each task makes four model calls and uses 9000 tokens and three tool calls and 14 seconds of worker time. The first plan uses the average hour. The second uses a festival day four times busier with 18 percent of the day in its busiest hour. Both add 30 percent headroom and compare needs with limits. The worker count uses the same rule as the Worker Pools lesson. Tasks per second multiplied by seconds per task gives busy workers. The code also estimates the monthly model budget with five festival days in the busy month.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. All figures are made up for teaching.

```python
import math

TODAY_TASKS_PER_DAY = 4000
GROWTH_PER_MONTH = 0.15
MONTHS_AHEAD = 3
PEAK_DAY_FACTOR = 4.0
PEAK_HOUR_SHARE = 0.18
HEADROOM = 1.3

PER_TASK = {"model calls": 4, "tokens": 9000, "tool calls": 3, "worker seconds": 14}
LIMITS = {"model calls per minute": 500, "tokens per minute": 400_000, "tool calls per minute": 1200, "workers": 16}
RUPEES_PER_TASK = 0.8


def plan(average_only):
    daily = TODAY_TASKS_PER_DAY * (1 + GROWTH_PER_MONTH) ** MONTHS_AHEAD
    peak_day = daily if average_only else daily * PEAK_DAY_FACTOR
    share = 1 / 24 if average_only else PEAK_HOUR_SHARE
    per_minute = peak_day * share / 60
    need = {
        "model calls per minute": per_minute * PER_TASK["model calls"] * HEADROOM,
        "tokens per minute": per_minute * PER_TASK["tokens"] * HEADROOM,
        "tool calls per minute": per_minute * PER_TASK["tool calls"] * HEADROOM,
        "workers": per_minute / 60 * PER_TASK["worker seconds"] * HEADROOM,
    }
    return daily, peak_day, per_minute, need


def show(title, average_only):
    daily, peak_day, per_minute, need = plan(average_only)
    print(title)
    print(f"  tasks per day in {MONTHS_AHEAD} months {daily:,.0f}  planning day {peak_day:,.0f}  busiest minute {per_minute:,.1f} tasks")
    for k, v in need.items():
        limit = LIMITS[k]
        status = "ok" if v <= limit else f"short by {math.ceil(v - limit):,}"
        print(f"  {k:<22} need {math.ceil(v):>9,}  have {limit:>9,}  {status}")
    print()


def main():
    show("Plan from the average hour", average_only=True)
    show("Plan from the peak hour of a festival day", average_only=False)
    daily, peak_day, _, _ = plan(False)
    normal_month = daily * 30 * RUPEES_PER_TASK
    festival_month = (daily * 25 + peak_day * 5) * RUPEES_PER_TASK
    print(f"Monthly model budget  normal Rs {normal_month:,.0f}  festival month Rs {festival_month:,.0f}")


main()
```

### 6.2 What You Will See

Save the file as capacity_planning.py and run `python capacity_planning.py`.

```text
Plan from the average hour
  tasks per day in 3 months 6,083  planning day 6,083  busiest minute 4.2 tasks
  model calls per minute need        22  have       500  ok
  tokens per minute      need    49,429  have   400,000  ok
  tool calls per minute  need        17  have     1,200  ok
  workers                need         2  have        16  ok

Plan from the peak hour of a festival day
  tasks per day in 3 months 6,083  planning day 24,334  busiest minute 73.0 tasks
  model calls per minute need       380  have       500  ok
  tokens per minute      need   854,124  have   400,000  short by 454,124
  tool calls per minute  need       285  have     1,200  ok
  workers                need        23  have        16  short by 7

Monthly model budget  normal Rs 146,004  festival month Rs 219,006
```

### 6.3 How the Code Works

1. **Growth.** Today's tasks grown by 15 percent a month for three months.
2. **plan.** Finds the busiest minute for an average day or a festival day.
3. **need.** Multiplies tasks per minute by the resources each one takes plus headroom.
4. **show.** Compares each need with its limit and prints any shortfall.
5. **main.** Runs both plans and prints the monthly budget.

Look at the two plans. From the average hour everything looked fine with large room to spare. From the festival peak the busiest minute had 73 tasks instead of about 4. Model calls stayed under their limit at 380 a minute but the agent needed over 850000 tokens per minute against a limit of 400000. It also needed 23 workers against 16. A festival month would cost about Rs 2.2 lakh against Rs 1.5 lakh for a normal one. Keep in mind that the code spreads the busiest hour evenly over its sixty minutes. Real traffic is lumpy even inside that hour and this is one more reason the headroom matters.

### 6.4 Try These Changes Yourself

1. Cut tokens per task to 4000 and see whether the token limit is enough.
2. Plan six months ahead instead of three.
3. Lower headroom to 10 percent and see what changes.

---

## 7. Common Mistakes

These mistakes leave agents short at the worst moment.

### 7.1 Mistakes Teams Make

- Planning from the average day.
- Ignoring growth between now and the peak.
- Forgetting lead time for quota increases.
- Measuring use per task once and never again.
- No headroom for surprises.
- Planning capacity without a budget.

> **Golden Rule**
> 
> Ask for quota increases weeks before a known peak. Providers rarely approve large increases within hours.

---

## 8. Interview Questions

These questions check whether you understand capacity planning.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is capacity planning? | Working out resources needed at the busiest time in advance. |
| Why plan from the peak minute? | Limits are per minute and averages hide peaks. |
| What is headroom? | Extra capacity for surprises. |
| What inputs does a plan need? | Demand forecast and resources per task and limits and money. |
| Why does lead time matter? | Increases take time to arrive. |
| How do you keep a plan current? | Remeasure task needs and compare forecast with actual. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Forecast with growth.
- Plan for the busiest minute.
- Measure use per task.
- Add headroom and respect lead time.
- Turn the plan into early actions.

### 9.2 What Comes Next

Many cost choices also change answer quality and speed. The next lesson **Latency vs Accuracy Trade-Offs** covers how to balance them.

