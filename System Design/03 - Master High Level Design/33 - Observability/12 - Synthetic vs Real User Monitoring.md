# Synthetic vs Real User Monitoring

*Master High Level Design › Observability*

Source: https://algorithmxlr8.io/hld/synthetic-vs-real-user-monitoring

A bus booking site in Tiruchirappalli sells tickets for routes across Tamil Nadu. The team ran synthetic checks every minute from servers in Mumbai and Singapore. A robot opened the home page and searched a route and opened the seat map. Every check passed with a load time near 1.6 seconds.

Yet bookings from small towns fell by 20 percent in one month. The robots saw nothing wrong. Real users told a different story. People on cheap Android phones over weak 4G waited more than 7 seconds for the seat map and many gave up. A new JavaScript bundle had grown to 2 MB and it was slow to download and slow to run on low end phones. Data centre robots on fast links with powerful machines never felt it.

A month later the opposite happened. The payment page broke at 2 AM after a config change. Almost nobody books at that hour so real user data showed only a handful of errors. Nobody noticed until morning when the first wave of bookings failed. A synthetic check of the full booking journey would have caught it within minutes.

The team now runs both. Robots test key journeys every minute around the clock and alert on breakage. A small script in every real page reports what users feel by phone and network and city. Each method covers the blind spot of the other.

![Synthetic monitoring uses scripted robots that run every minute from fixed places and finds outages fast even with no users while real user monitoring uses a script inside the app that reports every real visit and shows what users really feel](../images/synthetic-vs-real-user-monitoring/overview.png)

*Two complementary ways to watch a product*

This topic explains **synthetic monitoring** and **real user monitoring**. You will learn how each one works and what it can and cannot see. You will also learn the web metrics that matter and how to design useful checks. Finally you will see how to combine both into alerts and targets.

---

## 1. Two Ways to Watch a Product

Server metrics tell you what your servers did. They cannot tell you what a person on a phone in a small town actually experienced. Two kinds of monitoring look from the user's side.

| Point | Synthetic Monitoring | Real User Monitoring |
|---|---|---|
| Who makes the traffic | Scripted robots | Real people |
| When it runs | On a fixed schedule | Whenever people visit |
| Where from | Chosen locations | Wherever users are |
| Devices and networks | Controlled and usually fast | Every real phone and network |
| Works with no traffic | Yes | No |
| Shows true experience | Partly | Yes |
| Also called | Active monitoring | Passive monitoring or RUM |

> 💡 **Think of a Restaurant**
> 
> A restaurant owner can send a mystery diner every evening at 7 PM. The diner orders the same thali and notes the time and taste. If the kitchen has a problem the owner hears about it the same evening even on a quiet night.
> 
> Customer feedback cards tell a different story. They come from real people at all hours with all kinds of orders. They show that families at lunch wait too long and that the outdoor tables are too hot. The mystery diner never sat there.
> 
> **The mystery diner is synthetic monitoring and the feedback cards are real user monitoring. A good owner uses both.**

---

## 2. Synthetic Monitoring

Synthetic monitoring runs scripted checks against your product on a schedule from chosen places.

### 2.1 Kinds of Checks

| Check | What It Does | Example |
|---|---|---|
| Uptime ping | Requests a URL and checks the status | Home page returns 200 |
| API check | Calls an endpoint and checks the body | Search returns at least one bus |
| Browser journey | A real headless browser clicks through steps | Search then seat map then payment page |
| SSL and DNS | Checks certificate expiry and name lookups | Certificate valid for more than 14 days |
| Mobile app check | Runs a flow on a device or emulator | Login and view tickets |

### 2.2 A Journey Check

![A robot in Mumbai opens the home page and searches Chennai to Madurai and gets results in 1.2 seconds then picks a bus and the seat map fails with error 500 so it retries from Delhi to rule out a local network problem and with two places failed it raises an alert](../images/synthetic-vs-real-user-monitoring/journey.png)

*A journey check follows a real path and confirms failures from two places*

Tools such as Playwright and Puppeteer drive a real browser. Hosted services such as Checkly and Datadog Synthetics and Grafana Synthetic Monitoring run these scripts from many cities. Confirming a failure from a second location avoids false alarms from one bad network path.

### 2.3 Strengths

- **Works at any hour:** finds breakage even when nobody is visiting.
- **Consistent baseline:** the same steps from the same place make changes easy to spot.
- **Tests before launch:** checks can run against staging or a new region with no users yet.
- **Tests third parties:** a payment gateway outage shows up quickly.
- **Checks competitors:** some teams compare their speed with rivals.

