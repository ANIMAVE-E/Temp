# Design Job Scheduler

*High Level Design Interview Practice › Asynchronous Systems*

Difficulty: **Medium** · Asked: **High** · Companies: Airflow, Amazon, Kubernetes · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-job-scheduler

## 1. Problem Statement

Design a distributed job scheduler, the system responsible for running jobs, such as a nightly billing run or an hourly data sync, on a defined schedule, reliably and exactly once per trigger, even though the scheduler itself runs as multiple nodes for high availability and can itself experience downtime. This is the second problem in this project's Asynchronous Systems category, and its core difficulty is coordination: many independent scheduler nodes must agree on who executes a given trigger, and the scheduler must have a deliberate, honest answer for what happens to a trigger that was missed entirely while the whole scheduler was unavailable.

![Multiple scheduler nodes race to claim a due trigger, with exactly one winning and executing it, while a scheduler recovering from downtime applies each job's own catch-up policy to decide what happens to any triggers that were missed](../images/design-job-scheduler/1785230496457-81572751.png)

The two techniques that define this design are a distributed lock per job trigger, guaranteeing that even with many scheduler nodes running for availability, exactly one of them executes any single trigger, directly reusing this project's existing locking service design as the underlying mechanism, and a per-job, configurable missed-trigger catch-up policy, since a scheduler that was itself down when a trigger's time passed needs a deliberate, explicit answer, not an accidental one, for whether that missed run should still happen.

---

## 2. Functional Requirements

A user should be able to define a job with a recurring schedule and a specific action to run. When a job's trigger time becomes due, the system should execute it exactly once, even with multiple scheduler nodes running concurrently. Each job should be configurable with its own missed-trigger catch-up policy: catch up on every missed trigger, catch up on only the single most recent one, or skip missed triggers entirely. The system should record the outcome of every execution attempt. A single job's failure or unusually long runtime should not affect any other job's own schedule.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are this design's defining correctness concerns.

![A job never executes twice for the same trigger, missed triggers are handled deliberately rather than silently lost, a due job starts within seconds, one job's failure never affects another, and the scheduler itself recovers cleanly from its own downtime](../images/design-job-scheduler/1785230498255-297268816.png)

A job never executing twice for the same trigger matters because running the same billing job twice for the same day would be a real, damaging correctness bug, not merely a cosmetic one. Missed triggers being handled deliberately means whichever catch-up policy applies, the decision to run or skip a missed trigger must be an explicit, configured choice, never an accident of how the scheduler happened to recover. A due job starting within seconds matters for time-sensitive jobs like an hourly sync, which should not drift meaningfully behind its intended cadence. One job's failure never affecting another means a single slow or stuck job should never delay or starve every other scheduled job sharing the same infrastructure. And clean recovery from the scheduler's own downtime means the scheduler process itself can restart or fail over at any time and must resume correctly afterward.

---

## 4. Clarifying Questions

- Should the missed-trigger catch-up policy be set once per job at creation time, or changeable later without affecting already-resolved past triggers?
- Is job execution itself, running arbitrary user code or commands, in scope in depth, or can this design assume execution happens inside an already-isolated sandbox?
- How should the system handle a job whose previous execution is still running when its next trigger becomes due, skip the new trigger, queue it, or run them concurrently?
- Should there be a maximum number of catch-up executions allowed at once, to bound the backlog after an unusually long scheduler downtime?
- Is retry-with-backoff for a failed job execution in scope, or is a failed execution simply recorded and left for the next natural trigger?

---

## 5. Assumptions & Constraints

This design assumes job execution itself runs inside an already-isolated sandbox, so a job's own code or command cannot affect the scheduler process or any other job's execution, keeping this design's own scope focused on scheduling and coordination rather than sandboxing mechanics. A job whose previous execution is still running when its next trigger becomes due is assumed to have that next trigger simply queued behind it rather than run concurrently or silently dropped, since concurrent runs of the same job are rarely safe and queuing is the simplest broadly correct default. Retry-with-backoff for a failed execution is assumed to be a thin layer on top of the same per-trigger claim-and-execute mechanism described here, reusing it rather than requiring separate coordination logic.

---

## 6. Capacity Estimation

A large platform can realistically have tens of thousands of distinct scheduled jobs active at once, with many of them sharing the exact same trigger time, everything scheduled for midnight being the obvious example. Claiming a due trigger needs to resolve in a small fraction of a second, so that execution genuinely starts promptly rather than being delayed by the coordination step itself.

![A large platform can have tens of thousands of distinct scheduled jobs, many sharing the exact same trigger time, and claiming a due trigger needs to resolve in a small fraction of a second](../images/design-job-scheduler/1785230500092-343940974.png)

---

## 7. High-Level Architecture

Multiple scheduler nodes, run for high availability, independently evaluate every job's schedule against the current time. When a trigger becomes due, each node that notices it attempts to claim it through the distributed trigger lock; exactly one wins and hands the execution off to the shared worker pool, which reads and writes the job store for definitions and execution history.

![Multiple scheduler nodes evaluate schedules against a distributed trigger lock, handing a claimed, due trigger to a shared job execution worker pool backed by the job store](../images/design-job-scheduler/1785396018262-981194880.png)

### 7.1 The Distributed Trigger Lock

When a specific job's specific trigger time becomes due, every scheduler node that notices it attempts to claim it. The first node to successfully claim it is the only one that executes the job for that trigger; every other node observes it as already claimed and does not execute it again. This directly reuses the same locking mechanics as this project's existing locking service design, applied here per job trigger rather than per arbitrary resource.

![Every scheduler node races to claim a due trigger, the first to succeed executes the job, and every other node sees it already claimed and does not execute it again](../images/design-job-scheduler/1785230503131-383636641.png)

### 7.2 Detecting Missed Triggers

When the scheduler recovers after any period of downtime, it compares each job's full schedule against how much real time actually passed. Any trigger time that fell within that downtime window without ever being executed is a missed trigger, detected explicitly rather than silently forgotten.

![On recovery, the scheduler compares each job's full schedule against elapsed downtime, and any trigger time that passed without executing is explicitly identified as missed](../images/design-job-scheduler/1785230504650-318676403.png)

### 7.3 The Catch-Up Policy

Each job carries its own configured policy for what happens to its missed triggers. Catch-up-on-all executes once for every single missed trigger, in order. Coalesce executes exactly once, only for the most recent missed trigger, treating the earlier ones as superseded. Skip executes for none of them at all, simply waiting for the next naturally upcoming trigger.

![A job's own catch-up policy decides whether to execute once for every missed trigger, once for only the most recent one, or not at all](../images/design-job-scheduler/1785230506282-583306550.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Scheduler Nodes | Continuously evaluate every job's schedule against the current time | Run as multiple independent nodes purely for high availability | Scales horizontally, any number of nodes can evaluate the same schedules |
| Distributed Trigger Lock | Guarantees exactly one node executes any single job trigger | This is where the no-double-execution guarantee is actually enforced | Reuses this project's existing locking service design directly |
| Job Execution Worker Pool | Actually runs a claimed, due job's action inside an isolated sandbox | Separates the scheduling decision from the execution itself | Scales independently of the number of scheduler nodes |
| Job Store | Holds every job's definition, schedule, catch-up policy, and execution history | The durable source of truth every scheduler node reads from | Read-heavy for schedules, append-heavy for execution history |
| Catch-Up Resolver | Applies a recovering job's own configured policy to its missed triggers | What actually decides which missed triggers, if any, still execute | Runs once per job at recovery time, proportional to backlog size |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /jobs | POST | Define a new scheduled job, its schedule, action, and catch-up policy |
| /jobs/:jobId/executions | GET | View a job's past execution history and outcomes |
| /jobs/:jobId/catch-up-policy | PUT | Update a job's own configured missed-trigger catch-up policy |

Catch-up policy is deliberately a per-job, independently updatable setting rather than a global platform default, since different jobs genuinely need different answers, a billing job usually wants to catch up on everything, while a purely informational hourly sync often prefers to just skip ahead.

---

## 10. Database Design

![Job with its own schedule and catch-up policy, producing many TriggerClaims recording which node claimed each trigger, and many ExecutionRecords recording every actual run's outcome](../images/design-job-scheduler/1785230507872-781941082.png)

TriggerClaim is deliberately a small, fast-write table keyed by job and trigger time together, since a claim attempt needs to resolve in a small fraction of a second on the hot coordination path.

---

## 11. Data Modeling Decisions

A job's schedule and catch-up policy are modeled as small, infrequently-changing configuration, read constantly by every scheduler node's evaluation loop but written only when a user explicitly updates the job. Trigger claims and execution records, by contrast, are write-heavy and append-only, one row added per trigger claimed and per execution attempted, read far more often for later audit and debugging than for any live scheduling decision.

---

## 12. High-Level Data Flow

### 12.1 Lock Race Flow

![Two scheduler nodes both notice the same due trigger, the first successfully claims and executes it, the second is told it is already claimed](../images/design-job-scheduler/1785230509533-708121408.png)

### 12.2 Catch-Up Flow

![A recovering scheduler compares a job's full schedule against elapsed downtime, identifies its missed triggers, and applies that job's own configured catch-up policy to decide which of them actually execute now](../images/design-job-scheduler/1785230511149-392141473.png)

---

## 13. Detailed Workflows

The happy path is the lock race flow above, a due trigger claimed cleanly by exactly one node. The workflow worth walking through separately is recovery after downtime: rather than either blindly re-running every missed trigger for every job, which could badly overload the system after a long outage, or silently dropping all of them, which could hide a real correctness gap for a job that genuinely needed every run, each job's own explicit, pre-configured policy resolves the ambiguity deliberately and predictably.

---

## 14. Caching Strategy

![A job's schedule definition, read on every evaluation cycle by every scheduler node, is cached until the job definition itself is next updated](../images/design-job-scheduler/1785230512788-501482763.png)

Caching job schedule definitions aggressively is essential, since every scheduler node re-evaluates every job's schedule on every cycle, and schedules themselves change far less often than they are read.

---

## 15. Message Queues & Async Processing

![Every trigger that becomes due, across every job, is placed into a shared job execution queue, drained independently by a pool of workers](../images/design-job-scheduler/1785230514374-167656280.png)

Separating the scheduling decision, which node claims a trigger, from the execution itself, which worker actually runs it, through a shared queue is what keeps one job's slow or stuck execution from ever blocking the scheduler's own evaluation loop for every other job.

---

## 16. Load Balancing Strategy

![A claimed, due job execution is assigned to whichever worker in the shared pool is currently free](../images/design-job-scheduler/1785230516144-669807316.png)

Because claiming a trigger and executing it are deliberately separate steps, the execution worker pool can be load balanced using ordinary, simple least-busy-worker assignment, with no need to route based on which scheduler node happened to win a given trigger's claim.

---

## 17. Scaling Strategy

![A job execution queue growing faster than the worker pool can drain it triggers adding more workers to the shared pool](../images/design-job-scheduler/1785396018029-334208496.png)

Scaling here means growing the shared execution worker pool in response to actual execution load, entirely independent of how many scheduler nodes exist, since scheduler node count is driven by availability needs, not by throughput.

---

## 18. Database Scaling

Job definitions scale as a small, read-heavy, easily cached and replicated dataset. Trigger claims and execution history scale as an ordinary, high-write-volume, time-partitioned log, similar in shape to this project's existing time-series design, since both are append-heavy and overwhelmingly queried by a recent time range.

---

## 19. Consistency & Availability

![Which node has claimed one specific trigger is strongly consistent, zero tolerance for a double execution; the historical execution record is only eventually consistent, fine for audit and debugging](../images/design-job-scheduler/1785230519510-423570164.png)

The one piece of state this design cannot compromise on is a single trigger's own claim, while the historical execution log lagging slightly is a completely acceptable trade-off, since nothing live depends on reading it instantly.

---

## 20. Reliability & Fault Tolerance

![One scheduler node failing or restarting mid-operation leaves every other node continuing to evaluate and claim due triggers exactly as before](../images/design-job-scheduler/1785230521224-254402158.png)

Running multiple, independent scheduler nodes is itself the primary reliability mechanism, no single node's failure can stop the schedule from running, since the distributed trigger lock ensures whichever nodes remain simply continue claiming and executing due triggers without any special failover logic of their own.

---

## 21. Security Considerations

![A scheduled job running inside an isolated execution sandbox cannot affect the scheduler or any other job; without that isolation, a single misbehaving job risks the entire system](../images/design-job-scheduler/1785230522815-139366395.png)

Execution sandboxing is this design's defining security concern, distinct from every other category's angle in this project, since a job scheduler by its nature runs arbitrary, user-defined code or commands on a recurring, often unattended basis, making isolation between jobs and the scheduler itself essential.

---

## 22. Monitoring & Observability

Trigger claim latency is the most important thing to watch, a rising latency here signals contention or a struggling lock service directly on the path that determines how promptly every job actually starts. The size of a missed-trigger backlog after any scheduler downtime is also worth surfacing prominently, since it directly reflects how much catch-up work, if any, is about to run across the whole platform at once.

---

## 23. Bottlenecks & Single Points of Failure

![The distributed trigger lock itself under an enormous number of jobs sharing the same trigger time, a single very slow job execution occupying a worker far longer than typical, and a long scheduler downtime producing a large missed-trigger backlog across many jobs at once](../images/design-job-scheduler/1785230524414-310963413.png)

None of these are structural single-writer requirements the way some other designs in this project have, they are ordinary capacity and operational risks, each addressed by the same tools used elsewhere: scaling the lock service and worker pool, and bounding how much catch-up work a single recovery is allowed to trigger at once.

---

## 24. Trade-Offs

| Approach | Risk of double execution | Handling of missed triggers | Where it breaks down |
|---|---|---|---|
| Distributed trigger lock with a per-job catch-up policy | None, exactly one node ever claims a given trigger | Deliberate, explicit, and configurable per job | A very long downtime can still produce a large backlog to work through |
| A single, dedicated scheduler node with no peers | None, trivially, only one node exists | Same catch-up logic still applies on restart | That one node is a hard single point of failure for the entire schedule |
| Every node executes every due trigger independently, no coordination at all | High, every node executes every job redundantly | Same catch-up logic still applies, independently per node | Directly violates the exactly-once execution requirement |

> A distributed trigger lock paired with a per-job catch-up policy is the right default because it is the only approach that gets both genuine high availability across scheduler nodes and an honest, deliberate answer for what happens to a trigger the scheduler was unable to fire on time.

---

## 25. Cost Optimization

Separating the lightweight scheduling decision from the potentially heavy execution work is itself a meaningful cost optimization, scheduler nodes stay small and cheap since they only evaluate schedules and claim triggers, while the execution worker pool, the genuinely resource-intensive part, scales independently based on actual job workload rather than scheduler node count. Bounding how many missed triggers a single job's catch-up policy will process at once also prevents an unusually long downtime from triggering a disproportionately expensive recovery burst.

---

## 26. Edge Cases

- Two scheduler nodes attempt to claim the exact same trigger within milliseconds of each other, correctly resolved by the distributed trigger lock so exactly one succeeds, never both and never neither.
- A job's previous execution is still running when its next trigger becomes due, correctly queued behind the still-running execution rather than run concurrently or silently dropped.
- A job configured with the coalesce catch-up policy has no missed triggers at all on recovery, correctly resulting in no catch-up execution, coalescing an empty set is still empty.
- A job's catch-up policy is changed while it currently has unresolved missed triggers, correctly applying the newly updated policy going forward without retroactively re-deciding triggers already resolved under the previous policy.

---

## 27. Production Considerations

A change to the distributed trigger lock's own claim logic needs the most rigorous possible testing in this system, since any bug there risks either a double execution or a job silently never running at all, both serious correctness failures for jobs like billing runs. Catch-up policy defaults deserve careful, job-by-job review rather than a single platform-wide assumption, since the right answer genuinely differs between a financially critical job and a purely informational one.

---

## 28. Future Improvements

Configurable retry-with-backoff for a failed execution, reusing this same per-trigger claim mechanism to coordinate retries across scheduler nodes, could be layered on top of this design without changing its core coordination guarantees. Dependency-aware scheduling, letting one job's trigger wait for another job's successful completion rather than firing purely on a fixed time schedule, would extend this design toward the kind of workflow orchestration a full pipeline system needs.

---

## 29. Follow-Up Questions

- How would you extend this design to support configurable retry-with-backoff for a failed job execution?
- How would you design dependency-aware scheduling where one job waits for another job's successful completion rather than a fixed time?
- How would you bound the total catch-up work triggered across many jobs at once after an unusually long scheduler downtime?

---

## 30. Final Architecture Diagram

![The complete system: scheduler nodes evaluate schedules against a distributed trigger lock and hand claimed, due triggers to a shared execution worker pool backed by the job store, with an execution sandbox and monitoring watching the critical path closely](../images/design-job-scheduler/1785230526003-628528094.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the distributed trigger lock and the per-job catch-up policy, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating two scheduler nodes racing for the same trigger with exactly one winning, and three different jobs each resolving the same missed-trigger backlog according to their own distinct catch-up policy.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        JobScheduler scheduler = new JobScheduler();

        // Two scheduler nodes race for the same trigger; only one should win.
        System.out.println(scheduler.tryClaimAndExecute("node-1", "daily-report", 1000));
        System.out.println(scheduler.tryClaimAndExecute("node-2", "daily-report", 1000));
        // A different trigger time for the same job has no conflict at all.
        System.out.println(scheduler.tryClaimAndExecute("node-2", "daily-report", 2000));

        // The scheduler recovers after downtime; hourly-sync's schedule shows triggers
        // at 100, 200, 300, 400 with 200 and 300 missed while it was down, 400 not yet due.
        List<Long> missed = Arrays.asList(200L, 300L);
        System.out.println("ALL policy executes: " + scheduler.resolveCatchUp(missed, "ALL"));
        System.out.println("COALESCE policy executes: " + scheduler.resolveCatchUp(missed, "COALESCE"));
        System.out.println("SKIP policy executes: " + scheduler.resolveCatchUp(missed, "SKIP"));

        // A job with no missed triggers at all, coalescing an empty set stays empty.
        List<Long> none = new ArrayList<>();
        System.out.println("COALESCE policy with no missed triggers executes: " + scheduler.resolveCatchUp(none, "COALESCE"));
    }
}

// A distributed job scheduler: a trigger lock guarantees exactly one node
// executes any single job trigger, and each job's own configured catch-up
// policy deliberately decides what happens to triggers missed during downtime.
class JobScheduler {
    private final Set<String> claimedTriggers = new HashSet<>();

    String tryClaimAndExecute(String nodeId, String jobId, long triggerTime) {
        String key = jobId + "@" + triggerTime;
        if (claimedTriggers.contains(key)) {
            return nodeId + ": LOST race for " + jobId + " at trigger " + triggerTime + ", already claimed";
        }
        claimedTriggers.add(key);
        return nodeId + ": WON race, executing " + jobId + " for trigger " + triggerTime;
    }

    List<Long> resolveCatchUp(List<Long> missedTriggerTimes, String policy) {
        switch (policy) {
            case "ALL":
                return new ArrayList<>(missedTriggerTimes);
            case "COALESCE":
                if (missedTriggerTimes.isEmpty()) return new ArrayList<>();
                return new ArrayList<>(Collections.singletonList(missedTriggerTimes.get(missedTriggerTimes.size() - 1)));
            case "SKIP":
                return new ArrayList<>();
            default:
                throw new IllegalArgumentException("unknown policy: " + policy);
        }
    }
}
```

**python**

```python
class JobScheduler:
    # A distributed job scheduler: a trigger lock guarantees exactly one node
    # executes any single job trigger, and each job's own configured catch-up
    # policy deliberately decides what happens to triggers missed during downtime.
    def __init__(self):
        self.claimed_triggers = set()

    def try_claim_and_execute(self, node_id, job_id, trigger_time):
        key = f"{job_id}@{trigger_time}"
        if key in self.claimed_triggers:
            return f"{node_id}: LOST race for {job_id} at trigger {trigger_time}, already claimed"
        self.claimed_triggers.add(key)
        return f"{node_id}: WON race, executing {job_id} for trigger {trigger_time}"

    def resolve_catch_up(self, missed_trigger_times, policy):
        if policy == "ALL":
            return list(missed_trigger_times)
        elif policy == "COALESCE":
            if not missed_trigger_times:
                return []
            return [missed_trigger_times[-1]]
        elif policy == "SKIP":
            return []
        else:
            raise ValueError(f"unknown policy: {policy}")


def main():
    scheduler = JobScheduler()

    # Two scheduler nodes race for the same trigger; only one should win.
    print(scheduler.try_claim_and_execute("node-1", "daily-report", 1000))
    print(scheduler.try_claim_and_execute("node-2", "daily-report", 1000))
    # A different trigger time for the same job has no conflict at all.
    print(scheduler.try_claim_and_execute("node-2", "daily-report", 2000))

    # The scheduler recovers after downtime; hourly-sync's schedule shows triggers
    # at 100, 200, 300, 400 with 200 and 300 missed while it was down, 400 not yet due.
    missed = [200, 300]
    print("ALL policy executes:", scheduler.resolve_catch_up(missed, "ALL"))
    print("COALESCE policy executes:", scheduler.resolve_catch_up(missed, "COALESCE"))
    print("SKIP policy executes:", scheduler.resolve_catch_up(missed, "SKIP"))

    # A job with no missed triggers at all, coalescing an empty set stays empty.
    none = []
    print("COALESCE policy with no missed triggers executes:", scheduler.resolve_catch_up(none, "COALESCE"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <set>
#include <stdexcept>
using namespace std;

// A distributed job scheduler: a trigger lock guarantees exactly one node
// executes any single job trigger, and each job's own configured catch-up
// policy deliberately decides what happens to triggers missed during downtime.
class JobScheduler {
public:
    string tryClaimAndExecute(const string& nodeId, const string& jobId, long long triggerTime) {
        string key = jobId + "@" + to_string(triggerTime);
        if (claimedTriggers.count(key)) {
            return nodeId + ": LOST race for " + jobId + " at trigger " + to_string(triggerTime) + ", already claimed";
        }
        claimedTriggers.insert(key);
        return nodeId + ": WON race, executing " + jobId + " for trigger " + to_string(triggerTime);
    }

    vector<long long> resolveCatchUp(const vector<long long>& missedTriggerTimes, const string& policy) {
        if (policy == "ALL") {
            return missedTriggerTimes;
        } else if (policy == "COALESCE") {
            if (missedTriggerTimes.empty()) return {};
            return {missedTriggerTimes.back()};
        } else if (policy == "SKIP") {
            return {};
        } else {
            throw invalid_argument("unknown policy: " + policy);
        }
    }

private:
    set<string> claimedTriggers;
};

string joinLongs(const vector<long long>& values) {
    string result = "[";
    for (size_t i = 0; i < values.size(); i++) {
        result += to_string(values[i]);
        if (i + 1 < values.size()) result += ", ";
    }
    result += "]";
    return result;
}

int main() {
    JobScheduler scheduler;

    // Two scheduler nodes race for the same trigger; only one should win.
    cout << scheduler.tryClaimAndExecute("node-1", "daily-report", 1000) << endl;
    cout << scheduler.tryClaimAndExecute("node-2", "daily-report", 1000) << endl;
    // A different trigger time for the same job has no conflict at all.
    cout << scheduler.tryClaimAndExecute("node-2", "daily-report", 2000) << endl;

    // The scheduler recovers after downtime; hourly-sync's schedule shows triggers
    // at 100, 200, 300, 400 with 200 and 300 missed while it was down, 400 not yet due.
    vector<long long> missed = {200, 300};
    cout << "ALL policy executes: " << joinLongs(scheduler.resolveCatchUp(missed, "ALL")) << endl;
    cout << "COALESCE policy executes: " << joinLongs(scheduler.resolveCatchUp(missed, "COALESCE")) << endl;
    cout << "SKIP policy executes: " << joinLongs(scheduler.resolveCatchUp(missed, "SKIP")) << endl;

    // A job with no missed triggers at all, coalescing an empty set stays empty.
    vector<long long> none = {};
    cout << "COALESCE policy with no missed triggers executes: " << joinLongs(scheduler.resolveCatchUp(none, "COALESCE")) << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a distributed trigger lock guaranteeing exactly-once execution across multiple scheduler nodes, paired with a per-job, configurable catch-up policy for triggers missed during downtime.
- Capacity: tens of thousands of distinct scheduled jobs, many sharing the exact same trigger time, with trigger claims needing to resolve in a small fraction of a second.
- The core techniques: the distributed trigger lock and the missed-trigger catch-up policy, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a small, fast-write trigger claim table alongside a durable, append-heavy execution history log, similar in shape to this project's existing time-series design.
- End-to-end workflows: a normal lock-race flow and a downtime catch-up flow, both traced as sequence diagrams.
- Consistency: a strongly consistent, zero-tolerance-for-double-execution trigger claim, paired with an eventually consistent execution history log.
- Trade-offs: a distributed trigger lock with per-job catch-up versus a single dedicated scheduler node versus uncoordinated independent execution, compared directly on double-execution risk and missed-trigger handling.
