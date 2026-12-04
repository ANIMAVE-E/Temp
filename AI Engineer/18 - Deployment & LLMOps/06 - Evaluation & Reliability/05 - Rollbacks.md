# Rollbacks

*AI Engineer › Deployment & LLMOps › Evaluation & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/rollbacks

Feedback Loops covered in the previous lesson focused on improving a model over time. This lesson covers Rollbacks quickly reverting to a previous known-good model version whenever a new deployment behaves unexpectedly protecting real users while the actual problem gets investigated.

![A new model version deployed and behaving unexpectedly a rollback quickly reverting to the previous known-good version real users are protected while the actual problem gets investigated safely](../images/rollbacks/1785948292508-365618705.png)

*This is exactly what a rollback provides: a fast safe way to protect real users the moment a new deployment starts behaving unexpectedly.*

---

## 1. Introduction

### 1.1 What is it?

A rollback switches production traffic from a problematic new release back to the previous known-good release. In an LLM application a release is more than model weights. It is a bundle of the model or provider snapshot the prompt version the retrieval index and embedding model the tool definitions and the serving code. A rollback must restore a matching set of all of these.

### 1.2 Why does it exist?

Fixing a broken release forward under pressure is slow and risky. Every minute spent debugging live is a minute users get wrong answers. Rollbacks exist so the first response to an incident is fast and boring: put back what worked and then investigate calmly.

### 1.3 Why should you learn it?

This closes the Evaluation and Reliability module. It depends on Model Versioning and Prompt Versioning from LLMOps Fundamentals which keep old releases available and on Error Monitoring and Continuous Evaluation which tell you that something is wrong. Knowing how to roll back safely is what lets a team ship changes often without fear.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A product recall pulls a faulty item back immediately rather than trying to fix each one already out in the world. A rollback gives a model deployment that same immediate protective response before attempting a more careful permanent fix.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team upgraded its support bot to a newer model snapshot and a rewritten prompt in the same release. Within an hour answers started ignoring the refund policy. Engineers tried patching the prompt live three times and each patch broke something else. Switching the release alias back to the previous bundle would have fixed users in under a minute while the team found the real cause offline.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Error Monitoring and Continuous Evaluation tell a team that something has gone wrong. Rollbacks are the action that limits the damage. Without a tested rollback path every bad release becomes a long outage.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Known-good release | A previous release that passed evaluation and ran healthily in production |
| Release bundle | The pinned set of model snapshot prompt version index version and code that make up one release |
| Rollback trigger | The condition that starts a rollback such as error rate or latency above a limit compared with the stable release |
| Canary release | Sending a small share of traffic to the new release first so a bad release affects few users |
| Blue-green deployment | Keeping the old and new environments both running so traffic can flip back instantly |
| Roll forward | Fixing the problem with a new release instead of reverting |
| Rollback time | How long it takes from the trigger until all traffic is on the known-good release |

### 3.2 Fundamental principles

Roll back first and debug second. Reverting to a known-good release is fast and safe because that release already ran in production. Debugging can then happen without users waiting.

![Trying to fix a broken deployment forward under pressure being slow risky and more room for mistakes compared with rolling back to a known-good version first being fast safe and buying time to fix it properly](../images/rollbacks/1785948294601-638767685.png)

*This comparison shows exactly why rolling back first rather than trying to fix forward under pressure is the safer first response.*

A rollback only works if the old release can still run. Hosted model snapshots get deprecated by providers and old container images get deleted by cleanup jobs. Pin dated model snapshots instead of moving aliases and keep the last few release bundles deployable.

Some changes are not easy to reverse. If a release changed the embedding model the old release needs the old vector index too. If it migrated a database schema or wrote new style data the old code must still read it. Plan these changes so the previous release stays compatible.

### 3.3 Important components

- A registry of releases with pinned versions of every component from Model Versioning and Prompt Versioning.
- A traffic switch such as a model alias a feature flag a load balancer weight or a Kubernetes deployment revision.
- Rollback triggers based on error rate latency cost and quality scores compared with the stable release.
- An event log of every rollback with its reason for the post-incident review.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Deploy the new release to a small canary share of traffic while the stable release keeps the rest.
> - Compare the canary with the stable release on errors latency cost and quality checks.
> - If the canary is clearly worse after enough requests trigger a rollback.
> - Move traffic weight back to the stable release and record the event and reason.
> - Investigate with traces and logs then ship a fixed release through the same canary process.

### 4.2 Internal processing

