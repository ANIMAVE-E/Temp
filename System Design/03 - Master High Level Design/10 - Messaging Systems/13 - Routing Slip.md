# Routing Slip

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/routing-slip

A used car marketplace in Ambala lists about 3,000 vehicles a day from Punjab and Haryana and Himachal. Before a listing goes live it must pass several checks. Photos are screened for faces and phone numbers. The registration certificate is verified. Pending traffic fines are looked up. The asking price is compared with similar cars.

At first one central moderation service ran every check for every listing. It had grown to about 40 rules in one large file. A verified dealer with a clean record still waited for the full RC and fines checks. Commercial trucks needed extra permit and fitness checks that were bolted on with special cases. Every new check meant changing and redeploying the central service and listings took about nine minutes to go live.

The team moved to a **routing slip**. When a listing arrives a small slip builder decides which checks it needs and writes that list into the message. Each check service does its own work and then forwards the message to the next service on the list. Dealers skip checks they do not need and adding a new check is one new service plus one rule in the slip builder.

![A listing is submitted and the slip builder writes the route of photos then RC then fines then price into the message which passes through the photo check and RC check and traffic fines check and price check before the listing goes live](../images/routing-slip/overview.png)

*The message carries its own list of steps*

This topic explains the **routing slip** pattern. You will learn how the slip travels with the message and how each step forwards it. You will also learn how to build slips for different cases and how to handle errors. Finally you will see how a routing slip compares with orchestration and choreography and when a workflow engine is the better choice.

---

## 1. What a Routing Slip Is

A routing slip is a list of processing steps attached to a message. The message itself knows where to go next. No central coordinator decides each move.

| Part | Job |
|---|---|
| Slip builder | Looks at the message once and writes the list of steps |
| Slip | An ordered list of step addresses stored in the message header |
| Step | Does its work and passes the message to the next address on the slip |
| Final step | Finishes the process or sends the result to a completion address |

The pattern comes from the book **Enterprise Integration Patterns**. It is useful when the order of steps is mostly fixed but different messages need different subsets of steps.

> 💡 **Think of an Office File With a Movement Sheet**
> 
> In many government offices a file travels with a movement sheet clipped to the front. The sheet says which desks must see the file such as the clerk then the section officer then the accounts desk then the director.
> 
> Each desk does its part and signs the sheet. Then the file goes to the next desk listed. No manager walks the file around. A simple leave application may list two desks while a large purchase lists six.
> 
> **The movement sheet is the routing slip. It is written once at the start and every desk simply follows it.**

---

## 2. How It Works

Each step follows the same simple loop.

![The slip builder sends the message to the photo check with a slip of photos then RC then fines and the photo check forwards to the RC check with RC then fines remaining and the RC check forwards to the fines check with only fines left and the last step publishes the listing](../images/routing-slip/forward.png)

*Each step removes itself from the slip and forwards the rest*

1. Receive the message and read the slip.
2. Do the work for this step and record the result in the message.
3. Mark this step as done or move the pointer to the next entry.
4. Send the message to the address of the next step.
5. If no steps remain then publish the final result.

Each step usually reads from its own queue. The slip holds queue names such as the RC check queue. Moving a step to a new queue only needs a change in the slip builder.

Steps do not need to know about each other. The photo check does not know that the RC check comes next. It only reads the next address from the slip. This keeps every step small and reusable.

---

## 3. Building the Slip

The slip builder holds all the routing rules in one place.

![The slip builder reads the listing type and an individual car gets photos then RC then fines then price while a verified dealer gets photos then price and a commercial truck gets photos then RC then permit then fitness then price and a flagged seller gets manual review first and then the full route](../images/routing-slip/slips.png)

*Different listings get different slips from one set of rules*

- **Rules come from data:** listing type and seller history and region.
- **Rules live in configuration:** a new rule should not need code changes in the steps.
- **Mandatory steps are always added:** photo screening runs for every listing.
- **The slip is built once:** steps should follow it rather than rebuild it.

