# Logstash

*Monitoring & Logging › ELK / OpenSearch Stack*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-logstash

Tejas worked as a DevOps engineer at a travel booking company in Pune. The checkout service was an old Java application spread across 38 servers, and it wrote plain text logs like the line below. Filebeat already shipped every line into Elasticsearch, about 18 GB a day, so on paper the company had centralised logging.

In practice nobody could use it. Each log line landed as one big `message` string. When a customer complained that ₹2,499 was debited but no ticket was booked, the support team sent the order ID to Tejas, and Tejas searched for it as free text, waited, scrolled through hundreds of near matches and then counted failures by hand. One complaint took about 25 minutes. On a sale weekend there were 60 complaints a day. The data was all there. It just had no shape.

The fix was not a new database or a new dashboard. It was a processing step in the middle that read every line, cut it into proper fields like `order_id`, `status` and `amount`, and only then stored it. That step is Logstash, and this lesson builds exactly that pipeline.

![Map of this topic. At the top is Logstash. Below it are six parts: input, filter, output, the three stage pipeline. Grok and friends, turning text into fields. Inside a Logstash node, queues and worker threads. Running it in production, pipelines.yml, queues and tuning. Your first pipeline, test it with stdin first. And interview questions, what they really ask.](../images/monitoring-logging-logstash/1796023781772-399344705.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Logstash Actually Is

> 💡 **In one line**
> 
> Logstash is an open source data processing engine from Elastic that reads events from many sources, transforms them through filters such as grok and date, and sends the structured result to destinations like Elasticsearch, OpenSearch, Kafka or S3.

Logstash is the **L** in the ELK stack: Elasticsearch stores and searches, Logstash processes, Kibana shows. It runs on the JVM and is driven by plain text configuration files called **pipelines**.

Every pipeline has the same three stages. An **input** receives data, **filters** change it, and an **output** sends it somewhere. Between the stages each piece of data is an **event**: a set of fields such as `message`, `@timestamp` and `host` that filters can read, add, rename or remove.

Logstash has more than 200 plugins. You will use a handful most days: the `beats` input, the `grok`, `date`, `mutate` and `json` filters, and the `elasticsearch` output. For OpenSearch clusters there is a separate `opensearch` output plugin maintained by the OpenSearch project.

---

## 2. Where Logstash Sits in a Logging Stack

Logstash runs a JVM, so it is rarely put on every app server. The usual design is a small Logstash tier fed by lightweight agents.

![Flow of events. At the top, Filebeat on 38 servers ships raw lines to port 5044. The first row runs left to right: the input stage, a beats input, then the queue in memory or on disk, highlighted in yellow, then the filter workers running grok, date and mutate, also highlighted. The second row: the output stage sends bulk batches to Elasticsearch or OpenSearch, which stores the searchable fields.](../images/monitoring-logging-logstash/1796023783384-604207482.png)

*Shippers stay light on the app servers. The heavy parsing happens in one place.*

- **Input stage:** listens or pulls. The `beats` input listens on port 5044 by default. Other inputs read Kafka topics, files, syslog, HTTP or S3 buckets.
- **Queue:** holds events between the input and the workers. By default it is in memory. A persisted queue writes to disk so events survive a Logstash restart.
- **Filter workers:** a pool of threads, one per CPU core by default, each taking a batch of events (125 by default) and running every filter on them.
- **Output stage:** sends each batch to its destination. The Elasticsearch output uses the bulk API, so one request carries many documents.

---

## 3. Your First Pipeline, Tested With stdin

Never point a new pipeline at production logs straight away. Tejas started with one real log line and a pipeline that prints to the terminal.

```plaintext
2026-11-28 14:02:11,482 ERROR [http-nio-8080-exec-7] com.yatrify.checkout.PaymentService - order=ORD-88213 amount=2499.00 status=FAILED gateway=razorpay
```

*One real line from the checkout service. The whole thing arrives in Elasticsearch as a single message field.*

```plaintext
input {
  stdin {}
}

filter {
  grok {
    match => {
      "message" => "%{TIMESTAMP_ISO8601:log_time} %{LOGLEVEL:level} \[%{DATA:thread}\] %{JAVACLASS:logger} - order=%{NOTSPACE:order_id} amount=%{NUMBER:amount:float} status=%{WORD:status} gateway=%{WORD:gateway}"
    }
  }
  date {
    match => ["log_time", "yyyy-MM-dd HH:mm:ss,SSS"]
    timezone => "Asia/Kolkata"
    target => "@timestamp"
  }
  mutate {
    remove_field => ["log_time"]
  }
}

output {
  stdout {
    codec => rubydebug
  }
}
```

*test.conf: read from stdin, parse with grok, fix the timestamp with date, tidy up with mutate, print with rubydebug.*

```bash
echo '2026-11-28 14:02:11,482 ERROR [http-nio-8080-exec-7] com.yatrify.checkout.PaymentService - order=ORD-88213 amount=2499.00 status=FAILED gateway=razorpay' | /usr/share/logstash/bin/logstash --path.data "$HOME/ls-data" -f test.conf
```

*Run it as your normal user with a data folder you own. Logstash takes 20 to 40 seconds to start because it boots a JVM.*

On an Ubuntu 24.04 lab VM with Logstash 9 installed from the Elastic apt repository, the event prints like this after the startup messages; your host name will differ.

```plaintext
{
      "@timestamp" => 2026-11-28T08:32:11.482Z,
           "level" => "ERROR",
          "thread" => "http-nio-8080-exec-7",
          "logger" => "com.yatrify.checkout.PaymentService",
        "order_id" => "ORD-88213",
          "amount" => 2499.0,
          "status" => "FAILED",
         "gateway" => "razorpay",
         "message" => "2026-11-28 14:02:11,482 ERROR [http-nio-8080-exec-7] com.yatrify.checkout.PaymentService - order=ORD-88213 amount=2499.00 status=FAILED gateway=razorpay",
        "@version" => "1",
            "host" => {
        "hostname" => "lab"
    },
           "event" => {
        "original" => "2026-11-28 14:02:11,482 ERROR [http-nio-8080-exec-7] com.yatrify.checkout.PaymentService - order=ORD-88213 amount=2499.00 status=FAILED gateway=razorpay"
    }
}
```

Look at three details. The log said 14:02 India time and `@timestamp` shows 08:32 UTC, because the date filter knew the timezone and Elasticsearch always stores UTC. `amount` is a number, not a string, because of the `:float` suffix, so you can sum and compare it later. And `event.original` keeps the untouched line for audits.

---

## 4. The Filters You Will Use Every Week

| Filter | What it does | Typical use |
|---|---|---|
| grok | Matches text with named regex patterns like %{IP:client_ip} | Unstructured app logs, older formats |
| dissect | Splits on fixed delimiters, no regex | Lines with a stable layout; much faster than grok |
| date | Parses a time field into @timestamp | Use the log's own time, not the arrival time |
| mutate | Rename, convert, remove, lowercase fields | Clean up after grok, fix types |
| json | Parses a JSON string into fields | Apps that already log JSON |
| geoip | Adds country and city from an IP address | Nginx and API gateway logs |
| drop | Throws the event away | Health check noise, debug lines in prod |

Grok ships with a library of ready patterns such as `%{COMBINEDAPACHELOG}` for Apache and Nginx access logs, `%{IP}`, `%{NUMBER}` and `%{GREEDYDATA}`. When a line does not match, grok does not crash. It adds the tag `_grokparsefailure` to the event and lets it through, which is why you should always count that tag in Kibana or OpenSearch Dashboards.

![The journey of one event through filters, in two rows. First row from left to right: a raw line, one long string. Then grok, which cuts the text into fields, highlighted in yellow. Then date, which sets @timestamp, also highlighted. Second row: mutate, which converts types and drops junk. Finally the indexed document, where every field is searchable.](../images/monitoring-logging-logstash/1796023784499-368179277.png)

*Filters run in the order you write them. Each one sees the fields the previous one created.*

#### Conditionals: one pipeline, different rules

Filebeat can attach a custom field such as `fields.app`, and Logstash branches on it with `if` and `else if`.

```plaintext
filter {
  if [fields][app] == "checkout" {
    grok {
      match => { "message" => "%{TIMESTAMP_ISO8601:log_time} %{LOGLEVEL:level} %{GREEDYDATA:rest}" }
    }
  } else if [fields][app] == "nginx" {
    grok {
      match => { "message" => "%{COMBINEDAPACHELOG}" }
    }
    geoip {
      source => "[source][address]"
      target => "source"
    }
  }
  if [message] =~ /GET \/healthz/ {
    drop {}
  }
}
```

*Field references use square brackets. The =~ operator matches a regex.*

> **Note**
> 
> Recent Logstash versions run in ECS compatibility mode by default, so the `COMBINEDAPACHELOG` pattern names fields the Elastic Common Schema way, such as `source.address` and `http.response.status_code`, not the old `clientip` and `response`. Check the field names in your rubydebug output before writing conditions on them.

---

## 5. Running It as a Service

On a server you install Logstash from the Elastic apt or yum repository, or run the official Docker image. The package lays out its files like this.

| Path | What lives there |
|---|---|
| /etc/logstash/logstash.yml | Node settings: workers, batch size, queue type, API port |
| /etc/logstash/pipelines.yml | Which pipelines run and which config files each one loads |
| /etc/logstash/conf.d/*.conf | Your pipeline configs, loaded by the default main pipeline |
| /etc/logstash/jvm.options | Heap size, 1 GB by default (-Xms1g and -Xmx1g) |
| /var/log/logstash/ | Logstash's own logs, the first place to look when events stop |
| /var/lib/logstash/queue | Persisted queue files when queue.type is persisted |

Here is the production version of Tejas's pipeline. It listens for Filebeat, parses checkout logs and writes to the company's Elasticsearch cluster over HTTPS with an API key.

```plaintext
input {
  beats {
    port => 5044
  }
}

filter {
  if [fields][app] == "checkout" {
    grok {
      match => { "message" => "%{TIMESTAMP_ISO8601:log_time} %{LOGLEVEL:level} \[%{DATA:thread}\] %{JAVACLASS:logger} - order=%{NOTSPACE:order_id} amount=%{NUMBER:amount:float} status=%{WORD:status} gateway=%{WORD:gateway}" }
    }
    date {
      match => ["log_time", "yyyy-MM-dd HH:mm:ss,SSS"]
      timezone => "Asia/Kolkata"
    }
    mutate {
      remove_field => ["log_time"]
    }
  }
}

output {
  elasticsearch {
    hosts => ["https://es01.internal:9200", "https://es02.internal:9200"]
    api_key => "${ES_API_KEY}"
    ssl_certificate_authorities => ["/etc/logstash/certs/ca.crt"]
    index => "checkout-logs-%{+YYYY.MM.dd}"
  }
}
```

*/etc/logstash/conf.d/checkout.conf. The API key comes from the Logstash keystore, never from the file itself.*

```bash
sudo /usr/share/logstash/bin/logstash-keystore --path.settings /etc/logstash add ES_API_KEY
sudo -u logstash /usr/share/logstash/bin/logstash --path.settings /etc/logstash --config.test_and_exit
sudo systemctl enable --now logstash
sudo systemctl status logstash --no-pager
```

*Store the secret, check the syntax as the logstash user without starting the pipeline, then start the service. Logstash 9 refuses to run as root by default.*

```plaintext
Using bundled JDK: /usr/share/logstash/jdk
[INFO ][logstash.runner          ] Using config.test_and_exit mode. Config Validation Result: OK. Exiting Logstash
● logstash.service - logstash
     Loaded: loaded (/usr/lib/systemd/system/logstash.service; enabled; preset: enabled)
     Active: active (running) since Sat 2026-11-28 15:10:04 IST; 6s ago
```

*Trimmed output on Ubuntu 24.04. The validation line is what you are looking for.*

---

## 6. Production Settings That Matter

Once a pipeline works, the questions become: does it survive a restart, and can it keep up on a sale day?

```yaml
- pipeline.id: checkout
  path.config: "/etc/logstash/conf.d/checkout.conf"
  pipeline.workers: 4
  pipeline.batch.size: 250
  queue.type: persisted
  queue.max_bytes: 8gb
- pipeline.id: nginx
  path.config: "/etc/logstash/conf.d/nginx.conf"
  pipeline.workers: 2
```

*/etc/logstash/pipelines.yml with two separate pipelines. A slow nginx pipeline can no longer block checkout logs.*

- **pipeline.workers:** filter and output threads. Defaults to the number of CPU cores. Raise it only if CPU is idle while events back up.
- **pipeline.batch.size:** events each worker takes at once. Bigger batches mean fewer bulk requests but more heap.
- **queue.type: persisted:** events are written to disk before processing. A crash or restart does not lose what was in flight, and short Elasticsearch outages are absorbed by the queue.
- **queue.max_bytes:** the disk cap for that queue. When it fills, Logstash stops accepting input, and Filebeat simply waits and retries. That is called back pressure.
- **dead_letter_queue.enable:** in logstash.yml, keeps documents Elasticsearch rejected, for example because of a mapping conflict, instead of dropping them silently.

To see whether a pipeline is healthy, ask Logstash itself. Its monitoring API listens on port 9600 on localhost by default.

```bash
curl -s 'localhost:9600/_node/stats/pipelines/checkout?pretty' | grep -A4 '"events"'
```

```plaintext
    "events" : {
      "in" : 1843210,
      "filtered" : 1843190,
      "out" : 1843190,
      "duration_in_millis" : 912344,
```

*Sample numbers. If in keeps growing and out stalls, the output or the cluster behind it is the bottleneck.*

---

## 7. Logstash Compared With the Alternatives

| Tool | Where processing happens | Best when |
|---|---|---|
| Logstash | Central JVM tier with 200+ plugins | Heavy parsing, many sources, branching, enrichment |
| Elasticsearch ingest pipelines | Inside Elasticsearch ingest nodes | Light parsing, no extra servers to run |
| Filebeat or Elastic Agent processors | On each app server | Dropping noise, adding host or cloud fields |
| Fluent Bit and Fluentd | Agent or aggregator, CNCF projects | Kubernetes heavy shops, many backends |
| OpenSearch Data Prepper | Separate server side collector | OpenSearch clusters, traces and logs together |

Logstash is not always the right answer. If the app already logs clean JSON, Filebeat can ship straight to Elasticsearch and an ingest pipeline can handle small fixes.

---

## 8. Common Myths

**✅ Pros**

- Reality: Logstash runs as a central tier, and light shippers like Filebeat sit on app servers.
- Reality: a grok miss tags the event with _grokparsefailure and lets it pass, so failures are quiet.
- Reality: with a persisted queue, events in flight survive a Logstash restart.
- Reality: an app that logs JSON often needs no Logstash at all.

**❌ Cons**

- Myth: you must install Logstash on every server that writes logs.
- Myth: a bad grok pattern stops the pipeline, so you will notice at once.
- Myth: Logstash always loses data when it restarts.
- Myth: every logging setup needs Logstash in the middle.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Testing grok on production traffic | Thousands of events tagged _grokparsefailure | Test with stdin and rubydebug, or the Grok Debugger in Kibana Dev Tools |
| Skipping the date filter | @timestamp is arrival time, so delayed logs land at the wrong minute | Always parse the log's own time with a timezone |
| Leading GREEDYDATA everywhere | Slow regex backtracking, high CPU | Use specific patterns, or dissect for fixed layouts |
| Passwords inside .conf files | Secrets end up in Git and backups | Use the Logstash keystore and ${VAR} references |
| One pipeline for every app | One slow output blocks all logs | Split into separate pipelines in pipelines.yml |
| Memory queue on a critical stream | Events in flight vanish on restart | Use queue.type: persisted with a sensible max_bytes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the stages of a Logstash pipeline? | Input, filter, output, with events and a queue between input and workers |
| How does grok work and what if it fails? | Named regex patterns into fields, _grokparsefailure tag, test with stdin |
| grok or dissect? | dissect for fixed delimiters and speed, grok for variable formats |
| How do you avoid losing logs when Logstash restarts? | Persisted queue, back pressure to Beats, dead letter queue for rejects |
| Logstash or ingest pipelines? | Heavy multi source parsing in Logstash, light fixes in ingest pipelines |

#### A weak answer and a strong one

> Logstash collects logs from servers and sends them to Elasticsearch. We use grok in it.

> Logstash is our central processing tier. Filebeat ships raw lines to the beats input on 5044, a persisted queue protects events across restarts, and filters like grok, date and mutate turn each line into typed fields before the elasticsearch output bulk indexes them. At my last job I split one big pipeline into three in pipelines.yml, and we track _grokparsefailure on a dashboard so a log format change shows up the same day.

The strong answer explains the flow, names the safety features and ends with a real decision. Expect a follow up on back pressure.

---

## 11. Try This Today

You need only a Linux VM or WSL and about 30 minutes. No cloud account or Elasticsearch cluster is required.

1. Install Logstash from the Elastic apt repository on Ubuntu, or pull the official Docker image from docker.elastic.co.
2. Copy the sample log line and test.conf from section 3 into a folder.
3. Run the echo command and confirm order_id, amount and status appear as separate fields.
4. Change amount to amount=abc in the sample line and watch the _grokparsefailure tag appear.
5. Replace grok with a dissect filter for the same line and compare how much simpler the config is.
6. Add a drop filter for lines containing DEBUG and confirm they no longer print.

Two weeks after Tejas shipped the production pipeline, a support agent opened Kibana, typed `order_id:ORD-88213` and saw the failed payment, the gateway and the exact second in under ten seconds. A saved search for `status:FAILED` grouped by `gateway` showed that one payment provider caused 70% of the failures. The 25 minute hunt became a ten second lookup, and the team finally had numbers to take to the provider.

> 💡 **Why it worked**
> 
> The logs did not change and the cluster did not change. Tejas added structure before storage, so every later question became a field filter instead of a text search.

---

## 12. Key Takeaways

- Logstash is a processing engine with three stages: inputs, filters and outputs.
- It usually runs as a central tier, fed by lightweight shippers such as Filebeat on port 5044.
- grok, dissect, date and mutate turn raw text into typed, searchable fields.
- Always test a pipeline with stdin and rubydebug before it touches real traffic.
- Persisted queues, separate pipelines and the monitoring API on port 9600 keep it reliable in production.
- Next up is **Kibana / OpenSearch Dashboards**, which shows how people actually search and chart the fields Logstash creates.
