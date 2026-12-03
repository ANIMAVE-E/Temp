# Design LeetCode

*High Level Design Interview Practice › Specialized Systems*

Difficulty: **Medium** · Asked: **Medium** · Companies: HackerRank, CodeChef · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-leetcode

## 1. Problem Statement

Design an online coding judge, the system behind a platform like LeetCode, that accepts a user's arbitrary, untrusted source code for a given problem, runs it safely against a set of test cases, and returns a verdict, accepted, wrong answer, or one of several failure modes. Every prior design in this project coordinated trusted, internal services. This one is fundamentally different: its core input is arbitrary code written by an unknown, unvetted stranger, and that code must be executed at all, safely, without ever being allowed to affect the host machine, another user's submission, or the platform itself.The technique that makes this safe is strict sandbox isolation, no network access, a restricted filesystem, and hard, enforced CPU-time and memory ceilings, so that whatever the submitted code actually tries to do, the damage it can cause is always contained to its own single, disposable sandbox.

---

## 2. Functional Requirements

A user should be able to submit source code in one of several supported languages for a specific problem. The system should compile the code if needed and run it against every one of that problem's test cases. A clear verdict should be returned, accepted if every test case passes, or the specific failure reason, wrong answer, time limit exceeded, memory limit exceeded, runtime error, or compile error, and at which test case it first occurred. During a live contest, verdicts should feed a leaderboard ranking participants by problems solved and time taken.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first is what makes this design fundamentally unlike every other one in this project.

![Strong sandbox isolation, deterministic and fair judging, massively parallel judging, low judging latency, and resistance to malicious code](../images/design-leetcode/1785229714016-524622463.png)

Strong sandbox isolation means untrusted, arbitrary code must never be able to affect the host machine or any other user's submission, no matter what it tries to do. Deterministic and fair judging means the exact same submission must always receive the exact same verdict, since a nondeterministic judge would be a fundamentally broken one. Massively parallel judging means millions of independent submissions can be judged with zero coordination needed between them, the opposite constraint from the stock exchange design's per-symbol serialization. Low judging latency means a submitter expects a verdict back within a few seconds under normal load. And resistance to malicious code means code that deliberately tries to exhaust resources, reach the network, or escape its sandbox must be safely contained every single time.

---

## 4. Clarifying Questions

- Which languages need to be supported, and does each need its own compile step before execution?
- Should judging stop at the first failing test case, or run every test case for partial-credit scoring?
- Is live-contest leaderboard ranking in scope, or is this purely a practice-mode judge?
- What are typical time and memory limits per problem, and can they vary by problem?
- Should a resubmission of identical code against the same problem be judged again, or can a cached verdict be reused?

---

## 5. Assumptions & Constraints

This design assumes judging stops at the first failing test case, matching how most real coding judges operate, rather than scoring partial credit across every test case. Each problem defines its own time and memory limits, enforced identically regardless of submission language. Sandbox isolation is assumed to be provided by a container or equivalent OS-level isolation mechanism, with no network access and a restricted, read-only filesystem beyond the submission's own working directory, covered further in section 21.

---

## 6. Capacity Estimation

A large coding platform might judge hundreds of thousands of submissions per day in steady state, spiking to tens of thousands per minute during a popular live contest. Because every submission judges entirely independently, with no shared state between them, this workload is embarrassingly parallel, unlike almost every other design in this project. A typical verdict is expected back within a few seconds of submission, dominated by actual execution time against test cases rather than queueing delay, as long as the sandbox worker pool keeps pace with submission volume.

![Hundreds of thousands of submissions judged per day, spiking to tens of thousands per minute during a live contest, every submission judged completely independently, and a typical verdict returning within a few seconds](../images/design-leetcode/1785229715638-412617094.png)

---

## 7. High-Level Architecture

A submission enters through the submission API and is placed on a queue, from which a scheduler assigns it to an available sandbox drawn from a warm pool. The sandbox compiles the code if needed and runs it against every test case in isolation, reporting each test case's output, execution time, and memory usage to the judge, which determines the final verdict and, for a live contest, updates the leaderboard.

