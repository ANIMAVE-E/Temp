# Custom Monitoring Solution

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Detached Command Execution, Network Connection Inspection, Connectivity Testing, Terminal File Editing, Text Pattern Searching, Directory Navigation, Filesystem Paths, File Creation, Output Redirection, Process Inspection |
| Lab page | [https://labex.io/labs/custom-monitoring-solution-636750](https://labex.io/labs/custom-monitoring-solution-636750) |

> In this challenge, you will build a complete monitoring pipeline. You will start Node Exporter, configure Prometheus to scrape metrics, and set up a custom alert for high CPU load.

## Steps

1. Introduction
2. Start Node Exporter *(checked)*
3. Configure Prometheus *(checked)*
4. Create High Load Alert *(checked)*
5. Launch and Verify *(checked)*
6. Summary

---

## 1. Introduction

You are a Junior DevOps Engineer at a data center. Your manager has assigned you a critical task: deploy a complete monitoring stack for a new Linux server.

The tools (Node Exporter and Prometheus) have already been downloaded to your server, but they are not running or configured.

You need to:

1. **Start the Sensor**: Launch Node Exporter.
2. **Connect the Camera**: Configure Prometheus to scrape the sensor.
3. **Set up Alerts**: Configure an alarm for high CPU load.
4. **Launch**: Start the system and verify it works.

This challenge will test your ability to configure and link these components using the skills learned in the previous labs.

## 2. Start Node Exporter

The Node Exporter files are located in `/home/labex/project/node_exporter`. Your first task is to start the service so it begins exposing metrics.

### Tasks

Start Node Exporter from `/home/labex/project/node_exporter` and leave it running in the background so Prometheus can scrape metrics from port `9100`.

### Requirements

- Run the `node_exporter` binary from `/home/labex/project/node_exporter`.
- Start it in the background.
- Leave it listening on port `9100`.
- After starting it, the metrics endpoint on `http://localhost:9100/metrics` must respond.

### Examples

Checking the metrics:

```bash
curl http://localhost:9100/metrics | head
```

### Hints

<details>
<summary>Background Command</summary>

Use a background-safe command so the exporter keeps running after the shell prompt returns. Save the output to a log file in the same directory.

</details>

*This step is checked by the lab.*

## 3. Configure Prometheus

Prometheus is installed in `/home/labex/project/prometheus`. You need to configure it to "watch" the Node Exporter you just started.

### Tasks

Edit `/home/labex/project/prometheus/prometheus.yml` so Prometheus keeps scraping itself on `localhost:9090` and also adds a new scrape job named `node_exporter` for `localhost:9100`.

### Requirements

- Make the change in `/home/labex/project/prometheus/prometheus.yml`.
- Keep the existing `prometheus` scrape job.
- Add a second job named `node_exporter`.
- Set the `node_exporter` target to `localhost:9100`.

### Examples

Your `scrape_configs` section should look like this:

```yaml
scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: "node_exporter"
    static_configs:
      - targets: ["localhost:9100"]
```

### Hints

<details>
<summary>Job Configuration</summary>

Add the new job under `scrape_configs`. YAML indentation matters, so keep the new job aligned with the existing scrape job.

</details>

*This step is checked by the lab.*

## 4. Create High Load Alert

You want to be notified if the server is working too hard. You will create a custom alert rule.

### Tasks

Create `/home/labex/project/prometheus/alerts.yml` with a `host_alerts` rule group containing a `HighCpuLoad` alert, then update `prometheus.yml` so Prometheus loads that rule file.

### Requirements

- Create the file `alerts.yml` inside `/home/labex/project/prometheus`.
- Define a rule group named `host_alerts`.
- Define an alert named `HighCpuLoad`.
- Use the exact expression `rate(node_cpu_seconds_total[1m]) > 0.5`.
- Set `for: 1m`.
- Reference `alerts.yml` from `prometheus.yml` under `rule_files`.

### Examples

**alerts.yml**:

```yaml
groups:
  - name: host_alerts
    rules:
      - alert: HighCpuLoad
        expr: ...
```

**prometheus.yml**:

```yaml
rule_files:
  - "alerts.yml"
```

### Hints

<details>
<summary>Rule Syntax</summary>

Build the rule with three required parts: the alert name, the expression, and the `for` duration. Then make sure `prometheus.yml` includes the rule file path.

</details>

*This step is checked by the lab.*

## 5. Launch and Verify

Finally, let's launch the system and verify the configuration.

The alert definition lives in `alerts.yml`, but Prometheus will not read it unless `prometheus.yml` references that file under `rule_files`.

### Tasks

Start Prometheus from `/home/labex/project/prometheus` in the background, then verify from the command line that the `HighCpuLoad` rule is loaded.

### Requirements

- Start the `prometheus` binary from `/home/labex/project/prometheus`.
- Keep Prometheus running in the background.
- Confirm that the Prometheus Rules API at `http://localhost:9090/api/v1/rules` contains `HighCpuLoad`.

### Examples

Checking for rules:

```bash
curl -s http://localhost:9090/api/v1/rules | grep HighCpuLoad
```

### Hints

<details>
<summary>Start Command</summary>

Run the Prometheus binary from the directory that contains both `prometheus` and `prometheus.yml`. Save the process output to a log file.

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully configured a complete monitoring pipeline.

In this challenge, you:

1. started the **Node Exporter** to collect system metrics.
2. connected **Prometheus** to scrape those metrics.
3. implemented an **Alert Rule** to detect high CPU usage.

This challenge simulated a real-world task where the monitoring tools are provisioned (downloaded) by an automation script (like Ansible), and your job is to configure and launch them correctly.

