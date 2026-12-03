# What is a Prometheus scrape interval and why does it matter

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-prometheus-scrape-interval-and-why-does-it-matter

#### **Interviewer:**

What is a Prometheus scrape interval and why does it matter?

#### **Himanshu:**

The scrape interval defines how often Prometheus pulls fresh metric data from each configured target.

It matters because a shorter interval gives finer resolution while a longer interval reduces actual resource overhead.

#### **Interviewer:**

Why would you not just set every scrape interval as short as possible for maximum resolution?

#### **Himanshu:**

- A very short interval increases load on both Prometheus and every scraped target
- That added load could degrade the very systems being monitored
- Storage cost also grows proportionally with how frequently data gets collected

#### **Interviewer:**

How would you decide the right scrape interval for a given metric or target?

#### **Himanshu:**

Balancing how quickly you need to detect a change against the real cost of scraping more frequently.

A critical fast changing metric might justify a shorter interval while a stable one can tolerate a longer one.

#### **Interviewer:**

Would you use the same scrape interval across every single target in a large system?

#### **Himanshu:**

Not necessarily. Different targets can reasonably have different intervals based on their actual criticality and volatility.

A uniform interval is simpler to manage but not always the most efficient choice across a diverse actual fleet.

#### **Interviewer:**

Have you adjusted a scrape interval in a real system and did it matter for detecting an issue?

#### **Himanshu:**

Yes a too long scrape interval once delayed detection of a rapid spike that had already resolved itself before the next scrape.

Shortening that interval for that specific critical metric let us catch similar spikes going forward.

It reinforced that the right interval depends on how fast the underlying condition can change.
