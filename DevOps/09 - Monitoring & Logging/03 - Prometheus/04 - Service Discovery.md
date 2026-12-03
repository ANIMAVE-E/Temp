# Service Discovery

*Monitoring & Logging › Prometheus*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-service-discovery

Arjun ran the platform team at an edtech company in Pune. On board exam results day, traffic to the results API climbed fast, and the EC2 Auto Scaling group did its job: it grew from 6 instances to 22 in about 15 minutes. Prometheus, however, was still reading a `prometheus.yml` with six IP addresses typed in by hand months ago.

A bad environment variable in the new launch template meant four of the fresh instances returned 502 errors. The load balancer kept sending them traffic. Grafana looked calm because it only saw the original six healthy servers. For 35 minutes, roughly 1.2 lakh students saw an error page before someone checked the load balancer in the AWS console.

The next morning the group scaled back in and terminated the oldest instances, which were the six that Prometheus knew. At 3:10 AM the `InstanceDown` alert paged Arjun for machines that no longer existed. The monitoring was wrong in both directions: blind to new servers and loud about dead ones. Service discovery fixes both.

![Map of this topic. A black header node reads Service Discovery and points to six parts in two rows. First row: why static lists break because servers come and go, in yellow. EC2 discovery with tags and IAM roles. File discovery with JSON lists for anything. Second row: relabeling to keep, drop and rename, in yellow. Kubernetes discovery with pods and annotations. Interview questions on meta labels and debugging, in grey.](../images/monitoring-logging-service-discovery/1796025807013-305020520.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Service Discovery Is

> 💡 **In one line**
> 
> Service discovery is the way Prometheus builds its list of scrape targets automatically, by asking a source of truth such as the AWS EC2 API, the Kubernetes API, Consul or a file, and refreshing that list as machines and pods appear and disappear.

The previous lesson ended with a static list of exporters. That works for three servers that never change. It stops working once something else decides how many servers you have: an Auto Scaling group, a Kubernetes Deployment, a Terraform module run by another team. Those systems already know exactly what is running. Service discovery lets Prometheus ask them instead of asking you.

Discovery only answers one question: *what should I scrape?* It does not install exporters or open ports. A discovered target with no exporter behind it simply shows up as down.

---

## 2. The Discovery Mechanisms You Will Use

Prometheus ships with many built in mechanisms. Each is a block inside a scrape job, named `<something>_sd_configs`. These are the common ones.

| Mechanism | Config key | Use it when | How it refreshes |
|---|---|---|---|
| Static list | static_configs | A few fixed hosts | Only when you edit the file and reload |
| File | file_sd_configs | On premises, or any tool that can write JSON | Watches the file, plus refresh_interval (default 5m) |
| AWS EC2 | ec2_sd_configs | Virtual machines on AWS | Polls the EC2 API (default 60s) |
| Kubernetes | kubernetes_sd_configs | Pods, services and nodes in a cluster | Watches the API, updates within seconds |
| Consul | consul_sd_configs | Services registered in Consul | Blocking queries to Consul |
| DNS | dns_sd_configs | SRV or A records for a service | Re-resolves (default 30s) |
| HTTP | http_sd_configs | An internal API that lists targets | Polls the URL (default 60s) |

Azure, Google Compute Engine, OpenStack, Docker, Nomad and others have their own mechanisms too. The pattern is identical for all of them, so learning two or three well is enough.

---

## 3. How Discovery Feeds the Scrape Loop

![How discovery feeds scraping, in two rows. First row: a discovery source such as EC2, Kubernetes or a file, in black, produces target groups, each with an address plus meta labels. relabel_configs, in yellow, keeps, drops or rewrites them. Second row: final targets with the meta labels removed. The scrape loop, in black, pulls /metrics from each one.](../images/monitoring-logging-service-discovery/1796025807806-260991751.png)

*Discovery produces raw candidates; relabeling decides what actually gets scraped and how it is labelled.*

Every mechanism returns **target groups**: an `__address__` such as `10.20.3.41:9100`, plus a set of **meta labels** that start with `__meta_`. EC2 gives you `__meta_ec2_instance_id`, `__meta_ec2_availability_zone` and one `__meta_ec2_tag_<key>` per tag. Kubernetes gives you namespace, pod name, pod labels and annotations.

Then `relabel_configs` runs, rule by rule. This is where you filter and shape targets. After relabeling, every label that still starts with `__` is thrown away, so any meta label you want to keep must be copied to a normal label.

| Relabel action | What it does | Typical use |
|---|---|---|
| keep | Drops targets whose source labels do not match regex | Only scrape pods annotated for scraping |
| drop | Drops targets whose source labels match regex | Skip a noisy test environment |
| replace | Writes a new value into target_label (the default action) | Copy a tag into a service label |
| labelmap | Copies every label matching regex to a new name | Turn all pod labels into normal labels |
| labeldrop / labelkeep | Removes or keeps labels by name | Clean up labels you do not want |
| hashmod | Puts a hash of labels into a label | Split targets across several Prometheus servers |

A few special labels control the scrape itself: `__address__` is where to connect, `__metrics_path__` is the path (default `/metrics`), `__scheme__` is http or https, and `__param_<name>` adds URL parameters.

---

## 4. EC2 Discovery: Arjun's Fix

On AWS, the cleanest approach is to tag every instance that should be monitored and let Prometheus find them by tag.

```yaml
scrape_configs:
  - job_name: ec2-nodes
    ec2_sd_configs:
      - region: ap-south-1
        port: 9100
        refresh_interval: 60s
        filters:
          - name: tag:monitoring
            values: [enabled]
          - name: instance-state-name
            values: [running]
    relabel_configs:
      - source_labels: [__meta_ec2_tag_Name]
        target_label: name
      - source_labels: [__meta_ec2_tag_service]
        target_label: service
      - source_labels: [__meta_ec2_availability_zone]
        target_label: az
      - source_labels: [__meta_ec2_instance_id]
        target_label: instance
```

*Filters run on the AWS side, so only running instances tagged monitoring=enabled come back. The address defaults to the private IP plus the port you set.*

- **filters:** the same filter names as the EC2 DescribeInstances API. Filtering here is cheaper than dropping targets later.
- **port:** added to the private IP to form `__address__`. One job per exporter port is the usual layout.
- **instance label:** set to the instance ID, so dashboards stay readable after IPs are reused by new machines.

Prometheus needs permission to call the EC2 API. Attach an IAM role to the Prometheus instance with this policy. Never put access keys in `prometheus.yml`.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["ec2:DescribeInstances", "ec2:DescribeAvailabilityZones"],
      "Resource": "*"
    }
  ]
}
```

*DescribeInstances is required. DescribeAvailabilityZones is optional and adds the zone ID label.*

---

## 5. Kubernetes Discovery and the Annotation Pattern

Inside a cluster, `kubernetes_sd_configs` watches the Kubernetes API and supports the roles `node`, `service`, `pod`, `endpoints`, `endpointslice` and `ingress`. Prometheus needs a ClusterRole with get, list and watch on the objects it discovers.

A very common convention is to mark pods with `prometheus.io/*` annotations. Kubernetes and Prometheus give these annotations no special meaning; they only work because the relabel rules below read them.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: exams
spec:
  replicas: 3
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
        team: exams
      annotations:
        prometheus.io/scrape: "true"
        prometheus.io/port: "8080"
        prometheus.io/path: /metrics
    spec:
      containers:
        - name: app
          image: ghcr.io/example/results-api:2.4.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*Annotations are strings, so "true" and "8080" must be quoted.*

```yaml
scrape_configs:
  - job_name: kubernetes-pods
    kubernetes_sd_configs:
      - role: pod
    relabel_configs:
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_scrape]
        action: keep
        regex: "true"
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_path]
        action: replace
        target_label: __metrics_path__
        regex: (.+)
      - source_labels: [__address__, __meta_kubernetes_pod_annotation_prometheus_io_port]
        action: replace
        regex: ([^:]+)(?::\d+)?;(\d+)
        replacement: "$1:$2"
        target_label: __address__
      - action: labelmap
        regex: __meta_kubernetes_pod_label_(.+)
      - source_labels: [__meta_kubernetes_namespace]
        target_label: namespace
      - source_labels: [__meta_kubernetes_pod_name]
        target_label: pod
```

*Dots and slashes in annotation names become underscores in meta labels. Multiple source labels are joined with a semicolon before the regex runs.*

![Kubernetes pod discovery in two rows. First row: the Kubernetes API, in black, is watched for pods. Prometheus gets every pod with its meta labels. A keep rule, in yellow, keeps only pods whose scrape annotation is true. Second row: the path and port come from annotations, in yellow. Labels are copied, such as app, namespace and pod. Prometheus scrapes the pod IP on port 8080, in black.](../images/monitoring-logging-service-discovery/1796025808660-77732935.png)

*Every pod is discovered; relabeling decides which ones become targets and where to scrape them.*

If your cluster runs the Prometheus Operator, you write `ServiceMonitor` and `PodMonitor` objects instead. The Operator turns them into exactly this kind of `kubernetes_sd_configs` plus relabel rules, so the ideas carry over directly.

---

## 6. File Discovery: The Escape Hatch

For bare metal in a data centre, or a source Prometheus has no built in support for, write the target list to a JSON or YAML file. Prometheus watches the file and picks up changes without a reload.

```json
[
  {
    "targets": ["10.40.1.11:9100", "10.40.1.12:9100"],
    "labels": { "env": "prod", "dc": "pune-1", "role": "db" }
  },
  {
    "targets": ["10.40.2.21:9100"],
    "labels": { "env": "prod", "dc": "pune-1", "role": "cache" }
  }
]
```

*/etc/prometheus/targets/nodes.json: each group shares the same labels.*