![A submission is queued and assigned to a warm, isolated sandbox, which runs it against every test case; the judge turns the sandbox's results into a verdict, stored and, for contests, reflected on the leaderboard](../images/design-leetcode/1785396015436-229201520.png)

### 7.1 Sandbox Isolation

Every submission runs inside its own isolated sandbox, with no network access, a restricted filesystem, and a strict, enforced ceiling on CPU time and memory. Code that exceeds a limit or attempts something forbidden is simply killed, with the damage contained entirely to that one disposable sandbox.

![Untrusted code runs inside an isolated sandbox with no network access and hard resource ceilings; anything that exceeds a limit or attempts a forbidden action is killed, contained entirely within that one sandbox](../images/design-leetcode/1785229718872-568700589.png)

### 7.2 Verdict Logic

For each test case, the judge checks, in order, whether the submission failed to compile or crashed, whether it exceeded its time limit, whether it exceeded its memory limit, and only then whether its actual output matches the expected output. The first check that fails determines that test case's outcome, and judging stops there rather than continuing to later test cases.

![Each test case is checked in order for a crash or compile failure, then a time limit violation, then a memory limit violation, and only then an output mismatch, with the first failure determining the verdict](../images/design-leetcode/1785396015437-294227269.png)

### 7.3 Warm Sandbox Pools

Starting a fresh, fully isolated sandbox from scratch for every single submission would be slow enough that startup cost alone could dominate total judging time. Instead, a pool of already-initialized sandboxes sits ready, and a submission is assigned whichever one is currently free, reset to a clean state after each use.

![A cold sandbox started from scratch for every submission is slow, dominated by startup cost; a pool of pre-warmed, reset-after-use sandboxes lets a submission start judging almost immediately](../images/design-leetcode/1785229722210-198185033.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Submission API | Accepts a user's code submission for a given problem | A single, validated entry point for every submission | Scales horizontally, stateless |
| Submission Queue | Holds submissions waiting for an available sandbox worker | Absorbs bursts, such as a live contest's submission surge, without dropping any submission | Scales with submission volume |
| Sandbox Scheduler | Assigns queued submissions to available sandboxes from the warm pool | Someone has to match waiting work to available capacity | Scales with worker pool size |
| Isolated Sandbox | Compiles and runs one submission's code against test cases under strict resource limits | This is where untrusted code is actually, safely executed | Scales horizontally, one disposable instance per submission |
| Judge | Applies verdict logic to a sandbox's per-test-case results | Turns raw execution results into a clear, deterministic verdict | Stateless, scales with submission volume |
| Contest Leaderboard | Ranks live-contest participants by problems solved and time taken | A live contest needs real-time standings, not just individual verdicts | Read-heavy, updated as new verdicts arrive |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /problems/:problemId/submit | POST | Submit source code for a problem, in a given language |
| /submissions/:submissionId | GET | Fetch a submission's current status and verdict |
| /contests/:contestId/leaderboard | GET | Fetch the current live-contest standings |

A submission is judged asynchronously, the submit call returns immediately with a pending submission id, and the client polls or subscribes for the eventual verdict, since judging genuinely takes real, variable time to run.

---

## 10. Database Design

![Problem, defining its own time and memory limits, TestCase, and Submission, recording the eventual verdict for a given user's attempt](../images/design-leetcode/1785229723782-651214210.png)

Each Problem's own timeLimitMillis and memoryLimitMb columns are what the judge's verdict logic reads for every submission against that problem, letting different problems reasonably have very different resource budgets.

---

## 11. Data Modeling Decisions

Test case inputs and expected outputs are stored separately from the submission itself, since many submissions are judged against the exact same, unchanging set of test cases for a given problem. A submission's per-test-case results, output produced, time used, memory used, are kept alongside its final verdict, both for debugging a disputed verdict and for showing a user exactly where their submission failed.

---

## 12. High-Level Data Flow

### 12.1 Submit Flow

![A submission is queued, assigned to an available sandbox, run against every test case in isolation, and judged into a final verdict](../images/design-leetcode/1785229725235-485880483.png)

### 12.2 Worker Crash Flow

![A sandbox worker crashing mid-judge is detected by a missing acknowledgment, and the same submission is safely re-assigned to a healthy worker rather than being lost](../images/design-leetcode/1785229726863-471180395.png)

---

## 13. Detailed Workflows

The happy path is the submit flow above, an available sandbox runs the submission cleanly against every test case, and the judge returns accepted. The workflow worth walking through separately is a sandbox worker crashing partway through judging, perhaps due to a submission that genuinely destabilizes its own sandbox. Because the queue only removes a submission once its assigned worker acknowledges completion, a crash before that acknowledgment simply leaves the submission eligible for redelivery, and a different, healthy sandbox worker picks it up and judges it correctly, with the user seeing only a slightly delayed verdict rather than a lost submission.

---

## 14. Caching Strategy

![A sandbox judging a submission for a given problem reuses that problem's already-cached test cases rather than refetching them for every single submission](../images/design-leetcode/1785229728510-106973186.png)

Test cases for a popular problem are read by an enormous number of submissions and change only when the problem itself is edited, making them an easy, high-value caching target directly on each sandbox worker.

---

## 15. Message Queues & Async Processing

![The submission API places new submissions on a roughly FIFO queue, consumed by a pool of sandbox workers that acknowledge each submission once fully judged](../images/design-leetcode/1785229730108-994736864.png)

Queuing submissions, rather than judging them synchronously within the API request itself, is what lets a live contest's submission surge be absorbed smoothly rather than overwhelming the API layer directly.

---

## 16. Load Balancing Strategy

![An incoming submission is assigned to whichever sandbox worker is currently free, with no need to route by problem, user, or any other key](../images/design-leetcode/1785396015434-242258164.png)

This is the loosest load-balancing rule anywhere in this project, since submissions share no state with each other at all, any available worker is exactly as good as any other for handling the next one.

---

## 17. Scaling Strategy

![A growing submission queue backlog triggers adding more sandbox worker instances](../images/design-leetcode/1785396015433-992853677.png)

Because judging is embarrassingly parallel, scaling out is simply a matter of adding more sandbox workers behind the queue, with no coordination overhead between them at all, a sharp contrast to the stock exchange design's structurally unparallelizable per-symbol matching engine.

---

## 18. Database Scaling

Problems and their test cases are read far more often than written, and replicate easily across sandbox workers as a caching layer. Submissions themselves scale as a large, append-heavy, user-partitioned store, since a user's own submission history is the most common access pattern against it.

---

## 19. Consistency & Availability

![A submission's judged verdict is deterministic, the exact same submission always yields the exact same verdict; a live contest's displayed leaderboard ranking is eventually consistent, with a brief delay before a new verdict updates it](../images/design-leetcode/1785229734695-531527188.png)

This split lets the judge itself stay strict and exact, since a nondeterministic verdict would be genuinely unacceptable, while still allowing the leaderboard, a read-heavy, display-oriented view built from many verdicts, a small, ordinary amount of update lag.

---

## 20. Reliability & Fault Tolerance

![A sandbox worker that crashes mid-judge causes its submission to be safely re-queued rather than lost, and a different, healthy worker completes the judging](../images/design-leetcode/1785229736274-394640895.png)

Because every sandbox is disposable and every submission is judged independently, a crashed worker is a routine, cheaply recoverable event, exactly the kind of fault tolerance that a stateless, embarrassingly parallel workload makes easy to provide.

---

## 21. Security Considerations

![Submitted code attempting to reach the network, touch the filesystem, or exhaust host resources is contained by the sandbox's isolation; an actual escape from that isolation would be a critical security failure](../images/design-leetcode/1785229737960-214562399.png)

Sandbox escape resistance is this design's defining, unique security concern, distinct from every other category's concerns in this project, since the adversarial input here is not a spoofed request or a manipulated signal, it is arbitrary, executable code, which makes the isolation boundary itself, not any application-level validation, the single most safety-critical part of the entire system.

---

## 22. Monitoring & Observability

Submission queue depth and average time-to-verdict are the clearest signals of whether the sandbox worker pool is keeping pace with demand, especially critical to watch closely during a live contest's submission surge. Sandbox resource-limit violation rates, and any signal resembling an attempted sandbox escape, are worth alerting on immediately given how safety-critical the isolation boundary is.

---

## 23. Bottlenecks & Single Points of Failure

![A live contest's submission surge far exceeding steady-state judging rate, cold sandbox startup latency if the warm pool runs dry, and a single pathological submission consuming a sandbox until its time limit kills it](../images/design-leetcode/1785229739500-152999217.png)

The second of these, a warm pool running dry under an unexpected surge, is mitigated by sizing the pool with real headroom above typical peak, and by scaling out additional sandbox workers, per section 17, well before the pool is ever fully exhausted.

---

## 24. Trade-Offs

| Approach | Isolation strength | Startup latency per submission | Where it breaks down |
|---|---|---|---|
| Fresh container per submission, no warm pool | Strong | High, dominated by cold start | Startup cost alone can exceed the actual judging time for a simple submission |
| Warm, pre-initialized sandbox pool | Strong, reset between uses | Low, a submission starts almost immediately | The pool itself needs headroom sized for real peak demand |
| Shared process, no real sandboxing at all | None | Lowest | Unacceptable, one submission's bug or malice can directly affect every other submission and the host itself |

> A warm sandbox pool is the right default because it keeps the strong isolation a coding judge fundamentally cannot compromise on, while removing the one real cost that isolation would otherwise impose on every single submission's latency.

---

## 25. Cost Optimization

The warm sandbox pool itself is the largest latency-driven cost optimization here, avoiding a full cold start for the overwhelming majority of submissions. Caching problem test cases directly on sandbox workers avoids refetching the same, unchanging data for every one of a popular problem's many submissions.

---

## 26. Edge Cases

- A submission contains an intentional infinite loop, correctly killed once it exceeds its time limit rather than hanging its sandbox indefinitely.
- A submission attempts to read or write outside its own sandboxed working directory, correctly blocked by the sandbox's filesystem restrictions.
- A submission passes every test case but uses meaningfully more memory than the limit allows on the very last test case, correctly judged memory limit exceeded rather than accepted.
- A sandbox worker crashes mid-judge due to the submission itself destabilizing it, correctly resulting in a safe re-queue and re-judge rather than a lost or duplicated verdict.

---

## 27. Production Considerations

Rolling out a change to sandbox isolation configuration demands extremely careful testing against genuinely adversarial submissions, not just ordinary correct or incorrect code, since a regression here is a real security exposure, not merely a functional bug. Adding support for a new programming language needs its own dedicated sandbox image and resource-limit calibration, since different languages have meaningfully different baseline memory and startup characteristics.

---

## 28. Future Improvements

Partial-credit scoring, running every test case rather than stopping at the first failure, would suit certain contest formats better than this design's current stop-at-first-failure approach. A code similarity checker, run separately from judging itself, would help detect plagiarism between two suspiciously similar accepted submissions in a competitive contest setting.

---

## 29. Follow-Up Questions

- How would you size a warm sandbox pool to handle a live contest's submission surge without either wasting idle capacity or running dry?
- How would you detect and respond to a submission that appears to be attempting a sandbox escape?
- How would you extend this design to support partial-credit scoring across all test cases instead of stopping at the first failure?

---

## 30. Final Architecture Diagram

![The complete system: a queued submission is judged inside a warm, isolated sandbox against every test case, with the judge producing a verdict that is stored and, for live contests, reflected on the leaderboard, all watched by monitoring](../images/design-leetcode/1785396015435-421149785.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the judge's verdict logic, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating an accepted submission, a wrong answer stopping at the failing test case, a time limit exceeded verdict, and a memory limit exceeded verdict, given each test case's sandboxed execution result.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        long timeLimitMillis = 1000;
        long memoryLimitMb = 256;

        List<TestCase> testCases = Arrays.asList(
            new TestCase("[2,7,11,15], target=9", "[0,1]"),
            new TestCase("[3,2,4], target=6", "[1,2]"),
            new TestCase("[3,3], target=6", "[0,1]")
        );

        Judge judge = new Judge(timeLimitMillis, memoryLimitMb);

        // Submission A: correct output on every test case, well within resource limits.
        List<ExecutionResult> resultsA = Arrays.asList(
            new ExecutionResult("[0,1]", 200, 20, false),
            new ExecutionResult("[1,2]", 210, 20, false),
            new ExecutionResult("[0,1]", 190, 20, false)
        );
        System.out.println("Submission A: " + judge.evaluate(testCases, resultsA));

        // Submission B: wrong output on the second test case; judging should stop there.
        List<ExecutionResult> resultsB = Arrays.asList(
            new ExecutionResult("[0,1]", 200, 20, false),
            new ExecutionResult("[1,3]", 210, 20, false),
            new ExecutionResult("[0,1]", 190, 20, false)
        );
        System.out.println("Submission B: " + judge.evaluate(testCases, resultsB));

        // Submission C: exceeds the time limit on the very first test case.
        List<ExecutionResult> resultsC = Arrays.asList(
            new ExecutionResult("[0,1]", 1500, 20, false),
            new ExecutionResult("[1,2]", 210, 20, false),
            new ExecutionResult("[0,1]", 190, 20, false)
        );
        System.out.println("Submission C: " + judge.evaluate(testCases, resultsC));

        // Submission D: exceeds the memory limit on the first test case.
        List<ExecutionResult> resultsD = Arrays.asList(
            new ExecutionResult("[0,1]", 200, 300, false),
            new ExecutionResult("[1,2]", 210, 20, false),
            new ExecutionResult("[0,1]", 190, 20, false)
        );
        System.out.println("Submission D: " + judge.evaluate(testCases, resultsD));
    }
}

// One test case: the input description (for display) and its expected output.
class TestCase {
    String input;
    String expectedOutput;

    TestCase(String input, String expectedOutput) {
        this.input = input;
        this.expectedOutput = expectedOutput;
    }
}

// What a sandbox reported for one test case's execution: the actual output
// produced, time and memory used, and whether it crashed outright.
class ExecutionResult {
    String actualOutput;
    long timeUsedMillis;
    long memoryUsedMb;
    boolean crashed;

    ExecutionResult(String actualOutput, long timeUsedMillis, long memoryUsedMb, boolean crashed) {
        this.actualOutput = actualOutput;
        this.timeUsedMillis = timeUsedMillis;
        this.memoryUsedMb = memoryUsedMb;
        this.crashed = crashed;
    }
}

// Applies verdict logic to a sandbox's reported results: checks each test case
// in order for a crash, then a time limit violation, then a memory limit
// violation, and only then an output mismatch, stopping at the first failure.
class Judge {
    private final long timeLimitMillis;
    private final long memoryLimitMb;

    Judge(long timeLimitMillis, long memoryLimitMb) {
        this.timeLimitMillis = timeLimitMillis;
        this.memoryLimitMb = memoryLimitMb;
    }

    String evaluate(List<TestCase> testCases, List<ExecutionResult> results) {
        for (int i = 0; i < testCases.size(); i++) {
            TestCase testCase = testCases.get(i);
            ExecutionResult result = results.get(i);
            int caseNumber = i + 1; // 1-indexed, for a human-readable verdict message

            if (result.crashed) {
                return "RUNTIME_ERROR at test case " + caseNumber;
            }
            if (result.timeUsedMillis > timeLimitMillis) {
                return "TIME_LIMIT_EXCEEDED at test case " + caseNumber;
            }
            if (result.memoryUsedMb > memoryLimitMb) {
                return "MEMORY_LIMIT_EXCEEDED at test case " + caseNumber;
            }
            if (!result.actualOutput.equals(testCase.expectedOutput)) {
                return "WRONG_ANSWER at test case " + caseNumber;
            }
        }
        return "ACCEPTED"; // every test case passed every check
    }
}
```

**python**

```python
TIME_LIMIT_MILLIS = 1000
MEMORY_LIMIT_MB = 256


class TestCase:
    # One test case: the input description (for display) and its expected output.
    def __init__(self, input_description, expected_output):
        self.input_description = input_description
        self.expected_output = expected_output


class ExecutionResult:
    # What a sandbox reported for one test case's execution: the actual output
    # produced, time and memory used, and whether it crashed outright.
    def __init__(self, actual_output, time_used_millis, memory_used_mb, crashed):
        self.actual_output = actual_output
        self.time_used_millis = time_used_millis
        self.memory_used_mb = memory_used_mb
        self.crashed = crashed


class Judge:
    # Applies verdict logic to a sandbox's reported results: checks each test
    # case in order for a crash, then a time limit violation, then a memory
    # limit violation, and only then an output mismatch, stopping at the first failure.
    def __init__(self, time_limit_millis, memory_limit_mb):
        self.time_limit_millis = time_limit_millis
        self.memory_limit_mb = memory_limit_mb

    def evaluate(self, test_cases, results):
        for i, (test_case, result) in enumerate(zip(test_cases, results)):
            case_number = i + 1  # 1-indexed, for a human-readable verdict message

            if result.crashed:
                return f"RUNTIME_ERROR at test case {case_number}"
            if result.time_used_millis > self.time_limit_millis:
                return f"TIME_LIMIT_EXCEEDED at test case {case_number}"
            if result.memory_used_mb > self.memory_limit_mb:
                return f"MEMORY_LIMIT_EXCEEDED at test case {case_number}"
            if result.actual_output != test_case.expected_output:
                return f"WRONG_ANSWER at test case {case_number}"

        return "ACCEPTED"  # every test case passed every check


def main():
    test_cases = [
        TestCase("[2,7,11,15], target=9", "[0,1]"),
        TestCase("[3,2,4], target=6", "[1,2]"),
        TestCase("[3,3], target=6", "[0,1]"),
    ]

    judge = Judge(TIME_LIMIT_MILLIS, MEMORY_LIMIT_MB)

    # Submission A: correct output on every test case, well within resource limits.
    results_a = [
        ExecutionResult("[0,1]", 200, 20, False),
        ExecutionResult("[1,2]", 210, 20, False),
        ExecutionResult("[0,1]", 190, 20, False),
    ]
    print("Submission A:", judge.evaluate(test_cases, results_a))

    # Submission B: wrong output on the second test case; judging should stop there.
    results_b = [
        ExecutionResult("[0,1]", 200, 20, False),
        ExecutionResult("[1,3]", 210, 20, False),
        ExecutionResult("[0,1]", 190, 20, False),
    ]
    print("Submission B:", judge.evaluate(test_cases, results_b))

    # Submission C: exceeds the time limit on the very first test case.
    results_c = [
        ExecutionResult("[0,1]", 1500, 20, False),
        ExecutionResult("[1,2]", 210, 20, False),
        ExecutionResult("[0,1]", 190, 20, False),
    ]
    print("Submission C:", judge.evaluate(test_cases, results_c))

    # Submission D: exceeds the memory limit on the first test case.
    results_d = [
        ExecutionResult("[0,1]", 200, 300, False),
        ExecutionResult("[1,2]", 210, 20, False),
        ExecutionResult("[0,1]", 190, 20, False),
    ]
    print("Submission D:", judge.evaluate(test_cases, results_d))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

// One test case: the input description (for display) and its expected output.
struct TestCase {
    string inputDescription;
    string expectedOutput;
};

// What a sandbox reported for one test case's execution: the actual output
// produced, time and memory used, and whether it crashed outright.
struct ExecutionResult {
    string actualOutput;
    long timeUsedMillis;
    long memoryUsedMb;
    bool crashed;
};

// Applies verdict logic to a sandbox's reported results: checks each test case
// in order for a crash, then a time limit violation, then a memory limit
// violation, and only then an output mismatch, stopping at the first failure.
class Judge {
public:
    Judge(long timeLimitMillis, long memoryLimitMb)
        : timeLimitMillis(timeLimitMillis), memoryLimitMb(memoryLimitMb) {}

    string evaluate(const vector<TestCase>& testCases, const vector<ExecutionResult>& results) {
        for (size_t i = 0; i < testCases.size(); i++) {
            const TestCase& testCase = testCases[i];
            const ExecutionResult& result = results[i];
            int caseNumber = static_cast<int>(i) + 1; // 1-indexed, for a human-readable verdict message

            if (result.crashed) {
                return "RUNTIME_ERROR at test case " + to_string(caseNumber);
            }
            if (result.timeUsedMillis > timeLimitMillis) {
                return "TIME_LIMIT_EXCEEDED at test case " + to_string(caseNumber);
            }
            if (result.memoryUsedMb > memoryLimitMb) {
                return "MEMORY_LIMIT_EXCEEDED at test case " + to_string(caseNumber);
            }
            if (result.actualOutput != testCase.expectedOutput) {
                return "WRONG_ANSWER at test case " + to_string(caseNumber);
            }
        }
        return "ACCEPTED"; // every test case passed every check
    }

private:
    long timeLimitMillis;
    long memoryLimitMb;
};

int main() {
    long timeLimitMillis = 1000;
    long memoryLimitMb = 256;

    vector<TestCase> testCases = {
        {"[2,7,11,15], target=9", "[0,1]"},
        {"[3,2,4], target=6", "[1,2]"},
        {"[3,3], target=6", "[0,1]"}
    };

    Judge judge(timeLimitMillis, memoryLimitMb);

    // Submission A: correct output on every test case, well within resource limits.
    vector<ExecutionResult> resultsA = {
        {"[0,1]", 200, 20, false},
        {"[1,2]", 210, 20, false},
        {"[0,1]", 190, 20, false}
    };
    cout << "Submission A: " << judge.evaluate(testCases, resultsA) << endl;

    // Submission B: wrong output on the second test case; judging should stop there.
    vector<ExecutionResult> resultsB = {
        {"[0,1]", 200, 20, false},
        {"[1,3]", 210, 20, false},
        {"[0,1]", 190, 20, false}
    };
    cout << "Submission B: " << judge.evaluate(testCases, resultsB) << endl;

    // Submission C: exceeds the time limit on the very first test case.
    vector<ExecutionResult> resultsC = {
        {"[0,1]", 1500, 20, false},
        {"[1,2]", 210, 20, false},
        {"[0,1]", 190, 20, false}
    };
    cout << "Submission C: " << judge.evaluate(testCases, resultsC) << endl;

    // Submission D: exceeds the memory limit on the first test case.
    vector<ExecutionResult> resultsD = {
        {"[0,1]", 200, 300, false},
        {"[1,2]", 210, 20, false},
        {"[0,1]", 190, 20, false}
    };
    cout << "Submission D: " << judge.evaluate(testCases, resultsD) << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: submissions queued to a warm pool of isolated sandboxes, judged against test cases with strict resource limits, feeding a submission store and, for live contests, a leaderboard.
- Capacity: hundreds of thousands of submissions judged per day, spiking to tens of thousands per minute during a live contest, judged in a fully embarrassingly parallel way.
- The core techniques: strict sandbox isolation for untrusted code, and ordered verdict logic (crash, then time limit, then memory limit, then output match), both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a problem and test case store read far more than written, alongside an append-heavy, user-partitioned submission store.
- End-to-end workflows: a normal submit-and-judge flow and a worker-crash re-queue flow, both traced as sequence diagrams.
- Consistency: a deterministic, exact verdict for every submission, paired with an eventually consistent live-contest leaderboard.
- Trade-offs: a fresh container per submission versus a warm sandbox pool versus no real sandboxing at all, compared directly on isolation strength and startup latency.
