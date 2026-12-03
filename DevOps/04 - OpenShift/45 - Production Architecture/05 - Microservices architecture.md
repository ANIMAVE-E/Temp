# Microservices architecture

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-microservices-architecture

Sara was the only platform engineer at a food delivery startup in Hyderabad. The whole product was one Spring Boot application called `fooddash-app`, running as six pods of 3 GB each on an OpenShift cluster. Orders, payments, menus, coupons and SMS alerts all lived in the same JAR. Every Thursday release needed all four developer teams on one call, and a full rollout took about 40 minutes because every pod had to restart and warm up.

Then came the night of a cricket final. A coupon bug leaked memory, and within 15 minutes all six pods were OOMKilled one after another. For 18 minutes nobody could place an order, not even customers who never touched a coupon. About 9,000 orders were lost, roughly 27 lakh rupees of sales. The next morning the CTO asked a simple question: why does a broken coupon feature take down payments? Sara had no good answer, so the team decided to split the monolith into microservices on the same OpenShift cluster.

![Map of this topic. A black header node, Microservices architecture, points to a dashed box with six parts in two rows. Service boundaries, one job and one database, in yellow. Service discovery, DNS names and Services, in yellow. OpenShift building blocks, Deployment, Service and Route. Isolation and scaling, NetworkPolicy and HPA. Deploying one service, probes, limits and config. Interview questions, what they really ask, in grey.](../images/openshift-microservices-architecture/1796022538578-290500835.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Microservices Architecture Means

> 💡 **In one line**
> 
> Microservices architecture splits one large application into small services that each own one business capability and its own data, run and deploy on their own, and talk to each other only over the network through clear APIs or events.

In a monolith, a function call from the order code to the payment code happens inside the same process. In microservices, that call becomes an HTTP or gRPC request across the network, or a message on a queue. You give up the simplicity of one process and gain independence: the orders team can release on Tuesday without waiting for the catalog team, and a crash in coupons no longer kills payments.

OpenShift is a good home for this style because every building block you need already exists as a Kubernetes or OpenShift object. A service becomes a Deployment, its stable address becomes a Service, its public entry becomes a Route, and its settings live in ConfigMaps and Secrets.

---

## 2. How Microservice Ideas Map to OpenShift Objects

Before writing any YAML, it helps to see which OpenShift object handles which job.

| Microservice need | OpenShift object | What it does for you |
|---|---|---|
| Run the service and restart it on failure | Deployment | Keeps the desired number of pods running and does rolling updates |
| A stable internal address | Service (ClusterIP) | Gives a fixed virtual IP and a DNS name like payments.fooddash.svc.cluster.local |
| Public entry from the internet | Route | Exposes a Service through the OpenShift router with TLS |
| Configuration per environment | ConfigMap and Secret | Keeps URLs, flags and passwords out of the image |
| Know when a pod can take traffic | Readiness and liveness probes | Removes unhealthy pods from load balancing and restarts stuck ones |
| Scale only the busy service | HorizontalPodAutoscaler | Adds or removes pods of one Deployment based on CPU or memory |
| Limit who can call whom | NetworkPolicy | Blocks pod to pod traffic that is not explicitly allowed |
| Fair sharing between teams | Project with ResourceQuota | Caps CPU, memory and object counts per namespace |

An OpenShift **project** is a Kubernetes namespace with extra metadata. Small teams often keep all services in one project. Larger companies give each team its own project, which makes quotas and permissions cleaner.

---

## 3. Drawing Service Boundaries

The hardest part of microservices is not Kubernetes. It is deciding where one service ends and the next begins. A good boundary follows a business capability, not a technical layer. "Payments" is a good service. "Database layer" is not.

![Architecture of the FoodDash microservices from top to bottom. Customers on the mobile app and website, in black, reach an OpenShift Route at api.fooddash.in with TLS at the edge. The Route sends traffic to the orders service, three pods with its own PostgreSQL, in yellow. The orders service calls the payments service, internal only with its own database, and the catalog service, menus and prices with its own cache. The orders service also publishes to a Kafka topic called order-events, in yellow. The notifications service reads that topic and sends SMS and push messages asynchronously.](../images/openshift-microservices-architecture/1796022539312-605325102.png)

*Only the orders service is public. Payments and catalog are internal, and notifications works from events.*

- **One capability per service:** orders, payments, catalog and notifications each map to something the business talks about.
- **Database per service:** each service owns its tables. Other services ask through the API, never by reading the database directly. Shared tables quietly glue services back into a monolith.
- **Synchronous only when needed:** orders must know right now if a payment succeeded, so that call is HTTP. Sending an SMS can happen a second later, so it goes through Kafka.
- **Small enough for one team:** if a service needs three teams to change it, it is too big. If one team owns twelve tiny services, it is probably too small.

Sara did not split everything at once. The team started with notifications, because it had no callers and the least risk, then pulled out payments, and left the rest inside the monolith for a few months. This gradual approach is often called the **strangler fig pattern**.

---

## 4. Deploying One Service Properly

Every service on OpenShift follows the same shape: a Deployment, a Service, and a Route only if the service must be reachable from outside. Here is the orders service.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
  namespace: fooddash
  labels:
    app: orders
spec:
  replicas: 3
  selector:
    matchLabels:
      app: orders
  template:
    metadata:
      labels:
        app: orders
    spec:
      containers:
        - name: orders
          image: image-registry.openshift-image-registry.svc:5000/fooddash/orders:1.4.2
          ports:
            - name: http
              containerPort: 8080
          envFrom:
            - configMapRef:
                name: orders-config
          env:
            - name: PAYMENTS_URL
              value: http://payments:8080
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: orders-db
                  key: password
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 768Mi
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: http
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            initialDelaySeconds: 30
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: orders
  namespace: fooddash
spec:
  selector:
    app: orders
  ports:
    - name: http
      port: 8080
      targetPort: http
```

*orders.yaml: three replicas, config from a ConfigMap and Secret, a memory limit, and health probes from Spring Boot Actuator.*

- **image:** points to the internal OpenShift image registry. Each service has its own image and its own version tag.
- **PAYMENTS_URL:** uses the short Service name `payments`. Inside the same project, that name resolves through cluster DNS.
- **resources:** the memory limit means a leak in orders kills only orders pods, not the whole product.
- **readinessProbe:** a pod gets traffic only after it reports ready, so rolling updates never send requests to a cold JVM.

Only orders is public, so only orders gets a Route.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: orders
  namespace: fooddash
spec:
  host: api.fooddash.in
  path: /orders
  to:
    kind: Service
    name: orders
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*The router terminates TLS and forwards plain HTTP to the orders Service. HTTP requests are redirected to HTTPS.*

```bash
oc apply -f orders.yaml -f orders-route.yaml
oc get pods -l app=orders
oc get svc -n fooddash
```

On an OpenShift 4 cluster the output looks like this; your pod names and IPs will differ.

```plaintext
deployment.apps/orders created
service/orders created
route.route.openshift.io/orders created
NAME                      READY   STATUS    RESTARTS   AGE
orders-6d9c7b8f5d-2xkqp   1/1     Running   0          2m
orders-6d9c7b8f5d-8hnwz   1/1     Running   0          2m
orders-6d9c7b8f5d-tq4lm   1/1     Running   0          2m
NAME            TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)    AGE
catalog         ClusterIP   172.30.41.12     <none>        8080/TCP   3d
notifications   ClusterIP   172.30.150.7     <none>        8080/TCP   3d
orders          ClusterIP   172.30.203.96    <none>        8080/TCP   2m
payments        ClusterIP   172.30.88.41     <none>        8080/TCP   3d
```

---

## 5. How Services Find and Talk to Each Other

Pods come and go, and their IPs change every time. Services never hardcode pod IPs. They call a Service name, and OpenShift does the rest.

![Flow of one internal call. Top row: the orders pod calls payments on port 8080. Cluster DNS returns the Service IP. The payments Service has the ClusterIP 172.30.88.41, in yellow. Bottom row: the EndpointSlice holds only Ready pod IPs, in yellow. The payments pod answers the request, in black.](../images/openshift-microservices-architecture/1796022540078-983275552.png)

*A Service name resolves to a stable IP, and traffic goes only to pods that passed their readiness probe.*

The full DNS name of the payments Service is `payments.fooddash.svc.cluster.local`. From the same project the short name `payments` works. From another project you would use `payments.fooddash.svc`. You can test the path from inside a running pod:

```bash
oc rsh deploy/orders curl -s http://payments:8080/actuator/health
oc get endpointslices -l kubernetes.io/service-name=payments
```

```plaintext
{"status":"UP"}
NAME             ADDRESSTYPE   PORTS   ENDPOINTS                  AGE
payments-7xk2p   IPv4          8080    10.128.2.15,10.131.0.22    3d
```

The EndpointSlice lists the two payments pod IPs that are currently ready. If a pod fails its readiness probe, its IP disappears from this list and callers stop reaching it within seconds.

> **Note**
> 
> Every network call can fail or be slow. Give each HTTP client a timeout of a few seconds and a small retry budget, and make the callee safe to retry with an idempotency key. A missing timeout is how one slow service drags down every service that calls it.

---

## 6. Isolating and Scaling Each Service

#### Who is allowed to call payments?

By default any pod in the cluster can reach any other pod. A NetworkPolicy lets Sara say that only orders may talk to payments.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: payments-allow-orders
  namespace: fooddash
spec:
  podSelector:
    matchLabels:
      app: payments
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: orders
      ports:
        - protocol: TCP
          port: 8080
```

