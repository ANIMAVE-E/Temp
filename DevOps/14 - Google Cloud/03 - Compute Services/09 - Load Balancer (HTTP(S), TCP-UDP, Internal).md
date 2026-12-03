# Load Balancer (HTTP(S), TCP/UDP, Internal)

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-load-balancer-https-tcpudp-internal

Imagine a managed instance group running twenty healthy VMs but nothing telling incoming users which one to talk to. Users would need to know every instance's individual IP address which defeats the entire point of running a fleet.

A load balancer solves this by giving users one single address that then intelligently spreads every request across all the healthy instances behind it choosing the right VM automatically on every single request.

This topic covers the different load balancer types GCP offers and how to pick the right one for a given workload's traffic pattern.

![A load balancer routes every incoming request only to instances that are currently confirmed healthy](../images/gcp-load-balancer-https-tcpudp-internal/1786802243323-870633382.png)

*A load balancer routes every incoming request only to instances that are currently confirmed healthy*

---

## 1. Core Concepts

A handful of core ideas explain the different load balancer types and when each one fits.

### 1.1 The HTTPS load balancer for web traffic

The HTTPS load balancer understands web requests directly letting it route based on URL path or hostname terminate TLS and cache content making it the standard choice for any public facing website or API.

### 1.2 TCP and UDP load balancers for non HTTP traffic

A TCP or UDP load balancer operates below the HTTP layer simply forwarding raw packets which fits workloads like a game server or a custom protocol that HTTP routing does not understand.

### 1.3 Internal load balancers for private traffic

An internal load balancer never exposes an address to the public internet at all serving only traffic originating from inside the same VPC which fits an internal microservice that should never be reachable externally.

### 1.4 Global load balancers versus regional load balancers

A global load balancer uses one anycast IP address routing users to the nearest healthy region automatically while a regional load balancer serves traffic within a single region only.

### 1.5 The backend service tying a load balancer to real capacity

A backend service connects a load balancer to the real capacity serving traffic whether that is a managed instance group covered in earlier topics or a serverless backend like Cloud Run.

### 1.6 The older passthrough network load balancer

GCP also offers a regional passthrough network load balancer preserving the original client IP all the way to the backend which some legacy applications specifically depend on seeing.

### 1.7 Session affinity for stateful applications

Session affinity can route requests from the same client back to the same backend instance repeatedly which matters for an application holding session state locally rather than in a shared store.

### 1.8 Network endpoint groups as a flexible backend target

A network endpoint group lets a backend service point at specific IP and port combinations rather than only a managed instance group which is what enables backends like serverless functions or hybrid on premises systems.

### 1.9 How this relates to a web application firewall

The HTTPS load balancer paired with Cloud Armor together functions much like a traditional web application firewall inspecting and filtering traffic before it ever reaches an application.

| Load Balancer Type | Best Fit |
|---|---|
| HTTPS | Public web traffic needing URL based routing |
| TCP/UDP | Non HTTP protocols like game servers |
| Internal | Private traffic that never leaves the VPC |

---

## 2. How It Works

Setting up a load balancer for a new workload follows a repeatable process.

> 💡 **Setting up a load balancer for a new service**
> 
> Decide which load balancer type fits the traffic pattern and audience.Create a health check the load balancer will use to judge instance readiness.Create a backend service and attach the managed instance group to it.Configure routing rules such as URL paths if using an HTTPS load balancer.Point DNS at the load balancer's stable IP address once everything is verified working.

### 2.1 Why the health check directly drives routing decisions

The load balancer only ever sends traffic to an instance currently passing its health check so a misconfigured health check can silently take healthy capacity out of rotation.

### 2.2 Rolling out a change gradually through traffic splitting

A load balancer can split traffic between two backend services by percentage letting a team gradually shift users to a new version while watching for problems before completing the cutover.

### 2.3 Testing a load balancer configuration before going live

A team can validate URL routing rules and backend health from a test client before ever pointing real production DNS at the load balancer catching a misconfiguration before real users are affected.

---

## 3. Architecture

A typical HTTPS load balancer setup layers several pieces together to route traffic intelligently.

