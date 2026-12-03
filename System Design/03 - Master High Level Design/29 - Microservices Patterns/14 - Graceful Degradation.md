# Graceful Degradation

*Master High Level Design › Microservices Patterns*

Source: https://algorithmxlr8.io/hld/graceful-degradation

A food delivery app based in Gorakhpur serves 40 cities in North India. On New Year's Eve at 8 PM orders peaked at about 900 a minute. The home screen shows restaurants and offers and a section called Picks for You that comes from a recommendation service.

That night the recommendation service slowed down because its feature store ran out of memory. Calls that normally took 80 ms began to take 9 seconds. The home service had no short timeout and waited for each one. Its threads filled up within minutes. The home screen stopped loading for everyone and orders fell to almost zero for 35 minutes. About 31,500 orders were lost on the busiest night of the year.

Nothing was wrong with restaurants or menus or payments. A small optional section had taken down the whole app. Nobody needs personal suggestions to order a biryani. After that night the team decided that an optional feature must never be able to stop a critical one. When the recommendation service failed again in March most users saw a list of popular restaurants and never knew anything had gone wrong.

![A home screen request reaches the home service which calls the critical restaurant list and the important offers and optional recommendations which are down so it falls back to a cached popular list for the city](../images/graceful-degradation/overview.png)

*An optional feature fails and the rest of the screen keeps working*

This topic explains **graceful degradation**. You will learn how to rank features and what kinds of fallback you can use. You will also learn how to drop low priority traffic during overload and how to switch modes safely. Finally you will see why a fallback that is never tested can be more dangerous than having none.

---

## 1. What Is Graceful Degradation?

Graceful degradation means a system keeps its most important functions working when some parts fail or when load is too high. It gives up less important features or quality instead of failing completely. The user gets a reduced experience and not an error page.

The opposite is **catastrophic failure** where one small problem stops everything. Large systems always have something broken somewhere. So the real question is not whether parts will fail but how much the user will notice.

> 💡 **Think of a Home Inverter During a Power Cut**
> 
> When the power goes in summer the inverter takes over. It cannot run everything. So the fans and lights and the WiFi router stay on while the AC and the geyser stay off.
> 
> The family is less comfortable but life goes on. If the house tried to run everything on the inverter the battery would trip and everything would go dark.
> 
> **A well designed system behaves like that house. It knows which loads matter most and it switches off the rest before the whole thing trips.**

---

## 2. Why Small Failures Become Big Ones

In a service based system one request depends on many others. A failure rarely stays where it starts unless you design for that.

- **Slow is worse than down:** a dead service fails fast while a slow one holds threads and connections.
- **Resources run out:** callers wait and their thread pools fill up so they stop serving healthy work too.
- **Retries add load:** clients repeat failed calls just when the system can handle the least.
- **Failure spreads upward:** this chain is called a cascading failure.

Graceful degradation breaks the chain. It decides ahead of time what to do when a dependency cannot answer so that the caller stays healthy. It works closely with the **Circuit Breaker Pattern** and the **Bulkhead Pattern** which limit how far trouble can spread.

---

## 3. Ranking Features

You cannot degrade well without first deciding what matters. This is a business decision and not only an engineering one. Sit with product owners and sort every feature into tiers.

| Tier | Meaning | Food App Examples | When It Fails |
|---|---|---|---|
| Critical | The reason users came | Search and menu and cart and payment | Page the on call engineer |
| Important | Adds real value | Offers and delivery time estimates | Show a safe default |
| Optional | Pleasant extras | Recommendations and reviews and badges | Hide or replace silently |
| Background | Users never see it | Analytics and logging pipelines | Drop or delay |

Then map each critical user journey to the services it needs. If placing an order calls the reviews service then you have found a hidden dependency. Remove it or make it optional with a short timeout.

Write the result down as a table that lists each dependency and what happens without it. Reviewing that table often reveals surprising links before they cause an outage.

---

## 4. Ways to Degrade

There are many ways to give users something useful when the full answer is not available.

| Technique | What It Does | Example |
|---|---|---|
| Cached data | Serve an older copy | Yesterday's restaurant ratings |
| Default value | Use a safe fixed answer | Delivery in about 40 minutes |
| Simpler algorithm | Use a cheaper method | Popular items instead of personal picks |
| Hide the feature | Remove that section quietly | No reviews on the page |
| Read only mode | Allow viewing but not changes | Browse orders while writes are paused |
| Queue for later | Accept work and finish it afterwards | Save a review and publish it later |
| Lower quality | Send less data | Smaller images or 480p video |
| Reduced limits | Serve less for each user | Show 20 results instead of 100 |