*Once a policy selects the payments pods, every incoming connection not listed here is dropped.*

#### Scaling only the busy service

On a sale day most traffic is people browsing menus. With the monolith, Sara had to scale the whole 3 GB pod. Now only catalog scales.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: catalog
  namespace: fooddash
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: catalog
  minReplicas: 2
  maxReplicas: 12
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

```bash
oc get hpa catalog
```

```plaintext
NAME      REFERENCE            TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
catalog   Deployment/catalog   cpu: 64%/70%   2         12        9          5h
```

CPU utilisation is measured against the CPU *request*, so every Deployment that uses an HPA must set `resources.requests.cpu`.

---

## 7. Sara's Migration, Step by Step

Over three months the team moved from one JAR to four services without a big bang release.

1. **Pull out the safest piece first:** notifications moved to its own Deployment and read order events from Kafka.
2. **Give payments its own database:** the payment tables moved to a separate PostgreSQL, and the monolith started calling the new payments Service over HTTP.
3. **Add probes and limits everywhere:** readiness, liveness and memory limits on every Deployment.
4. **Lock down traffic:** NetworkPolicies so only orders can reach payments.
5. **Autoscale the hot path:** an HPA on catalog from 2 to 12 pods.
6. **Add tracing and dashboards:** each request carries a trace ID so a slow order can be followed across services.