![DNS resolves to the load balancer's stable IP which applies URL routing rules before reaching the backend service and its instances](../images/gcp-load-balancer-https-tcpudp-internal/1786802243745-272141987.png)

*DNS resolves to the load balancer's stable IP which applies URL routing rules before reaching the backend service and its instances*

### 3.1 Routing different paths to different backends

A URL map can route requests for one path such as api to one backend service and another path such as static assets to a completely different backend all under the same public address.

### 3.2 Serving traffic from the nearest healthy region

A global HTTPS load balancer attached to backends in several regions automatically routes each user to the nearest region with healthy capacity giving lower latency without any manual geographic routing logic.

### 3.3 Where TLS termination happens

The load balancer itself terminates TLS using a managed certificate so backend instances can communicate over plain unencrypted traffic internally within the trusted VPC boundary.

### 3.4 Chaining internal load balancers between microservices

A microservices architecture often places an internal load balancer in front of each service letting one service call another through a stable internal address rather than a specific instance IP.

### 3.5 Extending a backend service to an on premises system

A load balancer's backend service can include a hybrid connectivity network endpoint group pointing at an on premises system letting the same load balancer route traffic across a hybrid architecture.

### 3.6 Routing to a serverless backend directly

A serverless network endpoint group lets the same load balancer route traffic directly to Cloud Run or Cloud Functions covered later in this module without needing a managed instance group in between at all.

---

## 4. Key Features

- Global anycast routing sends users to the nearest healthy region automatically
- URL based routing lets one address serve many different backend services
- Integrated health checking removes unhealthy capacity from rotation instantly
- Managed TLS certificates handle renewal automatically without manual intervention

### 4.1 Built in integration with Cloud CDN

An HTTPS load balancer can enable Cloud CDN directly caching static content at edge locations close to users which is covered in more depth in a later module on scalability and performance.

### 4.2 Built in integration with Cloud Armor

An HTTPS load balancer integrates directly with Cloud Armor covered later in this course letting a team block malicious traffic right at the edge before it ever reaches backend instances.

---

## 5. Hands-on / CLI

Setting up an HTTPS load balancer from the CLI follows a short consistent sequence of commands.

### 5.1 Creating a health check

```bash
# Creates a health check the load balancer will use to judge instance health
gcloud compute health-checks create http web-health-check \
  --port=80 \
  --request-path=/healthz
```

### 5.2 Creating a backend service and attaching the group

```bash
# Creates a backend service and attaches the managed instance group to it
gcloud compute backend-services create web-backend \
  --protocol=HTTP \
  --health-checks=web-health-check \
  --global
gcloud compute backend-services add-backend web-backend \
  --instance-group=web-mig \
  --instance-group-region=us-central1 \
  --global
```

### 5.3 Creating a URL map and target proxy

```bash
# Creates the URL map and HTTPS proxy tying routing to the backend
gcloud compute url-maps create web-url-map --default-service=web-backend
gcloud compute target-https-proxies create web-https-proxy \
  --url-map=web-url-map \
  --ssl-certificates=web-managed-cert
```

### 5.4 Creating the global forwarding rule

```bash
# Creates the forwarding rule exposing the load balancer's public IP
gcloud compute forwarding-rules create web-forwarding-rule \
  --global \
  --target-https-proxy=web-https-proxy \
  --ports=443
```

### 5.5 Checking backend health status

```bash
# Shows the current health status of every instance behind a backend service
gcloud compute backend-services get-health web-backend --global
```

### 5.6 Creating an internal load balancer

```bash
# Creates a regional internal backend service for a private service
gcloud compute backend-services create internal-backend \
  --load-balancing-scheme=INTERNAL \
  --protocol=TCP \
  --region=us-central1 \
  --health-checks=internal-health-check
```

---

## 6. IAM & Security

A load balancer is often the single public entry point into an entire application making its security configuration especially important.

### 6.1 Treating the load balancer as the security perimeter

Since the load balancer is often the only public entry point security controls like Cloud Armor covered later in this course are typically applied right here rather than scattered across individual instances.

### 6.2 Restricting who can modify load balancer configuration

Limiting who can change routing rules or backend attachments on a production load balancer prevents an unreviewed change from silently redirecting real user traffic to the wrong place.

- Use an internal load balancer by default for anything that does not truly need public exposure
- Review URL map routing rules periodically to confirm they still match intended behavior

### 6.3 Why a Google managed certificate is the safer default

A Google managed certificate handles renewal automatically removing the recurring risk of an expired certificate silently breaking a service the way a manually managed certificate sometimes does.

### 6.4 Load balancer logs as a security audit trail

Enabled load balancer logs create a full record of every request reaching the edge which becomes valuable evidence during a security investigation into suspicious traffic patterns.

---

## 7. Networking

A load balancer sits directly at the intersection of external traffic and internal VPC networking.

### 7.1 How an internal load balancer stays private

An internal load balancer gets its address from within the VPC's own IP range meaning it is reachable only from resources already inside that network or a connected network.

### 7.2 Allowing the load balancer's own health check traffic

A VPC firewall must explicitly allow traffic from Google's health check IP ranges or every backend instance will appear unhealthy even though the application itself is running perfectly fine.

---

## 8. Scaling & Availability

A load balancer paired with a regional managed instance group and autoscaling is what delivers real end to end availability for a production service.

### 8.1 How the load balancer contributes to zone level fault tolerance

The load balancer automatically stops sending traffic to an entire zone if every instance there becomes unhealthy routing all traffic to the remaining healthy zones instead.

### 8.2 The load balancer itself scales without configuration

Unlike a self managed load balancing solution GCP's load balancer scales its own capacity transparently as traffic grows so a team never needs to size or scale the load balancer layer itself.

### 8.3 Adding a new backend region without downtime

A new regional backend can be added to an existing global load balancer and it starts receiving traffic gradually once healthy causing no disruption to users already being served by other regions.

---

## 9. Pricing & Cost Optimization

A load balancer carries a small forwarding rule cost plus a data processing charge based on the volume of traffic it handles.

### 9.1 How enabling Cloud CDN reduces effective load balancer cost

Serving cacheable content through Cloud CDN reduces how much traffic really reaches the backend and gets processed by the load balancer which lowers both compute and data processing cost together.

### 9.2 Internal load balancers avoid external data processing rates

Traffic served through an internal load balancer avoids the external data processing rate entirely since it never leaves the VPC which is a real cost benefit for internal service to service traffic.

---

## 10. Monitoring & Troubleshooting

Debugging a load balancer issue usually starts with checking whether backend instances are passing their health check at all.

### 10.1 Debugging a load balancer returning errors to users

An error response from the load balancer itself rather than the application usually means every backend instance is currently failing its health check so that is always the first thing worth checking.

- Check backend service health status before assuming the application itself is broken
- Review load balancer logs for the specific error code returned to affected users

> **Common beginner mistake**
> 
> Pointing DNS directly at an individual VM's IP address instead of the load balancer's stable address is a common early mistake that defeats the entire purpose of load balancing.

### 10.2 Using load balancer logs to trace a specific request

Enabling load balancer logging captures details for every request including which backend served it making it possible to trace exactly what happened for one specific problematic user report.

---

## 11. Real-World Use Cases

Global SaaS companies rely on the global HTTPS load balancer to route each customer to the nearest healthy region automatically without maintaining separate DNS entries per region.

Gaming companies running custom UDP based game protocols use the TCP UDP load balancer since HTTP based routing simply does not understand their traffic format.

Companies running internal microservices that should never be reachable from the public internet rely entirely on internal load balancers to keep that traffic contained within the VPC.

E commerce companies running risky feature rollouts use traffic splitting on their load balancer to gradually shift a small percentage of real users to a new checkout flow before a full rollout.

Enterprises operating a hybrid environment route traffic between cloud and on premises systems seamlessly by attaching a hybrid connectivity network endpoint group to their existing load balancer.

---

## 12. Common Mistakes

A few mistakes repeat often when teams first set up load balancers.

- Pointing DNS directly at an individual instance instead of the load balancer's stable address
- Using a public facing load balancer for a service that should have stayed internal only
- Misconfiguring the health check path so healthy instances get marked unhealthy
- Never testing what happens when an entire backend zone becomes unhealthy
- Forgetting to allow Google's health check IP ranges through the VPC firewall

A load balancer turns a fleet of individually unreliable instances into one dependable service address which is exactly the abstraction real production traffic depends on.

The next few topics on sole tenant nodes preemptible pricing and container based compute all build on top of the same fleet and traffic management concepts covered across this and the previous topics.
