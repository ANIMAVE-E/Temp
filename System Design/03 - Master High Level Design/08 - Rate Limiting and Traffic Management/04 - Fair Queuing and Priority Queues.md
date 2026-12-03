# Fair Queuing and Priority Queues

*Master High Level Design › Rate Limiting and Traffic Management*

Source: https://algorithmxlr8.io/hld/fair-queuing-and-priority-queues

A payroll software company in Bhiwani runs salaries for about 900 small and mid sized businesses across Haryana. On the last working day of the month every customer uploads attendance. The system then creates salary transfers and payslip PDFs and email notices as jobs on one queue.

One month a large textile group uploaded payroll for 60,000 workers at 10 AM. Its jobs filled the queue first. A small dhaba chain with 12 staff uploaded at 10:05 and waited about three hours for its payslips. Worse still the bank transfer jobs for many customers sat behind thousands of email notices. Some salaries missed the bank's afternoon cut off and landed a day late.

A plain first in first out queue treated every job the same. The team replaced it with **priority queues** so salary transfers always run before payslips and emails. They added **fair queuing** across companies so each customer gets a turn. The next month the textile group uploaded 65,000 workers and small companies still got their payslips in about four minutes.

![Company A has a queue of 60,000 jobs and company B has 200 jobs and company C has 50 jobs and a round robin scheduler takes one job from A then B then C and sends them to the payroll workers](../images/fair-queuing-and-priority-queues/fair.png)

*Each company gets a turn so one big customer cannot block the rest*

This topic explains **priority queues** and **fair queuing**. You will learn why a single FIFO queue fails in shared systems and how strict and weighted priorities work. You will also learn round robin and weighted fair queuing and deficit round robin. Finally you will see how to prevent starvation and how real brokers and schedulers support these ideas.

---

## 1. Why First In First Out Is Not Enough

FIFO is simple and fair in one narrow sense. Whoever comes first is served first. In shared systems that is often unfair.

| Problem | Example |
|---|---|
| One big producer floods the queue | 60,000 payroll jobs from one company |
| Urgent work waits behind routine work | Bank transfers behind email notices |
| Short jobs wait behind long jobs | A one page payslip behind a 500 page report |
| Paying customers wait like free ones | Enterprise plan stuck behind a trial account |

The fix is to decide **what** runs first with priorities and **who** runs next with fair queuing. Most real systems need both.

> 💡 **Think of a Bank Branch on Salary Day**
> 
> A bank branch has one long line on salary day. A business owner arrives with 300 cheques to deposit. If he stands at the only counter everyone behind him waits an hour.
> 
> So the branch opens a separate counter for senior citizens and urgent drafts. The cashier also takes the business owner's cheques in batches of twenty and serves one other customer between batches.
> 
> **The special counter is a priority queue. Taking turns between customers is fair queuing.**

---

## 2. Priority Queues

A priority queue serves higher priority items before lower ones.

| Priority | Payroll Example | Deadline |
|---|---|---|
| High | Salary transfers to the bank | Before the 2 PM cut off |
| Medium | Payslip PDFs | Same day |
| Low | Email notices and reports | Within hours |

### 2.1 Strict Priority

With strict priority a worker always takes from the highest non empty queue. High jobs never wait for lower ones. The danger is **starvation**. If high priority work never stops then low priority work never runs at all. On payroll day email notices could wait until midnight.

### 2.2 Priority Inversion

Sometimes a high priority job waits for a low priority one anyway. A low priority report job may hold a database lock on the payroll table. A salary transfer then waits for that lock and the priority order means nothing. Keep locks short and keep urgent work away from tables that long batch jobs lock. Operating systems solve the same problem by briefly raising the priority of the lock holder.

---

## 3. Weighted Priority

Weighted priority gives every level a share instead of an absolute rank.

![High priority salary transfers with weight 6 and medium priority payslip PDFs with weight 3 and low priority email notices with weight 1 feed a weighted scheduler that sends jobs to the workers](../images/fair-queuing-and-priority-queues/priority.png)

*Every level gets a share and higher levels get more*

- **Weights 6 then 3 then 1:** out of every 10 jobs the scheduler picks 6 high and 3 medium and 1 low when all queues have work.
- **Unused share is shared:** if the high queue is empty its turns go to the others.
- **No starvation:** low priority always gets at least its small share.