At the next big match a bug slipped into the new coupon code again. This time the coupon pods hit their memory limit and restarted, the orders service treated coupons as optional after a 2 second timeout, and customers still placed 41,000 orders that evening. The incident was a Slack message, not an outage. Releases now take about 6 minutes per service, and teams ship on their own days.

> 💡 **What changed**
> 
> The cluster and the code language stayed the same. What changed was that each part of the product got its own process, its own data, its own limits and its own release cycle, so one failure stayed inside one box.

---

## 8. Monolith or Microservices?

|  | Monolith on OpenShift | Microservices on OpenShift |
|---|---|---|
| Deployments | One Deployment, one image | One Deployment and image per service |
| Release | All teams release together | Each team releases on its own |
| Failure impact | One bug can take down everything | Failure stays in one service if timeouts are set |
| Scaling | Scale the whole app | Scale only the busy service |
| Data | One shared database | Database per service |
| Debugging | One log stream, stack traces | Needs tracing and central logs |
| Best for | Small team, early product | Several teams, clear business domains |

**✅ Pros**

- Reality: a well built monolith is often the right start for a team of five.
- Reality: microservices need tracing, central logs and contract testing to stay healthy.
- Reality: splitting the code but sharing one database keeps all the coupling.
- Reality: boundaries come from business capabilities, not from a target number of services.

**❌ Cons**

- Myth: microservices are always better than a monolith.
- Myth: once you split the app, operations get simpler.
- Myth: separate pods automatically mean independent services.
- Myth: more services means a more mature architecture.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharing one database between services | A schema change in one team breaks another | Give each service its own database and talk through APIs |
| No timeouts on HTTP clients | One slow service ties up threads in every caller | Set short timeouts and fail gracefully |
| Creating a Route for every service | Internal services become reachable from the internet | Expose only edge services; keep the rest ClusterIP |
| Hardcoding pod IPs | Calls break after every restart | Always call the Service DNS name |
| Skipping readiness probes | Rolling updates send traffic to pods still starting | Add a readiness probe to every Deployment |
| Splitting into too many tiny services | Endless network calls and slow features | Start with a few services that match business areas |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you decide service boundaries? | Business capabilities, database per service, team ownership, start small |
| How do services discover each other on OpenShift? | Service objects, cluster DNS names, EndpointSlices with ready pods only |
| Sync or async between services? | HTTP or gRPC when the caller needs an answer now, Kafka or queues otherwise |
| How do you stop cascading failures? | Timeouts, retries with limits, circuit breakers, resource limits, readiness probes |
| How do you secure service to service traffic? | NetworkPolicies, no Routes for internal services, mTLS with a service mesh |

#### A weak answer and a strong one

> Microservices means breaking the app into many small containers and running them on Kubernetes.

> Microservices split an app by business capability, each with its own data and release cycle. On OpenShift each one is a Deployment behind a ClusterIP Service, and only edge services get a Route. We use HTTP for calls that need an answer and Kafka for events. When we split our monolith, the main win was that a memory leak in coupons stopped taking down payments, because of per service limits and caller timeouts.

The strong answer talks about boundaries and data, names the real OpenShift objects, and ends with a concrete result.

---

## 11. Try This Today

You can practise this for free on the Red Hat Developer Sandbox, which gives you a shared OpenShift project, or on OpenShift Local on a laptop with enough RAM.

- **Deploy two services:** create Deployments and Services called `front` and `back` using any small HTTP image, such as `registry.access.redhat.com/ubi9/httpd-24`.
- **Call by name:** run `oc rsh deploy/front curl -s http://back:8080` and confirm the response.
- **Watch endpoints:** scale `back` to 3 replicas and run `oc get endpointslices -l kubernetes.io/service-name=back`.
- **Lock it down:** apply a NetworkPolicy that allows only `front` to reach `back`, then try the curl from a third pod and see it time out.

---

## 12. Key Takeaways

- Microservices split an app by business capability, each with its own data, deployment and release cycle.
- On OpenShift a service is a Deployment plus a ClusterIP Service; only edge services get a Route.
- Services find each other through cluster DNS names, and only ready pods receive traffic.
- Timeouts, memory limits, readiness probes and NetworkPolicies keep one failure inside one service.
- HPAs let you scale only the service that is busy, not the whole product.
- Next up is **API Gateway**, which puts one smart front door in front of all these services for routing, authentication and rate limits.
