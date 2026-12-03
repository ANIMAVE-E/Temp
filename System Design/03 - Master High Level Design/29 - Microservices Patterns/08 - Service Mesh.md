# Service Mesh

*Master High Level Design › Microservices Patterns*

Source: https://algorithmxlr8.io/hld/service-mesh

Picture a chain of coffee shops opening across the city. Every branch needs a security guard at the door, checks on who is allowed in, and a phone line back to head office for daily reports. If you leave it to each branch manager to hire their own guard and set their own rules, you get thirty different flavors of security, some good, most inconsistent, and head office has no clean way to see what is happening everywhere at once.

Now imagine head office does it differently. It hires one standard, trained guard for every single branch, wires each of them into the same central operations desk, and updates the rules for all of them from one place overnight. The barista never touches the security process. They just make coffee.

That is the entire idea behind a service mesh, except the branches are your microservices and the guard is a small proxy standing next to every one of them.

> A service mesh is a dedicated infrastructure layer that handles service to service networking, security, and observability through a proxy placed next to every service instance, all configured centrally, so application code never has to touch any of it.

---

## 1. Introduction

As a system grows past a handful of services, a strange thing happens. Every one of those services starts needing the exact same networking chores. Retry a failed call. Time out a slow one. Encrypt traffic to the next hop. Report metrics somewhere useful. None of that is what the service was actually built to do, and yet somebody has to write it, in every service, in whatever language that service happens to be written in.

---

### 1.1 The problem without a mesh

Say your company runs sixty microservices, written in Java, Go, and Node, owned by a dozen different teams. You want every one of those services to retry failed calls, encrypt traffic with mutual TLS, and report consistent metrics. Without a shared layer for that, each team writes its own version of all three, in its own language, on its own schedule.

- Retry, timeout, and mTLS logic gets reimplemented separately in every language and every service
- A bug fix or security patch in that logic means touching dozens of codebases instead of one
- Every team implements retries and timeouts slightly differently, so behavior is inconsistent across the system
- There is no single place to see how traffic actually flows between all these services

![Three services each reimplementing their own retry and mTLS logic](../images/service-mesh/1785396322807-878765118.png)

> **This should sound familiar**
> 
> This is the exact duplication problem the sidecar pattern solves for a single service. A service mesh is what happens when you apply that same idea, one small helper process handling infrastructure, to every service in the system at once, and add a brain that configures all of them together.

---

### 1.2 What a service mesh actually is

A service mesh is a dedicated infrastructure layer for handling service to service communication. It has two parts. The first is a small proxy, usually Envoy, deployed next to every single service instance. Together, all of those proxies are called the data plane, because they are the ones actually touching every byte of traffic that moves between services.

The second part is the control plane, a set of components that configure every proxy in the data plane centrally: what routes to use, which certificates to trust, what to retry, and what to report back.

![Sidecar proxies deployed next to every service instance forming the data plane](../images/service-mesh/1785396322808-564032152.png)

---

## 2. Building directly on the sidecar pattern

None of this works without the sidecar pattern underneath it. A service mesh is not a new deployment primitive, it is the sidecar pattern applied uniformly across an entire system.

---

### 2.1 One proxy per service instance

Every service instance gets its own sidecar proxy riding alongside it, in the same pod. That proxy transparently intercepts all inbound and outbound traffic for its service. The app container keeps making what looks like a normal network call. It has no idea a proxy is quietly sitting in the middle of that call, doing all the encryption, retrying, and reporting.

![A single sidecar scaled out into a full mesh of proxies across every service](../images/service-mesh/1785396324149-360965511.png)

---

### 2.2 The data plane and the control plane

The data plane is the collection of every one of those proxies, actually moving packets and enforcing rules on the wire. The control plane is separate from that traffic path entirely. It never touches a single request. Instead it pushes configuration down to every proxy: routing rules, TLS certificates, retry policies, and it pulls telemetry back up from all of them.

![Control plane pushing configuration down to three sidecar proxies](../images/service-mesh/1785396324150-371931621.png)