```yaml
scrape_configs:
  - job_name: onprem-nodes
    file_sd_configs:
      - files:
          - /etc/prometheus/targets/*.json
        refresh_interval: 5m
```

Anything can write these files: an Ansible play, a cron script that reads a CMDB, or a CI job. Write to a temporary file and rename it, so Prometheus never reads half a list.

> 💡 **Discovery is a contract with the source of truth**
> 
> Static configs make you the source of truth, and you will always be one step behind. Discovery moves that job to the system that actually creates the machines. Your job becomes keeping tags, labels and annotations consistent, which is far easier to enforce in a launch template or a Helm chart than in a hand edited target list.

---

## 7. Checking What Prometheus Found

When a target is missing, look at what discovery returned before touching anything. The **Service discovery** page under Status in the Prometheus UI shows every discovered target with its labels before relabeling, and which ones were dropped. The API gives the same view in a terminal.

```bash
curl -s 'http://localhost:9090/api/v1/targets?state=active' | jq -r '.data.activeTargets[] | [.labels.job, .labels.instance, .health] | @tsv'
```

On Arjun's Prometheus server after the fix, during a scale out, the output looked like this; your values will differ.

```plaintext
ec2-nodes	i-0a1b2c3d4e5f60718	up
ec2-nodes	i-0f9e8d7c6b5a40321	up
ec2-nodes	i-03c4d5e6f7a8b9012	unknown
kubernetes-pods	results-api-7d9c6b8f5-x2kqp	up
```

