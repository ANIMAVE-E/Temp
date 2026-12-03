# Design CI/CD Pipeline

*High Level Design Interview Practice › Asynchronous Systems*

Difficulty: **Medium** · Asked: **Medium** · Companies: GitHub, GitLab, Jenkins · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-ci-cd-pipeline

## 1. Problem Statement

Design a continuous integration and continuous delivery pipeline system, the mechanism that takes a single commit or merge and runs a defined set of stages, build, test, lint, deploy, against it, automatically. This is the third problem in this project's Asynchronous Systems category, and its defining shape is a dependency graph within one single run: some stages must wait for others to genuinely succeed first, while stages with no dependency relationship between them should run fully in parallel, and a failure anywhere should stop only the work that actually depended on it, never everything else.

![A commit triggers a pipeline whose stages form a dependency graph: a stage runs once its dependencies succeed, independent stages run concurrently, and a stage failure skips only the stages that depend on it](../images/design-ci-cd-pipeline/1785230530304-620421463.png)

The two techniques that define this design are dependency-graph-based stage scheduling, where a stage becomes eligible to run only once every one of its declared dependencies has genuinely succeeded, with independent stages sharing no dependency relationship running fully in parallel rather than being needlessly serialized, and fail-fast propagation, where a stage's failure automatically skips every stage that depends on it, directly or transitively, while leaving every unrelated, independent stage to continue completely unaffected.

---

## 2. Functional Requirements

A user should be able to define a pipeline as a set of stages, each with zero or more declared dependencies on other stages. A commit or merge should trigger a run of that pipeline. A stage should only begin executing once every one of its declared dependencies has succeeded. Stages with no dependency relationship between them should execute concurrently rather than waiting on each other. If a stage fails, every stage that depends on it, directly or transitively, should be marked skipped rather than executed, while every stage with no dependency on the failed one should continue and complete entirely normally.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the second and third are in a natural, deliberate tension the fail-fast mechanism exists to resolve correctly.

![A stage never starts before its dependencies genuinely succeed, independent stages run in parallel, a failure stops only what actually depended on it, feedback arrives as fast as the graph allows, and the same commit produces the same result every time](../images/design-ci-cd-pipeline/1785230532364-277767357.png)

A stage never starting before its dependencies genuinely succeed matters because deploying before tests have actually passed would defeat the entire purpose of having a pipeline at all. Independent stages running in parallel means two unrelated stages, like linting and unit testing, should never wait on each other for no structural reason. A failure stopping only dependent work means a failing lint stage should never stop a completely unrelated, independent test stage from finishing its own run. Fast feedback means a developer waiting on a pipeline result expects it as quickly as the dependency graph's own structure genuinely allows, not artificially slower. And reproducibility means the exact same commit run twice should not sometimes pass and sometimes fail for unrelated, non-deterministic reasons.

---

## 4. Clarifying Questions

- When a stage fails and its dependents are skipped, should already-running independent stages be allowed to keep running, or should the entire pipeline run be cancelled immediately regardless of dependency relationships?
- Is build artifact caching across separate pipeline runs in scope in depth, or can this design assume every run starts completely fresh?
- Should the dependency graph be validated for cycles at pipeline definition time, or is that assumed to be enforced entirely upstream?
- How should secrets, such as deployment credentials, be scoped for an untrusted pull request from an external contributor versus a trusted, protected branch?
- Is retrying a single failed stage in place, without rerunning the entire pipeline, in scope for this design?

---

## 5. Assumptions & Constraints

This design assumes that when a stage fails, only its actual dependents are skipped, while every independent, unrelated stage that is already running or not yet started is allowed to continue and complete entirely normally, since cancelling unrelated work provides no benefit and only destroys otherwise-useful feedback. Cycle validation in the dependency graph is assumed to happen at pipeline definition time, before any run is ever triggered, keeping the run-time scheduling logic itself simple, since a validated graph is guaranteed to be a genuine DAG. Secrets scoping is assumed to withhold sensitive credentials entirely from any stage triggered by an untrusted context, such as an external pull request, rather than attempting to selectively redact what a stage can do with them.

---

## 6. Capacity Estimation