### 4.1 Falling Back in Practice

A fallback needs a short timeout so the caller does not wait for a service that is already in trouble.

![The app opens the home screen and the home service asks recommendations for picks for user 901 and waits at most 150 ms and gets no reply so it uses the cached popular list and marks the section as degraded and returns a full home screen so the user can still order](../images/graceful-degradation/fallback.png)

*A short timeout and a cached answer keep the screen working*

After repeated failures a circuit breaker stops calling the service at all and uses the fallback straight away. That protects the caller and also gives the struggling service room to recover.

### 4.2 Choosing Honest Fallbacks

Some answers must never be guessed. A cached stock count may sell an item that is gone. A default payment approval would be a disaster. Ask what harm a wrong answer can do and choose one of these three responses.

- **Safe to guess:** recommendations and delivery estimates can use a fixed answer.
- **Safe if stale:** menus and prices can be a little old if the final price is checked at payment.
- **Never guess:** payments and balances must fail clearly and let the user try again.

---

## 5. Shedding Load

Degradation also applies when nothing is broken but traffic is above capacity. If a server accepts everything it slows down for everyone and may collapse. **Load shedding** means rejecting some work early so the rest can succeed.

![During overload payments and placing orders are served at 100 percent while menu browsing is at 90 percent and recommendations at 30 percent and analytics events at 0 percent](../images/graceful-degradation/shedding.png)

*Low priority traffic is dropped first during overload*

### 5.1 Priority Based Shedding

Tag every request with a priority at the edge. Services then drop the lowest priority first when CPU or queue length crosses a limit. Google uses criticality labels that travel with each request and Netflix prioritises playback over background traffic in its gateway.

- **Reject early:** dropping a request at the door costs far less than doing half the work.
- **Return 429 or 503:** with a Retry-After header so clients wait.
- **Use LIFO for queues under stress:** the newest request still has a waiting user while the oldest may have given up.
- **Drop work past its deadline:** pass the deadline along each call and skip work nobody will read.

The **Rate Limiting** and **Backpressure Handling** topics cover related controls. Rate limits protect against one noisy client while shedding protects the whole service.

---

## 6. Switching Modes Safely

A system needs a way to enter and leave a degraded mode.

| Trigger | How It Works | Good For |
|---|---|---|
| Timeout | Each call gives up quickly | Every remote call |
| Circuit breaker | Trips automatically after failures | A failing dependency |
| Load signal | Sheds when CPU or queue depth is high | Traffic spikes |
| Feature flag | An engineer flips a kill switch | Planned peaks and incidents |
| Brownout | Optional content is served to fewer users as load rises | Smooth control near the limit |

Kill switches are simple and powerful. Before a big match Disney+ Hotstar has described turning off non essential features such as personalisation so that core video keeps flowing. The team knows exactly what each switch does because it was prepared and tested in advance.

### 6.1 Recovering Without a Second Failure

Recovery can cause its own outage. When a service comes back every waiting client hits it at once. Bring it back gradually. A circuit breaker sends a few trial calls first. Flags should move from 1 percent to 10 percent and upward. Empty caches should be warmed before full traffic returns.

---

## 7. Testing Fallbacks

A fallback that never runs in normal life is a code path nobody trusts. Amazon has written about avoiding fallback paths in distributed systems for this reason. A rarely used path may fail or may add a sudden new load at the worst moment.

### 7.1 Make the Fallback Part of Normal Work

- **Prefer an always running path:** keep the cache filled by a background job all day rather than building it during a failure.
- **Keep it cheap:** a fallback that hits the main database can overload it during an incident.
- **Avoid new dependencies:** a fallback must not need a service that fails along with the original.
- **Exercise it daily:** send a small share of real traffic through the fallback so bugs appear early.
- **Test on purpose:** run game days that turn dependencies off. The **Chaos Engineering and Fault Injection** topic shows how.

### 7.2 Watch Degraded Mode

Degradation can hide real problems. If users are happy nobody may notice that a service has been down for three days. Count how often each fallback runs and alert on it. Track it separately in dashboards and in your error budget. The app may look fine while the business loses value from those missing features.

---

## 8. A Worked Example

Here is the Gorakhpur app before and after the change.

