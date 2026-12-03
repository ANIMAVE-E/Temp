# What is Alertmanager and how does it relate to Prometheus

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-alertmanager-and-how-does-it-relate-to-prometheus

#### **Interviewer:**

What is Alertmanager and how does it relate to Prometheus?

#### **Himanshu:**

Alertmanager receives fired alerts from Prometheus and handles routing grouping and notifying the right people.

Prometheus evaluates alert rules and hands off the actual delivery and noise reduction work entirely to Alertmanager.

#### **Interviewer:**

Why would you want that separation between evaluating alerts and delivering them?

#### **Himanshu:**

- Prometheus stays focused purely on evaluating rules against metric data
- Alertmanager handles the separate concern of routing grouping and silencing
- That separation keeps each component simpler and more maintainable individually

#### **Interviewer:**

What capability does Alertmanager add beyond simply forwarding a raw alert to a notification channel?

#### **Himanshu:**

Grouping related alerts together and deduplicating them so a single root cause does not spam multiple notifications.

Without that grouping every individual alert would fire its own separate notification creating real unnecessary noise.

#### **Interviewer:**

Would you run a single Alertmanager instance or a clustered setup for a real production system?

#### **Himanshu:**

For production reliability a clustered Alertmanager setup avoids the alerting pipeline itself becoming a single point of failure.

A single instance risks a critical alert never reaching anyone if that one instance happens to be down.

#### **Interviewer:**

Have you configured Alertmanager for a real system and did its grouping reduce alert noise?

#### **Himanshu:**

Yes we configured Alertmanager to group alerts by service and root cause rather than firing each one separately.

That grouping cut our actual notification volume significantly during incidents affecting many related alerts at once.

It made on call far more manageable compared to receiving dozens of individually separate notifications for one incident.
