# Setting up Alerts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Directory Navigation, File Creation, File Metadata, Process Signals, Detached Command Execution, Connectivity Testing, Text Pattern Searching, Command Pipelines |
| Lab page | [https://labex.io/labs/setting-up-alerts-636581](https://labex.io/labs/setting-up-alerts-636581) |

> In this lab, you will learn how to configure the Prometheus warning system. You will create alert rules to trigger notifications when specific thresholds are breached, ensuring system reliability.

## Steps

1. Introduction
2. Create a Rule File *(checked)*
3. Define the Alert *(checked)*
4. Load the Rules *(checked)*
5. Verify the Alert *(checked)*
6. Summary

---

## 1. Introduction

Prometheus can collect data continuously, but monitoring is not useful if humans must stare at dashboards all day waiting for problems.

We need the system to **shout at us** if something goes wrong.

In Prometheus, this is called **alerting**.

Alert rules turn metric conditions into events. They describe when something should be considered unhealthy or noteworthy.

This is a major shift from passive monitoring to active monitoring. Instead of waiting for a human to notice a graph, Prometheus evaluates rules continuously and turns threshold logic into actionable alert states.

- "If you see smoke, pull the fire alarm."
- "If a camera goes dark (Instance Down), send an email."

In this lab, you will:

1. **Create a Rulebook** (`alerts.yml`).
2. **Write an Order** ("Scream if a server is offline").
3. **Tell Prometheus** to read the Rulebook.

## 2. Create a Rule File

We could write our rules in the main config file, but that gets messy. It's better to interpret a separate **Rulebook**.

Begin by navigating to the workspace directory.

```bash
cd ~/project
```

Next, create the new alert configuration file using the `touch` command.

```bash
touch alerts.yml
```

Verify that the file was created successfully. It will be empty for now, but we will fill it shortly.

```bash
ls -l alerts.yml
```

*This step is checked by the lab.*

## 3. Define the Alert

Now we write the Order.

We want to know if a server is **Down**.

The `up` metric is a foundational Prometheus concept because it reflects scrape success. If `up` becomes `0`, Prometheus is telling you that communication with that target failed during collection.

Prometheus has a built-in metric called `up`.

- `up == 1`: Everything is fine.
- `up == 0`: It's broken (Down).

We will write a rule that says: **"If `up` is `0` for more than 1 minute, Trigger an Alarm."**

Open the file:

```bash
nano alerts.yml
```

Paste this Rulebook:

```yaml
groups:
  - name: example
    rules:
      - alert: InstanceDown
        expr: up == 0
        for: 1m
        labels:
          severity: page
        annotations:
          summary: "Instance {{ $labels.instance }} down"
```

**Let's decode the Order:**

- `alert: InstanceDown`: "The name of this alarm is 'InstanceDown'."
- `expr: up == 0`: "Trigger this when `up` equals `0`."
- `for: 1m`: "Wait for 1 minute before screaming (to avoid false alarms)."
- `summary`: "The message to send."

That waiting period is important because noisy systems often have short-lived glitches. Alerting should balance sensitivity with stability so operators are warned about real problems rather than every brief hiccup.

Save and Exit (`Ctrl+X`, `Y`, `Enter`).

*This step is checked by the lab.*

## 4. Load the Rules

We wrote the Rulebook, but we haven't given it to Prometheus yet. We need to reference it in the main config.

This again shows Prometheus's split between data and policy. Metrics are one part of monitoring, while rule files define what conditions should matter operationally.

First, open the main Prometheus configuration file.

```bash
nano prometheus.yml
```

Locate the `rule_files:` section. Update it to include your new alert file. **Important**: Make sure the indentation matches exactly!

```yaml
rule_files:
  - "alerts.yml"
```

Save your changes and exit the editor.

Finally, restart Prometheus so it reads the new rules. We'll stop any running instance first to be safe, then start it again.

```bash
pkill prometheus
./prometheus --config.file=prometheus.yml > prometheus.log 2>&1 &
```

*This step is checked by the lab.*

## 5. Verify the Alert

The Guard has the orders. Let's make sure they remember them.

We can ask the Prometheus API: "What rules do you have?"

```bash
curl -s http://localhost:9090/api/v1/rules | grep "InstanceDown"
```

- If you see `"InstanceDown"`, it means **Success!** Prometheus knows the rule.
- If you see nothing, it means Prometheus didn't load the file correctly (check your `prometheus.yml` indentation!).

You can also check this in the Prometheus UI:

1. Click the **Prometheus** tab to open the dashboard.
2. Click **Status** -> **Rules** in the top menu.
3. You should see your `InstanceDown` rule listed there.

*This step is checked by the lab.*

## 6. Summary

In this lab, you taught Prometheus to watch out for danger.

You learned:

1. **Rulebooks**: Creating specific files for alarms (`alerts.yml`).
2. **Orders**: Describing what a "failure" looks like (`up == 0`).
3. **Loading**: Telling Prometheus to read the rulebook.

Now, if a server dies, Prometheus will know. But who does it tell? That's the job of the **AlertManager**, which we will explore next.