This is called **weighted round robin** when jobs are similar in size. Sidekiq and many job runners support weighted queues in exactly this way.

---

## 4. Fair Queuing Across Tenants

Priorities decide what kind of work runs first. Fair queuing decides which customer goes next.

### 4.1 Round Robin

Keep one queue per tenant and take one job from each in turn. A company with 60,000 jobs and a company with 12 jobs each get one turn per round. The small company finishes in seconds. The big company barely slows down because it still gets most of the turns when others are idle.

### 4.2 Weighted Fair Queuing

Some tenants should get more. A business plan may get twice the share of a starter plan. Weighted fair queuing gives each tenant turns in proportion to its weight. It came from network routers that share a link between many traffic flows.

### 4.3 Deficit Round Robin

Plain round robin is unfair when jobs differ in size. One turn for a 500 page report is far more work than one turn for a payslip. Deficit round robin gives each queue a budget of work per round such as 10 seconds of processing. A queue can run several small jobs or wait to save budget for a big one. Each tenant gets a fair share of **work** rather than a fair count of jobs.

### 4.4 Fairness Inside a Tenant

Fairness can be layered. Inside one large company a single HR manager may upload a huge file while another branch waits. Hierarchical fair queuing first shares turns between companies and then between users or branches inside each company. Each level stays simple while the whole system stays fair.

![A chart compares wait times where a small company waits 180 minutes with FIFO and 4 minutes with fair queuing while a big company waits 190 minutes with FIFO and 196 minutes with fair queuing](../images/fair-queuing-and-priority-queues/wait.png)

*Fair queuing helps small tenants a lot and costs big tenants very little*

The chart shows the key trade off. Small tenants go from hours to minutes. The big tenant loses only a few minutes because small jobs are tiny compared with its own load.

---

## 5. Starvation and Aging

Any priority scheme can starve something if pushed hard.

- **Aging:** raise a job's priority the longer it waits.
- **Minimum share:** every queue gets at least a small fixed share.
- **Deadlines:** schedule by the nearest deadline when jobs carry one.
- **Separate workers:** keep a few workers only for low priority work.

When jobs carry real deadlines an **earliest deadline first** scheduler is a good fit. It always runs the job whose deadline is closest. Bank transfers due at 2 PM run before payslips due at 6 PM even if both were marked medium.

Watch the age of the oldest job in every queue. A steadily rising age in a low priority queue is the early sign of starvation.

---

## 6. Building It in Practice

Brokers support these ideas in different ways.

| Tool | How Priority or Fairness Works |
|---|---|
| RabbitMQ | Priority queues with a maximum priority setting per queue |
| Amazon SQS | Separate queues per priority and fair queues for multi tenant workloads |
| Kafka | No built in priority so use separate topics and consumer weights |
| Redis | Sorted sets with priority as the score |
| Celery and Sidekiq | Weighted or ordered queues per worker |

RabbitMQ advises using only a few priority levels because each level adds memory and CPU cost. Priorities also work only when consumers fetch a small number of messages at a time. A consumer that has already pulled a thousand low priority messages cannot see the urgent one that just arrived.

### 6.1 Too Many Tenant Queues

One queue per tenant is easy with ten tenants and painful with a hundred thousand. Common fixes are virtual queues inside one store and a scheduler that keeps a list of tenants that currently have work. Another option is **shuffle sharding** where each tenant maps to a few of many queues so a noisy tenant affects only a small slice. The **Noisy Neighbor Problem** topic explains this idea.

---

## 7. Fairness for Live Requests

Fair queuing is not only for background jobs. API servers use it too.

- **Per tenant concurrency shares:** no tenant may use more than a fixed share of request slots.
- **Kubernetes API Priority and Fairness:** classifies requests into priority levels and uses fair queuing with shuffle sharding inside each level.
- **Load balancers:** some can route by tenant to dedicated pools.
- **Rate limits per tenant:** stop one tenant from flooding the queue in the first place.

The **Tenant Quotas and Rate Limits** and **Concurrency Limits** topics work together with fair queuing.

---

## 8. Choosing Weights and Measuring

Weights should follow business promises.

