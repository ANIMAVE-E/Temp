# Event Analytics

*Master High Level Design › Big Data Processing*

Source: https://algorithmxlr8.io/hld/event-analytics

A vegetable delivery app in Jamnagar has 30 lakh installs and about 1 lakh people using it each day. Sales had flattened and the founder asked a simple question. Where do people give up before they pay?

Nobody could answer. The orders database knew who had paid but not who had tried and failed. Developers had added logging over the years with no plan. One screen sent checkoutStart and another sent checkout_started and an old version sent CheckoutStarted. Some buttons sent click_btn2. An analyst spent two days joining log files with SQL and the numbers changed every time someone reran the query.

The team designed this properly. They wrote a short list of 40 named events with agreed fields. A small SDK in the app sends them in batches to a collector and they land in a column store. The funnel that took two days now loads in about a second. The first chart showed half of all checkouts failing at payment. Splitting that step by phone type showed the failure sat almost entirely on Android 9 where a UPI screen would not open. A two line fix brought about 1,800 extra orders a day.

![An app SDK batches events to a collector API that checks the plan then Kafka then a step that enriches and removes repeats then a ClickHouse event table that powers funnels and retention charts](../images/event-analytics/overview.png)

*Events flow from the app to a store built for analysis*

This topic explains **event analytics**. You will learn how to design events and collect them reliably from phones and servers. You will also learn how to link anonymous visitors to known users and how to store billions of events. Finally you will see how funnels and retention work and how to respect user privacy.

---

## 1. What Is Event Analytics?

Event analytics records what users do as a stream of small facts and then studies those facts. Each **event** says that someone did something at a certain moment such as viewed a product or tapped pay.

A normal database stores the current state. It knows that an order is paid. It usually forgets the eleven steps a person took on the way and it knows nothing about the 40 people who left without buying. Events keep that whole story.

> 💡 **Think of a Sales Register and a Floor Manager**
> 
> A shop's sales register lists what was sold. It cannot tell you that 30 people picked up a shirt and put it down or that most walked out after seeing the long billing queue.
> 
> A good floor manager notes where people walk and stop and leave. Those notes explain why the register shows what it shows.
> 
> **Your database is the register and event analytics is the floor manager.**

### 1.1 How Events Differ From Logs and Metrics

| Data | Question It Answers | Example |
|---|---|---|
| Database row | What is true now? | Order 77 is paid |
| Event | What did a person do? | User 5521 tapped pay |
| Log line | What did the code do? | Payment client timed out |
| Metric | How is the system doing? | 2 percent of calls failed |

---

## 2. Designing Events

The quality of analysis depends on how events are named and shaped. Fixing this later is very hard because old data cannot be recollected.

### 2.1 Parts of an Event

| Field | Purpose | Example |
|---|---|---|
| event_id | Unique id to drop repeats | A UUID |
| name | What happened | checkout_started |
| user_id or anonymous_id | Who did it | 5521 or a91 |
| timestamp | When it happened on the device | 2026-10-31 19:04:11 |
| received_at | When the server got it | 2026-10-31 19:04:14 |
| session_id | Groups one visit | s-882 |
| properties | Details of this action | cart_value 320 |
| context | App version and device and network | Android 9 and 4G |

### 2.2 Naming

Choose one style and hold to it. A common form is object then action in past tense such as cart_viewed and payment_failed. Avoid names tied to the screen such as click_btn2 because the screen will change and nobody will remember what the button did.

### 2.3 The Tracking Plan

A **tracking plan** is a shared document that lists every event with its fields and owner. It works like an API contract for analytics. Start with the questions you want to answer and work backwards to the events you need. Forty well chosen events beat four hundred random ones.

Keep the plan in code when you can. A schema can then reject a wrong event during app testing or mark it at the collector. The **Data Lineage and Data Quality** topic explains why checks at the source matter.

---

## 3. Collecting Events

Phones are a difficult place to collect data from. Networks drop and users close apps and battery matters.

### 3.1 The SDK

- **Queue on disk:** events are saved first so that a crash loses little.
- **Send in batches:** every 30 seconds or 20 events to save battery and data.
- **Retry with backoff:** keep events until the server confirms them.
- **Add an event id:** a retried batch can then be recognised.
- **Stay out of the way:** analytics must never slow or crash the app.

### 3.2 Client and Server Events

| Source | Strength | Weakness | Use For |
|---|---|---|---|
| Client | Sees taps and screens | Blocked by ad blockers and lost offline | User behaviour |
| Server | Reliable and hard to fake | Cannot see what the user saw | Orders and payments |

