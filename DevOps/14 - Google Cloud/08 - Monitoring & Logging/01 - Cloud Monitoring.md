# Cloud Monitoring

*Google Cloud › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-monitoring

Veer was the only platform engineer at an edtech startup in Pune that ran online mock tests for engineering entrance exams. On the morning the big all India mock test results came out, 40,000 students were supposed to log in at 10 AM. At 10:07 the results site started returning errors. Nobody at the company knew. The first alert was a parent's angry post on social media, tagged to the founder, at 10:31.

Veer logged in to the Compute Engine VM and found the root disk 100% full of application logs. Clearing it took four minutes. Finding it had taken 24 minutes, because nothing was watching the disk, nothing was checking whether the site answered, and nothing told anyone when it stopped. The founder asked one question in the review: "Why did we hear about this from a parent?" This lesson is how Veer made sure that never happened again.

![Map of this topic. A black header node reads Cloud Monitoring and points to six parts in a dashed box, laid out in two rows. Top row: what it watches, metrics from all services, in yellow; the Ops Agent, memory and disk; and metrics scopes, many projects. Bottom row: uptime checks, probes from outside, in yellow; alerting policies, conditions and channels; and interview questions, what they ask, in grey.](../images/gcp-cloud-monitoring/1796026890871-369210947.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Monitoring Is

> 💡 **In one line**
> 
> Cloud Monitoring is the Google Cloud service that collects metrics from your resources and apps, checks whether your endpoints answer, and alerts the right people when a number crosses a line you define.

Cloud Monitoring is part of **Google Cloud Observability**, the family that also includes Cloud Logging, Cloud Trace and Cloud Profiler. Older blog posts call this family Stackdriver or the Operations suite; the product is the same idea under a newer name.

It is on by default. The moment you create a VM, a Cloud SQL instance or a Cloud Run service, Google Cloud starts recording metrics about it, such as CPU utilisation, request count and network bytes. You do not install anything for these. What you add on top is the useful part: guest level metrics through the Ops Agent, uptime checks from outside, alerting policies and dashboards.

> Monitoring is not about collecting numbers. It is about finding out before your users do.

---

## 2. What It Watches

Every number in Cloud Monitoring is a **time series**: a metric type, the resource it belongs to, some labels, and a list of timestamped values. Metrics come from four places.

| Source | Example metric type | Needs setup? |
|---|---|---|
| Google Cloud services | compute.googleapis.com/instance/cpu/utilization | No, collected automatically |
| Ops Agent inside a VM | agent.googleapis.com/disk/percent_used | Yes, install the agent |
| Uptime checks | monitoring.googleapis.com/uptime_check/check_passed | Yes, create the check |
| Your own code or Prometheus | custom.googleapis.com/results/published or Prometheus metrics | Yes, write or scrape them |

The first row surprises many beginners. A Compute Engine VM shows CPU, disk I/O and network traffic with no agent, because the hypervisor can see those from outside the guest. It cannot see inside the operating system, so **memory usage and disk space usage are missing** until the Ops Agent runs. Veer's full disk was invisible for exactly this reason.

> **Note**
> 
> Most metric data in Cloud Monitoring is kept for 24 months, so you can compare this exam season with the last one. Google Cloud's own system metrics are free; agent, custom and Prometheus metrics are billed by volume after a monthly free allotment.

---

## 3. How the Pieces Fit

![Architecture of Cloud Monitoring from top to bottom. Three sources feed it: Google Cloud services such as Compute Engine, GKE and Cloud SQL; the Ops Agent on the VM sending memory, disk and nginx metrics; and uptime checks probing from several regions. All three flow into Cloud Monitoring, which stores time series, in yellow. Cloud Monitoring feeds dashboards, charts for humans, and an alerting policy, a condition plus a duration, in yellow. The alerting policy sends to notification channels such as email, Slack and PagerDuty, shown in black.](../images/gcp-cloud-monitoring/1796026892045-49180026.png)

*Metrics flow in from three sources. Dashboards are for looking; alerting policies are for waking people up.*

- **Metrics scope:** the set of projects whose metrics one project can see. A scoping project can watch up to 375 projects, so one team can see prod, staging and shared services in one place.
- **Alerting policy:** one or more conditions, how long each must stay true, and which channels to notify.
- **Notification channel:** where alerts go: email, SMS, Slack, PagerDuty, webhooks, Pub/Sub or the Google Cloud mobile app.
- **Incident:** what a policy opens when its condition is met. It closes on its own when the condition clears.

---

## 4. Installing the Ops Agent

The Ops Agent is one package that collects both metrics and logs from a VM. Under the hood it runs OpenTelemetry for metrics and Fluent Bit for logs. On a single Ubuntu or Debian VM you install it with Google's repo script.

```bash
curl -sSO https://dl.google.com/cloudagents/add-google-cloud-ops-agent-repo.sh
sudo bash add-google-cloud-ops-agent-repo.sh --also-install
sudo systemctl status google-cloud-ops-agent"*" --no-pager
```

*The script adds Google's package repository, installs the agent and starts it. The status command shows all its sub services.*

On an Ubuntu 24.04 VM the important lines look like this; your timestamps will differ.

```plaintext
● google-cloud-ops-agent.service - Google Cloud Ops Agent
     Loaded: loaded (/usr/lib/systemd/system/google-cloud-ops-agent.service; enabled; preset: enabled)
     Active: active (exited) since Mon 2026-11-30 09:12:04 IST; 2min ago

● google-cloud-ops-agent-opentelemetry-collector.service - Google Cloud Ops Agent - Metrics Agent
     Active: active (running) since Mon 2026-11-30 09:12:04 IST; 2min ago

● google-cloud-ops-agent-fluent-bit.service - Google Cloud Ops Agent - Logging Agent
     Active: active (running) since Mon 2026-11-30 09:12:04 IST; 2min ago
```

The parent unit shows *active (exited)* because it only starts the two workers. The two workers must say *active (running)*. The VM's service account also needs the `roles/monitoring.metricWriter` and `roles/logging.logWriter` roles, which the default Compute Engine service account usually has. For a fleet, use the VM Manager agent policies or install the agent through your instance template's startup script instead of logging in to each VM.

#### Configuring what it collects

The agent reads `/etc/google-cloud-ops-agent/config.yaml` and merges it with its built in defaults. Veer added nginx metrics and the results app's log files.

```yaml
metrics:
  receivers:
    hostmetrics:
      type: hostmetrics
      collection_interval: 30s
    nginx:
      type: nginx
      stub_status_url: http://127.0.0.1:80/nginx_status
  service:
    pipelines:
      default_pipeline:
        receivers: [hostmetrics]
      nginx_pipeline:
        receivers: [nginx]
logging:
  receivers:
    results_app:
      type: files
      include_paths:
        - /var/log/results/*.log
  service:
    pipelines:
      results_pipeline:
        receivers: [results_app]
```

*Receivers say what to read. Pipelines switch receivers on. Restart with sudo systemctl restart google-cloud-ops-agent after any change.*

The nginx receiver needs nginx's `stub_status` page enabled at that URL. Within two minutes, metrics with names starting `workload.googleapis.com/nginx` appear in Metrics Explorer.

---

## 5. Uptime Checks: Testing From the Outside

A VM can look perfectly healthy while users cannot reach it because of a bad firewall rule, an expired certificate or a broken load balancer. An **uptime check** sends real HTTP, HTTPS or TCP requests to your endpoint from several Google locations around the world, as often as once a minute.

```bash
gcloud monitoring uptime create results-https \
  --resource-type=uptime-url \
  --resource-labels=host=results.example.in,project_id=results-prod \
  --protocol=https \
  --path=/healthz \
  --period=1 \
  --timeout=10

gcloud monitoring uptime list-configs \
  --format="table(displayName,period,httpCheck.path)"
```

*Checks https://results.example.in/healthz every minute with a 10 second timeout, then lists the checks.*

```plaintext
DISPLAY_NAME   PERIOD  PATH
results-https  60s     /healthz
```

Each check writes the `monitoring.googleapis.com/uptime_check/check_passed` metric per location. A good uptime alert fires only when several locations fail together, so one flaky network path in one region does not page anybody.

---

## 6. Alerting Policies That Mean Something

An alerting policy turns a metric into a decision. Here is the disk policy Veer wrote as a YAML file. The same structure works as JSON.

```yaml
displayName: "Results VMs: disk above 85%"
combiner: OR
conditions:
  - displayName: "Disk used above 85% for 5 minutes"
    conditionThreshold:
      filter: >-
        resource.type = "gce_instance" AND
        metric.type = "agent.googleapis.com/disk/percent_used" AND
        metric.label.state = "used"
      comparison: COMPARISON_GT
      thresholdValue: 85
      duration: 300s
      aggregations:
        - alignmentPeriod: 60s
          perSeriesAligner: ALIGN_MEAN
      trigger:
        count: 1
alertStrategy:
  autoClose: 1800s
notificationChannels:
  - projects/results-prod/notificationChannels/1234567890123456789
documentation:
  content: "Disk is filling up. Check /var/log/results and logrotate. Runbook: go/results-disk"
  mimeType: text/markdown
```

*policy.yaml*

- **filter:** which time series to watch: the disk percent metric from the Ops Agent, only the *used* state, on Compute Engine VMs.
- **aggregations:** average each series over 60 second windows so a single odd sample does not count.
- **thresholdValue and duration:** above 85 for a full 300 seconds. The duration is what stops flapping alerts.
- **documentation:** text that lands in the notification itself. A sleepy engineer at 3 AM reads this first.

Create the email channel and the policy from the command line. These commands sit in the beta and alpha command groups of the gcloud CLI, so install those components first.

```bash
gcloud beta monitoring channels create \
  --display-name="Results on call" \
  --type=email \
  --channel-labels=email_address=oncall@example.in

gcloud alpha monitoring policies create --policy-from-file=policy.yaml
```

![Life of an alert in two rows. Top row: the metric crosses the line, disk used above 85 percent, then the duration passes, still true after 5 minutes, in yellow, then the incident opens and the policy fires, in yellow. Bottom row: channels are notified by email and Slack, the engineer fixes it and disk goes back to 40 percent, and the incident closes because the condition is no longer true, in black.](../images/gcp-cloud-monitoring/1796026893069-947712615.png)

*An incident opens only after the condition holds for the full duration, and closes by itself when it clears.*

> 💡 **Alert on symptoms first**
> 
> Users feel slow pages and errors, not high CPU. Start with an uptime check and an error rate or latency alert, then add a few cause alerts like disk space that give you time to act before users notice. Fifty CPU alerts that nobody reads are worse than five that always matter.

---

## 7. Veer's Results Day, Done Properly

Before the next results day, Veer spent one afternoon setting things up. These were the steps.

1. **Agent everywhere:** added the Ops Agent install to the instance template's startup script, so all 6 VMs in the managed instance group report memory and disk.
2. **Outside check:** created the `results-https` uptime check on `/healthz` every minute.
3. **Channels:** an email channel for the team and a Slack channel for the on call room.
4. **Symptom alert:** uptime check failing from 2 or more locations for 2 minutes.
5. **Cause alerts:** disk above 85% for 5 minutes, and memory above 90% for 10 minutes.
6. **Proof:** filled a test VM's disk with `fallocate` and confirmed the alert reached Slack in about 6 minutes.

Three weeks later, during the next results release, the disk alert fired at 9:41 AM, a full 19 minutes before the traffic peak. A log rotation job had silently failed. Veer fixed the logrotate rule and the alert closed itself at 9:50. The site stayed up for all 40,000 students, and the founder only heard about it in the weekly report.

---

## 8. Common Myths

**✅ Pros**

- Reality: CPU and network come free, but memory and disk space inside a VM need the Ops Agent.
- Reality: a few symptom alerts plus a few cause alerts catch most real outages.
- Reality: uptime checks see what users see, including DNS, TLS and load balancer problems.
- Reality: one scoping project can show metrics from up to 375 projects together.

**❌ Cons**

- Myth: Google Cloud already monitors everything about my VM.
- Myth: more alerts means better monitoring.
- Myth: if the VM is healthy, the site is healthy.
- Myth: every project needs its own separate monitoring setup.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No Ops Agent on VMs | Full disks and memory leaks stay invisible | Bake the agent into the instance template |
| Duration of zero on alerts | One spike pages people for nothing | Use 2 to 10 minutes depending on urgency |
| Alerts with no documentation | On call engineer wastes time guessing | Put the runbook link in the policy |
| Only one notification channel | Alert lands in an inbox nobody reads at night | Add Slack or PagerDuty for urgent policies |
| Never testing an alert | You learn it is broken during a real outage | Trigger it on purpose once |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why can't I see VM memory usage? | Hypervisor metrics cannot see inside the guest; install the Ops Agent |
| What is a metrics scope? | A scoping project viewing metrics from many projects, up to 375 |
| How do you avoid noisy alerts? | Alignment, duration, alert on symptoms, multi location uptime failures |
| What does an uptime check catch that a VM metric misses? | DNS, TLS, firewall and load balancer problems seen from outside |
| Where do alerts go? | Notification channels: email, Slack, PagerDuty, webhooks, Pub/Sub |

#### A weak answer and a strong one

> Cloud Monitoring shows graphs of CPU, and you can set alerts on it.

> Cloud Monitoring collects system metrics automatically, but for VMs I install the Ops Agent to get memory and disk space. I start with an uptime check that alerts only when several locations fail, then add cause alerts with a 5 minute duration and a runbook in the documentation field. In my last role a disk alert gave us 19 minutes of warning before peak traffic.

The strong answer knows the agent gap, cares about noise and ends with a real result.

---

## 11. Try This Today

Everything here fits inside the Google Cloud free tier and the Cloud Monitoring free allotment.

- **Create:** an e2 micro VM in a free tier region such as us-central1 and install nginx.
- **Install:** the Ops Agent with the two commands above and confirm both workers are running.
- **Explore:** open Metrics Explorer and find `agent.googleapis.com/memory/percent_used` for your VM.
- **Alert:** create an email channel and a disk policy with a threshold of 50%, then run `fallocate -l 3G /tmp/big` and wait for the email.
- **Clean up:** delete the file, watch the incident close, then delete the VM.

---

## 12. Key Takeaways

- Cloud Monitoring collects Google Cloud metrics automatically and keeps most of them for 24 months.
- Memory and disk space inside a VM need the Ops Agent, configured in /etc/google-cloud-ops-agent/config.yaml.
- Uptime checks test your endpoints from several locations, the way users reach them.
- Good alerting policies use alignment, a duration, a runbook and the right channel.
- Alert on what users feel first, then on a few causes that give you time to act.
- Next up is **Metrics & Dashboards**, which shows how metric types, aligners and reducers work and how to build dashboards your team actually opens.
