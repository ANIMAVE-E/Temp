# Production Readiness Checklist

*SRE › Security & Production Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-production-readiness-checklist

Reyansh was an SRE at a quick commerce startup in Gurugram. Two days before the Diwali sale, a product team shipped a new coupon service. It worked perfectly in staging. It ran as a single pod with no memory limit, no readiness probe and no dashboard, and its only alert sent an email to one developer's inbox.

At 8:02 PM on sale night, traffic jumped to 9 times normal, about 4,500 requests per second. The coupon pod ran out of memory and restarted in a loop. Checkout called the coupon service on every order, so checkout failed too. The team found out from angry posts on social media, not from an alert. The outage lasted 47 minutes and cost roughly ₹18 lakh in lost orders. Nobody had done anything careless. Nobody had asked the right questions before launch either.

![Map of this topic. A black header node, Production Readiness Checklist, points to six parts. What it covers: reliability, alerts and operations. The review: who, when and how. Kubernetes checks: probes, PDB and HPA. Observability checks: SLOs, dashboards and alerts. Automate the basics with policies and CI. And interview questions, what they really ask.](../images/sre-production-readiness-checklist/1796027237555-516794915.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Production Readiness Checklist Is

> 💡 **In one line**
> 
> A production readiness checklist is a short, agreed list of questions every service must answer with evidence before it takes real traffic, covering how it scales, how it fails, how you will know and who will fix it.

Google's SRE teams made the idea popular as the **Production Readiness Review** (PRR). Before SREs take on a service, they check that it meets a minimum bar. You do not need a big SRE team to use it. A one page checklist that a launch cannot skip catches most of the problems that hurt Reyansh's team.

The key word is *evidence*. "We have alerts" is not an answer. A link to the alert rule, a screenshot of it firing in staging and the name of the person it pages is an answer.

> A checklist does not make engineers smarter. It stops smart engineers from forgetting things under launch pressure.

---

## 2. What a Good Checklist Covers

Keep it short enough that teams actually fill it in. Twenty to thirty questions grouped into a few areas works well.

| Area | Question to answer | Evidence that counts |
|---|---|---|
| Architecture | What does it depend on, and what depends on it? | Diagram with timeouts and fallbacks |
| Capacity | Can it handle 2x the expected peak? | Load test report with p99 latency |
| Reliability | What happens when a pod, node or zone dies? | 3+ replicas, probes, PDB, spread across zones |
| Observability | Is there an SLO, a dashboard and paging alerts? | Links to SLO, dashboard and alert rules |
| Operations | Can on call fix it at 3 AM? | Runbook link, tested rollback, rotation name |
| Security | Are secrets and images safe? | Secrets in a vault, clean image scan |
| Data | Is data backed up and restorable? | Last restore drill date and result |

Not every service needs the full list. Many teams use **tiers**. A tier 1 service, like checkout or payments, must pass every item. A tier 3 internal tool might only need an owner, a dashboard and a rollback plan. Agree on the tiers once, write them down, and the debate about "does this apply to us" disappears from every review.

Reyansh later added one more line to the top of the checklist: *which user journey breaks if this service is down?* For the coupon service the honest answer was checkout, which made it tier 1, even though it looked like a small side feature.

---

## 3. Running the Readiness Review

The review is a meeting with a clear input and a clear output. The service team brings the filled checklist. The SRE reviewer asks for evidence. Anything missing becomes a ticket with an owner and a date, not a vague promise.

![The readiness review flow in three steps down the page. First row: the team fills the checklist, a readiness.yaml file in the repo, then an SRE review of about one hour that looks only at evidence, in yellow. Second row: gaps become tickets with an owner and due date, then a load test at 2x expected peak, in yellow. At the bottom, a black outcome node: launch approved and on call takes the pager.](../images/sre-production-readiness-checklist/1796027238650-480628319.png)

*A review turns gaps into tickets before launch, not into incidents after it.*

1. Start the review at least two weeks before launch, not two days.
2. The service team fills the checklist in the repo, with links for every answer.
3. An SRE who did not build the service reviews it in about an hour.
4. Every gap becomes a ticket. Blocking gaps must be closed before launch.
5. Run a load test at twice the expected peak and record p99 latency and error rate.
6. The on call rotation gets a walkthrough of the runbook, then takes the pager.

---

## 4. Reliability Checks in Kubernetes

Most reliability questions map to a few lines of YAML. This is the coupon service as it should have shipped.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: coupon-service
  namespace: checkout
spec:
  replicas: 3
  selector:
    matchLabels:
      app: coupon-service
  template:
    metadata:
      labels:
        app: coupon-service
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: coupon-service
      containers:
        - name: app
          image: registry.example.com/coupon-service:1.8.2
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 768Mi
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /healthz
              port: 8080
            initialDelaySeconds: 20
            periodSeconds: 10
```

*Three replicas spread across zones, requests and a memory limit, a readiness probe that gates traffic and a liveness probe that restarts a stuck process.*

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: coupon-service
  namespace: checkout
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: coupon-service
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: coupon-service
  namespace: checkout
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: coupon-service
  minReplicas: 3
  maxReplicas: 12
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60
```

*The PDB keeps at least 2 pods up during node drains. The HPA scales from 3 to 12 pods when average CPU passes 60% of requests.*

```bash
kubectl get pdb,hpa -n checkout
```

On a cluster running kubectl 1.31 the output looks like this; your numbers will differ.

```plaintext
NAME                                        MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
poddisruptionbudget.policy/coupon-service   2               N/A               1                     12d

NAME                                                 REFERENCE                   TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
horizontalpodautoscaler.autoscaling/coupon-service   Deployment/coupon-service   cpu: 41%/60%   3         12        3          12d
```

---

## 5. Observability Checks: SLOs, Dashboards and Alerts

A service is not ready until someone gets paged when users are hurting. Write the SLO first, for example *99.9% of coupon requests succeed over 30 days*, then alert on symptoms users feel, not on CPU.

```yaml
groups:
  - name: coupon-service-slo
    rules:
      - alert: CouponHighErrorRate
        expr: |
          sum(rate(http_requests_total{service="coupon-service",code=~"5.."}[5m]))
          /
          sum(rate(http_requests_total{service="coupon-service"}[5m])) > 0.02
        for: 2m
        labels:
          severity: page
        annotations:
          runbook_url: https://wiki.example.com/runbooks/coupon-service
```

*A Prometheus rule that pages when more than 2% of requests fail for 2 minutes. The runbook link travels with the page.*

- **Dashboard:** request rate, error rate, p50 and p99 latency, saturation, and the same for each dependency.
- **Alert routing:** Alertmanager routes `severity: page` to the on call tool, never to one person's email.
- **Logs and traces:** structured logs with a request ID, and traces through checkout and coupon calls.

---

## 6. Operations Checks: Runbooks, Rollback and On Call

At 3 AM nobody reads source code. The runbook should say what the alert means, how to check it and the first safe action. Rollback must be tested before launch, not discovered during an incident.

```bash
kubectl rollout history deployment/coupon-service -n checkout
kubectl rollout undo deployment/coupon-service -n checkout
kubectl rollout status deployment/coupon-service -n checkout
```

*List revisions, roll back to the previous one and wait until the new pods are ready.*

```plaintext
deployment.apps/coupon-service
REVISION  CHANGE-CAUSE
14        <none>
15        <none>

deployment.apps/coupon-service rolled back
Waiting for deployment "coupon-service" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "coupon-service" rollout to finish: 2 of 3 updated replicas are available...
deployment "coupon-service" successfully rolled out
```

> **Note**
> 
> Also check the dependency side. Checkout should call the coupon service with a short timeout and a fallback, such as placing the order without a discount, so one small service cannot take down the whole checkout.

---

## 7. Automating the Basics and Reyansh's Next Launch

Humans should review the hard questions. Machines should enforce the easy ones. Reyansh added a Kyverno policy so no pod in the checkout namespace can run without requests and a memory limit.

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: require-requests-limits
spec:
  background: true
  rules:
    - name: validate-resources
      match:
        any:
          - resources:
              kinds:
                - Pod
              namespaces:
                - checkout
      validate:
        failureAction: Enforce
        message: "CPU and memory requests and a memory limit are required."
        pattern:
          spec:
            containers:
              - resources:
                  requests:
                    memory: "?*"
                    cpu: "?*"
                  limits:
                    memory: "?*"
```

*`?*` means the field must exist with any value. Kyverno also applies Pod rules to Deployments automatically.*

The checklist itself lives next to the code, so it is reviewed in the same pull request as the launch.

```yaml
service: coupon-service
owner: team-checkout
tier: 1
launch_date: 2026-10-15
checks:
  reliability:
    replicas_at_least_3: done
    probes_and_limits: done
    pdb_and_hpa: done
    load_test_2x_peak: done
  observability:
    slo_defined: "99.9% of requests succeed over 30 days"
    dashboard: done
    alerts_route_to_pager: done
  operations:
    runbook_linked: done
    rollback_tested: done
    on_call_rotation: team-checkout-primary
  security:
    secrets_in_vault: done
    image_scan_clean: done
```

*`readiness.yaml` in the service repo. A CI step can fail the launch PR if any tier 1 item is not done.*

![What the checks do during a spike. A sale traffic spike of 9x normal in 10 minutes splits into two paths. Left: the HPA adds pods, 3 to 12 replicas, in yellow, then the readiness probe sends traffic only to ready pods. Right: the SLO alert pages on call within 2 minutes, in yellow, then the runbook says scale, roll back and verify. Both paths end in a black outcome node: checkout stays up and customers barely notice.](../images/sre-production-readiness-checklist/1796027239776-185887672.png)

*Each checklist item does a specific job when real traffic arrives.*

For the next big sale, the coupon service ran 3 pods across zones with an HPA, a PDB and an SLO alert. Traffic hit 9x again. The HPA scaled to 11 pods. When one node died, the pods in the other zones kept serving, and when error rate briefly crossed 2% the on call engineer was paged within 2 minutes and followed the runbook. Customers never noticed.

> 💡 **What changed**
> 
> The code barely changed. What changed was a list of questions that every launch had to answer with evidence, and a few of them enforced by the cluster itself.

---

## 8. Common Myths

**✅ Pros**

- Reality: a one page checklist takes a few hours and saves days of firefighting.
- Reality: staging rarely sees real traffic, real data or real failures.
- Reality: the review checks evidence, so it is a safety net, not a judgement of the team.
- Reality: checklists are living documents, updated after each postmortem.

**❌ Cons**

- Myth: readiness reviews are bureaucracy that slows launches down.
- Myth: it worked in staging, so it is ready for production.
- Myth: a review means the SRE team does not trust developers.
- Myth: once written, the checklist never needs to change.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reviewing two days before launch | No time to fix gaps, so they get waived | Start the review two weeks before launch |
| Accepting yes or no answers | Alerts exist on paper but never fire | Ask for a link or proof for every item |
| A 150 item checklist | Teams tick boxes without reading | Keep 20 to 30 items, tiered by service criticality |
| Alerts sent to one person's email | Nobody sees them at night | Route paging alerts to an on call rotation |
| Ignoring dependencies | One small service takes down checkout | Check timeouts, retries and fallbacks |
| Never updating the list | The same incident repeats | Add an item after each relevant postmortem |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a production readiness review? | A pre launch review against a checklist, with evidence, before SRE support |
| What would be on your checklist? | Capacity, reliability, observability, operations, security, data |
| How do you keep it from becoming bureaucracy? | Short list, tiers, automation of easy checks, review early |
| Which checks can you automate? | Policies for limits and probes, CI checks on readiness files, alert rule linting |
| What do you do with gaps? | Tickets with owners; blocking gaps must close before launch |

#### A weak answer and a strong one

> Before going live we make sure the service is tested and working fine, and we add monitoring.

> We keep a 25 item readiness checklist in the service repo, grouped into capacity, reliability, observability, operations and security. Every answer needs evidence, like a load test at 2x peak or a link to an SLO alert. Kyverno enforces requests, limits and probes, so the review focuses on dependencies and failure modes. After a coupon service failed during a sale, this process got the next launch through a 9x spike with no customer impact.

The strong answer names concrete areas, insists on evidence, mentions automation and ends with a real outcome.

---

## 11. Try This Today

Run a mini readiness review on any small app in about 45 minutes, free, using kind or minikube on your laptop.

- **Deploy:** any sample app with one replica and no probes, then write down what would break.
- **Fix:** add 3 replicas, probes, requests, a memory limit and a PDB, using the YAML above.
- **Test:** delete a pod with `kubectl delete pod` and watch traffic keep flowing.
- **Write:** a 15 item readiness.yaml and mark each item done or missing with a reason.

---

## 12. Key Takeaways

- A production readiness checklist is a short list of questions answered with evidence before launch.
- Cover capacity, reliability, observability, operations, security and data.
- Start early, turn gaps into tickets and load test at twice the expected peak.
- Automate the easy checks with policies and CI, and spend human time on dependencies and failure modes.
- Update the checklist after every postmortem that exposes a missing question.
- Next up is **Change Management**, which shows how to ship changes to production safely once a service is live.
