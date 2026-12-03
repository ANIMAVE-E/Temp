# Design Monitoring and Alerting System

*High Level Design Interview Practice › Asynchronous Systems*

Difficulty: **Hard** · Asked: **Medium** · Companies: Datadog, PagerDuty, Amazon · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-monitoring-alerting-system

## 1. Problem Statement

Design a monitoring and alerting system, the mechanism that watches metrics collected across a platform, such as CPU usage or error rate, against configured thresholds, and pages an engineer when something is genuinely, sustainedly wrong. This is the fourth and final problem in this project's Asynchronous Systems category, and its defining difficulty is distinguishing a real, ongoing problem from a brief, harmless blip, while also never letting a metric hovering right at the boundary flip rapidly back and forth between firing and resolved.

![A metric crossing its threshold enters a pending state rather than firing immediately, only actually firing if the breach is sustained for a required duration, and only resolving once the metric drops below a separate, lower resolve threshold](../images/design-monitoring-alerting-system/1785230565950-239738514.png)

The two techniques that define this design are a for-duration pending state, where a metric crossing a threshold does not immediately fire an alert but must remain in breach for a sustained, configured window first, silently returning to normal without ever paging anyone if it recovers before that window elapses, and hysteresis between separate fire and resolve thresholds, so an alert that has fired only resolves once the metric drops meaningfully below its original threshold, preventing the exact same rapid back-and-forth flapping this project's circuit breaker design already had to solve, but here for a completely different purpose: deciding when to notify a human, not when to protect a downstream dependency.

---

## 2. Functional Requirements

A user should be able to define an alert rule against a specific metric, with a fire threshold, a separate resolve threshold, and a required sustained-breach duration. As new metric samples arrive, the system should evaluate every relevant rule against them. An alert should only actually fire once a breach has been sustained for its rule's configured duration, never on a single momentary sample. Once firing, an alert should only resolve once the metric has dropped below its rule's separate, lower resolve threshold. A firing alert should be handed off for delivery through the notification service.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are this design's defining, closely related correctness concerns.

![A brief blip never pages anyone, an alert never flaps rapidly between firing and resolved, a genuine sustained problem is still caught quickly, firing must be trustworthy, and the monitoring system itself must stay available when everything else is failing](../images/design-monitoring-alerting-system/1785230567789-3341004.png)

A brief, momentary blip never paging anyone matters because a single momentary spike lasting one second should not wake an engineer up at three in the morning. An alert never flapping rapidly means a metric hovering right at a boundary should not cause dozens of page-and-resolve notifications back to back. Catching a genuine sustained problem quickly means an actual ongoing outage still needs to be detected within a reasonable, bounded amount of time, the blip-suppression window cannot be so long it delays real incidents. Trustworthy firing means once engineers stop believing a firing alert reflects a real problem, they start ignoring alerts entirely, which defeats monitoring's entire purpose. And the monitoring system's own availability matters uniquely here, since it is often the very system responsible for telling everyone else that something else has gone down.

---

## 4. Clarifying Questions

- Should the required sustained-breach duration and the gap between fire and resolve thresholds be fixed platform-wide defaults, or fully configurable per individual alert rule?
- Is this design responsible for actually delivering a firing alert to an engineer, or can it assume the existing notification service handles delivery, channel fallback, and on-call routing once an alert fires?
- Should a firing alert automatically re-notify periodically while it remains firing, or notify only once at the moment it first transitions to firing?
- How should the system behave if metric samples themselves stop arriving entirely, treat that as a distinct kind of alert, or leave the rule in whatever state it was last observed in?
- Is grouping or correlating multiple related alerts firing at once, such as during a single larger incident, in scope for this design?

---

## 5. Assumptions & Constraints

This design assumes actual delivery of a firing alert to an engineer is handled entirely by this project's existing notification service, reusing its preference gating, urgency bypass, and channel fallback rather than re-deriving delivery logic here, this design's own responsibility ends at deciding when a firing transition genuinely occurs. Missing metric samples are assumed to be treated as a distinct condition, a stale-data alert, evaluated by its own separate rule rather than silently reusing the existing threshold state machine for an absence of data. Fire threshold, resolve threshold, and required duration are assumed to be fully configurable per individual alert rule, since the right values genuinely differ enormously between, for example, a CPU usage rule and an error rate rule.