`unknown` means the target was just discovered and has not been scraped yet. Two more checks are worth knowing:

- **promtool check config prometheus.yml:** catches YAML and relabel mistakes before you reload.
- **prometheus_sd_discovered_targets:** a gauge per scrape config showing how many targets discovery returned. If it drops to zero, discovery itself is broken, usually permissions.

---

## 8. Arjun's Results Day, Replayed Properly

1. **Tag at the source:** the launch template adds `monitoring=enabled` and `service=results-api` to every instance.
2. **Grant access:** an IAM role with `ec2:DescribeInstances` is attached to the Prometheus instance.
3. **Swap the job:** the six hard coded IPs are replaced with the `ec2_sd_configs` job above.
4. **Check before reload:** `promtool check config`, then `curl -X POST localhost:9090/-/reload` (the server runs with `--web.enable-lifecycle`).
5. **Verify:** the Service discovery page lists all 6 running instances with service and az labels.
6. **Fix the alert:** `InstanceDown` now only covers discovered targets, so terminated machines simply leave the list.

At the supplementary results a month later the group scaled from 6 to 26. Each new instance appeared in Prometheus within about a minute of entering the running state. One instance failed its health check; the error rate panel showed its 5xx spike within two minutes, and the alert named the exact instance ID. Scale in the next morning produced zero pages.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: discovery only finds targets; an exporter must still be running on each one.
- Reality: prometheus.io annotations are a convention that your relabel rules implement.
- Reality: meta labels vanish after relabeling unless you copy them to normal labels.
- Reality: an IAM role on the instance is enough, and safer than keys.

