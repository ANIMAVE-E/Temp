# Functional vs Non-Functional Requirements

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/functional-vs-non-functional-requirements

It is a Friday morning in Bengaluru and a small team has just launched a movie ticket app. A big new film releases today and the team has built every feature on its list. Users can search shows and pick seats and pay with UPI. Every feature passed testing.

At 10 am bookings open and 40,000 fans arrive in the same minute. The seat map takes nine seconds to load. Two people pay for seat F12 and both get a ticket. The payment page times out and some fans are charged with no booking to show for it. By noon the app is trending for the wrong reasons.

The feature list was complete. What was missing was a second list that said how fast and how reliable and how correct those features had to be when everyone arrived at once.

![A product idea splits into functional requirements about what the app does and non functional requirements about how well it does it and both feed the architecture](../images/functional-vs-non-functional-requirements/overview.png)

*Two lists that together shape the design*

**Functional and non functional requirements** separate what a system must do from how well it must do it. This topic shows how to tell them apart and how to turn vague goals like fast and always up into numbers that shape the design.

---

## 1. What Are Functional Requirements?

A functional requirement describes a behaviour of the system. It says what a user or another system can do and what result they get back. If you remove one the product is missing a feature.

For the movie app they look like this.

- **Search:** users can search shows by city and film and date.
- **Seat map:** users can see which seats are free for a show.
- **Booking:** users can hold a seat for 10 minutes and pay for it.
- **Ticket:** users get a ticket with a QR code after payment.
- **Cancel:** users can cancel a booking up to 2 hours before the show.

Each line can be tested with a simple yes or no. Can a user cancel a ticket? Either the button works or it does not.

---

## 2. What Are Non Functional Requirements?

A non functional requirement describes a quality of the system. It does not add a new feature. It says how well the existing features must work under real conditions such as peak traffic or a crashed server.

People also call them quality attributes or the ilities because many names end that way such as scalability and availability.

- **Speed:** the seat map loads within 300 ms for 99% of requests.
- **Scale:** the system serves 40,000 users who open the app in the same minute.
- **Availability:** booking works 99.95% of the time each month.
- **Correctness:** one seat is never sold to two people.
- **Durability:** a confirmed payment is never lost even if a server crashes.

> 💡 **Think of a Restaurant**
> 
> A restaurant menu lists what you can order. Paneer tikka and dal and butter naan. That menu is the functional list.
> 
> You also expect the food within 20 minutes and a clean kitchen and room for 80 guests on a Saturday night. None of these are dishes. They are promises about how the restaurant serves every dish.
> 
> **Functional requirements are the menu. Non functional requirements are the speed and hygiene and capacity that decide whether anyone comes back.**

---

## 3. How to Tell Them Apart

Most statements are easy to sort. A few are tricky. Ask these three questions.

1. **Is it a feature or a quality?** A feature is something a user does. A quality is a standard across features.
2. **Can one click test it?** A functional requirement passes or fails on a single try. A non functional one needs heavy load or long time or a deliberate failure to check.
3. **Does the feature still exist if this fails?** If search is slow the search feature still exists. So speed is non functional.

| Statement | Type | Why |
|---|---|---|
| Users can share a ticket on WhatsApp | Functional | A new action the user can take |
| Shared links open in under 1 second | Non functional | A speed target on an existing action |
| Users log in with an OTP | Functional | Describes how login behaves |
| Passwords are stored as salted hashes | Non functional | A security standard with no visible feature |
| Admins can export a sales report | Functional | A new action for one kind of user |
| The report covers 1 crore bookings in under 2 minutes | Non functional | A scale and speed target |
| Data of Indian users stays in India | Non functional | A compliance rule on where data lives |

Notice that every non functional line attaches to a functional one. Requirements come in pairs. First write the feature and then ask how fast and how big and how safe it must be.

### 3.1 Constraints

Some requirements are neither features nor qualities. They are fixed limits you must live with such as a budget of ₹2 lakh a month or a rule to use the company's existing PostgreSQL. These are constraints and teams list them next to the non functional requirements.

---

## 4. Common Non Functional Categories

You do not need every quality for every system. Pick the four or five that matter most for the product. This table shows the usual ones.