A large engineering organization can realistically trigger thousands of pipeline runs across a single busy day, with a single pipeline run capable of fanning out into dozens of independent, parallel-eligible stages at once. Fast feedback matters throughout, since a developer is often actively waiting on the result before continuing their own work.

![A large organization can trigger thousands of pipeline runs a day, a single run can fan out into dozens of parallel-eligible stages, and fast feedback matters since a developer is often actively waiting](../images/design-ci-cd-pipeline/1785230534217-95130534.png)

---

## 7. High-Level Architecture

A commit or merge trigger reaches the pipeline orchestrator, which hands the pipeline's defined stages to the dependency graph resolver. The resolver continuously identifies which stages have become eligible, every declared dependency already succeeded, and hands each eligible stage to the build runner pool, which reads from and writes to the build artifact and cache store as it executes.

![A trigger reaches the pipeline orchestrator, which resolves the stage dependency graph and hands eligible stages to a build runner pool backed by an artifact and cache store](../images/design-ci-cd-pipeline/1785396018262-515583292.png)

### 7.1 Dependency-Graph-Based Scheduling

Each stage carries its own declared list of dependencies. A stage becomes eligible to actually start executing only once every one of those dependencies has genuinely succeeded, or immediately if it has no dependencies at all. Until then, it simply stays waiting, not yet eligible.

![A stage becomes eligible to run only once every one of its declared dependencies has succeeded, or immediately if it has none at all](../images/design-ci-cd-pipeline/1785230537614-702711952.png)

### 7.2 Parallel Independent Branches

Once a stage's dependencies are satisfied, every other stage sharing that same satisfied dependency but with no dependency on each other runs fully concurrently. Two such independent branches, running unit tests and running lint checks are the classic example, never wait on one another, since neither one's own definition depends on the other at all.

![Two independent branches whose shared dependency is already satisfied run fully concurrently, since neither depends on the other](../images/design-ci-cd-pipeline/1785230539348-21108512.png)

### 7.3 Fail-Fast Propagation

When a stage fails during execution, every stage that depends on it, directly or transitively through the graph, is marked skipped and never actually attempted. Any stage with no dependency relationship to the failed one is entirely unaffected, continuing to run or completing normally exactly as if the failure had never happened.