> **Data plane vs control plane, in one line**
> 
> Data plane moves your traffic. Control plane decides how your traffic should move.

---

## 3. What the mesh gives you for free

Once every service has a proxy and a control plane is wired up, a set of capabilities show up automatically, without a single line of application code changing.

---

### 3.1 Automatic mTLS between every service

The proxies negotiate mutual TLS with each other on every call. Service A's app code makes a plain, unencrypted looking call to service B. Its proxy intercepts that call, wraps it in mutual TLS, sends it to service B's proxy, which decrypts it and hands the plain call to service B's app code. Both services get end to end encryption and identity verification without either one writing a line of crypto code.

![Two services communicating over automatic mutual TLS through their sidecar proxies](../images/service-mesh/1785396324151-635045008.png)

---

### 3.2 Consistent retries and timeouts

You define a retry policy and a timeout once, at the mesh level, and every proxy enforces it the same way, in every language, for every service. No team quietly forgets to add a timeout. No team accidentally retries five times when everyone else retries twice.

![A proxy automatically retrying a failed call against a healthy instance](../images/service-mesh/1785396324151-288199866.png)

---

### 3.3 Fine grained traffic shifting

Because every request already passes through a proxy, the control plane can tell those proxies to route a percentage of traffic anywhere it wants. Ninety five percent of requests to version one, five percent to version two, changed instantly from a single config update. This is what makes canary releases and gradual rollouts so clean at the mesh level, and it is exactly the worked example later in this doc.

---

### 3.4 Rich observability without touching app code

Since every request already flows through a proxy, the mesh can record latency, error rates, and request volume for every single call in the system, automatically. You get a full map of who calls whom, how often, and how slowly, without instrumenting a single service yourself.

![Metrics and traces flowing automatically from every proxy into a central dashboard](../images/service-mesh/1785396324152-111766096.png)

---

## 4. The real cost

None of this is free. A service mesh is genuinely one of the heavier pieces of infrastructure you can bolt onto a system, and it is worth being honest about what it costs.

---

### 4.1 Meaningful operational complexity

You are no longer just running services. You are running a control plane, a certificate authority issuing and rotating identities for every proxy, a config distribution system, and a telemetry pipeline collecting data from every single instance. All of that needs its own monitoring, its own upgrades, and its own on call rotation.

![Control plane managing a certificate authority, config store, and telemetry pipeline](../images/service-mesh/1785396324152-31484767.png)

---

### 4.2 Latency from the extra hop

Every call now goes app to proxy to network to proxy to app, instead of app straight to network to app. Each hop is fast on its own, but at scale, across a call chain that touches several services, it adds up. Deep call chains can pick up a noticeable amount of end to end latency purely from proxy hops.

![A request passing through two proxies instead of going directly between services](../images/service-mesh/1785396324153-122539645.png)

> **Measure it, do not guess it**
> 
> A well tuned proxy typically adds low single digit millisecond latency per hop. That is usually acceptable, but a call chain ten services deep is a very different story than one three services deep. Measure your actual chains before assuming the overhead is negligible.

---

### 4.3 The learning curve

Meshes come with their own vocabulary and their own YAML, VirtualServices, DestinationRules, PeerAuthentication policies, and more. Teams need real time to get comfortable debugging a call that fails somewhere inside the mesh instead of inside their own code. That ramp up is not free either.

| Pros | Cons |
|---|---|
| Automatic mTLS across every service, no app code | A full control plane and certificate authority to operate |
| Consistent retries, timeouts, and traffic rules everywhere | Extra network hop through a proxy on every single call |
| Fine grained canary releases with zero app changes | A real learning curve, new config objects and vocabulary |
| Rich observability with no per service instrumentation | One more system that can itself fail or misconfigure traffic |

---

## 5. Real world systems

---

### 5.1 Istio and Envoy

Istio is the most widely deployed service mesh, built on Envoy as its data plane proxy. Istio's control plane, istiod, handles configuration distribution, certificate issuance, and service discovery for every Envoy sidecar in the mesh.

---