| Category | Question It Answers | Example Target |
|---|---|---|
| [Performance](/hld/topic/latency-throughput-bandwidth) | How fast is one request and how many per second? | 99% of searches under 200 ms |
| [Scalability](/hld/topic/scalability) | How much growth can it absorb? | 10 times normal traffic on release day |
| [Availability](/hld/topic/availability) | How often is it usable? | 99.95% per month |
| Reliability | Does it keep giving correct results? | No double booked seats |
| Durability | Is saved data ever lost? | Zero loss of confirmed payments |
| [Consistency](/hld/topic/consistency-models) | Do all users see the same data? | Seat status matches for everyone within 1 second |
| Security | Who can do what and is data protected? | Card numbers never stored on our servers |
| Maintainability | How easily can the team change it? | A bug fix reaches production within 30 minutes |
| [Cost](/hld/topic/cost-vs-performance-tradeoffs) | What does it cost to run? | Under ₹3 lakh a month |
| Observability | Can we see what is going wrong? | Alert within 2 minutes of an error spike |

---

## 5. Turning Vague Words Into Numbers

Clients and product managers speak in vague words. They say the app must be fast and always up and able to handle lots of users. Nobody can design for these words or test them. Your job is to turn each one into a number.

### 5.1 The Shape of a Good Target

A measurable requirement has four parts.

1. **Metric:** what you measure such as response time or error rate.
2. **Number:** the target value such as 300 ms or 99.9%.
3. **Percentile or window:** which share of requests and over what period such as 99% of requests over a month. Averages hide slow users so targets use percentiles. [Latency Percentiles and Tail Latency](/hld/topic/latency-percentiles-and-tail-latency) explains why.
4. **Condition:** the load at which the target must hold such as 2,000 requests per second.

![The vague word fast becomes a testable requirement by picking a metric then a number then a percentile and then a load](../images/functional-vs-non-functional-requirements/vague.png)

*From a vague word to a testable target*

So fast becomes this. 99% of seat map requests finish under 300 ms at 2,000 requests per second. Now an engineer can build for it and a load test can prove it.

### 5.2 Common Translations

| Vague Word | Measurable Target | How You Check It |
|---|---|---|
| Fast | 99% of requests under 300 ms at peak | Load test and latency dashboards |
| Always up | 99.95% availability per month | Uptime monitoring |
| Lots of users | 40,000 concurrent users and 500 bookings per second | Load test above the expected peak |
| Never lose data | Zero loss of confirmed writes after a crash | Kill a server during a test |
| Real time | Seat status updates on screen within 1 second | Measure time from write to screen |
| Secure | Only the owner can open a ticket and all traffic uses HTTPS | Security review and penetration test |

Availability numbers look close but differ a lot. A 30 day month has 43,200 minutes. At 99.9% the system may be down for about 43 minutes a month. At 99.99% it gets only about 4 minutes. Each extra nine costs far more. The [Availability](/hld/topic/availability) topic covers how teams reach these numbers and [SLOs and SLAs](/hld/topic/slos-slis-slas) covers how a target becomes a formal promise.

---

## 6. A Worked Example

The founder of the movie app gives one sentence. The app must be fast and must never go down on release day and must never double book a seat. Let us turn that into requirements.

> 💡 **Dry Run**
> 
> - **Find the vague words:** fast and never go down and never double book.
> - **Get the scale:** on a big release 40,000 users arrive in the first minute. That is 40,000 ÷ 60 which is about 670 users per second.
> - **Estimate requests:** each user loads the seat map about 3 times. So seat map traffic peaks near 670 × 3 which is about 2,000 requests per second.
> - **Fix fast:** 99% of seat map loads finish under 300 ms at 2,000 requests per second.
> - **Fix never go down:** never is not a number. The team agrees on 99.95% per month for booking. That allows 43,200 × 0.0005 which is about 22 minutes of downtime a month.
> - **Fix never double book:** this one stays absolute. A seat is sold to at most one person even when a server fails halfway.
> - **Result:** two numbers and one hard rule replace three vague words.

---

## 7. How Requirements Shape the Design

Two systems with the same feature list can look completely different. The non functional list decides the architecture.

- **College fest app:** 500 users a day and a few minutes of downtime is fine. One server and one database are enough.
- **National release app:** 40,000 users a minute and 99.95% availability and no double booking. Now you need many servers behind a load balancer and a cache for the seat map and a database that locks seats safely.

![The movie booking app where each part carries the requirement that put it there: a load balancer and app servers for huge traffic and a seat map cache for low latency and a primary database with transactions for no double booking and a replica in a second zone for high availability and backups so no data is lost](../images/functional-vs-non-functional-requirements/architecture.png)

*Each requirement puts a part into the design*

| Requirement | Typical Design Choice |
|---|---|
| Low read latency | Cache hot data close to users |
| High availability | Run copies in more than one zone |
| Huge traffic | Add servers horizontally and spread the load |
| No double booking | Transactions and locks on one source of truth |
| Never lose writes | Replicate data and take regular backups |
| Spiky traffic | Queue the work and add servers automatically |

