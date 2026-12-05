# Monitoring Linux with Node Exporter

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Navigation, Detached Command Execution, Connectivity Testing, Network Connection Inspection, Remote File Transfer, Archive Operations, File Copying, Elevated Privileges, Terminal File Editing, Process Signals, Text Pattern Searching |
| Lab page | [https://labex.io/labs/monitoring-linux-with-node-exporter-636580](https://labex.io/labs/monitoring-linux-with-node-exporter-636580) |

> In this lab, you will learn how to install and configure Node Exporter to collect Linux host metrics (CPU, Memory, Disk) and integrate it with Prometheus.

## Steps

1. Introduction
2. Install Node Exporter *(checked)*
3. Start the Exporter *(checked)*
4. Configure Prometheus *(checked)*
5. Restart and Verify *(checked)*
6. Summary

---

## 1. Introduction

In the previous lab, Prometheus was running, but it still needed a source of host metrics to scrape.

To see things like "How hot is the room?" (CPU Usage) or "Is the room full?" (Disk Space), we need a helper.

We call this helper an **exporter**.

Exporters are a core Prometheus pattern. They translate system or application state into the metric format Prometheus expects, so the monitoring server does not need to understand every target type directly.

- It's like a **Sensor** you stick on the wall.
- It reads the room stats and shows them on a little screen.
- The Camera then zooms in on that screen to record the data.

An exporter is a program that exposes metrics in Prometheus's expected format. In this lab, you will install **Node Exporter**, which provides Linux host metrics such as CPU, memory, and filesystem data.

## 2. Install Node Exporter

First, let's get the Sensor (Node Exporter).

Start by navigating to your workspace.

```bash
cd ~/project
```

Next, download the Node Exporter package.

```bash
wget https://github.com/prometheus/node_exporter/releases/download/v1.10.2/node_exporter-1.10.2.linux-amd64.tar.gz
```

Once downloaded, unpack the archive using the `tar` command.

```bash
tar xvfz node_exporter-1.10.2.linux-amd64.tar.gz
```

To install the software properly, move the binary file into a system folder where it can be executed easily. This folder is `node_exporter-1.10.2.linux-amd64`, and we will copy the `node_exporter` binary to `/usr/local/bin/`.

```bash
cd node_exporter-1.10.2.linux-amd64
sudo cp node_exporter /usr/local/bin/
```

Finally, verify that the installation was successful by checking the version.

```bash
node_exporter --version
```

If you see version numbers, the sensor is ready.

*This step is checked by the lab.*

## 3. Start the Exporter

Now we need to turn the sensor on.

Once the exporter runs, it becomes a scrape target rather than a monitoring system by itself. It exposes metrics; Prometheus is still the component responsible for collecting and storing them over time.

We want it to keep running even if we close the terminal. We use a command called `nohup` (No Hang Up) for this, combined with `&` to run it in the background.

```bash
nohup node_exporter > node_exporter.log 2>&1 &
```

Node Exporter displays its data on port `9100`. Let's peek at it using `curl` to confirm it is broadcasting data.

```bash
curl http://localhost:9100/metrics
```

You should see a LOT of text scrolling by.

- `node_cpu_seconds...`: That's CPU data.
- `node_memory_MemFree...`: That's free memory.

The sensor is working!

You can also view the raw metrics in your browser if you like. We have pre-configured a tab for you:

Click the **Node Exporter** tab in the top left menu of the LabEx interface.

![Node Exporter](../../../images/636580/20260115-17-00-39-a8Fr4q7V@2x.png)

*This step is checked by the lab.*

## 4. Configure Prometheus

The Sensor is on, but the Camera doesn't know about it yet. We need to update the Camera's configuration.

This separation between exporter and scrape configuration is important. A target can expose useful metrics, but nothing is truly monitored until Prometheus is told to scrape it.

First, navigate to the Prometheus installation folder.

```bash
cd ~/project/prometheus
```

Open the configuration file using the `nano` editor.

```bash
nano prometheus.yml
```

Scroll to the bottom of the file. You will see the existing `prometheus` job. Add a new `node_exporter` job block right below it. **Crucially, make sure the indentation (spaces) matches exactly!**

```yaml
- job_name: "node_exporter"
  static_configs:
    - targets: ["localhost:9100"]
```

Your full `scrape_configs` section should look like this:

```yaml
scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: "node_exporter"
    static_configs:
      - targets: ["localhost:9100"]
```

Save your changes (`Ctrl+O`, `Enter`) and actul (`Ctrl+X`).

*This step is checked by the lab.*

## 5. Restart and Verify

Now we need to restart the Camera (Prometheus) so it reads the new config.

After the restart, the key question becomes target health: did Prometheus successfully discover the exporter and mark it as UP?

Start Prometheus using `nohup` to run it in the background. We will stop any existing instance first to avoid conflicts.

```bash
pkill prometheus
nohup ./prometheus --config.file=prometheus.yml > prometheus.log 2>&1 &
```

Now, verify the connection. Prometheus provides an API to check its status. Let's ask it: "Are your targets UP?"

```bash
curl -s http://localhost:9090/api/v1/targets
```

The output is messy JSON. To make it clearer, filter the output for the word "up".

```bash
curl -s http://localhost:9090/api/v1/targets | grep "up"
```

If you see `"health":"up"`, it means the Camera successfully connected to the Sensor!

You can also verify this in the Prometheus Web UI:

1. Click the **Prometheus** tab to open the dashboard.
2. Click **Status** -> **Targets** in the top menu.
3. You should see `node_exporter` listed as **UP**.

*This step is checked by the lab.*

## 6. Summary

In this lab, you expanded your security system.

You learned:

1. **The Sensor**: How to install Node Exporter to read system stats.
2. **The Connection**: How to point Prometheus at port `9100`.

Now standard system metrics (CPU, Memory, Disk) are being recorded. In the next lab, we will learn how to **Ask Questions** (Query) about this data.

