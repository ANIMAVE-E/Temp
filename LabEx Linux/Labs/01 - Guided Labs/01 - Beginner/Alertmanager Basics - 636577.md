# Alertmanager Basics

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Detached Command Execution, Directory Navigation, Terminal File Editing, Process Signals, Archive Operations, File Moving and Renaming, Process Inspection, Connectivity Testing, File Viewing, Network Connection Inspection |
| Lab page | [https://labex.io/labs/alertmanager-basics-636577](https://labex.io/labs/alertmanager-basics-636577) |

> In this lab, you will learn how to install, configure, and use Prometheus Alertmanager to route notifications and handle fired alerts effectively.

## Steps

1. Introduction
2. Install Alertmanager *(checked)*
3. Connect Prometheus *(checked)*
4. Configure Receiver *(checked)*
5. Test the System *(checked)*
6. Summary

---

## 1. Introduction

In previous labs, you configured Prometheus to generate alerts when conditions are met.

But if the Guard screams in an empty room, does anyone hear it?

We need a central **Dispatcher** to handle these screams and decide what to do.

- Should I email the admin?
- Should I text the engineer?
- Should I ignore it (if it's a known issue)?

This dispatcher is called **Alertmanager**.

Alertmanager is the part of the Prometheus ecosystem responsible for receiving alerts, grouping them, suppressing duplicates, and routing notifications to the right destination.

In this lab, you will:

1. **Install the Dispatcher** (Alertmanager).
2. **Connect** Prometheus to it.
3. **Configure** where to send the messages (to a local test port).
4. **Simulate** an emergency call.

## 2. Install Alertmanager

First, let's get the software.

Start by navigating to the workspace directory.

```bash
cd ~/project
```

Next, extract the pre-downloaded Alertmanager package using the `tar` command.

```bash
tar xvfz alertmanager-0.30.1.linux-amd64.tar.gz
```

To make things easier, rename the extracted folder to a simpler name.

```bash
mv alertmanager-0.30.1.linux-amd64 alertmanager
cd alertmanager
```

Now, start Alertmanager in the background using `nohup`. This ensures it keeps running even if you close the terminal.

```bash
nohup ./alertmanager --cluster.listen-address= > alertmanager.log 2>&1 &
```

Finally, verify that the process is running correctly.

```bash
pgrep -a alertmanager
```

You should see the process running.

You can also access the Alertmanager Web UI:

Click the **Alertmanager** tab in the top left menu of the LabEx interface.

*This step is checked by the lab.*

## 3. Connect Prometheus

Now we need to introduce the Guard to the Dispatcher.
"Hey Prometheus, if you have an alert, send it to `localhost:9093` (where Alertmanager lives)."

First, open the Prometheus configuration file.

```bash
cd ~/project/prometheus
nano prometheus.yml
```

Find the `alerting:` section (it might be commented out) and configure the `alertmanagers` to point to `localhost:9093`. Make sure the indentation matches exactly.

```yaml
alerting:
  alertmanagers:
    - static_configs:
        - targets:
            - localhost:9093
```

Finally, restart Prometheus to apply the changes.

```bash
pkill prometheus
nohup ./prometheus --config.file=prometheus.yml > prometheus.log 2>&1 &
```

*This step is checked by the lab.*

## 4. Configure Receiver

Alertmanager has the alert. Now what?

We need to tell it **who to call**.

Usually, this is Email or Slack. For this lab, we will use a **Webhook** (sending data to a URL).

First, stop the running Alertmanager process.

```bash
pkill alertmanager
```

Next, edit the Alertmanager configuration file located in the alertmanager directory.

```bash
cd ~/project/alertmanager
nano alertmanager.yml
```

Replace the entire content of the file with the following configuration. This sets up a "receiver" named `my_webhook` that sends notifications to `http://127.0.0.1:5001/`.

```yaml
route:
  receiver: "my_webhook"

receivers:
  - name: "my_webhook"
    webhook_configs:
      - url: "http://127.0.0.1:5001/"
```

Finally, restart Alertmanager to apply the new configuration.

```bash
nohup ./alertmanager --cluster.listen-address= > alertmanager.log 2>&1 &
```

*This step is checked by the lab.*

## 5. Test the System

Now to test the system. We need a **Phone** to receive the call. We will use `nc` (NetCat) to listen on port 5001.

First, set up the listener in the background using `nohup`. It will log whatever it hears to `notification.log`.

```bash
cd ~/project
nohup nc -l -p 5001 > notification.log 2>&1 &
```

Next, make a fake call. We will manually send an alert payload to the Dispatcher (Alertmanager) using `curl`.

```bash
curl -H "Content-Type: application/json" -d '[
  {
    "labels": {
      "alertname": "TestCall"
    }
  }
]' http://localhost:9093/api/v2/alerts
```

Wait about 10 seconds for the message to propagate, then check the `notification.log` file.

```bash
cat notification.log
```

```json
{"receiver":"my_webhook","status":"firing","alerts":[{"status":"firing","labels":{"alertname":"TestCall"},"annotations":{},"startsAt":"2026-01-18T09:26:19.41469+08:00","endsAt":"0001-01-01T00:00:00Z","generatorURL":"","fingerprint":"acb6f300ee865a04"},{"status":"firing","labels":{"alertname":"TestFire"},"annotations":{},"startsAt":"2026-01-18T01:24:40.705Z","endsAt":"0001-01-01T00:00:00Z","generatorURL":"http://696c35d6a8b45b9cfbaeb63e:9090/graph?g0.expr=vector%281%29\u0026g0.tab=1","fingerprint":"9155f0965fb17370"}],"groupLabels":{},"commonLabels":{},"commonAnnotations":{},"externalURL":"http://696c35d6a8b45b9cfbaeb63e:9093","version":"4","groupKey":"{}:{}","truncatedAlerts":0}
```

You should see a bunch of messy text (JSON) containing `"TestCall"`. This proves that the alert traveled from **You** -> **Alertmanager** -> **Webhook (Netcat)** successfully!

*This step is checked by the lab.*

## 6. Summary

In this lab, you completed the full monitoring circle.

- **Prometheus**: Watches the system.
- **Alert Rules**: Decides when something is wrong.
- **Alertmanager**: Decides who to tell.
- **Receiver**: The person/system that gets the message.

You have built a complete, working "911 Dispatch" system for your Linux servers!