High availability starts with removing every [Single Point of Failure](/hld/topic/single-point-of-failure). No double booking usually leans on [ACID Transactions](/hld/topic/acid-transactions). Each row has its own topic later in the course.

Every box in a good design should trace back to a requirement. If you cannot say which requirement a component serves it probably does not belong.

---

## 8. When Requirements Conflict

Non functional requirements often pull against each other. You cannot push all of them to the maximum at once so you must choose.

### 8.1 Common Tensions

- **Consistency against latency:** showing every user the latest seat status means checking one source of truth and that adds time. The [CAP Theorem](/hld/topic/cap-theorem) explains the hard limit during network failures.
- **Availability against cost:** each extra nine needs more copies in more places and a bigger bill.
- **Security against convenience:** an OTP on every payment protects users but adds a step and a few seconds.
- **Speed against freshness:** a cache makes pages fast but may show data that is a few seconds old.

![Four pairs of qualities pull against each other such as consistency with latency and availability with cost](../images/functional-vs-non-functional-requirements/conflicts.png)

*Qualities that pull against each other*

### 8.2 Different Parts Get Different Targets

The answer is rarely one rule for the whole system. Give each part the targets it really needs.

In the movie app the seat booking path needs strict correctness even if it is a little slower. Film ratings can be a few seconds stale because nobody is hurt by an old star rating.

Then say which requirement wins and why. That one sentence is often what interviewers remember. [Tradeoff Justification](/hld/topic/tradeoff-justification) shows how to argue it well.

---

## 9. Writing Them Down in an Interview

Spend the first few minutes of a design round writing both lists. [Requirement Clarification and Assumptions](/hld/topic/requirement-clarification-and-assumptions) covers which questions to ask. The final notes should look like this.

- **Functional:** 3 to 5 core features. Mark the rest as out of scope.
- **Non functional:** 3 to 5 qualities with a number for each.
- **Priority:** which quality wins when two of them conflict.
- **Scale:** daily users and peak requests per second from a quick [Capacity Estimation](/hld/topic/capacity-estimation).

---

## 10. Common Mistakes

These mistakes turn a clear requirements list into a vague wish list.

- **Listing only features:** the design then has nothing to say about speed or scale or failure.
- **Words without numbers:** saying scalable or highly available tells nobody what to build.
- **Using averages:** an average of 100 ms can hide 5% of users waiting 3 seconds.
- **Asking for perfection:** 100% availability and zero latency do not exist and chasing them wastes money.
- **Twelve qualities and no priority:** when everything is important nothing guides the trade offs.

> **Golden Rule**
> 
> A requirement without a number is a wish. Write what the system does and then write how well it must do it with a metric and a target and the load at which it must hold.

---

## 11. Questions Interviewers Ask

Requirements open almost every design round. These answers cover the usual questions.

- **What is the difference between functional and non functional requirements?** A functional one says what the system does such as booking a seat. A non functional one says how well it does it such as booking within 1 second at peak.
- **Is security functional or non functional?** Mostly non functional because it is a quality across many features. A visible feature such as an OTP login screen is functional.
- **How would you define fast for this system?** Give the main user action a percentile target at peak such as 99% of feed loads under 200 ms.
- **Why not target 100% availability?** No real system reaches it and each extra nine costs much more.
- **Which qualities matter most for a payment system?** Correctness and durability. A slow payment is annoying but a lost or doubled payment is a disaster.

---

## 12. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Functional | What the system does for a user |
| Non functional | How well it does it under real load and failure |
| Other name | Quality attributes or the ilities |
| Quick test | Does the feature still exist if this fails? |
| Constraints | Fixed limits like budget or a required database |
| Good target | Metric and number and percentile and load |
| Fast | 99% under 300 ms at peak and not just a low average |
| Always up | 99.9% is about 43 minutes and 99.99% about 4 minutes a month |
| Design link | Every component traces back to a requirement |
| Conflicts | Give each part its own targets and state which one wins |

---

## 13. Where to Go Next

These topics build directly on what you learned here.

- [Requirement Clarification and Assumptions](/hld/topic/requirement-clarification-and-assumptions): the questions to ask so both lists come out right.
- [Back of the Envelope Estimation](/hld/topic/back-of-the-envelope-estimation): how to get numbers like peak requests per second.
- [SLOs and SLAs](/hld/topic/slos-slis-slas): how targets become measured and promised numbers.
- [Availability](/hld/topic/availability): what the nines mean and how systems reach them.
- [Scalability](/hld/topic/scalability): how a system grows to meet its scale target.
- [Latency vs Throughput vs Bandwidth](/hld/topic/latency-throughput-bandwidth): the core performance words in depth.
