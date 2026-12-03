# API Gateway

*Google Cloud › Serverless Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-api-gateway

Vanya was the only platform engineer at an edtech startup in Pune that sold exam prep courses through an Android app. The backend was fully serverless on Google Cloud: a Cloud Run service for courses, a Cloud Run service for payments and a small Cloud Run function that served quiz questions. Each one had its own public URL, and the app had all three URLs baked into its code. Every service allowed `allUsers` to invoke it, because that was the quickest way to make the app work.

One Tuesday night the quiz function received 1.4 million requests in six hours. Somebody had found the URL inside the app package and was copying the entire question bank, 38,000 questions built over two years. The function scaled up happily, the bill for that night came to around ₹9,000, and there was no way to tell the scraper apart from 60,000 real students. Vanya could not block a key, because there were no keys. Vanya could not set a limit, because nothing sat in front of the services. That morning the team decided every request would go through one front door.

![Map of this topic. At the top is API Gateway. Below it are six parts: what a gateway does, one front door. Where it fits, compared with Apigee and Cloud Endpoints. OpenAPI config, mapping paths to backends. Keys, quotas and JWT, who calls and how often. Private backends, where only the gateway calls them. And interview questions, what they really ask.](../images/gcp-api-gateway/1796027091678-214395845.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What API Gateway Actually Is

> 💡 **In one line**
> 
> API Gateway is a fully managed Google Cloud service that puts one HTTPS endpoint in front of your serverless backends, routes each path to the right Cloud Run service, Cloud Run function or App Engine app, and checks API keys, JWTs and quotas before any request reaches your code.

You describe your API in an **OpenAPI** file: which paths exist, which backend handles each one and how callers must authenticate. You upload that file, Google turns it into a running gateway, and you get a hostname that ends in `gateway.dev`. Google runs and scales the proxy for you, so there are no VMs or containers to manage.

The gateway is a thin layer. It does not transform request bodies, run custom code or cache responses. Its job is routing, authentication, quotas, logging and monitoring.

> Your services should only answer questions. The gateway decides who is allowed to ask.

---

## 2. Where It Fits: API Gateway, Apigee and Cloud Endpoints

Google Cloud has three products that sit in front of APIs. Picking the wrong one either wastes money or leaves you missing features.

|  | API Gateway | Cloud Endpoints | Apigee |
|---|---|---|---|
| Who runs the proxy | Google, fully managed | You run the ESPv2 proxy next to your service | Google, as a full API platform |
| Best for | Serverless backends on Cloud Run and functions | Services on GKE or VMs where you control the proxy | Large API programmes with partners and paying customers |
| Config | OpenAPI spec | OpenAPI or gRPC service config | Proxies and policies, in the console or as code |
| Extras | Keys, JWT, quotas, logs | Keys, JWT, quotas, logs | Developer portal, monetisation, mediation, analytics |
| Cost model | Per call, with a free monthly allowance | Per call, plus the proxy you run | Subscription or pay as you go, far higher |

For a startup with a mobile app and a few serverless services, API Gateway is usually the right size. Apigee makes sense when APIs are a product sold to other companies. A load balancer with Cloud Armor adds WAF rules but does not check API keys or per caller quotas.

---

## 3. The Three Resources and How a Request Flows

API Gateway has three resources, and most confusion comes from mixing them up.

- **API:** a named container, such as `learnkar-api`. It also creates a *managed service* that API keys are tied to.
- **API config:** one uploaded version of your OpenAPI spec. Configs are **immutable**. To change a route you create a new config.
- **Gateway:** the running proxy in one region, serving exactly one API config at a time, with its own `gateway.dev` hostname.

![Request flow through API Gateway from top to bottom. The mobile app calls one hostname ending in gateway.dev. The gateway, highlighted in yellow, runs the active API config. It routes to two backends: courses-api, a Cloud Run service, and get-quiz, a Cloud Run function. Both lead to the final box: both backends are private and only the gateway may call them.](../images/gcp-api-gateway/1796027092380-68527009.png)

*The app knows one hostname. The gateway knows where each path really lives.*

Because configs are immutable, a rollout is simply pointing the gateway at a newer config. Rolling back means pointing it at the older one again. Keep config names versioned, like `learnkar-v1` and `learnkar-v2`, so the history is obvious.

---

## 4. Writing the OpenAPI Spec

API Gateway reads OpenAPI 2.0 files, the format it has supported from the start. Here is the spec Vanya wrote for two of the routes. The Google specific parts all start with `x-google-`.

```yaml
swagger: "2.0"
info:
  title: learnkar-api
  description: Public API for the Learnkar mobile app
  version: 1.0.0
schemes:
  - https
produces:
  - application/json
securityDefinitions:
  api_key:
    type: apiKey
    name: key
    in: query
x-google-management:
  metrics:
    - name: quiz-requests
      displayName: Quiz requests
      valueType: INT64
      metricKind: DELTA
  quota:
    limits:
      - name: quiz-limit
        metric: quiz-requests
        unit: 1/min/{project}
        values:
          STANDARD: 600
paths:
  /v1/courses:
    get:
      operationId: listCourses
      x-google-backend:
        address: https://courses-api-412345678901.us-central1.run.app/courses
      security:
        - api_key: []
      responses:
        "200":
          description: A list of courses
  /v1/quiz/{quizId}:
    get:
      operationId: getQuiz
      parameters:
        - name: quizId
          in: path
          required: true
          type: string
      x-google-backend:
        address: https://us-central1-learnkar-prod.cloudfunctions.net/get-quiz
        deadline: 10.0
      security:
        - api_key: []
      x-google-quota:
        metricCosts:
          quiz-requests: 1
      responses:
        "200":
          description: One quiz
```

*openapi.yaml: two routes, an API key requirement and a quota on the quiz route.*

- **securityDefinitions:** declares an API key read from the `key` query parameter. Each operation opts in with `security`.
- **x-google-backend:** the real URL behind a path. `deadline` is how many seconds the gateway waits for the backend.
- **path translation:** when `x-google-backend` sits on an operation, the default is `CONSTANT_ADDRESS`: the address stays fixed and path parameters become query parameters. So `/v1/quiz/42` reaches the function as `/get-quiz?quizId=42`. Set `path_translation: APPEND_PATH_TO_ADDRESS` if the backend wants the full path instead.
- **x-google-management:** defines a metric and a limit: 600 quiz requests per minute for each calling project.
- **x-google-quota:** says each call to `getQuiz` costs 1 unit of that metric.

---

## 5. Deploying the Gateway

The commands below use the gcloud CLI. Vanya's services already ran in `us-central1`, which is also a supported API Gateway location. API Gateway runs in fewer regions than Cloud Run, so check the locations list before you pick one.

```bash
gcloud services enable apigateway.googleapis.com servicemanagement.googleapis.com servicecontrol.googleapis.com

gcloud iam service-accounts create gateway-invoker \
  --display-name="API Gateway backend caller"

gcloud api-gateway apis create learnkar-api --project=learnkar-prod

gcloud api-gateway api-configs create learnkar-v1 \
  --api=learnkar-api \
  --openapi-spec=openapi.yaml \
  --backend-auth-service-account=gateway-invoker@learnkar-prod.iam.gserviceaccount.com \
  --project=learnkar-prod

gcloud api-gateway gateways create learnkar-gw \
  --api=learnkar-api \
  --api-config=learnkar-v1 \
  --location=us-central1 \
  --project=learnkar-prod
```

*Enable the three APIs, create the service account the gateway will use, then create the API, the config and the gateway. Creating the gateway can take several minutes.*

`--backend-auth-service-account` is the identity the gateway uses when it calls your backends. Once the gateway is ready, read its hostname:

```bash
gcloud api-gateway gateways describe learnkar-gw \
  --location=us-central1 --format="value(defaultHostname)"
```

```plaintext
learnkar-gw-3k9fz2qm7a1xw0bd.uc.gateway.dev
```

To change a route later, upload a new config and switch the gateway to it. The old config stays available for a quick rollback.

```bash
gcloud api-gateway api-configs create learnkar-v2 \
  --api=learnkar-api --openapi-spec=openapi.yaml \
  --backend-auth-service-account=gateway-invoker@learnkar-prod.iam.gserviceaccount.com

gcloud api-gateway gateways update learnkar-gw \
  --api=learnkar-api --api-config=learnkar-v2 --location=us-central1
```

---

## 6. Keys, Quotas, JWT and Private Backends

Every request now passes a short chain of checks before your code runs.

![Checks for one request, in two rows. First row, left to right: the request arrives as GET /v1/quiz/42 with a key. The API key check asks whether it is a valid key for this API. The quota check asks whether the caller is under 600 requests per minute. Second row: the gateway signs in by getting an ID token for its service account. Finally the backend runs, after Cloud Run checks that the caller has run.invoker.](../images/gcp-api-gateway/1796027093141-51091094.png)

*A request that fails a check never reaches your backend, so it costs you no compute.*

#### API keys

Keys belong to the API's managed service, which you must enable once. Then you create a key restricted to that service.

```bash
gcloud api-gateway apis describe learnkar-api --format="value(managedService)"

gcloud services enable learnkar-api-0f7c2a91b3d4e.apigateway.learnkar-prod.cloud.goog

gcloud services api-keys create --display-name="Android app" \
  --api-target=service=learnkar-api-0f7c2a91b3d4e.apigateway.learnkar-prod.cloud.goog
```

#### Quotas

The quota in the spec counts calls per consumer project, which the gateway works out from the API key. A caller that goes over 600 quiz requests in a minute gets HTTP 429 until the next minute starts. A request with no key at all is rejected with 401 before the quota is even checked.

```bash
curl -s -o /dev/null -w "%{http_code}\n" "https://learnkar-gw-3k9fz2qm7a1xw0bd.uc.gateway.dev/v1/quiz/42"
curl -s -o /dev/null -w "%{http_code}\n" "https://learnkar-gw-3k9fz2qm7a1xw0bd.uc.gateway.dev/v1/quiz/42?key=${API_KEY}"
```

```plaintext
401
200
```

#### JWT for signed in users

API keys identify an app, not a person, and anything inside an app package can be extracted. For user level access, the gateway can also validate JWTs. This block lets it accept Firebase Authentication ID tokens:

```yaml
securityDefinitions:
  firebase:
    authorizationUrl: ""
    flow: implicit
    type: oauth2
    x-google-issuer: "https://securetoken.google.com/learnkar-prod"
    x-google-jwks_uri: "https://www.googleapis.com/service_accounts/v1/metadata/x509/securetoken@system.gserviceaccount.com"
    x-google-audiences: "learnkar-prod"
```

*The gateway checks the token's signature, issuer, audience and expiry. Your backend reads the verified claims from the X-Apigateway-Api-Userinfo header.*

#### Private backends

All of this is pointless if the backend URLs are still public, because a scraper can skip the gateway. Give the gateway's service account the invoker role, then remove public access.

```bash
gcloud run services add-iam-policy-binding courses-api --region=us-central1 \
  --member="serviceAccount:gateway-invoker@learnkar-prod.iam.gserviceaccount.com" \
  --role="roles/run.invoker"

gcloud functions add-invoker-policy-binding get-quiz --region=us-central1 \
  --member="serviceAccount:gateway-invoker@learnkar-prod.iam.gserviceaccount.com"

gcloud run services remove-iam-policy-binding courses-api --region=us-central1 \
  --member="allUsers" --role="roles/run.invoker"
```

> **Note**
> 
> When the gateway calls a backend with its own ID token, it puts that token in the Authorization header. The caller's original Authorization header is moved to X-Forwarded-Authorization. Backends that read the user's token must look there.

---

## 7. Vanya's Fix, Step by Step

The rollout took one week and never broke the app for existing users.

1. **Describe the API:** write `openapi.yaml` covering every path the app calls, starting with no security so behaviour matches the old URLs.
2. **Create the gateway:** API, config `learnkar-v1` and gateway in `us-central1`, with the `gateway-invoker` service account.
3. **Ship an app update:** the new Android version calls only the `gateway.dev` hostname and sends an API key restricted to the Android package name.
4. **Add protection:** config `learnkar-v2` requires the key and adds the 600 per minute quota on quiz routes.
5. **Close the side doors:** once 95% of users had updated, remove `allUsers` from all three backends.
6. **Watch:** a Cloud Monitoring alert fires when the gateway's 429 count jumps, which usually means someone is scraping again.

Three weeks later the scraper came back with a copied key. This time it got 600 questions a minute for one minute, then a wall of 429 responses. Vanya deleted that key, created a fresh one for the next app release, and the night's extra cost was close to zero.

> 💡 **What changed**
> 
> The services did not change at all. What changed was where decisions are made: identity, limits and routing now live in one config file at the front door, and every backend trusts only the gateway.

---

## 8. Common Myths

**✅ Pros**

- Reality: an API key identifies the calling app; pair it with JWT checks for real user identity.
- Reality: a gateway only protects services that cannot be reached any other way.
- Reality: API Gateway is cheap at startup scale, with a free monthly allowance of calls.
- Reality: configs are immutable, which makes rollbacks a one line command.

**❌ Cons**

- Myth: an API key in the app is enough to stop abuse on its own.
- Myth: adding a gateway automatically makes the old service URLs private.
- Myth: API management is only affordable for big companies on Apigee.
- Myth: you have to delete and recreate the gateway to change routes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving allUsers on the backends | Attackers skip the gateway and its quotas | Grant run.invoker only to the gateway's service account |
| Forgetting to enable the managed service | Every keyed request fails even with a valid key | Enable the API's managed service once, then create keys |
| Assuming path parameters arrive in the path | Backend gets ?quizId=42 and returns 404 | Read the query parameter or set APPEND_PATH_TO_ADDRESS |
| Reading Authorization in the backend for user tokens | It holds the gateway's token, not the user's | Read X-Forwarded-Authorization or X-Apigateway-Api-Userinfo |
| Expecting the gateway to answer CORS preflight | Browsers see failed OPTIONS requests | Add OPTIONS operations that route to a backend that sends CORS headers |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does API Gateway give you over calling Cloud Run directly? | One hostname, routing by path, API keys, JWT checks, quotas, central logs and metrics |
| API Gateway vs Apigee? | Gateway is lightweight for serverless backends; Apigee is a full API platform with portals and monetisation |
| How do you change a route safely? | Configs are immutable, create a new config, update the gateway, roll back by switching again |
| How do backends stay private? | Backend auth service account, run.invoker only for it, remove allUsers |
| How do quotas know who the caller is? | The API key maps the request to a consumer project, limits are per project per minute |

#### A weak answer and a strong one

> API Gateway is a Google service that sits in front of APIs and makes them secure.

> API Gateway is a managed proxy configured with an OpenAPI 2.0 spec. Each path maps to a Cloud Run service or function through x-google-backend. It checks API keys and JWTs, enforces per project quotas, and calls backends with an ID token from its own service account, so I can remove allUsers and make the backends private. Configs are immutable, so I deploy a new one and switch the gateway, which also gives me instant rollback. I used it to stop a scraper that was pulling our quiz bank.

The strong answer explains the mechanism, mentions the security step most people forget and ends with a real problem it solved.

---

## 11. Try This Today

In about 40 minutes you can build a small gateway on a free trial or free tier project. API Gateway includes a free monthly allowance of calls, and Cloud Run has its own free tier.

- **Backend:** deploy a hello world Cloud Run service with `gcloud run deploy hello --image=us-docker.pkg.dev/cloudrun/container/hello --region=us-central1 --no-allow-unauthenticated`.
- **Spec:** write a one path `openapi.yaml` that sends `/hello` to that service's URL.
- **Gateway:** create a service account, grant it `roles/run.invoker` on the service, then create the API, config and gateway.
- **Test:** curl the gateway hostname, then curl the Cloud Run URL directly and confirm it returns 403.
- **Clean up:** delete the gateway, configs, API and service when you are done.

---

## 12. Key Takeaways

- API Gateway puts one managed HTTPS front door in front of Cloud Run services, Cloud Run functions and App Engine.
- It has three resources: the API, immutable API configs and a regional gateway that serves one config.
- x-google-backend maps each path to a backend, and path parameters become query parameters by default.
- API keys, JWT checks and per project quotas stop bad traffic before it costs you compute.
- Backends must allow only the gateway's service account, or the gateway can simply be bypassed.
- Next up is **Cloud Functions Triggers**, which shows every way a function can be started, from HTTP calls to Cloud Storage, Pub/Sub and Firestore events.
