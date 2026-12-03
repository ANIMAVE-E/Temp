# Microservices

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-microservices

Ira was a senior engineer at an online grocery company in Pune with about 3 lakh active users. The whole business ran on one Java application called kirana-shop: catalog, cart, checkout, coupons, delivery slots and the admin panel, all packed into a single 1.4 GB container image. Every release went through one pipeline that took 45 minutes, and every team had to wait for the same Thursday deploy window.

On the first morning of the Diwali sale, the marketing team asked for a tiny change: the DIWALI50 coupon should also work on dry fruits. The coupons team changed four lines. The full monolith had to be rebuilt and redeployed, a database migration in the delivery module failed halfway, and checkout was down for 38 minutes at peak traffic. The finance team later estimated about ₹22 lakh in lost orders. In the post mortem, the CTO asked Ira a direct question: could the coupons code live and ship on its own, without touching everything else? This lesson is the answer Ira built on the company's OpenShift cluster.

![Map of this topic. A black header node reads Microservices and points to six parts in a dashed box. What they are, small services with their own data. Splitting a monolith, the strangler fig pattern. Building blocks, Deployment, Service and Route. Services talking, DNS, REST and events. Running them well, probes, scaling and policies. Interview questions, what they really ask.](../images/openshift-microservices/1796022547548-76640679.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Microservices Actually Are

> 💡 **In one line**
> 
> Microservices is a way of building an application as a set of small, independently deployable services, each owning one business capability and its own data, talking to the others only over the network through clear APIs or events.

The important word is **independently**. A coupons service is a real microservice only if the coupons team can build, test, deploy and roll it back without asking the catalog or checkout teams for anything. If two services must always be deployed together, they are really one service split across two repositories, which is sometimes called a *distributed monolith*. That is the worst of both worlds.

Each microservice usually has its own repository, its own pipeline, its own container image and its own database or schema. Services do not reach into each other's tables. If checkout needs a coupon's discount, it asks the coupons API.

> A microservice is defined by what it can change alone, not by how few lines of code it has.

---

## 2. Monolith or Microservices: An Honest Comparison

Microservices are not automatically better. They trade one kind of pain for another, and the trade only pays off at a certain team size and change rate.

|  | Monolith | Microservices |
|---|---|---|
| Deploying a small change | Rebuild and redeploy the whole app | Redeploy only the service that changed |
| Scaling | Scale everything together | Scale only the busy service, for example checkout during a sale |
| Failure impact | One bad module can take the whole app down | A failing service can be isolated if callers handle errors |
| Debugging | One process, one log, one stack trace | Requests cross many services, so you need tracing |
| Data | One shared database, easy joins and transactions | Database per service, consistency needs events or sagas |
| Team fit | Works well for one or two small teams | Works well when many teams ship in parallel |
| Platform cost | One pipeline, one set of manifests | Many pipelines, manifests, dashboards and alerts |

Ira's company had six teams sharing one release train, a clear hot spot (checkout and coupons during sales) and an OpenShift cluster already in place. That made it a good candidate. A five person startup with one product would usually be better served by a well structured monolith.

---

## 3. How a Microservice Looks on OpenShift

On OpenShift, every microservice is built from the same small set of objects. Once you know them, adding the twentieth service feels the same as adding the second.

- **Deployment:** runs the container image as a set of pods, handles rolling updates and keeps the replica count.
- **Service:** gives the pods one stable name and virtual IP inside the cluster, such as `coupons` on port 8080.
- **Route:** OpenShift's way to expose a Service outside the cluster through the built in HAProxy based router, with TLS.
- **ConfigMap and Secret:** hold settings and credentials so the same image runs in dev, staging and prod.
- **HorizontalPodAutoscaler:** adds and removes pods for one service based on CPU or memory use.
- **NetworkPolicy:** controls which pods are allowed to talk to which, so a service is not open to the whole cluster.

![Architecture of the grocery app on OpenShift from top to bottom. Shoppers using the browser and mobile app, in black, reach the OpenShift router through a Route on the shop.apps host. The router sends traffic to the storefront, a Deployment plus a Service. The storefront calls three yellow microservices side by side: catalog for products and prices, checkout for cart and payment, and coupons for offers and codes. Each one connects to its own grey database below it: the catalog DB on PostgreSQL, the orders DB on PostgreSQL and the coupons DB on Redis.](../images/openshift-microservices/1796022548262-67854740.png)

*Each service owns its data. Nothing reads another service's database directly.*

---

## 4. Deploying the Coupons Service

Ira started with coupons because it changed most often and had few dependencies. Here is the manifest for its Deployment and Service. The image tag is pinned, the database URL comes from a Secret, and probes tell OpenShift when a pod is healthy and ready.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: coupons
  labels:
    app: coupons
spec:
  replicas: 2
  selector:
    matchLabels:
      app: coupons
  template:
    metadata:
      labels:
        app: coupons
    spec:
      containers:
        - name: coupons
          image: quay.io/kirana/coupons:1.4.0
          ports:
            - containerPort: 8080
          env:
            - name: DB_URL
              valueFrom:
                secretKeyRef:
                  name: coupons-db
                  key: url
          resources:
            requests:
              cpu: 100m
              memory: 256Mi
            limits:
              memory: 512Mi
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /health/live
              port: 8080
            initialDelaySeconds: 20
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: coupons
spec:
  selector:
    app: coupons
  ports:
    - port: 8080
      targetPort: 8080
```

*coupons.yaml: two replicas, a pinned image, the database URL from a Secret, resource requests and both probes.*

Apply it in the project and watch the pods come up. The outputs below are from an OpenShift 4 cluster; pod names and ages will differ on yours.

```bash
oc project kirana-shop
oc create secret generic coupons-db --from-literal=url='redis://coupons-redis:6379/0'
oc apply -f coupons.yaml
oc get pods -l app=coupons
```

*Create the Secret first, apply the manifest, then list only the coupons pods using the label.*

```plaintext
Now using project "kirana-shop" on server "https://api.prod.kirana.in:6443".
secret/coupons-db created
deployment.apps/coupons created
service/coupons created
NAME                       READY   STATUS    RESTARTS   AGE
coupons-6d8f7c9b54-4kq2x   1/1     Running   0          41s
coupons-6d8f7c9b54-vz7lm   1/1     Running   0          41s
```

#### Scale it on its own

```bash
oc autoscale deployment/coupons --min=2 --max=8 --cpu-percent=70
oc get hpa coupons
```

*During a sale, coupons can grow to 8 pods while the admin panel stays at 2.*

```plaintext
horizontalpodautoscaler.autoscaling/coupons autoscaled
NAME      REFERENCE            TARGETS       MINPODS   MAXPODS   REPLICAS   AGE
coupons   Deployment/coupons   cpu: 18%/70%   2         8         2          12s
```

---

## 5. Splitting the Monolith with the Strangler Fig Pattern

Ira did not rewrite kirana-shop. Big bang rewrites usually take far longer than planned while the old system keeps changing underneath. Ira used the **strangler fig pattern**: put new services beside the old app, send one slice of traffic to the new code, and let the monolith shrink module by module.

OpenShift makes the routing part simple. Two Routes can share the same host with different paths, and the router sends each request to the Route with the longest matching path.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: shop
spec:
  host: shop.apps.prod.kirana.in
  to:
    kind: Service
    name: monolith
  port:
    targetPort: 8080
  tls:
    termination: edge
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: coupons
spec:
  host: shop.apps.prod.kirana.in
  path: /api/coupons
  to:
    kind: Service
    name: coupons
  port:
    targetPort: 8080
  tls:
    termination: edge
```

*routes.yaml: everything goes to the monolith except paths under /api/coupons, which go to the new service.*

```bash
oc apply -f routes.yaml
oc get routes
```

```plaintext
route.route.openshift.io/shop created
route.route.openshift.io/coupons created
NAME      HOST/PORT                  PATH           SERVICES   PORT   TERMINATION   WILDCARD
coupons   shop.apps.prod.kirana.in   /api/coupons   coupons    8080   edge          None
shop      shop.apps.prod.kirana.in                  monolith   8080   edge          None
```

![Strangler fig routing from top to bottom. A request arrives at shop.apps.prod.kirana.in. The router, in yellow, matches the path and the longest path wins. Requests for /api/coupons go to the new coupons microservice. Everything else goes to the old monolith in grey, which still serves the rest. Both paths lead to the black outcome node: the monolith shrinks one module at a time.](../images/openshift-microservices/1796022549000-842059234.png)

*Users see one website while the code behind it moves piece by piece.*

If the new service misbehaves, Ira deletes the coupons Route and traffic falls back to the monolith in seconds. That safety net is what made the business agree to the change during sale season.

---

## 6. How Services Find and Talk to Each Other

Inside the cluster, services never use pod IPs, because pods come and go. They use the Service name, which cluster DNS resolves. The full name follows the pattern `service.namespace.svc.cluster.local`, and within the same project the short name `coupons` is enough.

```bash
oc exec deploy/checkout -- curl -s http://coupons.kirana-shop.svc.cluster.local:8080/api/coupons/DIWALI50
```

*Call the coupons API from inside a checkout pod, exactly the way checkout's code does.*

```plaintext
{"code":"DIWALI50","discountPercent":50,"maxDiscount":150,"categories":["snacks","dry-fruits"],"validTill":"2026-11-03T23:59:59+05:30"}
```

Synchronous calls like this are fine when the caller needs an answer right now. When the caller only needs to announce that something happened, such as an order being placed, an event on a message broker is a better fit. You will see that in the next topic.

#### Lock down who can call whom

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: coupons-allow
spec:
  podSelector:
    matchLabels:
      app: coupons
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: checkout
        - namespaceSelector:
            matchLabels:
              policy-group.network.openshift.io/ingress: ""
      ports:
        - protocol: TCP
          port: 8080
```

*Only checkout pods and the OpenShift router may reach coupons on port 8080. Everything else is dropped.*

> **Note**
> 
> Once you have more than a handful of services, many teams add OpenShift Service Mesh, Red Hat's supported distribution of Istio. It gives mutual TLS between services, retries, timeouts, traffic splitting and tracing without changing application code. Start without it, and add it when the number of services makes these problems real.

---

## 7. Ira's Migration, Step by Step

1. **Pick the first service:** coupons changed weekly, had a clear boundary and only two callers.
2. **Give it its own data:** move coupon rules into a dedicated Redis, and stop the monolith reading the old table.
3. **Build its own pipeline:** a separate repository and OpenShift Pipelines run that builds, tests and pushes only coupons.
4. **Deploy beside the monolith:** apply the Deployment, Service and probes in the same project.
5. **Shift traffic with a path Route:** send /api/coupons to the new service and keep a one line rollback ready.
6. **Add guard rails:** NetworkPolicy, an autoscaler and alerts on error rate and latency for coupons alone.
7. **Delete the old code:** remove the coupons module from the monolith so there is only one source of truth.

> 💡 **Why this order works**
> 
> Data is split before traffic moves. If two codebases keep writing the same table, they are still coupled, and every schema change becomes a cross team meeting again.

---

## 8. Common Myths

**✅ Pros**

- Reality: the goal is independent deployment, and a service can be fairly large if one team owns it.
- Reality: microservices add network calls, tracing and many pipelines, so they suit growing teams, not every app.
- Reality: the strangler fig pattern moves one slice at a time while the monolith keeps running.
- Reality: services sharing one database are still coupled, so each service owns its data.

**❌ Cons**

- Myth: a microservice must be tiny, a few hundred lines at most.
- Myth: microservices are always better than a monolith.
- Myth: you have to rewrite the whole app before you can start.
- Myth: splitting the code is enough, the database can stay shared.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Splitting by technical layer (UI service, DB service) | Every feature still touches every service | Split by business capability: coupons, checkout, catalog |
| Sharing one database across services | A schema change breaks other teams | Give each service its own database or schema |
| Calling pod IPs directly | Calls break when pods restart | Call the Service name through cluster DNS |
| No readiness probe | Traffic hits pods that are still starting | Add readiness and liveness probes to every service |
| Long chains of synchronous calls | One slow service makes all callers slow | Use timeouts, and events where an answer is not needed now |
| No tracing or correlation ID | Nobody can follow one order across services | Pass a request ID and add tracing early |

---

## 10. Interview Questions on This Topic

Microservices questions in DevOps interviews focus on trade offs and on how you run them, not on textbook definitions.

| Question | What a strong answer includes |
|---|---|
| What is a microservice? | Independently deployable, one business capability, owns its data, talks over APIs or events |
| When would you not use microservices? | Small team, simple product, no platform maturity; a modular monolith is cheaper |
| How do you migrate a monolith? | Strangler fig pattern, path based routing, data split first, delete old code |
| How do services find each other on OpenShift? | Service names resolved by cluster DNS, never pod IPs |
| How do you stop one slow service hurting others? | Timeouts, retries with limits, circuit breakers, events, separate scaling |

#### A weak answer and a strong one

> Microservices means breaking the application into small services so it scales better.

> A microservice is something one team can deploy alone, with its own data and a clear API. On OpenShift each one is a Deployment, a Service and sometimes a Route, with probes, an autoscaler and a NetworkPolicy. When we split our grocery monolith, we moved coupons first using a path based Route on the same host, so rollback was just deleting one Route. Deploy time for coupons dropped from 45 minutes to about 4.

The strong answer defines the term by independence, names the real OpenShift objects, shows a safe migration technique and ends with a measured result from real work.

---

## 11. Try This Today

You can practise this for free on the Developer Sandbox for Red Hat OpenShift or on OpenShift Local on your laptop.

- **Create a project:** `oc new-project micro-lab`.
- **Deploy two services:** run `oc new-app --name=hello --image=quay.io/openshift/origin-hello-openshift` twice with different names, for example hello and coupons.
- **Expose one path:** create a Route for hello on a host, then a second Route on the same host with `path: /api/coupons` pointing to coupons.
- **Test the routing:** `curl` both paths and confirm each answer comes from the right service.
- **Scale one service:** `oc scale deployment/coupons --replicas=3` and check that the other stays at one pod.

Two weeks after Ira's change, marketing asked for another coupon tweak at 11 AM on a sale day. The coupons team shipped it in 4 minutes, checkout never noticed, and nobody had to wait for Thursday.

---

## 12. Key Takeaways

- A microservice is defined by independent deployment and owning its own data, not by size.
- On OpenShift, each service is a Deployment, a Service, often a Route, plus probes, an autoscaler and a NetworkPolicy.
- The strangler fig pattern with path based Routes lets you move one module at a time with an instant rollback.
- Services call each other by Service name through cluster DNS, never by pod IP.
- Microservices add operational cost, so they pay off when many teams need to ship in parallel.
- Next up is **Event-driven architecture**, which shows how services can react to events like order placed instead of calling each other directly.