![A stage's failure marks every stage that depends on it as skipped, never attempted, while a completely independent, unrelated stage continues or completes normally](../images/design-ci-cd-pipeline/1785230541155-594218037.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Pipeline Orchestrator | The entry point that accepts a trigger and coordinates one entire pipeline run | The single place every triggered run passes through | Scales horizontally, one orchestrator instance per active run |
| Stage Dependency Graph Resolver | Continuously identifies which stages have become eligible to execute | This is where the correct dependency-ordering guarantee is actually enforced | Scales with the number of concurrently in-progress pipeline runs |
| Build Runner Pool | Actually executes an eligible stage's defined action | Isolates the scheduling decision from the potentially heavy work of execution itself | Scales independently based on overall execution demand across all runs |
| Build Artifact and Cache Store | Holds build outputs and caches reusable, unchanged intermediate artifacts | Avoids redundant, expensive rework across separate pipeline runs | Read-heavy for cache hits, write-heavy for genuinely new artifacts |
| Secrets and Trust Gate | Decides whether a given stage's execution context is trusted enough to receive sensitive credentials | What actually enforces safe handling of deployment credentials and similar secrets | Evaluated once per stage execution, lightweight relative to the stage itself |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /pipelines | POST | Define a pipeline as a set of stages with their declared dependencies |
| /pipelines/:pipelineId/runs | POST | Trigger a new run of a pipeline for a specific commit |
| /runs/:runId/stages | GET | View the current status of every stage within one specific pipeline run |

The stage status endpoint deliberately exposes every stage's own individual status, including skipped, rather than only a single overall run-level pass or fail result, since a developer needs to see exactly which stages actually ran, which failed, and which were skipped as a consequence.

---

## 10. Database Design

![PipelineRun containing many StageExecutions, with StageExecutions referencing each other through their own declared dependency relationships](../images/design-ci-cd-pipeline/1785396018031-58831679.png)

StageExecution is scoped entirely to a single PipelineRun, a stage's status in one run has no relationship at all to that same stage's status in any other, separate run.

---

## 11. Data Modeling Decisions

A stage's dependency list is modeled as part of the pipeline's own definition, read once per run to build that run's dependency graph, while each individual stage execution's live status is modeled as fast-changing, per-run state, updated frequently as stages become eligible, start, and finish. Build artifacts are modeled separately, keyed by a content-derived identity so an unchanged dependency genuinely produces a cache hit rather than depending on run-specific metadata.

---

## 12. High-Level Data Flow

### 12.1 Parallel Execution Flow

![Build succeeding makes both test and lint eligible at once, and the two run fully concurrently since neither depends on the other](../images/design-ci-cd-pipeline/1785230544569-162407084.png)

### 12.2 Fail-Fast Flow

![Test failing leaves lint, an independent stage, unaffected and successful, while deploy, which depends on both, is correctly skipped rather than run](../images/design-ci-cd-pipeline/1785230546534-992951539.png)

---

## 13. Detailed Workflows

The happy path is the parallel execution flow above, independent stages running concurrently once their shared dependency succeeds. The workflow worth walking through separately is a partial failure: rather than either cancelling the entire run indiscriminately, which would throw away a lint stage's otherwise-useful, already-completed result, or silently ignoring the failure and running deploy anyway, which would defeat the pipeline's entire purpose, fail-fast propagation walks the dependency graph precisely, skipping exactly the stages that genuinely depended on the failure and nothing more.

---

## 14. Caching Strategy

![A stage whose dependencies are unchanged since the last run reuses an already-cached, equivalent build artifact instead of rebuilding it from scratch](../images/design-ci-cd-pipeline/1785230548169-410523861.png)

Caching build artifacts keyed by their actual content, rather than by run number or timestamp, is what makes an unchanged dependency genuinely reusable across otherwise unrelated pipeline runs, meaningfully reducing both total build time and compute cost.

---

## 15. Message Queues & Async Processing

![Every stage that becomes eligible across every in-progress run is placed into a shared build runner queue, drained by a pool of runners executing many stages concurrently](../images/design-ci-cd-pipeline/1785230549768-319462630.png)

Feeding every eligible stage, across every currently running pipeline, into one shared runner queue is what allows genuinely independent stages, even from entirely different pipeline runs, to execute concurrently against a shared pool of compute rather than each run needing its own dedicated capacity.

---

## 16. Load Balancing Strategy

![An eligible stage ready to execute is assigned to whichever runner in the shared pool is currently free](../images/design-ci-cd-pipeline/1785230551368-571666916.png)

Because eligibility is already fully resolved by the dependency graph before a stage ever reaches the runner pool, load balancing itself can be a simple, ordinary least-busy-runner assignment, with no need to reason about dependency ordering at this layer at all.

---

## 17. Scaling Strategy

![Runner queue depth across all in-progress pipeline runs growing faster than the runner pool can drain triggers adding more runners to the shared pool](../images/design-ci-cd-pipeline/1785396018263-619726408.png)

Scaling here means growing the shared runner pool in response to overall eligible-stage volume across every active pipeline run, entirely independent of how many distinct pipelines or dependency graphs happen to be defined.

---

## 18. Database Scaling

Pipeline definitions scale as a small, infrequently-changing, easily cached dataset. Stage execution state scales per active run and is naturally short-lived, cleaned up or archived once a run completes. Build artifacts scale as a large, content-addressed store, similar in spirit to this project's existing content-addressable chunk deduplication design, since the same underlying goal, avoiding redundant storage of identical content, applies here too.

---

## 19. Consistency & Availability

![A stage's own current status within one specific run is strongly consistent, it cannot be both skipped and successful at once; whether a cached build artifact is still considered valid is only eventually consistent](../images/design-ci-cd-pipeline/1785230554505-746540388.png)

A single stage's own status within its own run must be unambiguous at all times, since the fail-fast propagation logic depends directly on reading it correctly, while a slightly stale cache validity check has no correctness consequence, it only ever costs an unnecessary rebuild, never an incorrect result.

---

## 20. Reliability & Fault Tolerance

![A single build runner failing or disconnecting mid-execution has that stage reassigned to a different, healthy runner, continuing the pipeline run without restarting it entirely from the beginning](../images/design-ci-cd-pipeline/1785230556099-159894715.png)

Because the runner pool is a stateless execution layer sitting below the dependency graph resolver, an individual runner failing is a routine, easily recovered event, only the one affected stage needs to be reassigned and re-attempted, the run's own overall progress and every other stage's status is completely unaffected.

---

## 21. Security Considerations

![A stage running in a trusted, verified context has secrets injected only for its own execution; a stage triggered from an untrusted context, such as an external pull request, has secrets withheld entirely](../images/design-ci-cd-pipeline/1785230557665-168417065.png)

Safe handling of deployment credentials and similar secrets is this design's defining security concern, distinct from every other category's angle in this project, since a pipeline by its nature often needs genuinely powerful credentials, and an untrusted external contributor's pull request triggering a run must never be able to exfiltrate them.

---

## 22. Monitoring & Observability

Per-stage execution duration is the most important thing to watch, a stage that many others transitively depend on becoming unusually slow directly delays every one of its dependents, and by extension the whole run's feedback time. The rate of stages skipped due to fail-fast propagation is also worth tracking over time, a rising trend can signal a genuinely flaky, frequently-failing upstream stage worth investigating directly.

---

## 23. Bottlenecks & Single Points of Failure

![The shared runner pool during a burst of many simultaneous pipeline runs, a single very long running stage that many others transitively depend on, and an overly broad dependency graph that serializes stages which could actually run in parallel](../images/design-ci-cd-pipeline/1785230559246-205840137.png)

The third of these is worth calling out specifically, an overly conservative dependency graph, declaring a dependency that does not genuinely need to exist, silently costs exactly the parallelism this design is built to provide, making dependency graph review itself an ongoing part of keeping a pipeline fast.

---

## 24. Trade-Offs

| Approach | Parallelism achieved | Behavior on a stage failure | Where it breaks down |
|---|---|---|---|
| Dependency-graph-based scheduling with fail-fast propagation | Full, exactly what the declared graph structurally allows | Skips only genuine dependents, independent stages continue unaffected | Requires an accurately declared, genuinely minimal dependency graph |
| Strictly sequential stage execution, one at a time | None, every stage waits for every prior one regardless of real dependency | A failure trivially stops everything after it | Wastes enormous time on stages that could have run in parallel |
| Cancel the entire run immediately on any single stage failure | Full, same as the graph-based approach until a failure occurs | Destroys otherwise-useful, already-completed independent results | Loses valuable feedback from unrelated stages that would have succeeded |

> Dependency-graph-based scheduling with precise fail-fast propagation is the right default because it is the only approach that achieves the full parallelism the graph genuinely allows while still stopping exactly the work that a failure actually invalidates, and nothing more.

---

## 25. Cost Optimization

Content-addressed build artifact caching is the largest cost optimization here, avoiding redundant, expensive rebuild work for dependencies that genuinely have not changed between runs. Running the shared runner pool across every active pipeline run, rather than provisioning dedicated capacity per pipeline, also keeps overall compute cost proportional to genuine total demand rather than the number of distinct pipelines defined.

---

## 26. Edge Cases

- A stage depends on two other stages, one of which fails and one of which succeeds, correctly skipped, since even a single failed dependency is enough to prevent it from becoming eligible.
- Two independent stages with no shared dependency at all are both defined with no dependencies, correctly starting immediately and running fully in parallel from the very beginning of the run.
- A stage that many others transitively depend on takes unusually long to complete, correctly leaving every dependent stage waiting exactly as intended, this is expected behavior, not a bug, and is why per-stage duration monitoring matters.
- A previously failed stage is manually retried in place, correctly re-evaluating its own dependents' eligibility fresh, rather than leaving them permanently skipped from the original failed attempt.

---

## 27. Production Considerations

A change to the dependency graph resolver's own eligibility logic needs the most rigorous possible testing in this system, since any bug there risks either a stage starting before its dependencies genuinely succeeded, a serious correctness failure, or a stage being incorrectly skipped despite its dependencies having actually succeeded, a serious availability failure. Dependency graphs themselves deserve periodic review for unnecessary edges, since an overly conservative graph silently costs real parallelism without providing any genuine correctness benefit.

---

## 28. Future Improvements

Retrying a single failed stage in place, re-evaluating only its own dependents' eligibility rather than requiring an entire fresh run, could be layered on top of this same dependency graph architecture without changing its core scheduling guarantees. Dynamic, historical-duration-aware runner allocation, prioritizing runners for stages that many others transitively depend on, would further reduce total feedback time for the most structurally important stages in a given graph.

---

## 29. Follow-Up Questions

- How would you extend this design to support retrying a single failed stage in place without rerunning the entire pipeline?
- How would you detect an overly conservative dependency graph that is silently serializing stages which could actually run in parallel?
- How would you design secrets scoping for a stage triggered by an untrusted external pull request versus one triggered from a trusted, protected branch?

---

## 30. Final Architecture Diagram

![The complete system: a trigger flows through the pipeline orchestrator and dependency graph resolver into a shared build runner pool backed by an artifact and cache store, with a secrets and trust gate and monitoring watching the critical path closely](../images/design-ci-cd-pipeline/1785230560854-386854945.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of dependency-graph-based stage scheduling and fail-fast propagation, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a four-stage pipeline where build succeeds, two independent stages become eligible together, one of them fails while the other succeeds completely unaffected, and the final stage depending on both is correctly skipped rather than run.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Pipeline pipeline = new Pipeline();
        pipeline.defineStage("build", Collections.emptyList());
        pipeline.defineStage("test", Arrays.asList("build"));
        pipeline.defineStage("lint", Arrays.asList("build"));
        pipeline.defineStage("deploy", Arrays.asList("test", "lint"));

        System.out.println(pipeline.runStage("build", true));   // no dependencies, runs immediately, succeeds
        System.out.println(pipeline.runStage("test", false));   // build succeeded, test becomes eligible, but fails
        System.out.println(pipeline.runStage("lint", true));    // independent of test, also eligible, succeeds normally
        System.out.println(pipeline.runStage("deploy", true));  // depends on test AND lint, test failed, so skipped

        System.out.println("Final statuses: " + pipeline.describe());
    }
}

// A CI/CD pipeline: a stage only actually executes once every one of its
// declared dependencies has succeeded, independent stages are otherwise
// unaffected by each other, and a failed dependency causes a stage to be
// skipped rather than run at all.
class Pipeline {
    enum Status { SUCCESS, FAILED, SKIPPED }

    private final Map<String, List<String>> dependencies = new LinkedHashMap<>();
    private final Map<String, Status> results = new LinkedHashMap<>();

    void defineStage(String stageId, List<String> deps) {
        dependencies.put(stageId, deps);
    }

    String runStage(String stageId, boolean outcomeIfRun) {
        for (String dep : dependencies.get(stageId)) {
            if (results.get(dep) != Status.SUCCESS) {
                results.put(stageId, Status.SKIPPED);
                return stageId + ": SKIPPED (dependency " + dep + " did not succeed)";
            }
        }
        if (outcomeIfRun) {
            results.put(stageId, Status.SUCCESS);
            return stageId + ": SUCCESS";
        } else {
            results.put(stageId, Status.FAILED);
            return stageId + ": FAILED";
        }
    }

    String describe() {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, Status> e : results.entrySet()) {
            sb.append(e.getKey()).append("=").append(e.getValue()).append(" ");
        }
        return sb.toString().trim();
    }
}
```

**python**

```python
class Pipeline:
    # A CI/CD pipeline: a stage only actually executes once every one of its
    # declared dependencies has succeeded, independent stages are otherwise
    # unaffected by each other, and a failed dependency causes a stage to be
    # skipped rather than run at all.
    def __init__(self):
        self.dependencies = {}  # stageId -> [depIds]
        self.results = {}  # stageId -> "SUCCESS" | "FAILED" | "SKIPPED"

    def define_stage(self, stage_id, deps):
        self.dependencies[stage_id] = deps

    def run_stage(self, stage_id, outcome_if_run):
        for dep in self.dependencies[stage_id]:
            if self.results.get(dep) != "SUCCESS":
                self.results[stage_id] = "SKIPPED"
                return f"{stage_id}: SKIPPED (dependency {dep} did not succeed)"

        if outcome_if_run:
            self.results[stage_id] = "SUCCESS"
            return f"{stage_id}: SUCCESS"
        else:
            self.results[stage_id] = "FAILED"
            return f"{stage_id}: FAILED"

    def describe(self):
        return " ".join(f"{stage_id}={status}" for stage_id, status in self.results.items())