**❌ Cons**

- Myth: turning on service discovery installs monitoring on new servers.
- Myth: Kubernetes scrapes pods with prometheus.io/scrape on its own.
- Myth: every EC2 tag automatically becomes a label on your metrics.
- Myth: Prometheus needs AWS access keys in its config to discover EC2.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Static IPs for an Auto Scaling group | New instances unseen, dead ones alert | Use ec2_sd_configs with tag filters |
| Discovering every instance in the account | Hundreds of down targets with no exporter | Filter on a monitoring tag and running state |
| Unquoted "true" in annotations | The manifest is rejected; annotation values must be strings | Quote annotation values in YAML |
| Using the private IP as instance | Graphs mix up old and new machines that reuse an IP | Set instance to the instance ID or pod name |
| Copying every meta label | Label explosion and huge series counts | Copy only the few labels you query by |
| Missing RBAC for pods | Discovery returns nothing in Kubernetes | Grant get, list, watch on the discovered objects |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use service discovery instead of static_configs? | Dynamic infrastructure; targets follow the source of truth automatically in both directions |
| What are __meta_ labels? | Metadata from discovery, available during relabeling, dropped afterwards unless copied |
| keep versus drop? | keep removes targets that do not match; drop removes targets that do |
| A new pod is not being scraped. How do you debug? | Service discovery page, check annotations and keep rule, RBAC, then the target error |
| How does Prometheus discover EC2 instances? | ec2_sd_configs, tag filters, IAM role with DescribeInstances, private IP plus port |

#### A weak answer and a strong one

> Service discovery means Prometheus finds services automatically, so we do not have to add them manually.

> Discovery asks a source of truth like the EC2 or Kubernetes API for targets, each with __meta_ labels, and relabel_configs then decides which to keep and which labels survive. In my last team we tagged instances in the launch template, filtered on that tag in ec2_sd_configs and set instance to the instance ID. When a target went missing, the Service discovery page showed it was being dropped by a keep rule because of a typo in the tag.

The strong answer names the moving parts, shows where relabeling fits and finishes with a real debugging story.

---

## 11. Try This Today

File discovery is the quickest way to see targets appear without a restart. You need Docker and about 15 minutes.

```yaml
scrape_configs:
  - job_name: lab
    file_sd_configs:
      - files:
          - /etc/prometheus/targets.json
        refresh_interval: 30s
```

*Save this as prometheus.yml in an empty folder.*

```bash
docker network create mon
docker run -d --name node1 --network mon prom/node-exporter
echo '[{"targets": ["node1:9100"], "labels": {"env": "lab"}}]' > targets.json
docker run -d --name prom --network mon -p 9090:9090 -v "$PWD":/etc/prometheus prom/prometheus
```

- **Watch it:** open localhost:9090, go to the Service discovery page and find node1.
- **Add a target:** start `node2` the same way, add `"node2:9100"` to targets.json and watch it appear without restarting Prometheus.
- **Break it:** add a target that does not exist and see it listed as down with an error.

---

## 12. Key Takeaways

- Service discovery builds the target list from a source of truth such as EC2, Kubernetes, Consul or a file.
- Discovery returns an address plus __meta_ labels; relabel_configs decides what to keep and how to label it.
- Meta labels disappear after relabeling unless you copy them.
- On AWS, filter by tag and use an IAM role; in Kubernetes, grant RBAC and use annotations or ServiceMonitors.
- Debug from the Service discovery page before changing config.
- Next up is **Scraping**, which explains what Prometheus does with each target once it is found: intervals, timeouts, the up metric and how a scrape can fail.