Internally a rollback is a pointer change. Kubernetes keeps old ReplicaSets so kubectl rollout undo can return to the previous revision. A model registry moves an alias such as production back to the earlier version. A feature flag or router changes the traffic weight to zero for the new release. Because the old release is already built and often still running the switch takes seconds instead of a full new deployment.

![A new model version deployed to production monitoring revealing an unexpected problem with that new version a rollback triggered switching traffic back to the previous version users served by the known-good version while the issue is investigated carefully](../images/rollbacks/1785948296262-699218547.png)

*This flow is exactly the practical process behind protecting real users the moment a new deployment shows a real problem.*

### 4.3 Data flow

Data flows from request logs and evaluation results into metrics per release. A trigger compares the canary metrics with the stable metrics and decides. The decision updates the traffic switch and writes a rollback event. Requests in flight finish on whichever release they started on so the switch should drain connections rather than drop them. Caches keyed only by prompt can keep serving answers from the bad release so include the release name in cache keys or clear them on rollback.

![Why rollbacks matter for safe production operations including quickly limiting the impact of a broken deployment on real users buying the team time to investigate a problem without pressure and turning a potential crisis into a routine well-practiced procedure](../images/rollbacks/1785948298078-670379845.png)

*Recognizing these benefits together is exactly why a fast reliable rollback procedure is considered essential for production reliability.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production deployment serving real traffic through a stable model endpoint relies on Model Versioning covered earlier to keep the previous version readily available. A rollback switches the endpoint back to that previous known-good version letting real users continue being served reliably while the new version's issue is fixed.