Putting the rules in one place is a big win. Anyone can read the slip builder and know exactly which checks a dealer listing goes through. With the old central service that answer was spread across 40 rules.

---

## 4. What the Slip Looks Like

A slip is usually a small structure in the message header.

| Field | Example | Purpose |
|---|---|---|
| Itinerary | photo then rc then fines then price | Steps still to run |
| Current position | 2 | Which step comes next |
| Activity log | photo passed at 10:02 and rc passed at 10:04 | What has already happened |
| Variables | rc owner name and fines total | Results later steps may need |
| Correlation id | listing 88231 | Ties the whole journey together |
| Error address | listing errors queue | Where to go if a step fails |

### 4.1 Keeping the Slip Small

The slip should hold step names and small results only. Large data such as photos stays in object storage and the message carries a link. A slip with ten steps and a short log is usually under 2 KB. The **Claim Check Pattern** topic explains how to keep large data out of messages.

The business data stays in the message body. The slip stays in the header so any step can read it without understanding the body. The **Command Message and Message Envelope** topic explains how headers and body are separated.

---

## 5. Routing Slip Compared With Other Styles

Three styles can move a message through several steps.

| Style | Who Decides the Next Step | Strengths | Weaknesses |
|---|---|---|---|
| Orchestration | A central orchestrator after every step | One place shows full state and handles branching | The orchestrator becomes a busy hub |
| Choreography | Each service reacts to events it cares about | Very loose coupling | Hard to see the whole flow |
| Routing slip | The slip written at the start | Flow is visible in one rule set and steps stay simple | Weak at branching after the start |

A routing slip sits between the other two. The route is decided centrally once but the execution is decentralised. The **SAGA Pattern** topic describes orchestrated and choreographed sagas.

---

## 6. Handling Errors

A step can fail. The slip must say what happens next.

| Situation | Response |
|---|---|
| Temporary failure such as a slow RTO lookup | Retry inside the step with backoff |
| Check fails such as a blurred photo | Stop the route and send to the rejection address |
| Step crashes repeatedly | Move the message to a dead letter queue |
| Earlier steps changed data | Run compensating steps in reverse order |

### 6.1 Compensation

Some steps change things outside the message such as reserving a featured slot or charging a listing fee. If a later step fails those changes must be undone. A routing slip with compensation records each completed activity in its log with enough data to reverse it. On failure the message travels backwards through the log and each step undoes its own work.

MassTransit Courier implements this exact idea. Each activity has a forward action and a compensate action. The **Dead Letter Queues** topic explains where messages that cannot be processed should go.

---

## 7. Changing the Route Midway

Sometimes a step learns something that needs an extra step. The RC check may find that the car is still under a bank loan. The listing then needs a bank NOC check.

- **Allow steps to add steps:** the RC check inserts a loan clearance step right after itself.
- **Never allow steps to remove mandatory steps:** a buggy step must not skip photo screening.
- **Protect the slip:** sign it or validate it at the final step so tampering is noticed.
- **Log every change:** the activity log should show who added what.

If many steps start changing the route then the routing slip has become an orchestration in disguise. That is a signal to move to a real workflow engine.

---

## 8. Seeing Where a Message Is

Without a central coordinator you need another way to answer the question of where a listing is stuck.

- **Activity log in the message:** shows completed steps when the message is inspected.
- **Tracking events:** each step emits a small event with the correlation id and step name.
- **Status table:** a consumer of tracking events keeps the latest step for each listing.
- **Alerts on age:** warn when a listing has been at one step for more than 15 minutes.

Distributed tracing with a shared trace id also works well. The **Distributed Tracing** topic explains how traces follow work across services.

---

## 9. When Not to Use a Routing Slip

A routing slip is a good fit for linear pipelines. It struggles in other shapes.