1. List each kind of work and its deadline.
2. Give higher weight to work with tighter deadlines.
3. Give paying plans higher tenant weights if contracts promise it.
4. Measure wait time per priority and per tenant at p95.
5. Adjust weights when deadlines are missed.

| Priority | Start Within | Finish Within |
|---|---|---|
| High | 30 seconds | 5 minutes |
| Medium | 5 minutes | 1 hour |
| Low | 1 hour | End of day |

Set an objective for each priority such as high priority jobs start within 30 seconds. Alert on the objective rather than on queue length alone.

---

## 9. A Worked Example

Here is the Bhiwani payroll system after the change.

> 💡 **Dry Run**
> 
> - **Peak day:** about 900 companies and 4 lakh jobs between 10 AM and 2 PM.
> - **Before:** one FIFO queue. Small companies waited up to three hours and some transfers missed the bank cut off.
> - **Priorities:** high for salary transfers and medium for payslips and low for emails with weights 6 and 3 and 1.
> - **Fairness:** deficit round robin across companies inside each priority with a budget of 5 seconds of work per round.
> - **Plan weights:** business plans get twice the budget of starter plans.
> - **Aging:** low priority jobs waiting over 45 minutes move up one level.
> - **Workers:** 40 workers shared plus 4 kept for low priority work.
> - **Next month:** the textile group uploaded 65,000 workers. Small companies got payslips in about 4 minutes and every transfer reached the bank before 1 PM.
> - **Big customer impact:** its total finish time grew by only about 6 minutes.

| Measure | One FIFO Queue | Priority and Fair Queuing |
|---|---|---|
| Small company payslip wait | About 3 hours | About 4 minutes |
| Transfers missing the bank cut off | Some every month | None |
| Big company finish time | About 190 minutes | About 196 minutes |
| Oldest email notice | Late night | Under 1 hour |

---

## 10. Real World Examples

Priority and fairness appear across computing.

| Example | Use |
|---|---|
| Network routers | Weighted fair queuing and deficit round robin between traffic flows |
| Linux scheduler | Shares CPU time fairly between processes |
| Kubernetes API server | Fair queuing protects the control plane from noisy clients |
| Amazon SQS fair queues | Reduce noisy neighbour delays in multi tenant queues |
| Hospital triage | Critical patients first with every patient eventually seen |

---

## 11. Common Mistakes

These mistakes make shared queues unfair or fragile.

- **One FIFO queue for everything:** big producers and routine work block urgent jobs.
- **Strict priority without limits:** low priority work starves.
- **Counting jobs instead of work:** big jobs get unfair shares.
- **Too many priority levels:** nobody can reason about ten levels.
- **Ignoring tenants:** one customer's batch delays everyone.
- **Alerting only on queue length:** a long queue of low priority emails may be fine.
- **Letting clients set their own priority:** everyone marks everything urgent.

---

## 12. Questions Interviewers Ask

These ideas come up in job scheduling and multi tenant design.

- **Why is FIFO not enough?** Big producers and routine work delay urgent and small jobs.
- **What is strict priority?** Always serve the highest non empty queue.
- **What is starvation?** Low priority work never running.
- **How do you prevent starvation?** Weights and aging and minimum shares.
- **What is fair queuing?** Taking turns between tenants or flows.
- **What is weighted fair queuing?** Turns in proportion to each tenant's weight.
- **Why deficit round robin?** It shares work fairly when jobs differ in size.
- **How do you build this on Kafka?** Separate topics per priority with weighted consumers.

> **Golden Rule**
> 
> Decide what runs first with priorities and who runs next with fair queuing. Give every level and every tenant a share so nothing waits forever.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| FIFO problem | Big or routine work blocks others |
| Strict priority | Highest first and risk of starvation |
| Weighted priority | Shares such as 6 and 3 and 1 |
| Round robin | One turn per tenant |
| Weighted fair queuing | Turns by weight |
| Deficit round robin | Fair share of work |
| Aging | Waiting jobs move up |
| Many tenants | Virtual queues or shuffle sharding |
| Kafka | Separate topics per priority |
| Live requests | Kubernetes fairness for API calls |
| Measure | Wait time per priority and tenant |
| Priority setting | Server decides and not the client |
