# Notification Channels

*Monitoring & Logging › Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-notification-channels

Navya was the only SRE at a food delivery startup in Hyderabad with about 80,000 orders a day. Prometheus and Alertmanager were set up well. Alert rules covered the database, the payment service and the order queue. But every alert, from a full disk to a slow cron job, went to one shared email address called alerts@. That inbox collected about 1,200 emails a week, and most people had a filter that moved them straight into a folder.

One Thursday at 1:40 AM the replica lag on the orders database crossed 300 seconds. The alert fired correctly and sent an email. Nobody was awake to read email at 1:40 AM, and even if they were, it sat between 30 copies of a disk warning from a test server. At 2:32 AM a customer support lead called Navya directly. In those 52 minutes about 3,400 orders had failed at checkout, roughly ₹9 lakh of lost orders. The monitoring had worked. The notification channel had not.

![Map of this topic. A black header node reads Notification Channels and points to six parts. Channel types: pager, chat and email. Severity routing into a page, a chat message or a ticket. Receivers, in Alertmanager and Grafana. Good messages, using templates and runbooks. Testing channels with amtool and a Watchdog alert. And Navya's missed alert together with interviews.](../images/monitoring-logging-notification-channels/1796025855587-861793625.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Notification Channel Is

> 💡 **In one line**
> 
> A notification channel is the path an alert takes to reach a human or a system, such as a phone page, a Slack or Teams message, an email, an SMS or a webhook, and choosing the right channel for each alert decides whether anyone acts on it in time.

Your monitoring stack has two separate jobs. The first is **detection**: Prometheus or Grafana evaluates rules and decides that something is wrong. The second is **delivery**: getting that fact in front of the right person, through the right medium, at the right urgency. Notification channels are the delivery half.

In Alertmanager a channel is configured inside a **receiver**. In Grafana Alerting the same idea is called a **contact point**. Datadog, New Relic and the cloud monitoring services have their own names, but the job is identical everywhere: map an alert to a medium a person will actually notice.

> An alert that reaches nobody is the same as no alert at all.

---

## 2. The Channels You Will Meet

Each channel has a different speed, cost and level of interruption. Good teams use several of them, each for a different kind of alert.

| Channel | Best for | Wakes someone at night? | Things to know |
|---|---|---|---|
| Paging tool (PagerDuty, Opsgenie, Grafana OnCall, incident.io) | Critical, customer facing problems | Yes: app push, SMS, phone call | Handles on call schedules, acknowledgement and escalation |
| Slack or Microsoft Teams | Warnings the team should see during work hours | No | Use one channel per team, not one channel for everything |
| Email | Daily summaries, low urgency reports | No | Slowest to be noticed; never use it for anything urgent |
| SMS or voice call | Backup for pages when data is weak | Yes | Usually sent through the paging tool, which handles Indian numbers and DND rules |
| Webhook | Feeding other systems: ticketing, chatops bots, auto remediation | Depends on the target | Alertmanager sends a JSON POST; the receiver must handle retries |
| Ticket (Jira, ServiceNow) | Work that needs a fix this week, not tonight | No | Good for capacity and certificate expiry warnings |

Alertmanager ships integrations for email, Slack, PagerDuty, Opsgenie, Microsoft Teams, Telegram, Discord, Webex, Pushover, VictorOps (Splunk On Call), Amazon SNS, generic webhooks and a few more. Grafana contact points cover a similar list. Atlassian has stopped selling Opsgenie as a separate product and is moving customers to Jira Service Management, so check the current state of any paging vendor before you pick it.

---

## 3. How an Alert Reaches a Channel

![Path of one alert from top to bottom. An alert rule fires with labels such as severity and team. Alertmanager groups and dedupes it. The routing tree, in yellow, uses matchers to pick a receiver. The receiver, also yellow, holds integrations such as slack_configs and pagerduty_configs. The channel API, which is Slack, PagerDuty or an SMTP server, delivers it. Finally a person sees it and acknowledges, shown in black.](../images/monitoring-logging-notification-channels/1796025856425-591613109.png)

*Labels on the alert decide the route. The route decides the receiver. The receiver decides the channel.*

The key idea is that **labels drive delivery**. An alert rule adds labels like `severity: critical` and `team: payments`. Alertmanager walks its routing tree, finds the route whose matchers fit those labels, and hands the alert group to that route's receiver. The receiver can contain several integrations at once, so one critical alert can page the on call phone and post in Slack together.

---

## 4. Configuring Receivers in Alertmanager

This is the receivers part of Navya's new `alertmanager.yml`. Secrets such as webhook URLs and routing keys are read from files, so the config can live in Git without leaking anything.

```yaml
global:
  resolve_timeout: 5m
  smtp_smarthost: 'smtp.example.in:587'
  smtp_from: 'alertmanager@example.in'
  smtp_auth_username: 'alertmanager@example.in'
  smtp_auth_password_file: /etc/alertmanager/secrets/smtp-password
  smtp_require_tls: true

receivers:
  - name: orders-oncall
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/pd-orders-key
        send_resolved: true
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-webhook
        channel: '#orders-incidents'
        send_resolved: true
  - name: orders-slack
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack-webhook
        channel: '#orders-alerts'
        send_resolved: true
  - name: platform-email
    email_configs:
      - to: 'platform-team@example.in'
        send_resolved: false
  - name: ticket-bot
    webhook_configs:
      - url: 'http://ticket-bot.monitoring.svc:8080/alerts'
        send_resolved: true
        max_alerts: 20
```

*Four receivers: a pager plus Slack for critical alerts, a Slack channel for warnings, email for low urgency, and a webhook into an internal ticket bot.*

- **pagerduty_configs:** uses a PagerDuty Events API v2 integration key, here called routing_key. PagerDuty then applies the on call schedule and sends push, SMS or a call.
- **slack_configs:** posts through a Slack incoming webhook. `send_resolved: true` posts a green resolved message when the problem clears.
- **email_configs:** uses the SMTP settings in `global`. Resolved emails are turned off here to keep the inbox quiet.
- **webhook_configs:** sends a JSON POST of the alert group to any URL. `max_alerts` caps how many alerts go in one payload.

For Microsoft Teams, newer Alertmanager releases have `msteamsv2_configs`, which works with Teams Workflows webhooks. The old Office 365 connector webhooks are being retired by Microsoft, so new setups should use the Workflows based option.

#### The same idea in Grafana

If your team alerts from Grafana instead, contact points can be provisioned from a file too.

```yaml
apiVersion: 1
contactPoints:
  - orgId: 1
    name: orders-oncall
    receivers:
      - uid: orders-pd
        type: pagerduty
        settings:
          integrationKey: $PD_ORDERS_KEY
      - uid: orders-slack
        type: slack
        settings:
          url: $SLACK_ORDERS_WEBHOOK
```

*Saved under provisioning/alerting/ in Grafana. The keys come from environment variables, not the file.*

---

## 5. Routing Severity to the Right Channel

![Decision on severity. A black node reads alert arrives, read the severity label. It splits three ways. Critical, in yellow, becomes a page by push, SMS or call. Warning, in white, goes to the team Slack channel. Info, in grey, goes to an email digest or a ticket.](../images/monitoring-logging-notification-channels/1796025857121-280710941.png)

*One rule decides the channel: how fast does a human need to act?*

A simple rule works for most teams. If a customer is hurt now, page. If something will hurt soon, post in the team channel. If it can wait for a working day, raise a ticket or send a digest.

```yaml
route:
  receiver: platform-email
  group_by: ['alertname', 'service']
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers:
        - team="orders"
        - severity="critical"
      receiver: orders-oncall
      repeat_interval: 30m
    - matchers:
        - team="orders"
        - severity="warning"
      receiver: orders-slack
    - matchers:
        - severity="info"
      receiver: ticket-bot
```

*Critical orders alerts page and repeat every 30 minutes until resolved. Warnings go to Slack. Info alerts become tickets. Anything else falls back to email.*

You can check where an alert would land before any real alert fires. `amtool` ships with Alertmanager.

```bash
amtool config routes test --config.file=alertmanager.yml team=orders severity=critical
amtool config routes test --config.file=alertmanager.yml team=orders severity=warning
amtool config routes test --config.file=alertmanager.yml team=search severity=warning
```

```plaintext
orders-oncall
orders-slack
platform-email
```

The third line is worth noticing. A warning from a team with no route of its own falls through to the default receiver. That is fine for email, but it is exactly how Navya's replica lag alert ended up in an inbox.

---

## 6. Writing Messages People Can Act On

A channel is only half the job. The message itself must tell a sleepy engineer what broke, where, how bad it is and what to do first. Alertmanager uses Go templates for this.

```yaml
slack_configs:
  - api_url_file: /etc/alertmanager/secrets/slack-webhook
    channel: '#orders-alerts'
    send_resolved: true
    title: '[{{ .Status | toUpper }}] {{ .CommonLabels.alertname }} on {{ .CommonLabels.service }}'
    text: |
      {{ range .Alerts }}*{{ .Labels.severity }}* {{ .Annotations.summary }}
      Runbook: {{ .Annotations.runbook_url }}
      {{ end }}
```

*The title shows status and the affected service. The body lists each alert in the group with its runbook link.*

In Slack the message then reads like this; the exact layout depends on your Slack client.

```plaintext
[FIRING] OrdersReplicaLagHigh on orders-db
warning Replica orders-db-2 is 312 seconds behind the primary
Runbook: https://wiki.example.in/runbooks/replica-lag
```

- **Put the impact in the summary:** "Checkout failing for about 4 percent of orders" beats "error rate high".
- **Always link a runbook:** the first three steps should be in the link, not in someone's memory.
- **Keep titles short:** phone lock screens show only the first line or two.
- **Send resolved messages to chat:** so the team knows when to stop looking.

---

## 7. Testing a Channel Before You Need It

Channels break quietly. Webhooks get revoked, someone renames a Slack channel, an SMTP password expires. Test every channel on purpose, and keep testing it.

```bash
amtool alert add alertname=ChannelTest team=orders severity=critical \
  --annotation=summary="Test page from Navya, please acknowledge" \
  --alertmanager.url=http://localhost:9093
amtool alert query --alertmanager.url=http://localhost:9093
```

*Fire a fake critical alert and confirm Alertmanager has it. The phone should ring within about a minute.*

```plaintext
Alertname    Starts At                Summary                                    State
ChannelTest  2026-11-30 10:12:03 UTC  Test page from Navya, please acknowledge  active
```

Alertmanager also reports its own delivery health as metrics. Alert on these so a broken channel is never silent.

```plaintext
sum by (integration) (rate(alertmanager_notifications_failed_total[10m])) > 0
```

> 💡 **Watch the watcher**
> 
> Many teams run an alert called Watchdog that is always firing on purpose. It goes to a heartbeat service that expects a message every few minutes. If the heartbeats stop, the heartbeat service pages you, because it means Prometheus, Alertmanager or the channel itself is down.

---

## 8. Navya's Night, Replayed Properly

After the incident Navya spent two days rebuilding delivery. Here is what changed.

1. **Labelled every rule:** each of the 140 rules got a `severity` and a `team` label, so routing had something to work with.
2. **Moved critical alerts to a pager:** replica lag over 120 seconds and checkout errors over 2 percent now page the orders on call phone through PagerDuty.
3. **Split chat by team:** warnings go to `#orders-alerts` and `#platform-alerts` instead of one shared channel.
4. **Kept email for digests only:** the alerts@ inbox now gets info level items, which dropped it from 1,200 emails a week to about 90.
5. **Added runbook links:** every critical alert carries a `runbook_url` annotation that appears in the page.
6. **Tested and watched the channels:** a monthly test page, plus a Watchdog heartbeat and an alert on failed notifications.

Three weeks later the same replica lag alert fired at 3:05 AM. The on call phone rang at 3:06, the engineer acknowledged at 3:08, followed the runbook, and moved reads off the lagging replica by 3:19. Fewer than 40 orders failed. Same Prometheus, same rule. Only the channel had changed.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: email is fine for reports, but urgent alerts need a pager with acknowledgement.
- Reality: more channels per alert means more noise; send each alert where its urgency belongs.
- Reality: channels break silently, so test them and alert on failed notifications.
- Reality: the message text matters as much as the channel; impact and a runbook link save minutes.

**❌ Cons**

- Myth: if an email was sent, someone was told.
- Myth: sending every alert to every channel is the safest option.
- Myth: once a Slack webhook works, it keeps working forever.
- Myth: the channel is all that matters, the message can be anything.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One channel for every alert | Important alerts drown in noise and people mute it | Route by severity and team to separate channels |
| Paging on warnings | On call engineers get woken for things that can wait | Page only when a customer is hurt now |
| Webhook URLs pasted in the config | Secrets leak into Git and anyone can post to your channel | Use api_url_file and routing_key_file with mounted secrets |
| No default route plan | Unlabelled alerts land somewhere nobody reads | Make the default receiver visible and fix missing labels |
| Never testing the pager | The first real page fails because a key expired | Send a test page monthly and alert on failed notifications |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you decide which channel an alert uses? | Urgency: page for customer impact now, chat for soon, ticket or digest for later |
| How does Alertmanager pick a channel? | Labels on the alert, routing tree matchers, receiver with one or more integrations |
| How do you keep webhook URLs and keys safe? | File based secrets like api_url_file, Kubernetes Secrets, never plain text in Git |
| How do you know your alerting pipeline itself works? | Watchdog heartbeat, alertmanager_notifications_failed_total, regular test pages |
| What makes a good alert message? | Service, impact, severity, a runbook link, resolved notifications |

#### A weak answer and a strong one

> We send all our alerts to Slack and email so that everyone can see them.

> We route by severity and team labels. Critical alerts that mean customers are hurt go to PagerDuty, which follows the on call schedule and escalates if nobody acknowledges. Warnings go to the owning team's Slack channel, and info goes to tickets. Secrets come from mounted files, and a Watchdog heartbeat plus an alert on failed notifications tells us if delivery itself breaks.

The strong answer explains how the choice is made, shows awareness that delivery can fail, and names real config fields. That is what an interviewer is listening for.

---

## 11. Try This Today

Build a working Slack channel for alerts in about 30 minutes, all free.

- **Create a Slack workspace:** on the free plan and add an incoming webhook app for a channel called #alerts-test.
- **Run Alertmanager locally:** with `docker run -d -p 9093:9093 -v "$PWD/alertmanager.yml:/etc/alertmanager/alertmanager.yml" prom/alertmanager`, using a config with one slack receiver.
- **Fire a test alert:** with `amtool alert add alertname=Test severity=warning --alertmanager.url=http://localhost:9093` and watch it arrive.
- **Add a template:** with a title and a runbook link, restart the container and fire again.
- **Check routing:** with `amtool config routes test` for a critical and a warning label set.

---

## 12. Key Takeaways

- Detection and delivery are separate jobs; notification channels are the delivery half.
- Pick the channel by urgency: page for customer impact now, chat for soon, tickets or digests for later.
- In Alertmanager, labels drive routes, routes pick receivers and receivers hold the channel integrations.
- Keep webhook URLs and keys in files or secrets, never in the config text.
- Good messages carry the service, the impact and a runbook link.
- Test channels on purpose and alert on failed notifications and a missing Watchdog heartbeat.
- Next up is **Alert Fatigue**, which looks at what happens when people get so many alerts that they stop reading them, and how to fix it.