Client data can undercount by 10 percent or more on the web because of ad blockers. So events that involve money must come from the server. Compare the two sources from time to time as a health check.

### 3.3 Time

Phone clocks can be wrong by hours. Store both the device time and the server time. A common correction is to compare the device clock with the server clock when a batch is sent and adjust every event in that batch by the difference. The **Clock Skew** topic explains why clocks drift. Offline events may arrive days late so reports must allow for that. The **Windowing and Aggregation** topic covers late data.

---

## 4. The Pipeline

Most systems share the same shape.

1. **Collector:** a simple and highly available API that accepts batches and replies quickly.
2. **Log:** Kafka holds events so that a slow store loses nothing during a spike.
3. **Validation:** bad events go to a separate topic for review.
4. **Enrichment:** add city from the IP address and details from the app version.
5. **Removing repeats:** keep recent event ids and skip any seen before.
6. **Storage:** load in batches into a column store and raw files into object storage.

Keep the raw events in cheap storage for good. A new question or a bug fix may need a full replay. The **OLTP vs OLAP** topic explains why analytics needs a column store.

---

## 5. Knowing Who Is Who

A person may browse for a week without logging in. They might use a phone and a laptop too. Linking those visits into one person is called **identity resolution**.

![The app sends viewed product and added to cart as anonymous a91 then logged in as user 5521 and the collector links a91 to user 5521 in the identity map then paid arrives as user 5521 so queries treat them as one person](../images/event-analytics/identity.png)

*Anonymous activity joins a known user at login*

- **Anonymous id:** created at first launch and kept on the device.
- **User id:** assigned at login or signup.
- **Alias:** at login record that the two ids belong to one person.
- **Shared devices:** on logout create a fresh anonymous id so that two people do not merge.

The merge can happen at query time through a mapping table or by rewriting ids in a nightly job. Query time merging keeps history correct when a late link arrives. Rewriting makes queries faster.

---

## 6. Storing Billions of Events

One wide table works surprisingly well.

| Choice | Good Practice | Reason |
|---|---|---|
| Engine | ClickHouse or BigQuery or Pinot | Column storage fits scans |
| Partition | By day | Most queries cover recent dates |
| Sort key | Event name then user then time | Fast funnels and filters |
| Properties | Common fields as columns and the rest as JSON | Speed with flexibility |
| Retention | Hot for 90 days and raw files for years | Controls cost |

### 6.1 Sample by User

At huge scale teams analyse a sample. Never sample random events because each person's journey would be full of holes and funnels would give wrong answers. Hash the user id and keep 10 percent of users with all of their events. Results stay correct when scaled up. Amplitude and others call this **user based sampling**.

---

## 7. Core Analyses

A few question shapes cover most product work.

### 7.1 Funnels

A **funnel** counts how many people complete a series of steps in order within a time limit.

![A funnel chart where 100,000 people opened the app and 62,000 viewed a product and 31,000 added to cart and 18,000 started checkout and 9,000 paid](../images/event-analytics/funnel.png)

*Each step shows where people leave*

A funnel query must follow each user through time so a plain group by is not enough. ClickHouse offers a windowFunnel function for such queries. Always state the conversion window such as within one day. Compare steps rather than only the total. Here half of those who began checkout never paid and that step deserves the first look.

### 7.2 Retention

**Retention** asks how many people come back. People who joined in one week form a **cohort** and you follow them over time.

| Joined In | Week 0 | Week 1 | Week 2 | Week 4 |
|---|---|---|---|---|
| 1 September | 100% | 42% | 31% | 24% |
| 8 September | 100% | 44% | 33% | 26% |
| 15 September | 100% | 51% | 39% | 32% |

A curve that flattens means the product has found people who stay. A curve that falls to zero means growth is only filling a leaking bucket. The cohort from 15 September did better after a new onboarding screen.

### 7.3 Segmentation and Paths

**Segmentation** splits a number by a property such as city or phone or plan. It found the Android 9 bug. **Path analysis** shows what people did before or after a step such as where users go after a failed payment.

### 7.4 Experiments

A/B tests depend on events. An exposure event records which version a person saw and later events show what they did. Compare the two groups only after enough people have taken part. Stopping as soon as a result looks good produces false wins.

---

## 8. Privacy

Event data describes real people so treat it with care.

- **Ask first:** India's DPDP Act and Europe's GDPR require a lawful basis and often consent.
- **Collect less:** a cart value is useful and a full address is not.
- **Keep personal data out:** never put emails or phone numbers in properties.
- **Support deletion:** a user's events must be removable on request.
- **Limit retention:** delete raw events after an agreed time.
- **Limit access:** not every employee should see user level data.