def main():
    pipeline = Pipeline()
    pipeline.define_stage("build", [])
    pipeline.define_stage("test", ["build"])
    pipeline.define_stage("lint", ["build"])
    pipeline.define_stage("deploy", ["test", "lint"])

    print(pipeline.run_stage("build", True))    # no dependencies, runs immediately, succeeds
    print(pipeline.run_stage("test", False))    # build succeeded, test becomes eligible, but fails
    print(pipeline.run_stage("lint", True))     # independent of test, also eligible, succeeds normally
    print(pipeline.run_stage("deploy", True))   # depends on test AND lint, test failed, so skipped

    print("Final statuses:", pipeline.describe())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
using namespace std;

// A CI/CD pipeline: a stage only actually executes once every one of its
// declared dependencies has succeeded, independent stages are otherwise
// unaffected by each other, and a failed dependency causes a stage to be
// skipped rather than run at all.
class Pipeline {
public:
    void defineStage(const string& stageId, const vector<string>& deps) {
        dependencies[stageId] = deps;
        stageOrder.push_back(stageId);
    }

    string runStage(const string& stageId, bool outcomeIfRun) {
        for (const auto& dep : dependencies[stageId]) {
            if (results.count(dep) == 0 || results[dep] != "SUCCESS") {
                results[stageId] = "SKIPPED";
                return stageId + ": SKIPPED (dependency " + dep + " did not succeed)";
            }
        }

        if (outcomeIfRun) {
            results[stageId] = "SUCCESS";
            return stageId + ": SUCCESS";
        } else {
            results[stageId] = "FAILED";
            return stageId + ": FAILED";
        }
    }

