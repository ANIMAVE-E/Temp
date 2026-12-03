# Data Sources

*Monitoring & Logging › Grafana*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-data-sources

Manav was a DevOps engineer at a logistics startup in Gurugram that tracked about 1,200 delivery vans. The company ran three Grafana instances, one each for dev, staging and production. Over two years, data sources had been added by hand through the UI by whoever needed one. Nobody had written down what pointed where.

One Tuesday at 7 PM, the busiest hour for deliveries, every one of the 40 production dashboards showed *No data*. Prometheus was fine. The problem was the Prometheus data source URL, which someone had once pasted as a pod IP, `http://10.42.3.17:9090`. A Kubernetes node upgrade that afternoon had moved the Prometheus pod to a new IP. It took 50 minutes to find, and during that time two vans broke down on the Delhi Mumbai Expressway with nobody watching the alerts. The next week a dashboard copied from staging to production failed with *Datasource not found*, because the same Prometheus had a different uid in each instance. Manav decided data sources would never be clicked together again.

![Map of this topic. A black header node labelled Data Sources points to a dashed box with six parts. Yellow: what a data source is, its URL, auth and settings. Yellow: provisioning as code, YAML with a fixed uid. White: common types, for metrics, logs, traces and SQL. White: correlations, from metrics to logs to traces. White: add and test, with the UI, the API and the health check. Grey: interview questions, what they really ask.](../images/monitoring-logging-data-sources/1796025776309-983793491.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Data Source Is

> 💡 **In one line**
> 
> A data source in Grafana is a saved connection to one backend, such as a Prometheus server, a Loki cluster, a CloudWatch region or a PostgreSQL database, holding its type, URL, credentials and options, so every panel and alert rule can query it by reference.

A panel never stores a URL or a password. It stores a pointer to a data source, and the data source holds the connection details. Change the URL once and every panel that uses it follows. Point it at the wrong place and every panel breaks at once, which is what Manav saw.

Each data source has a **type**, which picks the plugin that knows how to talk to that backend, a human friendly **name** and a **uid**. The uid is the stable identifier that dashboards and alert rules actually use, so it matters far more than the name.

---

## 2. The Types You Will Meet

Grafana ships with plugins for most backends a DevOps team runs. The type id is what you write in provisioning files.

| Backend | Type id | Used for | Usual port |
|---|---|---|---|
| Prometheus | prometheus | Metrics with PromQL | 9090 |
| Loki | loki | Logs with LogQL | 3100 |
| Tempo | tempo | Traces with TraceQL | 3200 |
| Elasticsearch | elasticsearch | Logs and search | 9200 |
| Amazon CloudWatch | cloudwatch | AWS metrics and logs | AWS API |
| Azure Monitor | grafana-azure-monitor-datasource | Azure metrics, logs, Resource Graph | Azure API |
| Google Cloud Monitoring | stackdriver | GCP metrics | GCP API |
| PostgreSQL | grafana-postgresql-datasource | Business data with SQL | 5432 |
| MySQL | mysql | Business data with SQL | 3306 |

There are also three special ones. **Mixed** lets one panel query several data sources. **-- Grafana --** gives built in random test data and annotations. **-- Dashboard --** reuses the result of another panel on the same dashboard, which saves a second query.

---

## 3. How Grafana Uses a Data Source

![How a data source is used, from top to bottom. A white Panel JSON node refers to datasource uid prom-main. It points to a yellow Data source record node holding type, url and jsonData. The record points to a grey secureJsonData node, encrypted with secret_key, and to a white Prometheus plugin node that builds the HTTP call. The secureJsonData node also feeds the plugin. The plugin points to a black Prometheus server node on port 9090 inside the cluster.](../images/monitoring-logging-data-sources/1796025777452-412254965.png)

*Panels hold only a uid. The data source record and its encrypted secrets turn that into a real call.*

- **url:** where the backend lives. Use a stable DNS name, never a pod or container IP.
- **access:** `proxy`, shown as *Server* in the UI, means the Grafana server makes the call. The old *Browser* mode sent viewers straight to the backend and is deprecated for most data sources.
- **jsonData:** plain options for that type, such as the HTTP method or scrape interval for Prometheus.
- **secureJsonData:** passwords, tokens and keys. Grafana encrypts them with its `secret_key` and never sends them back to the browser.
- **isDefault:** the data source a new panel picks first. Only one per organization.

---

## 4. Adding One by Hand, and Testing It

In the UI, go to *Connections*, then *Data sources*, then *Add new data source*. Pick the type, fill in the URL and auth, and click *Save & test*. That button runs the plugin's health check, which is worth automating too.

The same check is available over the HTTP API with a service account token. The output below is from a Grafana 12 instance; your uids and URLs will differ.

```bash
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" \
  https://grafana.example.in/api/datasources \
  | jq -r '.[] | [.uid, .type, .url] | @tsv'

curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" \
  https://grafana.example.in/api/datasources/uid/prom-main/health | jq .
```

*List every data source with its uid, type and URL, then run the health check for one of them.*

```plaintext
prom-main	prometheus	http://prometheus-operated.monitoring.svc:9090
loki-main	loki	http://loki-gateway.monitoring.svc
tempo-main	tempo	http://tempo.monitoring.svc:3200
{
  "message": "Successfully queried the Prometheus API.",
  "status": "OK"
}
```

Run the first command on each of your Grafana instances and compare. If a uid differs between staging and production, dashboards will not move cleanly between them. If a URL is an IP address, it will break one day.

---

## 5. Provisioning Data Sources as Code

Grafana reads YAML files from `/etc/grafana/provisioning/datasources/` at startup and creates or updates the data sources they describe. This is how Manav fixed both problems for good.

```yaml
apiVersion: 1

datasources:
  - name: Prometheus
    uid: prom-main
    type: prometheus
    access: proxy
    url: http://prometheus-operated.monitoring.svc:9090
    isDefault: true
    editable: false
    jsonData:
      httpMethod: POST
      timeInterval: 15s
      exemplarTraceIdDestinations:
        - name: trace_id
          datasourceUid: tempo-main

  - name: Loki
    uid: loki-main
    type: loki
    access: proxy
    url: http://loki-gateway.monitoring.svc
    jsonData:
      maxLines: 1000
      derivedFields:
        - name: TraceID
          matcherRegex: "trace_id=(\\w+)"
          url: "$${__value.raw}"
          datasourceUid: tempo-main

  - name: Tempo
    uid: tempo-main
    type: tempo
    access: proxy
    url: http://tempo.monitoring.svc:3200
    jsonData:
      tracesToLogsV2:
        datasourceUid: loki-main
        filterByTraceID: true

  - name: Orders DB
    uid: orders-pg
    type: grafana-postgresql-datasource
    url: orders-db.internal:5432
    user: grafana_ro
    jsonData:
      database: orders
      sslmode: require
    secureJsonData:
      password: $ORDERS_DB_PASSWORD
```

*datasources.yaml: metrics, logs, traces and a read only SQL user, each with a fixed uid.*

- **uid:** set it yourself. The same file on dev, staging and production gives the same uid, so dashboards move between them unchanged.
- **editable: false:** the UI shows the data source as managed by config, so nobody can quietly change the URL.
- **timeInterval:** tells Grafana your scrape interval, so `$__rate_interval` and step sizes are calculated correctly.
- **$ORDERS_DB_PASSWORD:** Grafana expands environment variables in provisioning files, so the secret comes from the environment, not Git. Write `$$` when you need a literal dollar sign, as in the derived field.

![Provisioning flow in two rows. Top row from left to right: a white Git repo node holding datasources.yaml. A white File or ConfigMap node, mounted into Grafana. A yellow Grafana starts node that reads provisioning. An arrow goes down to the bottom row. Bottom row from left to right: a yellow Create or update node, matched by uid. A white Locked in the UI node, no manual drift. A black Same uid everywhere node, across dev, staging and prod.](../images/monitoring-logging-data-sources/1796025778218-121549433.png)

*One reviewed file in Git becomes the same data sources on every Grafana instance.*

On Kubernetes with the kube-prometheus-stack Helm chart, a sidecar container in the Grafana pod loads data sources from any ConfigMap with the label `grafana_datasource: "1"`. No restart is needed.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: grafana-datasource-loki
  namespace: monitoring
  labels:
    grafana_datasource: "1"
data:
  loki.yaml: |
    apiVersion: 1
    datasources:
      - name: Loki
        uid: loki-main
        type: loki
        access: proxy
        url: http://loki-gateway.monitoring.svc
```

*A data source shipped as a ConfigMap. Keep passwords in a Secret and pass them as environment variables, never in the ConfigMap.*

---

## 6. Cloud Data Sources and Correlations

#### Cloud credentials without keys

Cloud data sources should use the identity of the machine or pod, not long lived access keys pasted into a form.

```yaml
apiVersion: 1

datasources:
  - name: CloudWatch Mumbai
    uid: cw-mumbai
    type: cloudwatch
    jsonData:
      authType: default
      defaultRegion: ap-south-1
```

*authType default uses the AWS SDK credential chain, so an IAM role on EC2 or on an EKS pod supplies credentials.*

Azure Monitor works the same way with a managed identity, and Google Cloud Monitoring with a service account. For SQL data sources, always use a database user with read only grants on the tables Grafana needs. A panel query is just SQL, and anyone with Editor rights can type one.

#### Correlations

The YAML above also wires the three pillars together. `exemplarTraceIdDestinations` lets you click a dot on a Prometheus latency graph and open that exact trace in Tempo. `derivedFields` turns `trace_id=abc123` in a Loki log line into a link to Tempo. `tracesToLogsV2` takes you from a slow span back to its logs. This works only because each one refers to the others by a fixed uid.

> **Note**
> 
> Grafana never copies data out of a data source into its own database. Every panel refresh is a fresh query, so a slow or overloaded backend shows up directly as a slow dashboard.

---

## 7. Manav's Data Sources, Rebuilt

The fix took two days, most of it testing.

1. **Take stock:** run the API listing on all three instances and note every uid, type and URL.
2. **Pick stable names:** replace the pod IP with the Kubernetes Service name `prometheus-operated.monitoring.svc`.
3. **Write one file:** put all data sources in one provisioning YAML with fixed uids, reviewed in Git.
4. **Keep secrets out:** pass database passwords from a Kubernetes Secret as environment variables.
5. **Fix old dashboards:** update panels that referenced the old uids, once, with a small script against the dashboard API.
6. **Check health in CI:** after each deploy, call the health endpoint for every data source and fail the pipeline if one is not OK.

> 💡 **What changed**
> 
> When Prometheus moved to a new node a month later, nothing happened. The Service name followed the pod, every dashboard kept working, and a dashboard built on staging worked on production the first time because `prom-main` meant the same thing everywhere.

---

## 8. Common Myths

**✅ Pros**

- Reality: Grafana queries each data source live and stores none of its data.
- Reality: dashboards refer to data sources by uid, so the uid must be stable.
- Reality: secrets in secureJsonData are encrypted and never sent to the browser.
- Reality: one panel can combine several data sources with the Mixed data source.

**❌ Cons**

- Myth: adding a data source imports its data into Grafana.
- Myth: the name is what matters, so renaming is harmless and uids are random noise.
- Myth: anyone who can view a dashboard can see the database password.
- Myth: each panel can only ever show one backend.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a pod or container IP as the URL | Dashboards break when the pod moves | Use a Service or DNS name |
| Letting Grafana generate random uids | Dashboards fail when moved between instances | Set uid yourself in provisioning |
| A SQL data source with a read write user | Any Editor can run UPDATE or DROP from a panel | Create a read only database user |
| Access keys typed into the CloudWatch form | Long lived keys leak and are hard to rotate | Use an IAM role with authType default |
| Passwords committed in provisioning YAML | Secrets end up in Git history | Use environment variables from a secret store |

---

## 10. Interview Questions on This Topic

Expect these in SRE and platform rounds, often right after a question on Grafana architecture.

| Question | What a strong answer includes |
|---|---|
| What is a Grafana data source? | A saved connection with type, URL, auth and options; panels refer to it by uid |
| Server versus browser access? | Server means Grafana makes the call and keeps secrets; browser mode is deprecated |
| How do you manage data sources across environments? | Provisioning YAML in Git with fixed uids and secrets from the environment |
| How do you jump from a metric to a trace? | Exemplars on Prometheus, derived fields on Loki, trace to logs on Tempo |
| How do you secure a SQL data source? | Read only user, TLS, secrets in secureJsonData, limited Editor access |

#### A weak answer and a strong one

> I add data sources in the Grafana UI. I go to settings, add Prometheus, put the URL and click save and test.

> We provision data sources from a YAML file in Git, with a fixed uid for each, so dashboards move between dev, staging and production unchanged. URLs are Kubernetes Service names, secrets come from environment variables, and SQL sources use read only users. Exemplars and derived fields link Prometheus and Loki to Tempo, and our pipeline calls each data source's health endpoint after every deploy.

The strong answer covers repeatability, safety and correlation, and each claim is something the interviewer can dig into.

---

## 11. Try This Today

About 30 minutes with Docker, free.

- **Start two containers:** create a network with `docker network create mon`, then run `docker run -d --name prom --network mon -p 9090:9090 prom/prometheus` and `docker run -d --name grafana --network mon -p 3000:3000 grafana/grafana:12.1.0`.
- **Add it by hand:** in Grafana, add a Prometheus data source with URL `http://prom:9090` and click *Save & test*.
- **Do it as code:** write a provisioning file with `uid: prom-main`, mount it at `/etc/grafana/provisioning/datasources/` and start a fresh Grafana container.
- **Check it:** create a service account token and call `/api/datasources/uid/prom-main/health` with curl.

---

## 12. Key Takeaways

- A data source is a saved connection: type, URL, auth and options. Panels and alert rules refer to it by uid.
- Use stable DNS names for URLs and set uids yourself, so dashboards work on every instance.
- Provision data sources from YAML in Git, with secrets from environment variables.
- Use IAM roles or managed identities for cloud data sources and read only users for SQL.
- Exemplars, derived fields and trace to logs links connect metrics, logs and traces.
- Next up is **Dashboards**, which shows how to organize panels, rows, folders and time ranges into dashboards people actually use, and how to keep them in Git.