Deleting from a column store is slow so run such jobs in batches. The **Data Masking and PII Protection** topic shows how to hide sensitive fields.

---

## 9. Build or Buy

Few teams should build all of this at the start.

| Option | Examples | Good For |
|---|---|---|
| Hosted product analytics | Mixpanel and Amplitude | Fast start with charts ready |
| Open source | PostHog | Self hosting and control of data |
| Free web analytics | Google Analytics 4 | Simple websites |
| Event routing | Segment and RudderStack | One SDK feeding many tools |
| Own pipeline | Snowplow or Kafka with ClickHouse | Large scale and full ownership |

Hosted tools charge by event or by user and bills grow quickly with success. A common path is to begin with a hosted tool and keep raw events in your own warehouse from day one. That leaves the door open to move later.

---

## 10. A Worked Example

Here is the Jamnagar system in numbers.

> 💡 **Dry Run**
> 
> - **Volume:** 1 lakh people a day and 60 events each is 60 lakh events a day.
> - **Rate:** about 70 events a second on average and about 280 at the evening peak.
> - **Raw size:** 400 bytes each is 2.4 GB a day.
> - **Stored size:** about 10 times compression leaves 240 MB a day or about 88 GB a year.
> - **Hardware:** one small ClickHouse server handles this for about ₹15,000 a month.
> - **Funnel:** 18,000 people started checkout and 9,000 paid.
> - **Segment:** Android 9 is 20 percent of checkouts at 11 percent success. All other phones sit at 60 percent.
> - **Check:** 3,600 at 11 percent is about 400 and 14,400 at 60 percent is about 8,640. That gives roughly 9,000 paid.
> - **Fix:** Android 9 reaches 60 percent which adds about 1,800 orders a day.
> - **Value:** at ₹320 per order that is about ₹5.8 lakh a day.

| Measure | Ad Hoc Logs | Event Analytics |
|---|---|---|
| Time to build a funnel | Two days | About a second |
| Names for one action | Three or more | One |
| Trust in the numbers | Change on each run | Same every time |
| Payment bug found | Never | In the first week |
| Monthly cost | Analyst time | About ₹15,000 |

---

## 11. Real World Examples

Event data drives many well known products.

| Company | Use |
|---|---|
| Facebook | Found that new users who reached a certain number of friends tended to stay |
| Duolingo | Studies streaks and retention through constant experiments |
| Netflix | Tests artwork and layouts with viewing events |
| PostHog | Built its open source product analytics on ClickHouse |
| Uber | Ingests huge event volumes for product and marketing analysis |

---

## 12. Common Mistakes

These mistakes make analytics data untrustworthy.

- **No tracking plan:** names drift and nobody trusts the charts.
- **Tracking everything:** cost rises and the useful events get buried.
- **Money events from the client:** ad blockers and offline phones undercount.
- **Sampling events instead of users:** journeys break apart.
- **Trusting device time alone:** wrong clocks scramble the order of steps.
- **No event id:** retries inflate every count.
- **Merging people on shared phones:** two users become one.
- **Personal data in properties:** a privacy risk that is hard to clean up.

---

## 13. Questions Interviewers Ask

These questions appear in designs for analytics platforms.

- **How would you design an analytics pipeline?** SDK batches then a collector then Kafka then enrichment then a column store.
- **How do you avoid duplicates?** Give each event a unique id and remove repeats in the pipeline.
- **Why store events in a column store?** Queries scan a few columns across billions of rows.
- **What is a funnel?** The count of people who finish ordered steps within a time limit.
- **What is retention?** The share of a cohort that returns over time.
- **How do you sample correctly?** Sample users and keep all their events.
- **How do you link anonymous and known users?** Record an alias at login in an identity map.
- **Which events must come from the server?** Anything involving money.

> **Golden Rule**
> 
> Decide your questions first and name your events second. A short clean list of events beats a mountain of logs that nobody trusts.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Event | A small fact about what someone did |
| Tracking plan | Agreed list of events and fields |
| Naming | Object then action in past tense |
| SDK | Disk queue and batches and retries |
| Source | Server events for money |
| Time | Keep device and server time |
| Pipeline | Collector and Kafka and column store |
| Identity | Alias at login |
| Sampling | By user and never by event |
| Funnel | Ordered steps in a time limit |
| Retention | Cohorts over time |
| Privacy | Collect less and support deletion |