### 2.4 Limits

- **Only scripted paths:** it cannot see flows that have no script.
- **Unrealistic conditions:** fast networks and strong machines hide real slowness.
- **Fragile scripts:** a renamed button breaks the test even when the site works.
- **Test data care:** a booking robot must not reserve real seats or charge real money.

---

## 3. Real User Monitoring

Real user monitoring adds a small script to every page or a small SDK to the app. It measures each real visit and sends the numbers back.

### 3.1 What It Collects

| Data | Example |
|---|---|
| Page and route | Seat map page |
| Timing | Load time and Core Web Vitals |
| Errors | JavaScript errors and failed API calls |
| Device | Phone model and memory |
| Network | 4G or Wi-Fi and estimated speed |
| Place | City and country from the IP address |
| Release | App version or deploy id |

### 3.2 Core Web Vitals

Google defines three metrics that capture how a page feels.

| Metric | Measures | Good Value |
|---|---|---|
| LCP Largest Contentful Paint | When the main content appears | Under 2.5 seconds |
| INP Interaction to Next Paint | How fast the page responds to taps | Under 200 ms |
| CLS Cumulative Layout Shift | How much the layout jumps around | Under 0.1 |

INP replaced the older First Input Delay metric in March 2024. Google judges these at the 75th percentile of real visits. Search ranking also uses them. The browser exposes them through the Performance API and the web-vitals library makes them easy to collect. Mobile apps use similar measures such as app start time and frozen frames.

### 3.3 Strengths

- **True experience:** every real phone and network and city.
- **Finds unknown problems:** slow pages nobody scripted.
- **Business link:** you can relate slowness to lost bookings.
- **Release comparison:** see whether a new version made things better or worse.

### 3.4 Limits

- **Needs traffic:** nothing to measure at 2 AM or on a new feature.
- **Noisy:** results depend on users' phones and networks which you do not control.
- **Blind to total outages:** if the page never loads the script never runs.
- **Privacy duties:** you collect data about real people.
- **Some loss:** ad blockers and closed tabs mean some visits never report.

---

## 4. The Gap Between Robots and People

Robots in data centres almost always see a faster product than real people see.

![A horizontal bar chart of p75 page load where synthetic checks from data centres see 1.6 seconds while people on Wi-Fi see 2.4 seconds and those on 4G see 3.8 seconds and those on 3G or weak 4G see 7.5 seconds](../images/synthetic-vs-real-user-monitoring/gap.png)

*Real users on weak networks see a far slower product than robots do*

Data centres have fast links and powerful CPUs. Many Indian users browse on phones with 3 or 4 GB of memory over networks that change speed every few seconds. Downloading and running a large JavaScript bundle takes several times longer there. You can narrow the gap by making synthetic checks throttle their network and CPU. You cannot close it entirely so RUM remains the source of truth for experience.

---

## 5. Designing Good Checks

Bad synthetic checks create noise and false confidence.

1. **Cover journeys that earn money:** search and booking and payment and login.
2. **Assert meaning:** check that results appear and not only that the status is 200.
3. **Run from several places:** at least two regions near your users.
4. **Confirm before alerting:** require a failure from two locations or two runs in a row.
5. **Use test accounts:** mark robot traffic and keep it out of business reports.
6. **Throttle some runs:** a slow 4G profile shows what many users feel.
7. **Keep scripts in code:** review them like any other code and run them in CI.

Mark robot traffic with a header or user agent. Then analytics and billing can exclude it. The **Event Analytics** topic explains why polluted data misleads product decisions.

---

## 6. Running RUM Well

RUM produces a lot of data and needs care to be useful.

- **Sample:** keep perhaps 10 to 20 percent of sessions on busy sites to control cost.
- **Use percentiles:** report p75 for vitals and p95 for API calls as the **Latency Percentiles and Tail Latency** topic explains.
- **Segment:** split by device class and network and city and release.
- **Link to traces:** pass a trace id so a slow page connects to backend spans.
- **Watch errors:** group JavaScript errors and alert on new ones after a release.
- **Respect privacy:** mask input fields and avoid personal data and honour consent rules.

Segmenting matters most. An overall p75 can look fine while users on low end phones in one state suffer. The **Tenant-Level Monitoring** topic makes a similar point about averages hiding pain.

---

## 7. Using Both Together

Each method answers different questions.

| Question | Best Tool |
|---|---|
| Is the site up right now? | Synthetic |
| Did the 2 AM deploy break checkout? | Synthetic |
| Is the new region ready before launch? | Synthetic |
| How fast is the site for users in small towns? | RUM |
| Did the new release slow down low end phones? | RUM |
| Which pages make users leave? | RUM |
| Is a third party script slowing pages? | Both |

