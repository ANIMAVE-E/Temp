# 3scale API Management

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-3scale-api-management

Yuvan was a platform engineer at a logistics company in Chennai. The company had a shipment tracking API that 40 e-commerce sellers called to show delivery status to their customers. Access control was a list of API keys hardcoded in an NGINX config, and every seller could send as many requests as they liked.

On the first morning of a big festive sale, one seller shipped a bug: a retry loop with no delay. Within minutes it was sending 1,800 requests a second. The tracking pods hit their CPU limits, the other 39 sellers started getting timeouts, and the API was effectively down for 25 minutes. Afterwards finance asked a second question nobody could answer: how many calls did each seller make last month, because the large ones were supposed to pay for higher usage. Yuvan's team decided to put Red Hat 3scale API Management in front of the API.

![Map of this topic. A black header node, 3scale API Management, points to six parts. What 3scale does, keys, plans and usage. Through APIcast, with the 200, 401, 403 and 429 answers. The moving parts, the gateway and the backend. Staging to production, test and then promote. Products and backends written as operator YAML. And interview questions, what they really ask.](../images/openshift-3scale-api-management/1796031163157-352423511.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What 3scale Does

> 💡 **In one line**
> 
> Red Hat 3scale API Management is an API manager that sits in front of your services and decides who may call them, how often, on which plan, and records every call for analytics, with a developer portal where consumers sign up and get their keys.

An OpenShift Route only answers one question: which pods get this traffic. It knows nothing about who the caller is or how much they are allowed to use. 3scale adds that business layer on top of the API you already run.

| Need | Route only | With 3scale |
|---|---|---|
| Know which partner made a call | Only from your own app logs | Every call is tied to an application and account |
| Different limits per partner | Not possible | Application plans with limits per minute, hour, day or month |
| Issue and revoke keys | Edit config and redeploy | Self service in the developer portal, revoke in the Admin Portal |
| Usage reports for billing | Build it yourself | Built in analytics per metric, method and application |
| API documentation for partners | A wiki page | Interactive docs from your OpenAPI file in the developer portal |

> **Note**
> 
> Red Hat also offers Red Hat Connectivity Link, built on the Gateway API and the Kuadrant project. For a brand new project, check Red Hat's product life cycle pages to decide which one fits.

---

## 2. The Moving Parts

3scale is a set of components, all installed by one operator into a project such as `3scale`.

- **API Manager (system):** the Admin Portal where you define products, plans and accounts, and the Developer Portal your consumers use.
- **APIcast:** the API gateway, built on NGINX and OpenResty. It receives the traffic, checks credentials and enforces limits. There is a staging and a production APIcast.
- **Backend:** the fast counting service that answers "is this key valid and does it have limit left" and stores usage. It uses Redis.
- **Zync:** creates OpenShift Routes for the developer portal and for each product's staging and production gateway.

Two words matter in every 3scale conversation. A **Backend** is your internal service, reached at its private base URL. A **Product** is what consumers see: one or more backends, an authentication method, mapping rules, policies and application plans. One product can combine several backends under different paths.

---

## 3. Installing It With the Operator

Yuvan installed the Red Hat Integration 3scale operator from OperatorHub into the `3scale` project, then created a single `APIManager` resource.

```yaml
apiVersion: apps.3scale.net/v1alpha1
kind: APIManager
metadata:
  name: apimanager
  namespace: 3scale
spec:
  wildcardDomain: apps.ocp1.example.com
  resourceRequirementsEnabled: true
```

*apimanager.yaml: wildcardDomain is your cluster's apps domain, used to build every 3scale Route.*

```bash
oc new-project 3scale
oc apply -f apimanager.yaml
oc get pods -n 3scale
```

*The operator creates the whole platform from this one resource. Production setups usually point system storage at S3 compatible storage and use external databases; check the installation guide for your version.*

On an OpenShift 4.17 cluster the output looks like this after a few minutes; pod name suffixes will differ.

```plaintext
NAME                                  READY   STATUS    RESTARTS   AGE
apicast-production-6c8f9d7b5-x2kqp    1/1     Running   0          6m
apicast-staging-5d9b8c7f4-qm7tz       1/1     Running   0          6m
backend-cron-7f6d5c9b8-lw4rn          1/1     Running   0          7m
backend-listener-6b7c8d9f5-p8xvd      1/1     Running   0          7m
backend-redis-7d8f9b6c5-z2nqk         1/1     Running   0          8m
backend-worker-5c6d7f8b9-h4kmt        1/1     Running   0          7m
system-app-8b9c7d6f5-r5tjw            3/3     Running   0          6m
system-memcache-6f7d8c9b5-k9wpl       1/1     Running   0          8m
system-mysql-7c8d9f6b5-n3vxq          1/1     Running   0          8m
system-redis-5b6c7d8f9-t6zrm          1/1     Running   0          8m
system-searchd-6d7f8b9c5-w2hqs        1/1     Running   0          8m
system-sidekiq-7b8c9d6f5-f7lnx        1/1     Running   0          6m
zync-6c7d8f9b5-j8ptk                  1/1     Running   0          8m
zync-database-5f6d7c8b9-q4rvz         1/1     Running   0          8m
zync-que-7d8c9b6f5-m5kxw              1/1     Running   0          8m
```

---

## 4. Products, Backends and Plans as YAML

You can click everything together in the Admin Portal, but Yuvan wanted the setup in Git. The operator provides custom resources for this, so a Backend and a Product are ordinary YAML files.

```yaml
apiVersion: capabilities.3scale.net/v1beta1
kind: Backend
metadata:
  name: track-backend
  namespace: 3scale
spec:
  name: Tracking Backend
  systemName: track_backend
  privateBaseURL: http://track-api.logistics-prod.svc.cluster.local:8080
  mappingRules:
    - httpMethod: GET
      pattern: "/v1/shipments/{id}$"
      metricMethodRef: hits
      increment: 1
    - httpMethod: POST
      pattern: "/v1/pickups$"
      metricMethodRef: hits
      increment: 5
```

*backend.yaml: the private service and its mapping rules. A pickup costs 5 hits because it does far more work than a status lookup.*

- **privateBaseURL:** where APIcast forwards allowed calls. Here it is the in cluster Service, so the tracking pods no longer need a public Route of their own.
- **mappingRules:** patterns that decide which metric a call increments. `{id}` matches one path segment and `$` means the path must end there.

```yaml
apiVersion: capabilities.3scale.net/v1beta1
kind: Product
metadata:
  name: track-api
  namespace: 3scale
spec:
  name: Tracking API
  systemName: track_api
  deployment:
    apicastHosted:
      authentication:
        userkey:
          authUserKey: x-api-key
          credentials: headers
  backendUsages:
    track_backend:
      path: /
  applicationPlans:
    starter:
      name: Starter
      published: true
      limits:
        - period: minute
          value: 600
          metricMethodRef:
            systemName: hits
    partner_plus:
      name: Partner Plus
      published: false
      limits:
        - period: minute
          value: 6000
          metricMethodRef:
            systemName: hits
```

*product.yaml: what sellers subscribe to. The key travels in an x-api-key header, and each plan sets its own limit on the hits metric.*

```bash
oc apply -f backend.yaml -f product.yaml
oc get product track-api -n 3scale -o jsonpath='{.status.conditions[?(@.type=="Synced")].status}{"\n"}'
```

*The operator pushes the resources into the API Manager and reports a Synced condition.*

```plaintext
True
```

Each seller then gets an **application** on a plan, either by signing up in the developer portal or created by Yuvan's team in the Admin Portal. The application carries the seller's key, and every call with that key is counted against that plan.

---

## 5. A Request Through APIcast

![Path of one call through 3scale in two rows. Top row: a partner app sends a request with an x-api-key header, it reaches the OpenShift Route for the production host, and the APIcast gateway matches a mapping rule. Bottom row: the 3scale backend checks whether the key is valid and has limit left, then the call goes to the tracking service at its private base URL, and finally the response goes back to the partner with the hit counted.](../images/openshift-3scale-api-management/1796031164417-874365237.png)

*APIcast caches backend answers so most calls do not wait for a round trip.*

```bash
GW=https://track-api-3scale-apicast-production.apps.ocp1.example.com
curl -i -H "x-api-key: $SELLER_KEY" "$GW/v1/shipments/SHP48213"
```

*A normal call from a seller on the Starter plan. The production host is a Route that zync created.*

```plaintext
HTTP/1.1 200 OK
content-type: application/json

{"shipmentId":"SHP48213","status":"OUT_FOR_DELIVERY","city":"Coimbatore"}
```

When something is wrong, APIcast answers by itself and the tracking pods never see the request. These are the default responses; you can change their text per product.

| Situation | Status | Default body |
|---|---|---|
| No x-api-key header sent | 401 | Authentication parameters missing |
| Unknown or suspended key | 403 | Authentication failed |
| Path matches no mapping rule | 404 | No Mapping Rule matched |
| Plan limit used up | 429 | Usage limit exceeded |

```bash
for _ in $(seq 1 700); do curl -s -o /dev/null -w "%{http_code}\n" -H "x-api-key: $SELLER_KEY" "$GW/v1/shipments/SHP48213"; done | sort | uniq -c
```

*Send 700 calls in under a minute on a plan that allows 600 per minute.*

```plaintext
    600 200
    100 429
```

---

## 6. Staging to Production

Changes to a product do not reach partners straight away. They go to the staging APIcast first, where you can test them, and are then promoted to production as a numbered configuration version.

![Configuration flow from top to bottom: Product and Backend YAML merged in Git, the 3scale operator syncs it to the API Manager, the staging APIcast runs the new config so it can be tested there, then a promote step sends the same version to production, and finally the production APIcast serves it and partners see the change.](../images/openshift-3scale-api-management/1796031165495-380413638.png)

*Nothing reaches partners until someone promotes a tested version.*

You promote from the Admin Portal, under the product's Integration page, or with the operator's `ProxyConfigPromote` resource so the step can live in a pipeline. Always call the staging host once before promoting; a wrong mapping rule shows up there as a 404 instead of breaking 40 sellers.

---

## 7. Yuvan's Sale Day, Replayed Properly

1. **Put APIcast in front:** sellers move to the 3scale production host, and the old public Route to the tracking pods is removed.
2. **One application per seller:** each gets their own key, so a leak or a bug affects only that seller.
3. **Plans by size:** 36 sellers on Starter at 600 hits a minute, 4 large sellers on Partner Plus at 6,000.
4. **Size the pods for the sum of limits:** the tracking service is load tested above the total that all plans allow.
5. **Watch the analytics:** usage per application feeds the monthly billing report finance wanted.

Three months later, during the next sale, the same seller shipped another retry bug. This time APIcast returned 429 to that one seller after 600 calls in the minute. The other 39 sellers saw normal response times, and Yuvan found out from a 3scale alert instead of a flood of support tickets.

> 💡 **What changed**
> 
> The tracking service did not get any faster. What changed is that every caller now has an identity and a budget, enforced at the gateway before traffic reaches the pods. One bad client can only spend its own budget.

---

## 8. Common Myths

**✅ Pros**

- Reality: 3scale adds identity, plans and analytics that a Route or plain gateway does not have.
- Reality: Product and Backend resources let you keep the whole setup in Git.
- Reality: limits protect your pods only if the pods can handle what the plans allow in total.
- Reality: rejected calls (401, 403, 429) are answered by APIcast and never reach your service.

**❌ Cons**

- Myth: an OpenShift Route with TLS is already API management.
- Myth: 3scale can only be configured by clicking in the Admin Portal.
- Myth: once rate limits exist, capacity planning no longer matters.
- Myth: every request still hits the backend service, so 3scale only adds latency.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the service's own public Route in place | Clients skip APIcast and all limits | Expose only the APIcast Route; keep the service internal |
| Sending keys in the query string | Keys end up in proxy and access logs | Use a header such as x-api-key |
| Forgetting to promote | Staging works but partners see the old config | Test on staging, then promote the same version |
| Mapping rules without `$` | A short pattern matches many paths and counts them wrongly | End exact patterns with $ |
| One shared key for all partners | No per partner limits, usage or revocation | One application and key per consumer |

---

## 10. Interview Questions on This Topic

Integration and platform roles on OpenShift often ask about 3scale, usually with a rate limit scenario.

| Question | What a strong answer includes |
|---|---|
| What are the main 3scale components? | API Manager with Admin and Developer Portals, APIcast gateway, backend for counting, zync for Routes |
| Product versus Backend? | Backend is the internal service; Product is what consumers subscribe to, with plans and auth |
| How are rate limits enforced? | Application plans set limits per metric; APIcast checks the backend and returns 429 |
| Why staging and production APIcast? | Test config changes safely, then promote a numbered version |
| How do you manage 3scale as code? | Operator custom resources like Product and Backend, or the 3scale toolbox, kept in Git |

#### A weak answer and a strong one

> 3scale is an API gateway that does rate limiting.

> 3scale is Red Hat's API manager. APIcast is the gateway that checks each call, the backend counts usage against application plans, and the API Manager gives an Admin Portal and a developer portal for partner sign up. I define Backends and Products as operator YAML in Git, test on staging APIcast and promote to production. We used plans of 600 and 6,000 hits a minute so one seller's retry bug got 429s while 39 others were unaffected.

The strong answer names the parts, explains how limits are enforced and ends with numbers from a real situation.

---

## 11. Try This Today

You can practise with no paid subscription. A free Red Hat Developer subscription for individuals includes OpenShift Local.

- **Start OpenShift Local:** give it room with `crc config set memory 24576`, then `crc start`. 3scale needs far more memory than a default OpenShift Local setup.
- **Install the operator:** from OperatorHub into a project named `3scale`, then create an APIManager with `wildcardDomain: apps-crc.testing`. If it reports a storage problem, follow the operator's system storage notes.
- **Create a Backend and Product:** point the backend at any small demo app and give a plan a limit of 5 hits per minute.
- **See the gateway work:** create an application, call the staging host 6 times in a minute, and watch the sixth call return 429.

---

## 12. Key Takeaways

- 3scale adds identity, plans, limits, analytics and a developer portal in front of APIs running on OpenShift.
- APIcast is the gateway, the backend counts usage, the API Manager holds configuration, and zync creates Routes.
- A Backend is your internal service; a Product is what consumers subscribe to, with mapping rules and plans.
- Rejected calls get 401, 403, 404 or 429 from APIcast and never touch your pods.
- Keep Product and Backend YAML in Git, test on staging and promote to production.
- Next up is **Developer Console**, which starts the developer experience module with the OpenShift web console view built for people who ship applications.
