# Service-to-Service Communication

*Azure › Microservices Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-service-to-service-communication

Vanya was one of three platform engineers at an online grocery startup in Hyderabad. Over six months the team had broken a single Node.js app into six services on Azure Container Apps: checkout, pricing, inventory, orders, notifications and invoices. The split looked great on the architecture slide. In production it was messy. Every service had external ingress, so checkout called pricing through a public URL that went out to the internet and came back in. Each hop added about 120 ms, and a checkout that touched four services had a p95 of 2.8 seconds.

Security was worse. Every service accepted the same API key, stored as a plain environment variable in all six apps. During the Diwali sale, with about 42,000 orders that day, a developer pushed a test script with the key to a public GitHub repo. Within hours someone outside the company was calling the orders API directly. On top of that, checkout waited for the notifications service to send an SMS before replying, so when the SMS provider slowed down, 11% of checkouts timed out and customers saw a spinning wheel while their money was already debited.

The CTO gave Vanya two weeks and one goal: make the services talk to each other privately, safely and without one slow service dragging down the rest. That is what this topic is about.

![Map of this topic. At the top is a black header node, Service-to-Service Communication, pointing to six parts. The one line idea, services asking services. Sync or async, wait now or later. Finding each other, internal names on Azure. Who is calling, managed identity tokens. Dapr invocation, names, retries and tracing. And interview questions, what they really ask.](../images/azure-service-to-service-communication/1796034533266-843182860.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Service-to-Service Communication Means

> 💡 **In one line**
> 
> Service-to-service communication is how the independent services of one application find each other, prove who they are and exchange requests or messages over the network, either waiting for an answer (synchronous) or handing work off to be done later (asynchronous).

In a monolith, checkout calls pricing with a function call that takes microseconds and never fails because of the network. Once pricing becomes its own service, that same call becomes a network request. It can be slow, it can fail, it can be intercepted, and it needs an address. Every one of those problems is now yours to solve.

On Azure you solve them with four decisions for every pair of services: **how** they talk (HTTP, gRPC or a message), **where** the traffic flows (a private network path, never the public internet when avoidable), **who** is allowed to call (identity, not shared keys) and **what happens when it fails** (timeouts, retries and queues).

---

## 2. The Two Styles: Synchronous and Asynchronous

Every call between services falls into one of two styles. The next two topics go deep into each one. Here is the big picture.

| Style | How it works | Azure options | Use it when |
|---|---|---|---|
| Synchronous | Caller sends a request and waits for the reply | HTTP or gRPC between Container Apps, AKS services, App Service, API Management | The caller cannot continue without the answer, like a price or stock check |
| Asynchronous | Caller drops a message or event and moves on | Azure Service Bus, Event Grid, Event Hubs, Storage Queues | The work can happen a few seconds later, like SMS, invoices or analytics |

Vanya's checkout mixed these up. It needed the price and the stock count before charging the customer, so those calls had to be synchronous. It did not need the SMS to be sent before replying, so that call should never have been synchronous at all.

![Checkout architecture. A customer app sends POST checkout to the checkout service, shown in black, which has external ingress. Checkout calls pricing and inventory synchronously and waits, and both have internal ingress. Checkout also publishes asynchronously to a Service Bus topic named order-placed, highlighted in yellow, without waiting. The topic delivers to two subscribers: notifications for SMS and email, and invoices for PDF and GST data.](../images/azure-service-to-service-communication/1796034534728-644887808.png)

*Only the calls that checkout truly needs before replying stay synchronous. Everything else goes through Service Bus.*

---

## 3. How Services Find Each Other on Azure

A service needs a stable name for the service it calls, because instances come and go. Each Azure compute platform gives you that name differently.

#### Azure Container Apps

Apps in the same Container Apps environment share an internal network. Set ingress to `internal` and the app gets no public address at all. Other apps in the environment can reach it by its name.

```bash
az containerapp create \
  --name pricing \
  --resource-group rg-grocery-prod \
  --environment cae-grocery-prod \
  --image acrgroceryprod.azurecr.io/pricing:1.14.2 \
  --target-port 8080 \
  --ingress internal \
  --min-replicas 2 \
  --max-replicas 10 \
  --system-assigned
```

*`--ingress internal` keeps pricing off the internet. `--system-assigned` gives the app its own managed identity for later.*

```bash
az containerapp show \
  --name pricing \
  --resource-group rg-grocery-prod \
  --query properties.configuration.ingress.fqdn \
  --output tsv
```

```plaintext
pricing.internal.kindsky-4f8a21c3.centralindia.azurecontainerapps.io
```

The `.internal.` part of the name tells you it resolves only inside the environment. From the checkout container, the short form `http://pricing` also works. The output above is the shape Azure returns; your environment's unique part will differ.

#### Azure Kubernetes Service

On AKS, a Kubernetes Service gives a set of pods one stable virtual IP and a DNS name managed by CoreDNS.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: pricing
  namespace: shop
spec:
  type: ClusterIP
  selector:
    app: pricing
  ports:
    - name: http
      port: 80
      targetPort: 8080
```

*Other pods call `http://pricing.shop.svc.cluster.local`, or just `http://pricing` from the same namespace.*

#### App Service and Functions

App Service apps have public hostnames by default. To keep service calls private, put the callers on a virtual network with VNet integration and give the callee a **private endpoint**, so its `azurewebsites.net` name resolves to a private IP through a Private DNS zone.

---

## 4. Who Is Calling: Identity Between Services

Vanya's shared API key had two problems. Anyone who found it could call everything, and rotating it meant redeploying six apps at once. The Azure answer is **managed identity** plus tokens from **Microsoft Entra ID**.

![Token flow in two rows. First row: checkout needs to call orders, so it asks the identity endpoint inside its container, which gets a signed token from Microsoft Entra ID, highlighted in yellow. Second row: checkout makes an HTTPS call with the Bearer token attached, the orders API checks the audience and role in the token, highlighted in yellow, and the request is allowed with no shared secret, shown in black.](../images/azure-service-to-service-communication/1796034535953-299390702.png)

*The caller proves who it is with a short lived token. No password or key lives in the app.*

The orders API is registered in Entra ID with an application ID URI such as `api://orders-api` and an app role like `Orders.Write`. Vanya assigned that role to the checkout app's managed identity, and only to it. Inside a container app, Azure exposes two environment variables, `IDENTITY_ENDPOINT` and `IDENTITY_HEADER`, that let the app ask for a token.

```bash
curl -s "${IDENTITY_ENDPOINT}?resource=api://orders-api&api-version=2019-08-01" \
  -H "X-IDENTITY-HEADER: ${IDENTITY_HEADER}"
```

*Run inside the checkout container. In real code the Azure Identity SDK does this for you through `DefaultAzureCredential` or `ManagedIdentityCredential`.*

```plaintext
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIs...",
  "expires_on": "1796036400",
  "resource": "api://orders-api",
  "token_type": "Bearer",
  "client_id": "5c0e2d47-9b1a-4f3e-8d62-a17c4b9e0f58"
}
```

Checkout sends that token in the `Authorization: Bearer` header. The orders API validates the signature, checks that the `aud` claim matches its own ID and that the `roles` claim contains `Orders.Write`. A leaked token expires on its own, usually within about an hour to a day, and there is nothing long lived to leak in the first place.

---

## 5. Dapr Service Invocation in Container Apps

Container Apps has built in support for **Dapr**, an open source runtime that runs as a sidecar next to your app. With service invocation, your code calls its own local Dapr sidecar, and Dapr finds the target app, adds tracing headers and applies retry policies you configure.

```bash
az containerapp dapr enable \
  --name pricing \
  --resource-group rg-grocery-prod \
  --dapr-app-id pricing \
  --dapr-app-port 8080
```

*Turns on the Dapr sidecar for pricing. Do the same for checkout with its own app id.*

```bash
curl -s http://localhost:3500/v1.0/invoke/pricing/method/api/prices/SKU-48213
```

*From inside the checkout container. Port 3500 is the Dapr sidecar's default HTTP port.*

```plaintext
{"sku":"SKU-48213","mrp":120,"price":99,"currency":"INR"}
```

> **Note**
> 
> Dapr is a convenience, not a requirement. Plain HTTP to http://pricing works fine. Teams usually adopt Dapr when they also want its pub/sub and state APIs, or need consistent retries and tracing across many languages.

---

## 6. Choosing the Right Path

| Need | Good Azure choice | Why |
|---|---|---|
| Private HTTP call inside one Container Apps environment | Internal ingress, call by app name | No public exposure, no extra components |
| Same, with retries and tracing across languages | Dapr service invocation | Policies live in config, not in every code base |
| Pod to pod on Kubernetes | AKS ClusterIP Service, optionally a service mesh | Stable DNS name, mesh can add mutual TLS |
| App Service talking to App Service privately | VNet integration plus private endpoints | Traffic stays on Azure's private network |
| Many teams exposing internal APIs with quotas | Azure API Management in internal mode | One gateway for auth, throttling and versioning |
| Fire and forget work, buffering spikes | Azure Service Bus queue or topic | Caller never waits, messages survive outages |
| Reacting to Azure resource events | Azure Event Grid | Push delivery with built in retries |

---

## 7. Vanya's Services, Rebuilt

Here is what Vanya changed over those two weeks, in order.

1. **Close the front doors:** switched pricing, inventory, orders, notifications and invoices to `--ingress internal`. Only checkout kept external ingress behind Azure Front Door.
2. **Use internal names:** replaced public URLs in config with `http://pricing` and `http://inventory`.
3. **Delete the shared key:** turned on system assigned managed identities, created app roles in Entra ID and assigned each caller only the roles it needed.
4. **Move slow work out of the request:** checkout now publishes an `order-placed` message to a Service Bus topic; notifications and invoices subscribe to it.
5. **Set timeouts:** checkout gives pricing and inventory 800 ms each, with one retry for reads only.
6. **Watch the calls:** Application Insights now shows every dependency call with its duration and result code.

The next sale brought 51,000 orders in a day. Checkout p95 dropped from 2.8 seconds to 640 ms because calls no longer left Azure's network and the SMS step no longer sat in the request. When the SMS provider slowed down again, messages simply waited in the subscription and went out a few minutes late. Zero checkouts failed because of it.

> 💡 **What changed**
> 
> Vanya did not rewrite a single business rule. The services did the same work. What changed was the path between them: private names instead of public URLs, tokens instead of a shared key, and a queue in front of anything the customer did not need to wait for.

---

## 8. Common Myths

**✅ Pros**

- Reality: internal ingress or private endpoints keep service traffic off the public internet entirely.
- Reality: managed identities and Entra ID tokens remove long lived secrets from service calls.
- Reality: most systems mix both styles, sync for answers needed now and async for everything else.
- Reality: plain HTTP by app name is enough for many teams; Dapr or a mesh is optional.

**❌ Cons**

- Myth: services must use public URLs because that is how the cloud works.
- Myth: a strong API key in an environment variable is good enough between services.
- Myth: microservices should talk only through events, never through HTTP.
- Myth: you need a service mesh before you can run microservices on Azure.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| External ingress on every service | Internal APIs are reachable from the internet and every hop is slower | Use internal ingress and expose only the edge service |
| One shared API key for all services | One leak opens everything, rotation needs a full redeploy | Managed identity tokens with per caller app roles |
| Waiting on work the user does not need | A slow SMS or email provider fails the whole request | Publish a message and let a consumer do it later |
| No timeout on outgoing calls | Threads pile up waiting and the caller falls over too | Set an explicit timeout on every client |
| Long synchronous chains | A to B to C to D multiplies latency and failure | Keep chains short; fetch in parallel or use events |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do microservices communicate? | Sync HTTP or gRPC versus async messaging, with an example of when each fits |
| How do services find each other on Azure? | Container Apps app names and internal ingress, AKS Service DNS, private endpoints for App Service |
| How do you secure service calls? | Private network path plus managed identity tokens validated for audience and role |
| What is Dapr service invocation? | Sidecar on localhost:3500 that resolves the app id and adds retries and tracing |
| A downstream service is slow and your API times out. What do you check? | Timeouts, dependency durations in Application Insights, whether the call should be async |

#### A weak answer and a strong one

> Services talk to each other using REST APIs and we secure them with API keys.

> It depends on whether the caller needs the answer right now. On Container Apps we keep internal services on internal ingress and call them by app name, and each caller uses its managed identity to get an Entra ID token with only the app roles it needs. Anything the user does not wait for, like SMS and invoices, goes through a Service Bus topic. That cut our checkout p95 from 2.8 seconds to 640 ms and removed a shared key that had leaked.

The strong answer covers the style, the network path and identity, then ends with numbers from real work. Interviewers will follow up on any one of those, and the candidate is ready for each.

---

## 11. Try This Today

You can try internal service calls on an Azure free account in about 30 minutes. Container Apps includes a monthly free grant of requests and compute.

- **Create an environment:** `az containerapp env create --name cae-lab --resource-group rg-lab --location centralindia`.
- **Deploy an internal app:** create `hello` from `mcr.microsoft.com/k8se/quickstart:latest` with `--ingress internal --target-port 80`.
- **Deploy a caller:** create a second app with external ingress, then open a shell in it with `az containerapp exec --name caller --resource-group rg-lab`.
- **Call by name:** run `curl -s http://hello` inside the caller and see the page. Then try the internal FQDN from your laptop and see it fail to resolve.
- **Clean up:** `az group delete --name rg-lab --yes` so nothing keeps running.

---

## 12. Key Takeaways

- Splitting a monolith turns function calls into network calls that can be slow, fail or be intercepted.
- Use synchronous calls only when the caller needs the answer now; push everything else through queues or events.
- On Azure, keep internal services private with internal ingress, ClusterIP Services or private endpoints.
- Replace shared keys with managed identities and Entra ID tokens checked for audience and role.
- Dapr service invocation adds name based calls, retries and tracing, but plain HTTP by app name is often enough.
- Next up is **Synchronous Communication**, which goes deep into HTTP and gRPC calls, timeouts, retries and how to keep a chain of waiting services fast.