---

## 6. Capacity Estimation

A large platform can realistically have tens of thousands of distinct alert rules active at once, with metrics typically evaluated against their rules on the order of once every ten to sixty seconds. Detecting a genuinely sustained breach should still complete within a small number of minutes, balancing blip-suppression against timely detection of a real, ongoing problem.

![A large platform can have tens of thousands of active alert rules, metrics are typically evaluated every ten to sixty seconds, and a genuinely sustained breach should still be caught within a small number of minutes](../images/design-monitoring-alerting-system/1785230569588-438890374.png)

---

## 7. High-Level Architecture

Metrics collected across the platform land in the time series store, this project's existing time-series database design. The alert rule evaluator continuously reads relevant samples from it and advances each rule's own independent alert state machine, handing any rule that transitions into firing off to the notification service for actual delivery.

![Metrics land in the time series store, the alert rule evaluator advances each rule's own state machine, and a transition to firing is handed off to the notification service](../images/design-monitoring-alerting-system/1785396018495-194469779.png)

### 7.1 The For-Duration Pending State

A metric crossing its configured fire threshold does not immediately fire an alert, it enters a pending state instead. If the breach is sustained for the rule's full required duration, the alert transitions to firing, a genuine alert. If the metric recovers before that duration elapses, the pending state silently resets back to ok, and no alert ever fires at all, a brief blip is exactly what this mechanism exists to filter out.

![A breach enters pending rather than firing immediately, transitioning to firing only if sustained for the full required duration, or silently resetting back to ok if it recovers first](../images/design-monitoring-alerting-system/1785230572614-957776148.png)

### 7.2 Hysteresis Between Fire and Resolve

Once an alert is firing, it does not resolve the instant the metric dips back below the original fire threshold. It only resolves once the metric drops below a separate, deliberately lower resolve threshold. This gap between the two thresholds is what prevents a metric oscillating right around the boundary from causing the alert to rapidly flap between firing and resolved.

![A firing alert only resolves once the metric drops below the lower, separate resolve threshold, not merely below the original, higher fire threshold](../images/design-monitoring-alerting-system/1785396018497-46636996.png)

### 7.3 The Alert State Machine

Together, these two mechanisms form a three-state machine: ok, pending, and firing. This is structurally similar to this project's existing circuit breaker state machine, but built for a fundamentally different purpose, a circuit breaker protects a downstream dependency from being overwhelmed by continuing to send it requests while it is unhealthy, while this state machine exists purely to decide when a human should be notified about an external condition.

![The full alert state machine: ok, pending on a breach, firing once sustained long enough, and back to ok once genuinely resolved](../images/design-monitoring-alerting-system/1785230575808-481906460.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Time Series Store | Durably holds every collected metric sample | Reuses this project's existing time-series database design directly | Scales exactly as that existing design already does |
| Alert Rule Evaluator | Reads relevant metric samples and advances each rule's own state machine | The core logic deciding pending, firing, and resolved transitions | Scales horizontally across independent alert rules |
| Per-Rule Alert State | Holds one specific rule's own current state and breach streak | What the for-duration and hysteresis logic reads and updates | Small, fast, one entry per active alert rule |
| Notification Handoff | Passes a newly firing alert to the existing notification service | Reuses proven delivery, preference gating, and fallback logic rather than duplicating it | Scales exactly as the notification service already does |
| Self-Monitoring Watchdog | An independent process that verifies the monitoring system's own evaluators are actually running | What catches the monitoring system silently failing to notice anything is wrong at all | Deliberately simple and independent of the main evaluation path |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /alert-rules | POST | Define a new alert rule with its metric, thresholds, and required duration |
| /alert-rules/:ruleId/state | GET | View a specific alert rule's current state and recent transition history |
| /alert-rules/:ruleId | PUT | Update a rule's own thresholds or required duration |

Fire threshold, resolve threshold, and required duration are deliberately all part of a single rule definition rather than separate settings, since the three values only make correct sense evaluated together as one coherent policy for one specific metric.

---

## 10. Database Design

![AlertRule holding its own fire threshold, resolve threshold, and required duration, producing a history of StateTransitions over time](../images/design-monitoring-alerting-system/1785396018496-369259864.png)

AlertRule is deliberately small and read-optimized, since the evaluator reads it on every single evaluation cycle for every metric sample, while StateTransition is an append-only log, useful for later review of exactly when and why an alert fired or resolved.

---

## 11. Data Modeling Decisions

A rule's own thresholds and required duration are modeled as small, infrequently-changing configuration, cached aggressively since they are read on every evaluation cycle. A rule's live state, ok, pending, or firing, along with its current breach streak count, is modeled as small, frequently-updated per-rule state, distinct from the durable, append-only transition history, which exists purely for later analysis and is never read on the live evaluation path itself.

---

## 12. High-Level Data Flow

### 12.1 Blip Suppression Flow

![A breach enters pending, but the very next sample recovers, resetting the breach streak back to ok without ever firing an alert](../images/design-monitoring-alerting-system/1785230578781-368871876.png)

### 12.2 Hysteresis Resolve Flow

![A firing alert stays firing even as the metric drops below the fire threshold, only genuinely resolving once it drops below the lower resolve threshold](../images/design-monitoring-alerting-system/1785230580327-782387749.png)

---

## 13. Detailed Workflows

The happy path is a metric staying comfortably within normal range, never entering pending at all. The workflow worth walking through separately is a metric that breaches briefly and recovers, correctly never firing at all thanks to the for-duration requirement, contrasted directly against a metric that breaches and stays breached long enough to genuinely fire, and then hovers just below the original threshold without yet dropping far enough to resolve, correctly staying firing thanks to hysteresis, until it genuinely recovers past the lower resolve threshold.

---

## 14. Caching Strategy

![An alert rule's own threshold and duration configuration, read on every evaluation cycle, is cached until the rule itself is next updated](../images/design-monitoring-alerting-system/1785230581947-422474024.png)

Caching rule configuration aggressively is essential, since every single metric sample evaluation reads it, and rule definitions themselves change far less often than they are read during ordinary operation.

---

## 15. Message Queues & Async Processing

![Every new metric sample is routed to the evaluation queue for every alert rule watching that metric, drained by a pool of evaluators advancing each rule's own state machine independently](../images/design-monitoring-alerting-system/1785230583515-124008385.png)

Routing samples into per-rule evaluation work that a shared pool of evaluators processes independently is what keeps one rule's evaluation from ever blocking or delaying a completely unrelated rule's own timely evaluation.

---

## 16. Load Balancing Strategy

![One specific alert rule's own evaluation advances its own independent state machine, entirely unaffected by any other rule](../images/design-monitoring-alerting-system/1785230585102-256976151.png)

Because each rule's state machine is entirely independent of every other rule's, evaluation work can be load balanced using simple, ordinary least-busy-evaluator assignment, with no coordination needed between rules at all.

---

## 17. Scaling Strategy

![The number of active alert rules growing beyond one evaluator pool's capacity triggers adding more evaluators to the shared pool](../images/design-monitoring-alerting-system/1785396018496-185541179.png)

Scaling here means growing the evaluator pool in response to total active rule count and sample volume, entirely independent of the underlying time-series store's own, already-established scaling story.

---

## 18. Database Scaling

Alert rule configuration scales as a small, read-heavy, easily cached and replicated dataset. Live per-rule state is similarly small, one entry per active rule, and naturally partitioned since no rule's state ever depends on another's. State transition history scales as an ordinary, append-heavy, time-partitioned log, exactly like this project's existing time-series design.

---

## 19. Consistency & Availability

![One specific alert rule's own current state is strongly consistent, it cannot be simultaneously both firing and resolved; the historical transition record is only eventually consistent, fine for later review](../images/design-monitoring-alerting-system/1785230588381-78244328.png)

A single rule's own live state must be unambiguous at every moment, since the for-duration and hysteresis logic both depend on reading it correctly on every evaluation, while the historical transition log lagging slightly has no live consequence at all.

---

## 20. Reliability & Fault Tolerance

![A separate, independent watchdog specifically monitors whether the monitoring system's own evaluators are actually running, paging engineers directly if evaluation itself has silently stopped](../images/design-monitoring-alerting-system/1785230590024-197546190.png)

This design has a reliability requirement none of this project's other designs share as sharply, the monitoring system must remain available specifically during the exact moments everything else is failing, which is why a separate, deliberately simple watchdog exists purely to monitor the monitor itself.

---

## 21. Security Considerations

![A request to modify or silence an alert rule is only applied if it comes from an authorized, audited source; an unauthorized request is rejected](../images/design-monitoring-alerting-system/1785230591729-18161551.png)

Preventing unauthorized silencing or tampering with alert rules is this design's defining security concern, distinct from every other category's angle in this project, since a maliciously or accidentally silenced alert rule can hide a genuine, ongoing incident from the very people who need to know about it.

---

## 22. Monitoring & Observability

Evaluation lag, the delay between a metric sample arriving and its relevant rules being evaluated against it, is the most important thing to watch, since it directly determines how quickly a genuine, sustained problem is actually caught. The rate of alerts entering pending but never reaching firing is also worth tracking, a very high rate can suggest thresholds are set too sensitively relative to normal, expected variance.

---

## 23. Bottlenecks & Single Points of Failure

![The evaluator pool during a platform-wide incident breaching an enormous number of rules simultaneously, the monitoring system's own availability since it must stay up specifically when everything else is failing, and poorly tuned thresholds or durations producing either constant noise or genuinely missed incidents](../images/design-monitoring-alerting-system/1785230593477-936109406.png)

The second of these is the sharpest, most distinctive risk in this entire design, unlike every other system in this project, a monitoring and alerting system's own outage is often simultaneous with, and sometimes even caused by, the very incident it exists to detect.

---

## 24. Trade-Offs

| Approach | Blip suppression | Flapping resistance | Where it breaks down |
|---|---|---|---|
| For-duration pending state with fire and resolve hysteresis | Strong, a brief blip never fires an alert at all | Strong, a hysteresis gap prevents rapid firing and resolving | Both parameters need genuine, thoughtful per-metric tuning |
| Fire immediately on any single sample crossing the threshold | None, a single momentary spike fires just like a real incident | Poor, a metric near the boundary flaps constantly | Produces so much noise that engineers start ignoring alerts entirely |
| Sustained-duration firing but a single shared threshold for both firing and resolving | Strong, same for-duration protection | Poor, a metric oscillating right at that one threshold still flaps | Loses the flapping protection hysteresis specifically provides |

> A for-duration pending state combined with separate fire and resolve thresholds is the right default because it is the only approach that filters out brief, harmless blips while also refusing to flap on a metric hovering right at the boundary, without sacrificing how quickly a genuinely sustained problem is caught.

---

## 25. Cost Optimization

Reusing the existing time-series store and notification service rather than building dedicated storage or delivery infrastructure for alerting specifically is itself the largest cost optimization here, this design's own footprint is limited to the relatively lightweight evaluation and state-machine logic. Caching rule configuration aggressively also keeps the constant, high-frequency evaluation cycle cheap even as the number of active alert rules grows into the tens of thousands.

---

## 26. Edge Cases

- A metric breaches, recovers, and immediately breaches again before ever reaching the required sustained duration on either occasion, correctly never firing, since neither individual breach was sustained long enough on its own.
- A firing alert's metric drops all the way to a genuinely healthy value in a single sample, well below the resolve threshold, correctly resolving immediately rather than waiting through any additional delay.
- An alert rule's thresholds are updated while it currently has an active breach streak in progress, correctly evaluating subsequent samples against the newly updated thresholds rather than the ones in effect when the streak began.
- Metric samples stop arriving entirely for a rule, correctly handled by this design's separate stale-data alert condition rather than silently leaving the rule's existing state machine unchanged indefinitely.

---

## 27. Production Considerations

A change to the alert state machine's own transition logic needs the most rigorous possible testing in this system, since any bug there risks either a real, sustained incident never actually firing, a serious detection failure, or constant false alarms that erode engineers' trust in every alert going forward. Threshold and duration tuning deserves ongoing, metric-by-metric review using real historical data, since the right balance between blip suppression and timely detection genuinely differs for every distinct metric being watched.

---

## 28. Future Improvements

Correlating multiple related alerts firing together during a single larger incident into one grouped notification, rather than paging separately for each individual rule, could be layered on top of this same state-machine architecture as an additional aggregation step before notification handoff. Adaptive, historically-learned thresholds, adjusting a rule's fire and resolve values automatically based on that specific metric's own normal, observed variance over time, would reduce the ongoing manual tuning burden this design currently requires per rule.

---

## 29. Follow-Up Questions

- How would you extend this design to correlate multiple related alerts firing together during a single larger incident?
- How would you design adaptive, historically-learned thresholds instead of fixed, manually configured ones?
- How would you detect the monitoring system's own evaluators silently failing without relying on any part of the system that might itself be down?

---

## 30. Final Architecture Diagram

![The complete system: metrics land in the time series store, the alert rule evaluator advances each rule's own state machine and hands a firing alert to the notification service, with rule-change access control and a self-monitoring watchdog watching the critical path closely](../images/design-monitoring-alerting-system/1785230595084-639180694.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the for-duration pending state and fire-versus-resolve hysteresis, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a brief blip correctly suppressed without ever firing, a sustained breach correctly promoting to firing after the required duration, and a firing alert correctly staying firing until the metric drops below the lower resolve threshold.

**java**

```java
public class Main {
    public static void main(String[] args) {
        AlertEvaluator evaluator = new AlertEvaluator(90.0, 70.0, 3); // fire at 90, resolve at 70, needs 3 sustained breaches

        System.out.println(evaluator.evaluate(1, 95)); // breach, enters pending (streak 1)
        System.out.println(evaluator.evaluate(2, 92)); // still breaching, pending (streak 2)
        System.out.println(evaluator.evaluate(3, 60)); // recovers before required duration, blip suppressed, back to ok

        System.out.println(evaluator.evaluate(4, 95)); // breach again, pending (streak 1)
        System.out.println(evaluator.evaluate(5, 93)); // pending (streak 2)
        System.out.println(evaluator.evaluate(6, 91)); // sustained for 3 straight breaches, now firing

        System.out.println(evaluator.evaluate(7, 80)); // below fire threshold but above resolve threshold, stays firing
        System.out.println(evaluator.evaluate(8, 65)); // below the lower resolve threshold, genuinely resolves
    }
}

// A monitoring alert evaluator: a breach must be sustained for a required
// number of consecutive samples before actually firing, filtering out brief
// blips, and a firing alert only resolves once the metric drops below a
// separate, lower resolve threshold, preventing rapid flapping at the boundary.
class AlertEvaluator {
    enum State { OK, PENDING, FIRING }

    private final double fireThreshold;
    private final double resolveThreshold;
    private final int requiredBreachTicks;

    private State state = State.OK;
    private int breachStreak = 0;

    AlertEvaluator(double fireThreshold, double resolveThreshold, int requiredBreachTicks) {
        this.fireThreshold = fireThreshold;
        this.resolveThreshold = resolveThreshold;
        this.requiredBreachTicks = requiredBreachTicks;
    }

    String evaluate(long timestamp, double value) {
        boolean isBreaching = value >= fireThreshold;

        if (state == State.FIRING) {
            if (value <= resolveThreshold) {
                state = State.OK;
                breachStreak = 0;
            }
        } else { // OK or PENDING
            if (isBreaching) {
                breachStreak++;
                state = (breachStreak >= requiredBreachTicks) ? State.FIRING : State.PENDING;
            } else {
                breachStreak = 0;
                state = State.OK;
            }
        }

        return "t=" + timestamp + ": value=" + value + " -> " + state;
    }
}
```

**python**

```python
class AlertEvaluator:
    # A monitoring alert evaluator: a breach must be sustained for a required
    # number of consecutive samples before actually firing, filtering out brief
    # blips, and a firing alert only resolves once the metric drops below a
    # separate, lower resolve threshold, preventing rapid flapping at the boundary.
    def __init__(self, fire_threshold, resolve_threshold, required_breach_ticks):
        self.fire_threshold = fire_threshold
        self.resolve_threshold = resolve_threshold
        self.required_breach_ticks = required_breach_ticks
        self.state = "OK"
        self.breach_streak = 0

    def evaluate(self, timestamp, value):
        is_breaching = value >= self.fire_threshold

        if self.state == "FIRING":
            if value <= self.resolve_threshold:
                self.state = "OK"
                self.breach_streak = 0
        else:  # OK or PENDING
            if is_breaching:
                self.breach_streak += 1
                self.state = "FIRING" if self.breach_streak >= self.required_breach_ticks else "PENDING"
            else:
                self.breach_streak = 0
                self.state = "OK"

        return f"t={timestamp}: value={value} -> {self.state}"


def main():
    evaluator = AlertEvaluator(90.0, 70.0, 3)  # fire at 90, resolve at 70, needs 3 sustained breaches

    print(evaluator.evaluate(1, 95))  # breach, enters pending (streak 1)
    print(evaluator.evaluate(2, 92))  # still breaching, pending (streak 2)
    print(evaluator.evaluate(3, 60))  # recovers before required duration, blip suppressed, back to ok

    print(evaluator.evaluate(4, 95))  # breach again, pending (streak 1)
    print(evaluator.evaluate(5, 93))  # pending (streak 2)
    print(evaluator.evaluate(6, 91))  # sustained for 3 straight breaches, now firing

    print(evaluator.evaluate(7, 80))  # below fire threshold but above resolve threshold, stays firing
    print(evaluator.evaluate(8, 65))  # below the lower resolve threshold, genuinely resolves


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// A monitoring alert evaluator: a breach must be sustained for a required
// number of consecutive samples before actually firing, filtering out brief
// blips, and a firing alert only resolves once the metric drops below a
// separate, lower resolve threshold, preventing rapid flapping at the boundary.
class AlertEvaluator {
public:
    AlertEvaluator(double fireThreshold, double resolveThreshold, int requiredBreachTicks)
        : fireThreshold(fireThreshold), resolveThreshold(resolveThreshold),
          requiredBreachTicks(requiredBreachTicks), state("OK"), breachStreak(0) {}

    string evaluate(long long timestamp, double value) {
        bool isBreaching = value >= fireThreshold;

        if (state == "FIRING") {
            if (value <= resolveThreshold) {
                state = "OK";
                breachStreak = 0;
            }
        } else { // OK or PENDING
            if (isBreaching) {
                breachStreak++;
                state = (breachStreak >= requiredBreachTicks) ? "FIRING" : "PENDING";
            } else {
                breachStreak = 0;
                state = "OK";
            }
        }

        return "t=" + to_string(timestamp) + ": value=" + to_string(value) + " -> " + state;
    }

private:
    double fireThreshold;
    double resolveThreshold;
    int requiredBreachTicks;
    string state;
    int breachStreak;
};

int main() {
    AlertEvaluator evaluator(90.0, 70.0, 3); // fire at 90, resolve at 70, needs 3 sustained breaches

    cout << evaluator.evaluate(1, 95) << endl; // breach, enters pending (streak 1)
    cout << evaluator.evaluate(2, 92) << endl; // still breaching, pending (streak 2)
    cout << evaluator.evaluate(3, 60) << endl; // recovers before required duration, blip suppressed, back to ok

    cout << evaluator.evaluate(4, 95) << endl; // breach again, pending (streak 1)
    cout << evaluator.evaluate(5, 93) << endl; // pending (streak 2)
    cout << evaluator.evaluate(6, 91) << endl; // sustained for 3 straight breaches, now firing

    cout << evaluator.evaluate(7, 80) << endl; // below fire threshold but above resolve threshold, stays firing
    cout << evaluator.evaluate(8, 65) << endl; // below the lower resolve threshold, genuinely resolves

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a for-duration pending state that filters out brief blips, paired with hysteresis between separate fire and resolve thresholds that prevents rapid flapping.
- Capacity: tens of thousands of active alert rules for a large platform, with metrics typically evaluated every ten to sixty seconds.
- The core techniques: the for-duration pending state and fire-versus-resolve hysteresis, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: small, cacheable rule configuration and per-rule live state, alongside a durable, append-heavy state transition history log.
- End-to-end workflows: a blip suppression flow and a hysteresis resolve flow, both traced as sequence diagrams.
- Consistency: a strongly consistent per-rule live state, paired with an eventually consistent historical transition log.
- Trade-offs: for-duration with hysteresis versus firing immediately on any breach versus sustained-duration firing with only a single shared threshold, compared directly on blip suppression and flapping resistance.