### 5.2 Linkerd

Linkerd takes a lighter weight approach with its own purpose built proxy instead of Envoy, aiming for a smaller resource footprint and a simpler operational story than Istio, at the cost of some flexibility.

---

### 5.3 Consul Connect

Consul Connect builds mesh capabilities on top of HashiCorp Consul's existing service discovery and configuration store, which makes it a natural fit for teams already using Consul for service discovery outside Kubernetes.

---

## 6. Worked example: a five percent canary release

Here is where all of this comes together. Say the checkout team just built version two of their service and wants to prove it is safe before sending it all the traffic.

---

### 6.1 The setup

Version one of checkout is running in production, stable, handling all traffic. Version two is deployed alongside it, same service, same routing name, just a different set of pods labeled with a different version. Both versions already have their sidecar proxies running, since every pod in the mesh gets one automatically.

---

### 6.2 What happens at the mesh level

The checkout team pushes one configuration change to the control plane: route ninety five percent of traffic to version one, and five percent to version two. The control plane pushes that rule out to every proxy in the mesh. From that moment, every proxy that handles a call to checkout independently rolls a die and sends the small slice of traffic to version two.

No application code changed. No service was redeployed. No client was told anything different. The routing decision lives entirely in the mesh.

![Mesh router splitting traffic ninety five percent to version one and five percent to version two](../images/service-mesh/1785396324153-242712398.png)

> **Rolling it back is just as fast**
> 
> If version two starts throwing errors, rolling back is the same one line config change, back to zero percent. No rollback deploy, no waiting for a build pipeline.

---

## 7. Implementation: an Istio VirtualService for traffic splitting

Here is what actually configures the canary release from the previous section, as real Istio resources.

---

### 7.1 The config

**yaml**

```yaml
apiVersion: networking.istio.io/v1beta1
kind: VirtualService
metadata:
  name: checkout-route
spec:
  hosts:
    - checkout
  http:
    - route:
        - destination:
            host: checkout
            subset: v1
          weight: 95
        - destination:
            host: checkout
            subset: v2
          weight: 5
---
apiVersion: networking.istio.io/v1beta1
kind: DestinationRule
metadata:
  name: checkout-subsets
spec:
  host: checkout
  subsets:
    - name: v1
      labels:
        version: v1
    - name: v2
      labels:
        version: v2
```

---

### 7.2 Walking through the config

- The DestinationRule defines two subsets of the checkout service, v1 and v2, based on a pod label
- The VirtualService routes ninety five percent of traffic to the v1 subset and five percent to the v2 subset
- Both resources apply the moment they are pushed, every Envoy sidecar in the mesh picks up the new routing rule immediately
- Changing the weights later, say from five percent to fifty percent, is the same file with two numbers changed

---

## 8. The interview angle

When an interviewer asks how you would keep cross cutting networking concerns, security, retries, observability, consistent across dozens of microservices without every team reinventing them, service mesh is the answer that signals real production experience.

- Name the two pieces: a sidecar proxy next to every service, the data plane, and a control plane configuring all of them centrally
- Point out this is the sidecar pattern taken to its logical conclusion across the whole system, not a separate idea
- Bring up mTLS, consistent retries, and canary releases as concrete wins that need zero application code
- Be upfront about the cost too, an extra system to operate, a real latency hop, and a learning curve for the team

> Mentioning a service mesh unprompted, and then immediately naming its cost alongside its benefit, is what separates someone who read a blog post from someone who has actually run one in production.

---

## 9. Summary

- A service mesh is a dedicated infrastructure layer built from sidecar proxies, the data plane, plus a control plane that configures them all centrally
- It gives you automatic mTLS, consistent retries and timeouts, fine grained traffic shifting, and rich observability, all without touching application code
- It costs real operational complexity, a genuine latency hop on every call, and a learning curve for the whole team
- Istio, Linkerd, and Consul Connect are the systems you will actually run into in production

![Deciding whether to adopt a service mesh based on how many polyglot services you run](../images/service-mesh/1785396324154-527833062.png)
