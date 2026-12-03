# Log filtering

*OpenShift › Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-log-filtering

Prisha was a platform engineer at a quick commerce startup in Gurugram. Its OpenShift cluster ran 600 pods across order, payment, rider and catalogue services, and every application log was forwarded to the company's Splunk, whose licence covered 200 GB of ingestion a day. For months the cluster sent about 150 GB a day. Then, over three weeks, it crept up to 340 GB.

The Splunk admin started sending licence warnings every morning. At the same time, the in cluster LokiStack began rejecting writes during the evening rush, and the collector logs filled with HTTP 429 errors because tenants were hitting their ingestion limits. Searching for a failed payment now took over a minute. When Prisha finally looked at what was being stored, most of it was noise: debug logs that someone had switched on in two namespaces and never switched off, service mesh access logs, health check lines from 600 pods, and long annotation fields copied onto every single line.

![Map of this topic. A black header node, Log filtering, points to six parts. Where to filter: four places to cut volume. Pruning fields: smaller lines, same story. Input selectors: namespaces and containers. Wiring pipelines: different rules per output. Drop filters: debug and health checks. Interview questions: what they really ask.](../images/openshift-log-filtering/1796023506180-802285737.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Filtering Means

> 💡 **In one line**
> 
> Log filtering is deciding, as early as possible, which log lines and which fields are worth sending and storing, so that the logs you keep are useful, affordable and fast to search.

Every line you collect costs CPU in the collector, network to the store, disk in the store and often licence money. Filtering is not about hiding problems. It is about removing lines nobody will ever read, so the ones that matter are easy to find.

| Where you filter | How in OpenShift Logging 6 | Saves storage? |
|---|---|---|
| At the input | includes, excludes and a label selector on a custom input | Yes, lines are never read |
| In a filter | drop removes whole lines; prune removes fields | Yes, before sending |
| In a pipeline | Send each input only to the outputs that need it | Yes, per output |
| At query time | LogQL in the console or Grafana | No, data is already stored |
| In the app | Set the right log level in production | Yes, and saves app CPU too |

> The cheapest log line is the one your app never writes. The next cheapest is the one the collector never sends.

---

## 2. Where Filtering Happens in the Collector

![The filtering path from top to bottom. Node log files contain every container and every line. Input selectors, highlighted yellow, pick which namespaces and containers to read. The drop filter, highlighted yellow, removes whole lines. The prune filter removes fields from the remaining lines. The outputs, shown in black, are LokiStack, Splunk and Kafka.](../images/openshift-log-filtering/1796023507005-429377813.png)

*Filtering narrows the stream in steps: first which pods, then which lines, then which fields.*

All of this lives in one `ClusterLogForwarder`. Inputs decide what is read, `spec.filters` defines named filters, and each pipeline lists the filters to apply with `filterRefs`, in order. A filter does nothing until a pipeline references it.

| Filter type | What it does | Typical use |
|---|---|---|
| drop | Removes lines that match test conditions | Debug noise, health checks, chatty sidecars |
| prune | Removes fields, or keeps only listed fields | Annotations, labels, IPs nobody queries |
| detectMultilineException | Joins stack trace lines into one record | Java, Python and Go stack traces |
| kubeAPIAudit | Applies an audit policy to API audit events | Keep only the audit events you need |

---

## 3. Filtering at the Input

The built in `application` input reads every user namespace. A custom input narrows that. This is the cheapest filter because excluded containers are never read at all.

```yaml
spec:
  inputs:
    - name: prod-apps
      type: application
      application:
        includes:
          - namespace: orders
          - namespace: payments*
          - namespace: riders
        excludes:
          - container: istio-proxy
    - name: opted-in-apps
      type: application
      application:
        selector:
          matchLabels:
            logging: enabled
```

*Two custom inputs: one by namespace with the mesh sidecar excluded, one by pod label.*

- **includes:** only these namespaces, or namespace and container pairs. Glob patterns like `payments*` work.
- **excludes:** skips matches even if they are included. Excluding `istio-proxy` removes service mesh access logs from every pod at once.
- **selector:** a normal Kubernetes label selector on pods. Teams can opt in by adding a label.

---

## 4. Dropping Lines With the Drop Filter

A `drop` filter holds a list of rules. Each rule has a `test` list of conditions. All conditions inside one rule must match for the line to be dropped, and if any rule matches, the line goes. In other words: AND inside a rule, OR between rules.

```yaml
spec:
  filters:
    - name: drop-noise
      type: drop
      drop:
        - test:
            - field: .level
              matches: "debug|trace"
        - test:
            - field: .message
              matches: "GET /(healthz|readyz)"
            - field: .kubernetes.namespace_name
              matches: "^(orders|payments)"
```

*Rule 1 drops debug and trace lines anywhere. Rule 2 drops health check lines, but only in orders and payments namespaces.*

![How the drop filter decides, top to bottom. One log line arrives at the drop filter. Rule 1, a yellow check: do all its tests match? If yes, the line is dropped, shown grey, and never sent anywhere. If no, Rule 2, another yellow check: do all its tests match? If yes, dropped. If no, the line is kept, shown in black, and moves to the next filter.](../images/openshift-log-filtering/1796023507644-514382736.png)

*Inside a rule every test must match; across rules, any match drops the line.*

- **field:** a dotted path into the log record, such as `.message`, `.level` or `.kubernetes.container_name`. Label keys with dots or slashes are quoted, for example `.kubernetes.labels."app.kubernetes.io/name"`.
- **matches and notMatches:** regular expressions. `notMatches` lets you write "drop everything that is not from this namespace".
- **.level:** the collector looks for level words such as error, warn, info and debug in each message and fills this field, so it works even for plain text logs.

> **Note**
> 
> Test every regular expression against real lines before you apply it. A pattern like `error` without anchors also matches `no error found`, and a too broad drop rule silently deletes the very lines you need during an incident.

---

## 5. Pruning Fields

Even after dropping lines, each kept line carries metadata. Pod annotations alone can be several hundred bytes, and they repeat on every line. The `prune` filter removes fields with `in`, or keeps only listed fields with `notIn`.

```yaml
spec:
  filters:
    - name: slim-fields
      type: prune
      prune:
        in:
          - .kubernetes.annotations
          - .kubernetes.namespace_labels
          - .kubernetes.pod_ip
```

*Removes three bulky fields that nobody at Prisha's company ever searched on.*

Use `in` when you know exactly what is useless. Use `notIn` only when you are sure of everything you need, because any new field is removed automatically. Never prune `.log_type`, `.log_source` or `.message`, and keep the Kubernetes fields your store uses for labels, such as namespace, pod and container names.

---

## 6. Wiring Filters Into Pipelines

Different outputs can get different rules. Prisha sent only production apps to Splunk with both filters, and kept a wider view in LokiStack with only the drop filter, where retention was short anyway.

```yaml
apiVersion: observability.openshift.io/v1
kind: ClusterLogForwarder
metadata:
  name: collector
  namespace: openshift-logging
spec:
  serviceAccount:
    name: collector
  outputs:
    - name: splunk-prod
      type: splunk
      splunk:
        url: https://splunk-hec.example.in:8088
        index: ocp-prod
        authentication:
          token:
            key: hecToken
            secretName: splunk-hec
    - name: default-lokistack
      type: lokiStack
      lokiStack:
        authentication:
          token:
            from: serviceAccount
        target:
          name: logging-loki
          namespace: openshift-logging
      tls:
        ca:
          key: service-ca.crt
          configMapName: openshift-service-ca.crt
  pipelines:
    - name: prod-to-splunk
      inputRefs:
        - prod-apps
      filterRefs:
        - drop-noise
        - slim-fields
      outputRefs:
        - splunk-prod
    - name: all-to-loki
      inputRefs:
        - application
        - infrastructure
      filterRefs:
        - drop-noise
      outputRefs:
        - default-lokistack
```

*The inputs and filters from the earlier sections sit in the same spec; they are left out here to keep it short.*

Filters run in the order listed in `filterRefs`. Put `drop` before `prune`, so the collector does not spend effort trimming lines it is about to throw away.

#### Measure before and after

Do not guess where the volume comes from. Run this LogQL query in *Observe*, *Logs* or in Grafana against LokiStack to see which namespaces send the most bytes.

```plaintext
topk(5, sum by (kubernetes_namespace_name) (bytes_over_time({log_type="application"}[24h])))
```

*LogQL: total bytes per namespace over the last 24 hours, top five.*

```plaintext
kubernetes_namespace_name   bytes (24h)
orders                      118.6 GB
payments-gateway            71.2 GB
riders                      44.9 GB
catalogue                   38.3 GB
notifications               21.7 GB
```

That table, taken on Prisha's cluster before the change, showed that two namespaces made more than half the volume, and both had debug logging switched on.

---

## 7. Prisha's Cleanup, Step by Step

1. **Measure:** ran the bytes per namespace query and sampled lines from the top two namespaces.
2. **Fix at the source:** asked the orders and payments teams to set the production log level back to info. Their releases went out the next day.
3. **Exclude the sidecar:** a `prod-apps` input with `istio-proxy` excluded, since mesh metrics already covered request rates.
4. **Drop noise:** the `drop-noise` filter for debug, trace and health check lines.
5. **Prune fields:** the `slim-fields` filter removed annotations, namespace labels and pod IPs.
6. **Check nothing important was lost:** searched for a known payment failure ID and an error from each service. All were still there.

> 💡 **What changed**
> 
> Within a week daily volume to Splunk dropped from 340 GB to about 150 GB, the licence warnings stopped, and the LokiStack 429 errors disappeared. Searching for a failed payment went from over a minute to a few seconds, because there were fewer lines to scan and almost all of them meant something.

---

## 8. Common Myths

**✅ Pros**

- Reality: filtering removes noise so real errors are easier to find.
- Reality: query time filters only hide lines; you still pay to store them.
- Reality: excluding at the input is cheaper than dropping later.
- Reality: the best fix for debug noise is the app's log level.

**❌ Cons**

- Myth: filtering logs means you will miss incidents.
- Myth: a LogQL filter in the console reduces storage.
- Myth: all filtering should happen in one big drop filter.
- Myth: the collector should clean up whatever apps send.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Defining a filter but not adding it to filterRefs | Nothing is filtered | Reference it in every pipeline that needs it |
| Unanchored, broad regex | Real error lines are dropped | Test patterns on sample lines first |
| Expecting AND across rules | Lines drop on any single match | Put all conditions for one case in one test list |
| Pruning with notIn too eagerly | Required or useful fields disappear | Prefer in, and never prune .message |
| Filtering without measuring | You cut the wrong things | Query bytes per namespace first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you reduce log volume on OpenShift? | Fix log levels, input excludes, drop and prune filters, per output pipelines |
| How does the drop filter evaluate rules? | AND within a test list, OR across rules |
| drop versus prune? | drop removes lines, prune removes fields |
| Why not filter only at query time? | Data is still collected, sent, stored and paid for |
| How do you know filtering is safe? | Measure before, test regex, search known errors after |

#### A weak answer and a strong one

> I would filter out unnecessary logs so storage is less.

> First I measure bytes per namespace with LogQL. Then I fix log levels at the source, exclude noisy containers like istio-proxy in the input, add a drop filter for debug and health checks, where tests in one rule are ANDed and rules are ORed, and prune fields like annotations. I reference the filters per pipeline, so Splunk gets a slimmer stream. On one cluster this cut ingestion from 340 GB to 150 GB a day.

The strong answer starts with measurement, uses the right tool at each stage and proves the result with a number.

---

## 11. Try This Today

You can practise filter logic for free on your laptop in about 30 minutes, because the OpenShift collector is built on Vector.

- **Install Vector:** use Homebrew, apt or the official install script, and create a small config with a `stdin` source, a `filter` transform and a `console` sink.
- **Feed it lines:** pipe in a file mixing debug, info, error and `GET /healthz` lines.
- **Write rules:** express the same two rules as the drop filter above, then check which lines survive.
- **Break it on purpose:** use an unanchored pattern like `error` and watch it drop a line that says `no error found`.

---

## 12. Key Takeaways

- Filter as early as possible: app log level, then input, then drop, then prune.
- Inputs choose namespaces, containers and pod labels; excluded containers are never read.
- The drop filter ANDs tests inside a rule and ORs across rules.
- Prune removes bulky fields, but keep .message, .log_type and your label fields.
- Measure bytes per namespace before and after, and check that known errors still arrive.
- Next up is **Log troubleshooting**, which walks through finding out why logs are missing, late or rejected, from the collector to the store.
