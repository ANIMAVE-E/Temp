# API Gateway Pattern

*Google Cloud › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-api-gateway-pattern

Kiara was the only platform engineer at a grocery delivery startup in Pune with about 1.8 lakh monthly users. The Android app talked to nine Cloud Run services, and every service had its own public URL baked into the app. Each team had written its own login check, and two of them had quietly skipped rate limiting because it was "on the backlog".

One Saturday a competitor's scraper found the pricing service. It sent about 4,000 requests a minute for 30 hours. Cloud Run happily scaled out, the weekend bill jumped by ₹38,000, and the real users saw slow search because the catalogue database was busy feeding a bot. Blocking it meant changing code in three services. Moving the pricing service to a new URL meant a new app release and three days of waiting for users to update. Kiara wrote one line in the incident notes: *we have nine front doors and no lock on most of them.*

![Map of this topic. A black header node, API Gateway Pattern, points to six parts. The pattern, one front door for APIs. Building it, an OpenAPI spec and gcloud. Gateway jobs, auth, quotas and routing. BFF and aggregation, a gateway per client type. Options on Google Cloud, API Gateway, Apigee and GKE. Interview questions, what they really ask.](../images/gcp-api-gateway-pattern/1796027265693-209084303.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the API Gateway Pattern Is

> 💡 **In one line**
> 
> The API gateway pattern puts a single managed entry point in front of many backend services, so clients call one stable address and the gateway handles routing, authentication, quotas and logging before any request reaches your code.

Without a gateway, every client knows every service. With a gateway, clients know only one host name, such as `api.example.in`, and paths like `/v1/catalog` or `/v1/orders`. The gateway reads the path, applies the rules for that route, and forwards the request to the right backend.

This is a pattern, not a product. On Google Cloud you can build it with API Gateway, Apigee, Cloud Endpoints, the GKE Gateway API or an Application Load Balancer. The idea stays the same: move the common, boring and security critical work out of each service and into one layer that one team owns.

> Services should do business logic. The front door should do door work.

---

## 2. The Jobs a Gateway Takes Over

Most of what a gateway does is **cross cutting** work, things every service needs but nobody wants to write nine times.

| Job | What it means | Kiara's problem it fixes |
|---|---|---|
| Routing | Map public paths to private backends | App no longer hardcodes nine Cloud Run URLs |
| Authentication | Validate API keys or JWTs before the backend | One login check instead of nine different ones |
| Quotas and rate limits | Cap calls per consumer per minute | The scraper gets HTTP 429, not free compute |
| Backend auth | Call private services with a service account | Cloud Run services stop being public |
| Observability | One place for request counts, latency, errors | One dashboard instead of nine log queries |
| Versioning | Run /v1 and /v2 side by side | Move a backend without an app release |

A gateway should *not* hold business rules like discount logic or order validation. Once it does, every product change needs a gateway change and the gateway team becomes a bottleneck.

---

## 3. How a Request Flows Through the Gateway

Here is the path of one call from the app after Kiara's change.

![Request flow in two rows. First row, left to right: the mobile app sends GET /v1/catalog/42. The gateway checks the API key or JWT, highlighted in yellow. A quota check allows 600 reads per minute, also yellow. Second row: the route step sends the path to the right backend. The Cloud Run service is called with an ID token. Response and logs end the flow in a black node, one place for metrics.](../images/gcp-api-gateway-pattern/1796027266916-508404748.png)

*Auth and quota run before your code ever sees the request.*

- **Front door:** the app calls the gateway host over HTTPS. TLS ends at the gateway.
- **Identity:** the gateway checks the API key, or validates a JWT signature, issuer and audience. A bad token stops here with 401.
- **Quota:** the call is counted against the consumer's limit. Over the limit means 429.
- **Routing:** the path is matched to a backend address from the config.
- **Backend auth:** the gateway signs a Google ID token with its own service account, so the Cloud Run service can stay private.

---

## 4. Gateway Options on Google Cloud

| Option | Best fit | Config style | Watch out for |
|---|---|---|---|
| API Gateway | Serverless backends, keys, JWT, simple quotas | OpenAPI spec with x-google extensions | Available only in some regions |
| Apigee | Partner and public APIs, developer portal, monetisation | Proxies and policies (XML) | Much higher cost and setup effort |
| Cloud Endpoints | Older setups using the ESPv2 proxy | OpenAPI or gRPC config | You run the proxy yourself |
| GKE Gateway API | Microservices inside GKE | Gateway and HTTPRoute YAML | Auth and quotas need extra pieces |
| Application Load Balancer | Path routing at global scale | URL maps, Cloud Armor rules | No API keys or per consumer quotas |

When you are not sure, walk the decision below from the top.

![Decision flow from top to bottom. First question in yellow: need a developer portal, monetisation or deep analytics? Yes leads to Apigee, full API management, in black. No leads to the next question: backends on Cloud Run or Cloud Run functions? Yes leads to API Gateway, managed and OpenAPI driven, in black. No leads to: services run inside GKE? Yes leads to the GKE Gateway API with Cloud Armor, in black. No leads to an Application Load Balancer with URL maps and Cloud Armor, in white.](../images/gcp-api-gateway-pattern/1796027268155-38910835.png)

*Pick the lightest option that covers what your consumers actually need.*

---

## 5. Building It with API Gateway

Kiara's backends were all on Cloud Run, so API Gateway was the lightest fit. The whole gateway is described in one OpenAPI 2.0 file. The `x-google-backend` block tells the gateway where to send each path, and `x-google-management` defines a quota.

```yaml
swagger: "2.0"
info:
  title: dukaan-api
  version: "1.0.0"
schemes:
  - https
produces:
  - application/json
securityDefinitions:
  api_key:
    type: apiKey
    name: key
    in: query
  firebase:
    authorizationUrl: ""
    flow: implicit
    type: oauth2
    x-google-issuer: "https://securetoken.google.com/dukaan-prod"
    x-google-jwks_uri: "https://www.googleapis.com/service_accounts/v1/metadata/x509/securetoken@system.gserviceaccount.com"
    x-google-audiences: "dukaan-prod"
x-google-management:
  metrics:
    - name: catalog-reads
      displayName: Catalog reads
      valueType: INT64
      metricKind: DELTA
  quota:
    limits:
      - name: catalog-read-limit
        metric: catalog-reads
        unit: 1/min/{project}
        values:
          STANDARD: 600
paths:
  /v1/catalog/{itemId}:
    get:
      operationId: getCatalogItem
      parameters:
        - name: itemId
          in: path
          required: true
          type: string
      security:
        - api_key: []
      x-google-quota:
        metricCosts:
          catalog-reads: 1
      x-google-backend:
        address: https://catalog-412345678901.asia-south1.run.app
        path_translation: APPEND_PATH_TO_ADDRESS
      responses:
        "200":
          description: Item found
  /v1/orders:
    post:
      operationId: createOrder
      security:
        - firebase: []
      x-google-backend:
        address: https://orders-412345678901.asia-south1.run.app
        path_translation: APPEND_PATH_TO_ADDRESS
        deadline: 15.0
      responses:
        "201":
          description: Order created
```

*openapi.yaml: catalog reads need an API key and count against a quota of 600 per minute per consumer project. Orders need a Firebase login token.*

`APPEND_PATH_TO_ADDRESS` keeps the original path, so the catalogue service receives `/v1/catalog/42`. The `deadline` of 15 seconds stops slow order calls from hanging forever.

#### Create the API, the config and the gateway

```bash
gcloud services enable apigateway.googleapis.com servicemanagement.googleapis.com servicecontrol.googleapis.com

gcloud api-gateway apis create dukaan-api --project=dukaan-prod

gcloud api-gateway api-configs create dukaan-v1 \
  --api=dukaan-api --openapi-spec=openapi.yaml \
  --backend-auth-service-account=gateway-invoker@dukaan-prod.iam.gserviceaccount.com \
  --project=dukaan-prod

gcloud api-gateway gateways create dukaan-gw \
  --api=dukaan-api --api-config=dukaan-v1 \
  --location=asia-northeast1 --project=dukaan-prod
```

*API configs are immutable. A change means a new config, then updating the gateway to point at it.*

API Gateway runs only in a fixed list of regions, so check the current locations page and pick a supported one close to your users. Next, lock the backends so only the gateway can call them.

```bash
gcloud run services add-iam-policy-binding catalog \
  --region=asia-south1 \
  --member=serviceAccount:gateway-invoker@dukaan-prod.iam.gserviceaccount.com \
  --role=roles/run.invoker

gcloud run services remove-iam-policy-binding catalog \
  --region=asia-south1 --member=allUsers --role=roles/run.invoker
```

*Give the gateway's service account the invoker role, then remove public access.*

API keys only work once the gateway's managed service is enabled in the project that owns the key.

```bash
SERVICE=$(gcloud api-gateway apis describe dukaan-api --project=dukaan-prod --format='value(managedService)')
gcloud services enable "$SERVICE" --project=dukaan-prod
```

#### Test it

```bash
GW="https://$(gcloud api-gateway gateways describe dukaan-gw --location=asia-northeast1 --project=dukaan-prod --format='value(defaultHostname)')"
curl -s -o /dev/null -w '%{http_code}\n' "$GW/v1/catalog/42"
curl -s -o /dev/null -w '%{http_code}\n' "$GW/v1/catalog/42?key=$API_KEY"
for _ in $(seq 1 700); do curl -s -o /dev/null -w '%{http_code}\n' "$GW/v1/catalog/42?key=$API_KEY"; done | sort | uniq -c
```

*No key, a valid key, then 700 quick calls with the same key.*

From Kiara's laptop the output looked like this. The split in the last two lines can shift a little if the loop crosses a minute boundary.

```plaintext
401
200
    600 200
    100 429
```

---

## 6. Backends for Frontends and Aggregation

Once one gateway works, teams often ask for more. Two well known variations are worth knowing.

- **Backend for Frontend (BFF):** a separate gateway or thin service per client type. The mobile BFF returns small payloads for slow 4G networks, while the web BFF returns richer data. Each client team owns its own BFF.
- **Aggregation:** one client call fans out to several services and returns a combined answer. The home screen needs the cart, offers and the last order, so one `/v1/home` call replaces three round trips.

API Gateway on Google Cloud routes each path to one backend, so aggregation lives in a small Cloud Run service behind the gateway, not in the gateway config. Apigee can do some of it with policies. Keep aggregation code thin, with timeouts on every downstream call, or the slowest service sets the speed of the home screen.

> 💡 **Why this matters**
> 
> A gateway is shared by every team, so treat its config like production code. Kiara kept openapi.yaml in Git, ran a review on every change and deployed new API configs through the same CI pipeline as the services. A bad route then costs one rollback, not a Saturday.

---

## 7. Kiara's Rollout, Step by Step

Kiara moved all nine services behind the gateway in two weeks without a big bang release.

1. **Write the spec:** list every path the app calls and map it to a backend in `openapi.yaml`.
2. **Create the gateway:** one API, one config, one gateway, plus a custom domain in front.
3. **Ship the app change once:** the new app version points to the single gateway host.
4. **Add keys and quotas:** the app gets an API key restricted to the Android package name, and catalogue reads get the 600 per minute quota.
5. **Close the side doors:** remove `allUsers` invoker access from every Cloud Run service.
6. **Watch:** alert on the 429 and 5xx counts from the gateway in Cloud Monitoring.

The next time the scraper came back, it got 429 responses after the first 600 calls each minute. Cloud Run did not scale, the bill stayed flat and search stayed fast. When the pricing service later moved to a new region, Kiara changed one `address` line, created a new config and updated the gateway. No app release was needed.

---

## 8. Common Myths

**✅ Pros**

- Reality: a gateway centralises the front door, while each service still checks what the caller is allowed to do.
- Reality: for most startups the managed API Gateway is enough, and Apigee is for API products sold to partners.
- Reality: an extra hop adds a few milliseconds, which is small next to a database call.
- Reality: business logic belongs in services, and the gateway stays a thin policy layer.

**❌ Cons**

- Myth: once you have a gateway, services do not need any security.
- Myth: a serious company must use Apigee from day one.
- Myth: a gateway always makes APIs noticeably slower.
- Myth: the gateway is a good place to put shared business rules.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving Cloud Run services public | Attackers skip the gateway and its quotas | Grant run.invoker only to the gateway service account |
| Treating an API key as a password | Keys ship inside apps and leak easily | Use keys to identify and limit, JWTs to authenticate users |
| Putting aggregation logic in the gateway | Every product change needs a gateway change | Use a thin BFF service behind the gateway |
| Editing configs by hand in the console | Nobody knows which spec is live | Keep the spec in Git and deploy configs from CI |
| No deadline on slow routes | Requests hang and pile up | Set a deadline per backend in x-google-backend |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the API gateway pattern? | Single entry point, routing, auth, quotas, logging, services stay private |
| Gateway vs load balancer? | Load balancer spreads traffic; gateway adds identity, quotas and API policies |
| When would you choose Apigee? | Developer portal, monetisation, partner APIs, complex policies |
| What is a BFF? | One gateway or thin service per client type, owned by that client team |
| Is the gateway a single point of failure? | Managed and replicated by Google; keep it thin and watch its error rate |

#### A weak answer and a strong one

> An API gateway is a server that sits in front of the microservices and forwards requests to them.

> An API gateway is one managed entry point for many services. It validates API keys or JWTs, applies per consumer quotas, routes each path to a private backend and gives one place for metrics. On Google Cloud I used API Gateway in front of Cloud Run with an OpenAPI spec, and a 600 per minute quota turned a scraper that cost ₹38,000 in a weekend into a stream of 429 responses.

The strong answer names the jobs, separates the gateway from a plain proxy and ends with a real result and a number.

---

## 11. Try This Today

This lab fits in the free tier and takes about 40 minutes.

- **Deploy a backend:** run `gcloud run deploy hello --image=us-docker.pkg.dev/cloudrun/container/hello --region=asia-south1 --no-allow-unauthenticated`.
- **Write a spec:** copy the catalogue part of the spec above, point `address` at your service URL and set the quota to 5 per minute.
- **Create the gateway:** create a service account, give it `roles/run.invoker` on the service, then create the API, config and gateway.
- **Prove it:** call the service URL directly (403), the gateway without a key (401), with a key (200), and in a loop until you see 429.
- **Clean up:** delete the gateway, the API and the Cloud Run service so nothing keeps running.

---

## 12. Key Takeaways

- The API gateway pattern gives clients one stable front door and keeps backend services private.
- Gateways own cross cutting jobs: routing, authentication, quotas, backend auth and metrics, not business logic.
- On Google Cloud, API Gateway suits serverless backends, Apigee suits API products, and GKE uses the Gateway API.
- Quotas turn abuse into cheap 429 responses instead of expensive autoscaling.
- Keep the gateway spec in Git and remove public invoker access from every backend.
- Next up is **Load Balancer Pattern**, which shows how to spread traffic across many healthy backends so no single server becomes the bottleneck.
