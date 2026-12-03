# Variables

*Monitoring & Logging › Grafana*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-variables

Anaya was a platform engineer at a B2B SaaS company in Noida that ran 34 microservices in three environments: dev, staging and prod. Over two years the Grafana folder had grown to 102 dashboards. Each one was a copy of the same template with the service name and environment typed straight into every query. Nobody planned it. Someone needed a dashboard for a new service, clicked Save As, and changed a few words.

Then the platform team renamed a Prometheus label from `app` to `service`. Someone fixed the template and about 60 copies, but not the rest. On a Tuesday evening the billing service in prod started returning errors, and its dashboard showed flat zero for errors because its queries still used the old label. The on call engineer trusted the zero and looked elsewhere for 18 minutes while about 1,400 invoice runs failed. Anaya was asked to make sure this could never happen again, and the answer was one dashboard with variables instead of 102 copies.

![Map of this topic. A black header node labelled Variables points to a dashed box with six parts. Yellow: what a variable is, a drop down used in queries. Yellow: syntax and formats, dollar var, regex and multi value. White: variable types, query, custom and data source. White: repeat and share, repeated panels and URLs. White: chained variables, env, service and instance. Grey: interview questions, what they really ask.](../images/monitoring-logging-variables/1796023844296-462802222.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Variable Actually Is

> 💡 **In one line**
> 
> A Grafana variable is a named placeholder, shown as a drop down at the top of a dashboard, whose current value is substituted into panel queries, titles and links so one dashboard can show any service, environment or server you pick.

In the last topic you built panels with queries like `rate(http_requests_total{service="billing"}[5m])`. The word `billing` is hard coded. With a variable named `service`, the same query becomes `{service="$service"}`, and the reader picks the service from a drop down.

Variables live in the dashboard settings under **Variables**, and in the dashboard JSON under `templating.list`. Grafana replaces each variable with its current value just before a query is sent. This step is called **interpolation**.

> Copying a dashboard to change one word is the moment you need a variable.

---

## 2. How Variables Flow Through a Dashboard

![Flow of a variable in two rows. Top row from left to right: a white Variable query node, label_values of up and env. A white Drop down node showing prod, staging and dev. A yellow User picks node, or opens a shared URL. An arrow goes down to the bottom row. Bottom row from left to right: a yellow Interpolation node, dollar env becomes prod. A white Data source query node, sent to Prometheus. A black node, every panel updates on the same dashboard.](../images/monitoring-logging-variables/1796023845786-160147830.png)

*A variable is resolved first, then every panel query is rewritten with its value.*

- **Fill the drop down:** for a query variable, Grafana asks the data source for possible values, for example every value of the `env` label.
- **Pick a value:** the reader picks from the drop down, or the value arrives in the URL as `?var-env=prod`.
- **Interpolate:** Grafana rewrites each query, title and link that mentions the variable.
- **Run the panels:** every panel runs its rewritten query, so the whole dashboard switches together.

---

## 3. Variable Types

Grafana offers several types. Most DevOps dashboards use the first four.

| Type | Where values come from | Typical use |
|---|---|---|
| Query | A query to a data source | Environments, services, pods, instances |
| Custom | A comma separated list you type | Fixed lists like p50, p90, p99 |
| Data source | Data sources of one type | Switch between Prometheus in two regions |
| Interval | A list of time spans | Let readers pick 1m, 5m or 1h aggregation |
| Text box | Free text the reader types | Filter by an order ID or a user ID |
| Constant | A hidden fixed value | A shared prefix used in many queries |
| Ad hoc filters | Label keys and values from the data source | Add any label filter to every query at once |

Each variable also has a **refresh** setting. *On dashboard load* fetches values when the dashboard opens. *On time range change* fetches them again whenever the time picker moves, which is useful for pods that come and go but costs more queries.

---

## 4. Query Variables and Chaining

For Prometheus, Grafana provides helper functions in the variable query editor. The most useful one is `label_values`.

```plaintext
label_values(up, env)
label_values(up{env="$env"}, service)
label_values(up{env="$env", service=~"$service"}, instance)
```

*Three query variables. Each one filters by the variables above it, so the lists stay short and relevant.*

Behind the scenes Grafana calls the Prometheus label values API. You can call it yourself to see exactly what the drop down will contain. This output is from a Prometheus server with three environments; your values will differ.

```bash
curl -s http://localhost:9090/api/v1/label/env/values | jq -r '.data[]'

curl -s -G http://localhost:9090/api/v1/label/service/values \
  --data-urlencode 'match[]=up{env="prod"}' | jq -r '.data[]'
```

```plaintext
dev
prod
staging

billing
checkout
notifications
orders
payments
```

This is called **chaining**. When the reader changes `$env`, Grafana refreshes `$service`, and then `$instance`. Order matters: a variable can only use variables defined above it in the list.

![Chained variables in two rows. Top row from left to right: a white node, dollar ds, picks which Prometheus. A yellow node, dollar env, from label_values of up and env. A yellow node, dollar service, filtered by dollar env. An arrow goes down to the bottom row: a white node, dollar instance, filtered by env and service, then a black node, Panels, showing only the chosen targets.](../images/monitoring-logging-variables/1796023847135-242910668.png)

*Each variable narrows the next one, so readers never see services from the wrong environment.*

Here is how the `service` variable looks inside the dashboard JSON. The `regex` field hides internal services whose names start with `tmp`.

```json
{
  "name": "service",
  "label": "Service",
  "type": "query",
  "datasource": { "type": "prometheus", "uid": "${ds}" },
  "query": "label_values(up{env=\"$env\"}, service)",
  "regex": "/^(?!tmp).*/",
  "refresh": 1,
  "sort": 1,
  "multi": true,
  "includeAll": true,
  "allValue": ".*"
}
```

*`refresh: 1` means on dashboard load, `2` means on time range change. `sort: 1` sorts alphabetically.*

---

## 5. Using Variables in Queries: Syntax and Formats

You can write a variable as `$service` or `${service}`. Use the braces form when the variable touches other text, like `${service}_requests_total`. The old `[[service]]` form still works but is deprecated.

When **Multi-value** is on, the reader can pick several values. For Prometheus, Grafana joins them as a regex like `(payments|orders)`, so the query must use `=~` instead of `=`.

```plaintext
up{env="$env", service=~"$service"}
```

With env set to prod and two services picked, the Query tab in Panel inspect shows the interpolated query; your values will differ.

```plaintext
up{env="prod", service=~"(payments|orders)"}
```

#### Format options

Add a format after a colon to control how values are written. This matters most for SQL, Loki, Elasticsearch and links.

| Syntax | Result for payments and orders | Use it for |
|---|---|---|
| ${service:regex} | (payments\|orders) | Prometheus and Loki regex matchers |
| ${service:csv} | payments,orders | APIs and simple lists |
| ${service:pipe} | payments\|orders | Custom regex building |
| ${service:singlequote} | 'payments','orders' | SQL IN clauses |
| ${service:queryparam} | var-service=payments&var-service=orders | Links to other dashboards |

For the **All** option, set a custom all value of `.*`. Without it, Grafana writes every single value into the regex, which gets slow when there are hundreds of pods.

> **Note**
> 
> Grafana also has built in variables you never define yourself, such as `$__interval`, `$__rate_interval`, `$__range` and `$__dashboard`. You have already used `$__rate_interval` in rate queries.

---

## 6. Repeating Panels and Sharing Links

A panel can repeat itself once for each selected value of a multi value variable. Set **Repeat options** in the panel editor, or add these fields to the panel JSON.

```json
{
  "type": "stat",
  "title": "Error ratio: $service",
  "repeat": "service",
  "repeatDirection": "h",
  "maxPerRow": 4
}
```

*One stat panel per selected service, up to four in a row. Rows can repeat the same way.*

Every variable value is kept in the URL, so a link opens the dashboard exactly as the sender saw it. Paste this in an incident channel and everyone looks at the same thing.

```plaintext
https://grafana.example.com/d/svc-overview/service-overview?var-env=prod&var-service=billing&from=now-1h&to=now
```

---

## 7. Anaya's Dashboard, Rebuilt

Anaya replaced 102 dashboards with one in a single sprint.

1. **Pick the axes:** data source, environment, service and instance were the only things that changed between the copies.
2. **Create the chain:** `$ds`, then `$env`, `$service` and `$instance` using `label_values`, each filtered by the ones above.
3. **Rewrite the queries:** replace hard coded names with `service=~"$service"` and `env="$env"` in every panel.
4. **Set defaults:** save the dashboard with env set to prod so on call engineers land on production.
5. **Commit and provision:** keep the JSON in Git and load it with file provisioning.
6. **Redirect old links:** post the new URL with `var-` parameters in each team channel, then delete the copies.

> 💡 **What changed**
> 
> The next label change took one pull request to one JSON file instead of 102 manual edits. Two months later the billing service failed again, the on call engineer opened the shared link with var-service=billing, and the error panel showed the real numbers at once. The fix was out in nine minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: one dashboard with variables is easier to keep correct than many copies.
- Reality: variables are just text substitution, so a wrong matcher like = instead of =~ breaks multi value picks.
- Reality: chained query variables keep long lists short and fast.
- Reality: variable values live in the URL, so sharing a link shares the exact view.

**❌ Cons**

- Myth: a separate dashboard per service is clearer for each team.
- Myth: variables are magic and work in any query without changes.
- Myth: query variables always make dashboards slow.
- Myth: you must tell teammates which drop down values to choose.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using = with a multi value variable | No data when two values are picked | Use =~ with multi value variables |
| All option without a custom all value | Huge regex with hundreds of values | Set the all value to .* |
| Variables in the wrong order | A variable uses one defined below it and stays empty | Order the list from broad to narrow |
| Refresh on time range change everywhere | Extra load on Prometheus on every zoom | Use on dashboard load unless targets change often |
| Hard coding the data source | Cannot switch regions or clusters | Add a data source variable and use ${ds} |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are Grafana variables? | Placeholders shown as drop downs, interpolated into queries, titles and links |
| What are chained variables? | A variable whose query uses another variable, like service filtered by env |
| Why =~ with multi value? | Grafana joins values into a regex like (a\|b) for Prometheus |
| What does a custom all value do? | Replaces the long list of every value with a short regex like .* |
| How do you share a specific view? | var- parameters and from and to in the dashboard URL |

#### A weak answer and a strong one

> Variables are the drop downs at the top of Grafana. You can choose a server from them.

> Variables are placeholders that Grafana interpolates into queries before sending them. I usually chain a data source variable, then env, service and instance using label_values, with multi value and an all value of .* on service, and =~ in the queries. At my last job this let us replace about a hundred copied dashboards with one, so a label rename became a single pull request.

---

## 11. Try This Today

Practise in about 30 minutes on the free Grafana Play site or your own local Grafana.

- **Explore a real one:** open `play.grafana.org`, find a dashboard with drop downs and open Settings, then Variables, to read how each one is defined.
- **Build your own:** run Grafana and Prometheus locally with Docker, then add a query variable `label_values(up, job)`.
- **Chain it:** add `instance` with `label_values(up{job=~"$job"}, instance)` and turn on multi value and All.
- **Watch interpolation:** use `up{job=~"$job", instance=~"$instance"}` in a panel and check the Query tab in Panel inspect.
- **Share it:** copy the URL and look at the `var-` parameters.

---

## 12. Key Takeaways

- A variable is a named placeholder that Grafana interpolates into queries, titles and links.
- Query variables with label_values fill drop downs from real data, and chaining keeps them relevant.
- Multi value variables need =~ in Prometheus queries, and an All value of .* keeps them fast.
- Repeat panels by a variable, and share exact views with var- parameters in the URL.
- One dashboard with variables is easier to keep correct than many hard coded copies.
- Next up is **Alerts**, which turns the queries behind your panels into rules that page the right person before customers notice.