### 7.1 Alerts and Targets

- **Page on synthetic failures:** a broken booking journey is an emergency at any hour.
- **Page on RUM error spikes:** when traffic is high enough to trust the numbers.
- **Use RUM for targets:** a goal such as LCP p75 under 2.5 seconds for mobile users.
- **Use synthetic for availability:** journey success rate across the day.

Together they also help find causes. If RUM shows slowness and synthetic checks are fast then the problem is probably on the user's side such as network or device. If both are slow then the problem is likely in your servers or CDN. The **Alerting and Monitoring** topic covers alert design.

---

## 8. A Worked Example

Here is the Tiruchirappalli site in numbers.

> 💡 **Dry Run**
> 
> - **Traffic:** about 4 lakh page views a day and 70 percent from mobile phones.
> - **Synthetic setup:** 3 journeys every minute from 3 cities is about 13,000 runs a day.
> - **Synthetic cost:** about ₹12,000 a month on a hosted service.
> - **RUM sampling:** 20 percent of sessions report which is about 80,000 page views a day.
> - **The hidden slowness:** robots saw seat map load in 1.6 seconds. RUM showed p75 of 7.5 seconds on weak 4G.
> - **Fix:** splitting the 2 MB bundle and loading the seat map on demand cut the weak network p75 to 3.2 seconds.
> - **Result:** small town bookings recovered the 20 percent loss within a month.
> - **The 2 AM outage:** a journey check now fails twice in a row from two cities and pages the on call engineer within 3 minutes.
> - **Before:** the same outage went unseen for about 5 hours.

| Measure | Synthetic Only | Synthetic and RUM |
|---|---|---|
| Slowness on weak networks | Not seen | Seen and fixed |
| Night outage detection | About 3 minutes | About 3 minutes |
| Detection with RUM alone | Not applicable | Would take hours at night |
| Small town bookings | Down 20 percent | Recovered |
| Monthly cost | About ₹12,000 | About ₹20,000 |

---

## 9. Real World Examples

Many tools and companies use both approaches.

| Tool or Company | Approach |
|---|---|
| Google Chrome UX Report | Public real user data for millions of sites |
| Lighthouse and WebPageTest | Synthetic lab tests with throttled networks |
| Checkly | Synthetic checks written with Playwright |
| Datadog and New Relic | Offer both synthetic checks and RUM |
| Sentry | Real user error tracking and performance |

---

## 10. Common Mistakes

These mistakes leave blind spots.

- **Only synthetic checks:** real slowness on weak networks stays hidden.
- **Only RUM:** outages at quiet hours go unseen.
- **Checking status codes only:** a 200 page with no results looks healthy.
- **One location:** a local network problem looks like an outage.
- **Robot traffic in analytics:** conversion rates and counts become wrong.
- **Average page load:** slow users vanish in the mean.
- **No segmenting:** low end phones suffer unseen.
- **Collecting personal data:** RUM scripts capture form inputs by mistake.

---

## 11. Questions Interviewers Ask

These questions come up in monitoring and frontend performance rounds.

- **What is synthetic monitoring?** Scripted robots that test the product on a schedule.
- **What is real user monitoring?** Measuring the experience of real visitors from inside the app.
- **Why use both?** Synthetic finds outages at any hour while RUM shows true experience.
- **Why do robots look faster than users?** They run on fast networks and strong machines.
- **What are Core Web Vitals?** LCP and INP and CLS judged at the 75th percentile.
- **How do you avoid false synthetic alarms?** Retry from a second city before raising the alarm.
- **What does RUM miss?** Total outages and quiet hours and features with no users yet.
- **How do you keep robot traffic out of reports?** Mark it with a header and filter it.

> **Golden Rule**
> 
> Robots tell you the product is up and real users tell you whether it is good. Run both and let each one cover the blind spot of the other.

---

## 12. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Synthetic | Scripted robots on a schedule |
| RUM | Real visits measured in the app |
| Synthetic strength | Works with no traffic |
| RUM strength | True experience |
| Synthetic gap | Fast networks hide slowness |
| RUM gap | Blind when nobody visits |
| Core Web Vitals | LCP and INP and CLS |
| Judged at | 75th percentile |
| Good checks | Assert meaning from two places |
| RUM practice | Sample and segment and protect privacy |
| Alerts | Synthetic for outages and RUM for spikes |
| Targets | RUM percentiles for experience |