| Need | Better Choice |
|---|---|
| Many branches based on results | Orchestrator or workflow engine |
| Steps that run in parallel | Scatter gather or a workflow engine |
| Long waits for humans lasting days | Workflow engine with durable timers |
| Full central view of every run | Orchestrator |
| Simple fixed two step flow | A direct call or one queue |

The **Scatter-Gather and Aggregator** topic covers parallel steps.

---

## 10. A Worked Example

Here is the Ambala marketplace after the change.

> 💡 **Dry Run**
> 
> - **Volume:** about 3,000 listings a day.
> - **Mix:** about 55 percent individual cars and 35 percent dealer cars and 10 percent commercial vehicles.
> - **Before:** every listing ran every check in the central service and took about 9 minutes.
> - **Dealer slip:** photos then price. Dealer listings now go live in about 2 minutes.
> - **Individual slip:** photos then RC then fines then price in about 5 minutes.
> - **Truck slip:** adds permit and fitness checks and takes about 8 minutes.
> - **Average:** about 0.35 times 2 plus 0.55 times 5 plus 0.10 times 8 which is about 4.3 minutes.
> - **Dynamic step:** about 6 percent of RC checks find an active loan and get an extra NOC step from the bank.
> - **New rule:** after floods in another state a flood damage check was added for cars registered there. It took one new service and one slip rule with no change to other steps.

| Measure | Central Service | Routing Slip |
|---|---|---|
| Average time to go live | About 9 minutes | About 4.3 minutes |
| Dealer listings | About 9 minutes | About 2 minutes |
| Adding a new check | Change and redeploy the central service | One new service and one rule |
| Where routing rules live | Spread across 40 rules | One slip builder |

---

## 11. Real World Examples

Several frameworks support routing slips directly.

| Tool | Support |
|---|---|
| MassTransit Courier | Routing slips with activities and compensation for .NET |
| Apache Camel | A routing slip component that reads steps from a header |
| Spring Integration | A routing slip feature for message flows |
| Document approval systems | Files carry an approval chain decided at submission |
| Insurance claim pipelines | Claims carry a list of checks based on claim type |

---

## 12. Common Mistakes

These mistakes make routing slips fragile.

- **Steps that know the next step:** hard coded forwarding defeats the pattern.
- **Routing rules spread across steps:** the slip builder should own them.
- **No error address:** failed messages disappear.
- **No compensation for side effects:** fees stay charged after a rejected listing.
- **Unprotected slips:** a bug or attacker can skip mandatory checks.
- **No tracking:** nobody can tell where a message is stuck.
- **Forcing branching logic into slips:** use a workflow engine for complex flows.

---

## 13. Questions Interviewers Ask

Routing slips appear in integration and pipeline design questions.

- **What is a routing slip?** A list of steps carried in the message that each step follows to forward it.
- **Who decides the route?** A slip builder decides once at the start.
- **How is it different from orchestration?** No central coordinator after each step.
- **How is it different from choreography?** The route is explicit and decided in one place.
- **How do you handle failures?** Error address and retries and compensation in reverse order.
- **Can the route change midway?** Steps may add steps but must not remove mandatory ones.
- **How do you track progress?** Activity log plus tracking events with a correlation id.
- **When is it a poor fit?** Heavy branching or parallel steps or long human waits.

> **Golden Rule**
> 
> Decide the route once and let the message carry it. Keep every step unaware of its neighbours and keep all routing rules in the slip builder.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Routing slip | Steps listed inside the message |
| Slip builder | Decides the route once |
| Step | Works then forwards to next address |
| Header | Slip and activity log live here |
| Rules | All in the slip builder |
| Errors | Error address and dead letter queue |
| Compensation | Undo completed steps in reverse |
| Dynamic steps | Add allowed and remove mandatory never |
| Tracking | Correlation id and tracking events |
| Versus orchestration | No central hub after each step |
| Versus choreography | Route is explicit |
| Poor fit | Branching and parallel and long waits |