![A production deployment serving real traffic through a stable model endpoint Model Versioning covered earlier keeping the previous version readily available a rollback switching the endpoint back to that previous known-good version real users continuing to be served reliably while the new version's issue is fixed](../images/rollbacks/1785948299685-782252648.png)

*This end-to-end view is exactly how a rollback relies on prior versioning discipline to protect real users quickly.*

### 5.2 Component interaction

- The next module covers Security and Governance protecting a model deployment from misuse and unauthorized access.
- This builds directly on Model Versioning and Error Monitoring both covered earlier.
- It also connects to Model Endpoints covered earlier since a rollback typically works by switching an endpoint's target version.

### 5.3 Scalability considerations

A pointer based rollback takes about the same time at any scale because the old release is already running. A rollback that needs to start new GPU pods or load large model weights can take many minutes so keep warm capacity for the stable release during a rollout.

### 5.4 Where it fits in production

Rollbacks are part of the release process in the CI/CD for LLMs pipeline. Every release plan should state how it will be rolled back and the procedure should be rehearsed before it is needed in a real incident.

---

## 6. Examples

### 6.1 Beginner example

The simplest rollback keeps releases in a registry and moves an alias. Nothing is rebuilt.

```python
releases = {
    "v1": {"model": "chat-model-2026-03", "prompt": "support-prompt@7"},
    "v2": {"model": "chat-model-2026-09", "prompt": "support-prompt@8"},
}
aliases = {"production": "v2", "previous": "v1"}

def active_config():
    return releases[aliases["production"]]

def rollback():
    aliases["production"], aliases["previous"] = aliases["previous"], aliases["production"]

print("Serving:", aliases["production"], active_config())
rollback()
print("After rollback:", aliases["production"], active_config())

```

Output:

```text
Serving: v2 {'model': 'chat-model-2026-09', 'prompt': 'support-prompt@8'}
After rollback: v1 {'model': 'chat-model-2026-03', 'prompt': 'support-prompt@7'}
```

### 6.2 Intermediate example

An automated trigger must not fire on a few unlucky requests. This one waits for a minimum number of requests and compares with the baseline error rate rather than a fixed number.

```python
from collections import deque

class RollbackTrigger:
    def __init__(self, baseline_error_rate, window=200, min_requests=100, max_ratio=2.0):
        self.baseline = baseline_error_rate
        self.results = deque(maxlen=window)
        self.min_requests = min_requests
        self.max_ratio = max_ratio

    def record(self, ok):
        self.results.append(ok)

    def should_rollback(self):
        if len(self.results) < self.min_requests:
            return False
        error_rate = self.results.count(False) / len(self.results)
        return error_rate > self.baseline * self.max_ratio

trigger = RollbackTrigger(baseline_error_rate=0.02)
for i in range(50):
    trigger.record(ok=(i % 5 != 0))
print("After 50 requests:", trigger.should_rollback())
for i in range(100):
    trigger.record(ok=(i % 5 != 0))
print("After 150 requests:", trigger.should_rollback())

```

Output:

```text
After 50 requests: False
After 150 requests: True
```

The new release fails 20 percent of requests. The trigger stays quiet at 50 requests because the sample is too small and fires once 100 or more have been seen.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A new release goes to 10 percent of traffic. The canary error rate is four times the stable rate and its p95 latency is far higher. The deployment controller sets the canary weight to zero within minutes and pages the on-call engineer with the reason. The team traces the issue to a longer prompt that overflowed the context window and fixes it in the next release.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation runs a canary release of a full release bundle and rolls back automatically when the canary is clearly worse than the stable release on error rate or p95 latency.

```python
import random
from dataclasses import dataclass, field
from datetime import datetime, timezone

@dataclass(frozen=True)
class Release:
    name: str
    model: str
    prompt_version: str
    index_version: str

@dataclass
class Stats:
    requests: int = 0
    errors: int = 0
    latencies: list = field(default_factory=list)

    def error_rate(self):
        return self.errors / self.requests if self.requests else 0.0

    def p95(self):
        ordered = sorted(self.latencies)
        return ordered[int(0.95 * (len(ordered) - 1))] if ordered else 0.0

class CanaryDeployment:
    def __init__(self, stable, canary, canary_weight=0.1, min_requests=50):
        self.stable, self.canary = stable, canary
        self.canary_weight = canary_weight
        self.min_requests = min_requests
        self.stats = {stable.name: Stats(), canary.name: Stats()}
        self.events = []

    def route(self, rng):
        return self.canary if rng.random() < self.canary_weight else self.stable

    def observe(self, release, ok, latency_ms):
        s = self.stats[release.name]
        s.requests += 1
        s.errors += 0 if ok else 1
        s.latencies.append(latency_ms)

    def check(self):
        base, new = self.stats[self.stable.name], self.stats[self.canary.name]
        if new.requests < self.min_requests:
            return "waiting"
        reasons = []
        if new.error_rate() > max(2 * base.error_rate(), 0.02):
            reasons.append(f"error rate {new.error_rate():.1%} vs {base.error_rate():.1%}")
        if new.p95() > 1.5 * base.p95():
            reasons.append(f"p95 {new.p95():.0f} ms vs {base.p95():.0f} ms")
        if reasons:
            self.rollback("; ".join(reasons))
            return "rolled back"
        return "healthy"

    def rollback(self, reason):
        self.canary_weight = 0.0
        self.events.append({
            "at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "action": "rollback",
            "from": self.canary.name,
            "to": self.stable.name,
            "reason": reason,
        })

stable = Release("r41", "chat-model-2026-03", "support@7", "kb-index@12")
canary = Release("r42", "chat-model-2026-09", "support@8", "kb-index@13")
deploy = CanaryDeployment(stable, canary)
rng = random.Random(7)

for _ in range(1500):
    release = deploy.route(rng)
    if release is canary:
        ok, latency = rng.random() > 0.08, rng.gauss(1400, 200)
    else:
        ok, latency = rng.random() > 0.01, rng.gauss(900, 150)
    deploy.observe(release, ok, latency)
    status = deploy.check()
    if status == "rolled back":
        break

print("Status:", status)
print("Canary weight now:", deploy.canary_weight)
print("Canary requests seen:", deploy.stats["r42"].requests)
print("Reason:", deploy.events[0]["reason"])

```

Output:

```text
Status: rolled back
Canary weight now: 0.0
Canary requests seen: 50
Reason: error rate 8.0% vs 0.6%
```

### 7.2 Code explanation

- Release pins the model snapshot prompt version and index version together so a rollback restores a matching bundle.
- route sends about 10 percent of requests to the canary using a seeded random generator so the run is reproducible.
- check waits for min_requests and then compares the canary with the stable release instead of a fixed threshold.
- The 0.02 floor stops a near zero stable error rate from making the trigger too sensitive.
- rollback sets the canary weight to zero and logs the time release names and reason for the incident review.

### 7.3 Best coding practices

- Automate triggers for clear measurable failures and keep a one command manual rollback for everything else.
- Compare against the stable release and require a minimum sample before deciding.
- Rehearse rollbacks in staging so you know the old release still starts.
- Include the release name in cache keys and logs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Kubernetes keeps deployment revisions so kubectl rollout undo returns to the previous one.
- Argo Rollouts and Flagger run canary and blue-green rollouts on Kubernetes and abort automatically when metric checks fail.
- MLflow Model Registry aliases such as champion let you point serving at a different model version.
- Feature flag tools such as LaunchDarkly Unleash and OpenFeature switch prompts or models without a redeploy.

### 8.2 Frameworks

Managed platforms also support automatic rollback. Amazon SageMaker deployment guardrails can shift traffic in steps and roll back on CloudWatch alarms and Vertex AI endpoints let you split traffic between deployed model versions.

### 8.3 Tools

Alerting from the Monitoring and Observability module usually feeds the rollback decision either by calling the deployment tool directly or by paging an engineer who runs the rollback.

### 8.4 When to use each

Use an automated rollback for well-understood clearly measurable failure conditions and a manual rollback decision for more ambiguous situations needing human judgment.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Quickly limits the impact of a broken deployment on real users.
- Buys the team time to investigate a problem without pressure.

### 9.2 Drawbacks

- A rollback reverts to an older release and does not fix the underlying problem.
- A trigger that is too sensitive reverts good releases on normal noise.
- Releases that changed data formats or embedding models can be hard to reverse.

### 9.3 Trade-offs

Rollbacks trade a temporary loss of the new version's improvements for immediate protection of real users during an active problem.

### 9.4 Common mistakes

- Not keeping the previous release deployable for example by relying on a provider model alias that now points to a newer model.
- Rolling back the model but not the prompt or index that was changed with it.
- Treating a rollback as the final fix instead of a temporary measure.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always keeps a previous known-good version readily deployable and tests the rollback procedure regularly not just during an actual incident.

### 10.2 Optimization techniques

Automate rollback triggers based on clear well-understood error and latency thresholds.

### 10.3 Performance recommendations

Minimize rollback time specifically since every second spent reverting is a second users are affected by the underlying problem.

---

## 11. Real Company Usage

### 11.1 Google SRE practice

Google's Site Reliability Engineering books recommend progressive rollouts and fast rollback as the default response to a bad release and treat the ability to roll back as a requirement for shipping.

### 11.2 Managed ML platforms

AWS documents automatic rollback for SageMaker endpoints through deployment guardrails with canary and linear traffic shifting. Google Cloud Vertex AI supports traffic splits between model versions on one endpoint so traffic can be moved back.

### 11.3 Model providers

OpenAI and Anthropic publish dated model snapshots alongside moving aliases and deprecation schedules for old models. Pinning a dated snapshot is what keeps a previous release reproducible until that model is retired.

### 11.4 Production architecture

A typical production architecture keeps at least one previous model version readily deployable with an automated or well-rehearsed manual rollback procedure ready at all times.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a rollback plan and automation for an LLM support bot release.

### 12.2 Step-by-step implementation

1. Define a release bundle with pinned model snapshot prompt version and index version.
2. Deploy the new bundle to 10 percent of traffic as a canary.
3. Write a trigger that compares canary and stable error rate and p95 latency after a minimum sample.
4. Automate setting the canary weight to zero and logging the reason.
5. Rehearse the rollback in staging and time how long it takes.
6. Write a short post-incident template that the team fills in after every rollback.

### 12.3 Production-ready approach

A production-ready approach keeps a known-good version always deployable automates rollback triggers on clear thresholds and tests the procedure regularly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a previous release that no longer starts because its image or model snapshot was deleted and caches that keep serving answers from the bad release after traffic was switched back.

### 13.2 Debugging techniques

After a rollback use Tracing and Error Monitoring from the Monitoring and Observability module to compare failing requests from the bad release with the same requests on the stable one. Replay a sample of real prompts offline against both releases to find the exact change that caused the problem.

### 13.3 Monitoring

Monitor deployment health closely right after any new release since that is when a rollback is most likely to be needed.

### 13.4 Logging

Log every rollback event clearly including what triggered it supporting later review and process improvement.

### 13.5 Security

Restrict who can trigger a manual rollback while still keeping the process fast and accessible to the right people during an incident.

### 13.6 Cost optimization

A fast rollback limits the business cost of a broken deployment making the investment in rollback readiness worthwhile.

---

## 14. Summary

### 14.1 Key takeaways

- A rollback switches traffic back to a known-good release bundle.
- In LLM systems the model prompt index and code must be rolled back together.
- Canary releases with automatic triggers keep the impact of a bad release small.

### 14.2 Important points to remember

- Always keep a previous known-good version readily deployable.
- Automate rollback triggers on clear well-understood thresholds where possible.
- The next module covers Security and Governance protecting a model deployment from misuse and unauthorized access.

### 14.3 Quick revision

Rollbacks quickly revert a broken deployment to a previous known-good model version protecting real users while the actual problem gets investigated safely. This completes the Evaluation and Reliability module. The next module covers Security and Governance protecting a model deployment from misuse and unauthorized access.