    string describe() {
        string result;
        for (const auto& stageId : stageOrder) {
            result += stageId + "=" + results[stageId] + " ";
        }
        if (!result.empty()) result.pop_back();
        return result;
    }

private:
    map<string, vector<string>> dependencies;
    map<string, string> results;
    vector<string> stageOrder;
};

int main() {
    Pipeline pipeline;
    pipeline.defineStage("build", {});
    pipeline.defineStage("test", {"build"});
    pipeline.defineStage("lint", {"build"});
    pipeline.defineStage("deploy", {"test", "lint"});

    cout << pipeline.runStage("build", true) << endl;   // no dependencies, runs immediately, succeeds
    cout << pipeline.runStage("test", false) << endl;   // build succeeded, test becomes eligible, but fails
    cout << pipeline.runStage("lint", true) << endl;    // independent of test, also eligible, succeeds normally
    cout << pipeline.runStage("deploy", true) << endl;  // depends on test AND lint, test failed, so skipped

    cout << "Final statuses: " << pipeline.describe() << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: dependency-graph-based stage scheduling that runs independent stages in parallel, paired with fail-fast propagation that skips only a failed stage's genuine dependents.
- Capacity: thousands of pipeline runs a day for a large organization, with a single run capable of fanning out into dozens of parallel-eligible stages.
- The core techniques: DAG-based eligibility scheduling and fail-fast dependent-skipping, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: pipeline definitions as small, cacheable configuration, per-run stage execution state, and a content-addressed build artifact and cache store.
- End-to-end workflows: a normal parallel execution flow and a fail-fast flow, both traced as sequence diagrams.
- Consistency: a strongly consistent per-run stage status, paired with an eventually consistent build artifact cache validity check.
- Trade-offs: dependency-graph scheduling with fail-fast propagation versus strictly sequential execution versus cancelling an entire run on any failure, compared directly on parallelism and failure blast radius.
