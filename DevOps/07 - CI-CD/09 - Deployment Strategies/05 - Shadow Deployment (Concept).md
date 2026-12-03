# Shadow Deployment (Concept)

*CI/CD › Deployment Strategies*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-shadow-deployment-concept

Harsh was a backend engineer at a food delivery company in Hyderabad. The delivery fee service was an old Python app that worked out distance, surge, packaging charges and GST for every cart. It handled about 1.2 million fee requests a day, and its p99 latency had crept up to 310 ms. Harsh had spent six weeks rewriting it in Go, and on a laptop the new version answered in 40 ms.

The problem was trust. A year earlier, a new fee engine had gone out as a canary to 5% of users and charged wrong fees on about 11,000 orders in 40 minutes. Refunds and goodwill coupons cost the company ₹2.6 lakh. The engineering manager made a rule after that: no new pricing code touches a real customer until it has answered real production traffic and matched the old system. Harsh needed a way to run the new service on live requests without any customer ever seeing its answers.

![Map of this topic. A black header node reads Shadow Deployment (Concept) and points to a dashed box with six parts. The core idea, copy real traffic and drop replies. Istio and NGINX, mirror config you can use. How mirroring works, one request reaching two services. Side effects, no double charges. Shadow vs canary, who sees the new code. Interview questions, what they really ask.](../images/ci-cd-shadow-deployment-concept/1796034269963-916914864.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Shadow Deployment Actually Is

> 💡 **In one line**
> 
> Shadow deployment runs the new version next to the live one, sends it a copy of real production requests, and throws away its responses, so you can compare behaviour and performance with zero impact on users.

It is also called **traffic mirroring** or **dark launching**. The live version keeps serving every user exactly as before. The shadow version receives the same requests a moment later, does its work, and returns an answer that nobody uses except your comparison tooling.

- **Live (or primary):** the version whose responses go back to users.
- **Shadow:** the new version that gets copied requests. Its responses are discarded.
- **Mirror percentage:** how much of the live traffic is copied, from 1% to 100%.
- **Diffing:** comparing live and shadow responses for the same request to find differences.

Shadow is a testing step inside your release process, not a release on its own. Nobody is using the new code yet. When the shadow run looks clean, you still release with canary or blue green.

---

## 2. How Traffic Mirroring Works

![Shadow traffic flow from top to bottom. The customer app asks for a delivery fee and the request reaches the black Istio sidecar node, which routes and copies. An arrow labelled original goes to pricing v1, live, which answers the user. A dotted arrow labelled copy goes to pricing v2 in yellow, the shadow, whose reply is dropped. Pricing v1 sends the response back to the customer. Both v1 and v2 write to a grey comparison logs node that stores the same request id with two answers.](../images/ci-cd-shadow-deployment-concept/1796034272194-989229255.png)

*The user only ever waits for v1. The copy to v2 is fire and forget.*

A proxy sits in the request path. That can be a service mesh sidecar like Envoy in Istio, an ingress such as NGINX, or an API gateway. For each request it does two things:

1. Forwards the original request to the live version and waits for its answer.
2. Sends a copy to the shadow version without waiting. Whatever the shadow returns, or if it times out, the proxy ignores it.
3. Both versions log the request id and their answer, so a separate job can compare them later.

Because the copy is fire and forget, a slow or crashing shadow does not slow down users. It does add load on the shared parts, though, such as databases and caches both versions read from. Plan capacity for that.

---

## 3. Shadow vs Canary vs Blue Green

|  | Shadow | Canary | Blue green |
|---|---|---|---|
| Who sees new responses | Nobody | A small share of users | Everyone after the switch |
| Real production traffic | Yes, copied | Yes, a slice | Only after the switch |
| User risk | None for read paths | Small and controlled | All users at once |
| Finds | Wrong answers, latency, crashes | Errors users feel, business metrics | Startup and config problems |
| Extra infra | Full shadow capacity | Small canary pods | A full second environment |
| Hard part | Side effects of writes | Picking good metrics | Database changes |

Many teams chain them: shadow first to prove correctness, then canary to prove real users are fine, then full rollout. Shadow cannot tell you whether users like a change, because no user sees it.

---

## 4. Setting Up Mirroring

#### With Istio

Harsh's cluster ran Istio. Both versions run as separate Deployments with labels `version: v1` and `version: v2` behind one Kubernetes Service called `pricing`. A DestinationRule names the two subsets, and the VirtualService sends 100% to v1 while mirroring 10% to v2.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: pricing
  namespace: delivery
spec:
  host: pricing
  subsets:
    - name: v1
      labels:
        version: v1
    - name: v2
      labels:
        version: v2
---
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: pricing
  namespace: delivery
spec:
  hosts:
    - pricing
  http:
    - route:
        - destination:
            host: pricing
            subset: v1
          weight: 100
      mirror:
        host: pricing
        subset: v2
      mirrorPercentage:
        value: 10.0
```

*The `mirror` block names the shadow subset. `mirrorPercentage` controls how many requests are copied; if you leave it out, Istio mirrors all of them.*

```bash
kubectl apply -f pricing-shadow.yaml
kubectl get virtualservice,destinationrule -n delivery
```

On a cluster with Istio installed, the output looks like this; ages will differ.

```plaintext
virtualservice.networking.istio.io/pricing created
destinationrule.networking.istio.io/pricing created
NAME                                         GATEWAYS   HOSTS         AGE
virtualservice.networking.istio.io/pricing              ["pricing"]   8s

NAME                                          HOST      AGE
destinationrule.networking.istio.io/pricing   pricing   8s
```

Two details matter. Istio adds `-shadow` to the Host or Authority header of mirrored requests, so the shadow app can tell copies apart. And newer Istio releases also accept a `mirrors` list if you want to copy to more than one destination; use either `mirror` or `mirrors`, not both.

#### With NGINX

Without a mesh, NGINX can mirror at the edge with its built in `mirror` directive. Each request to `/api/fee` also fires an internal subrequest to `/shadow`, and NGINX ignores that subrequest's response.

```plaintext
upstream pricing_v1 { server 10.0.4.11:8080; }
upstream pricing_v2 { server 10.0.4.21:8080; }

server {
    listen 80;

    location /api/fee {
        mirror /shadow;
        mirror_request_body on;
        proxy_pass http://pricing_v1;
    }

    location = /shadow {
        internal;
        proxy_set_header X-Shadow-Request "true";
        proxy_pass http://pricing_v2$request_uri;
    }
}
```

*nginx.conf snippet. `mirror_request_body on` copies POST bodies too, and the extra header marks the copy as a shadow request.*

> **Note**
> 
> AWS also has a feature called VPC Traffic Mirroring, but it copies network packets to an inspection appliance for security and monitoring. It is not an application level shadow, because nothing replays those packets as real requests to your new service.

---

## 5. The Hard Part: Side Effects

Mirroring a read only request is safe. Mirroring a request that writes is dangerous. If a copied *place order* request reaches the shadow, the shadow could insert a second order, charge the card again or send a duplicate SMS.

![Decision flow for what to mirror. A yellow diamond asks: does the endpoint write or call out? If no, read only, the flow goes to mirror as is, covering quotes, search and lookups. If yes, it goes to isolate the writes using a shadow database or stubs, then to a yellow node: check the X-Shadow header and skip payments, SMS and email. Both paths end at a black node, compare and measure, then move to canary.](../images/ci-cd-shadow-deployment-concept/1796034273295-622477118.png)

*Read paths are easy to shadow. Write paths need isolation first.*

| Technique | How it works | Good for |
|---|---|---|
| Mirror read only endpoints | Only GET style calls get copied | Quotes, search, recommendations |
| Shadow database | Shadow writes to its own copy, never prod | Order and booking flows |
| Stubbed downstreams | Payment, SMS and email clients replaced with fakes in shadow | Anything that calls third parties |
| Shadow header check | App sees X-Shadow-Request or the -shadow host and skips side effects | Shared code paths |

Harsh was lucky: the fee endpoint only calculated and returned a number. It read surge and distance data but never wrote anything, so mirroring it needed no isolation.

---

## 6. Comparing Responses

Mirroring alone proves nothing. The value comes from comparing. Each version logs one JSON line per request with the request id and the response body. A small script then joins the two files.

```python
import json
import sys
from collections import Counter


def load(path):
    rows = {}
    with open(path) as f:
        for line in f:
            item = json.loads(line)
            rows[item["request_id"]] = item["body"]
    return rows


live = load(sys.argv[1])
shadow = load(sys.argv[2])
fields = Counter()
compared = matched = 0

for rid, body in live.items():
    if rid not in shadow:
        continue
    compared += 1
    diff = [k for k in body if body[k] != shadow[rid].get(k)]
    if diff:
        fields.update(diff)
    else:
        matched += 1

bad = compared - matched
print(f"requests compared: {compared}")
print(f"matched: {matched} ({matched / compared:.2%})")
print(f"mismatched: {bad} ({bad / compared:.2%})")
for name, count in fields.most_common(3):
    print(f"field {name}: {count}")
```

*compare.py: joins live and shadow logs by request id, counts matches, and lists the fields that differ most.*

```bash
python3 compare.py live-fee.jsonl shadow-fee.jsonl
```

This is what the first day of Harsh's 10% mirror produced. Your numbers will differ.

```plaintext
requests compared: 118420
matched: 117946 (99.60%)
mismatched: 474 (0.40%)
field gst_paise: 461
field total_paise: 461
field eta_minutes: 13
```

Correctness is half the story. For latency and errors, Istio already exports metrics per workload, so one Prometheus query shows the shadow's p99 latency next to the live one.

```plaintext
histogram_quantile(0.99,
  sum by (le, destination_workload) (
    rate(istio_request_duration_milliseconds_bucket{destination_service_name="pricing"}[5m])
  )
)
```

*PromQL in Grafana or the Prometheus UI. One line per workload, so pricing-v1 and pricing-v2 appear side by side.*

---

## 7. Harsh's Rollout, Done Properly

1. **Deploy v2 with zero live traffic:** a new Deployment labelled `version: v2`, same Service.
2. **Mirror 10%:** apply the VirtualService and watch v2's CPU, memory and error rate for a day.
3. **Diff the answers:** the script showed 0.40% mismatches, all on surge orders, all in `gst_paise`.
4. **Fix the real bug:** Go code rounded GST per item, Python rounded it on the cart total. One line fix, one new test.
5. **Mirror 100% for a week:** mismatches fell to 0.002%, all explained by surge values changing between the two calls.
6. **Remove the mirror and canary:** 5%, 25%, 100% over two days, with p99 at 48 ms.

> 💡 **What changed**
> 
> The rewrite had the same rounding bug that would have repeated last year's incident. This time it was found by comparing 1.2 million real requests a day, and not a single customer paid a wrong fee.

---

## 8. Common Myths

**✅ Pros**

- Reality: shadow is safe for reads, but writes need a shadow database, stubs or header checks.
- Reality: shadow proves correctness and performance, then canary still proves real user impact.
- Reality: mirroring a small percentage first keeps the extra cost and load under control.
- Reality: without automated diffing, mirroring is just extra load with no answer at the end.

**❌ Cons**

- Myth: shadow traffic can never affect production in any way.
- Myth: once shadow passes, you can switch 100% of users at once.
- Myth: you must mirror 100% of traffic from the first minute.
- Myth: setting up the mirror is the whole job.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mirroring write endpoints blindly | Duplicate orders, double charges, extra SMS | Isolate writes or mirror only read paths |
| Shadow sharing the prod database at full load | Live queries slow down for real users | Start at 5 to 10%, watch DB load |
| No request id in logs | You cannot match the two answers | Log the same id in both versions |
| Comparing timestamps and random ids | Thousands of fake mismatches | Ignore fields that are meant to differ |
| Leaving the mirror on for months | Paying for double compute forever | Set an end date and remove it |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is shadow deployment? | Copy live traffic to the new version, discard its responses, zero user impact |
| How is it different from canary? | Canary users see new responses; shadow users never do |
| How do you set it up in Kubernetes? | Istio VirtualService mirror and mirrorPercentage, or NGINX mirror |
| What is the biggest risk? | Side effects of writes: payments, emails, DB inserts |
| How do you know the shadow passed? | Diff by request id, compare p99 latency and error rate |

#### A weak answer and a strong one

> Shadow deployment means we deploy the new version in the background and test it.

> Shadow deployment mirrors real production requests to the new version and drops its responses, so users only see the old version. I used an Istio VirtualService with mirror and mirrorPercentage at 10%, logged request ids from both versions and diffed them. It caught a GST rounding bug in 0.4% of requests. For write paths I would add a shadow database or skip side effects using the shadow header, and after a clean shadow run I would still release with a canary.

The second answer explains the mechanism, names real config, gives a measured result and shows awareness of side effects and what comes next.

---

## 11. Try This Today

You can try mirroring on your laptop for free in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name shadow-lab`.
- **Install Istio:** download istioctl and run `istioctl install --set profile=demo -y`, then `kubectl label namespace default istio-injection=enabled`.
- **Deploy two versions:** use Istio's httpbin sample twice with labels `version: v1` and `version: v2` behind one Service.
- **Mirror:** apply a DestinationRule and VirtualService like the one above with `mirrorPercentage` set to 100.
- **Check:** send requests with curl from a client pod, then run `kubectl logs` on the v2 pod and confirm it received copies with the `-shadow` host.

---

## 12. Key Takeaways

- Shadow deployment copies real traffic to a new version and throws away its responses, so users never see it.
- Istio uses mirror and mirrorPercentage in a VirtualService; NGINX uses the mirror directive.
- The copy is fire and forget, but it still adds load on shared databases and caches.
- Write paths need isolation: shadow databases, stubbed downstreams or a shadow header check.
- The real value is diffing responses by request id and comparing latency and errors.
- Next up is **Feature Flags (Concept)**, which shows how to ship code switched off and turn it on for chosen users without a new deployment.