> 💡 **Dry Run**
> 
> - **Peak orders:** 900 a minute at about ₹350 each is about ₹3.15 lakh a minute.
> - **Home traffic:** about 6,000 home screens per second across 20 servers with 200 threads each. That is 4,000 threads.
> - **The failure:** when each call waits 9 seconds capacity falls to 4,000 divided by 9 which is about 444 requests per second. Demand is 6,000 so nearly everything times out.
> - **Cost of that night:** 35 minutes at 900 orders a minute is 31,500 orders or about ₹1.1 crore in order value.
> - **The new timeout:** 150 ms for recommendations. Normal calls take 80 ms so healthy requests are not affected.
> - **The fallback:** a popular list for each city that a background job refreshes every 5 minutes into Redis. A lookup takes about 2 ms.
> - **The breaker:** it opens after half of calls fail within 10 seconds. After that the home screen skips the call and loads in about 300 ms.
> - **The next incident:** recommendations fail for 40 minutes in March. Orders dip by about 3 percent because popular lists convert a little less well.
> - **Load shedding:** at 140 percent of capacity analytics and recommendations are dropped first and payments stay at 100 percent.

| Measure | No Degradation Plan | With a Plan |
|---|---|---|
| Effect of the recommendation failure | Whole app down | One section replaced |
| Orders during the incident | Close to zero | About 97 percent of normal |
| Home screen time | Timeouts | About 300 ms |
| Who noticed | Every user | Only the on call team |
| Order value lost | About ₹1.1 crore | About ₹3.8 lakh |

---

## 9. Real World Examples

Large products plan for this openly.

| Company | How It Degrades |
|---|---|
| Netflix | Shows popular titles when personalised rows fail and keeps playback as the top priority |
| Disney+ Hotstar | Turns off non essential features during peak cricket traffic |
| Google | Tags requests with criticality so that the most important traffic survives overload |
| Amazon | Sets strict time budgets for each widget on a product page and leaves out slow ones |
| YouTube | Lowers video quality when the network or the system is under pressure |

---

## 10. Comparing With Related Ideas

Several resilience ideas sit close together.

| Idea | What It Does | How It Relates |
|---|---|---|
| Fault tolerance | Keeps full service despite failures | Graceful degradation accepts reduced service |
| Failover | Moves work to a healthy copy | Tried first and degradation covers what remains |
| Circuit breaker | Stops calls to a failing service | Triggers the fallback |
| Bulkhead | Separates resources between callers | Stops one failure from using everything |
| Load shedding | Rejects work during overload | One form of degradation |
| Rate limiting | Caps each client | Fairness rather than survival |

---

## 11. Strengths and Limits

Degradation is valuable but it takes real work to do well.

| Strengths | Limits |
|---|---|
| Users stay productive during failures | Every feature needs a planned fallback |
| Small failures stay small | More code paths to build and test |
| Time to fix without panic | Stale or default data can mislead users |
| Revenue keeps flowing | Hidden failures can last too long |
| Capacity can be stretched at peaks | Business must agree on feature priorities |

---

## 12. Common Mistakes

These mistakes leave a system fragile even when a plan exists on paper.

- **No timeouts:** the fallback never runs because the caller keeps waiting.
- **Treating every feature as critical:** if nothing can be dropped then everything falls together.
- **Untested fallbacks:** the first real use happens during an outage and it fails.
- **Fallbacks that hit the main database:** an expensive backup path finishes off a struggling system.
- **Faking important answers:** showing a wrong balance is worse than showing an error.
- **Hidden degraded mode:** nobody notices the service has been broken for days.
- **Recovering all at once:** returning traffic knocks the service down again.

---

## 13. Questions Interviewers Ask

Graceful degradation comes up whenever a design must stay available at scale. These answers cover the usual follow ups.

- **What is graceful degradation?** Keeping core functions working with reduced features or quality when parts fail or load is too high.
- **What would you do if this dependency fails?** Use a short timeout and a circuit breaker and then a cached or default answer.
- **What is load shedding?** Rejecting low priority work early so that important work succeeds during overload.
- **Which features can you degrade?** Rank them by business value and protect only the critical user journeys.
- **Is a cached answer always safe?** No. Payments and balances should fail clearly instead of guessing.
- **What is the risk of fallbacks?** Rarely tested paths can fail or add new load at the worst moment.
- **How do you recover?** Gradually with trial calls and flag rollouts and warmed caches.

> **Golden Rule**
> 
> Decide today what your system will give up tomorrow. Protect the critical journey and test every fallback before an outage does it for you.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Reduced service instead of total failure |
| First step | Rank features into tiers |
| Fallbacks | Cached data or defaults or a simpler method or hiding |
| Timeouts | Short so the caller stays healthy |
| Circuit breaker | Skips a failing call |
| Load shedding | Drop low priority work early |
| Priority | Tag requests at the edge |
| Kill switch | Planned flags for peaks |
| Never guess | Payments and balances |
| Fallback risk | Untested paths fail when needed |
| Monitoring | Alert on fallback usage |
| Recovery | Bring traffic back slowly |
