# Root Cause Analysis (RCA)

*SRE › Incident Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-root-cause-analysis-rca

Ruhi was an SRE at an edtech company in Hyderabad that ran live evening classes for engineering entrance students. Every weekday around 7 PM, about 40,000 students joined at once. For three weeks in a row, the `class-api` service kept falling over right at that moment. Video froze, chat stopped and roughly 9,000 students were thrown out of their class each time. Parents called support, and two coaching partners threatened to move to a competitor.

The on call engineers did what tired people do. They restarted the pods, things recovered in about 12 minutes, and the incident ticket said *Root cause: high traffic at 7 PM*. It happened six times in three weeks. Nobody could explain why traffic that the service had handled for a year was suddenly too much.

Ruhi's manager gave a simple instruction: no more restarts without an answer. This lesson follows how Ruhi found the real answer, using the method SREs call **root cause analysis**, or RCA.

![Map of this topic. At the top is Root Cause Analysis, pointing to six parts. What RCA is, going from symptom to real cause. Cause vocabulary, five terms to agree on. Gathering evidence with kubectl, helm and logs. Five whys, one chain of questions. Fishbone and verify, Ruhi's 7 PM crashes. And interview questions, what they really ask.](../images/sre-root-cause-analysis-rca/1796025366119-578617202.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Root Cause Analysis Is

> 💡 **In one line**
> 
> Root cause analysis is a structured investigation that traces an incident from its visible symptom back to the underlying system conditions that allowed it, so the fix stops it from happening again instead of just ending this one occurrence.

"High traffic" was not a root cause. It was a condition that had always existed. A real root cause answers a sharper question: *what changed, or what was missing, that turned normal traffic into an outage?* If fixing the thing you found would not have prevented the incident, you have not found the root cause yet.

RCA is the engine inside a postmortem. The postmortem is the document and the meeting. RCA is the thinking that fills its causes section with something better than a guess.

> **Note**
> 
> In complex systems there is rarely a single root cause. Most incidents need several conditions to line up. Good teams write "root cause and contributing factors" and fix more than one of them.

---

## 2. The Vocabulary of Causes

Teams waste whole meetings because people mean different things by "cause". Agree on these words first.

| Term | Meaning | In Ruhi's incident |
|---|---|---|
| Symptom | What users or monitoring saw | Classes froze, 5xx errors from class-api |
| Trigger | The event that started the failure | Evening traffic peak at 7 PM |
| Proximate cause | The direct technical reason | Pods killed by the kernel for using too much memory |
| Root cause | The underlying condition that made failure likely | JVM heap size not tied to the container memory limit |
| Contributing factor | Something that made it worse or slower to fix | No memory alert, and staging never sees evening load |

Restarting pods treated the symptom. Blaming traffic named the trigger. Neither would ever stop the next outage.

---

## 3. The RCA Process

![A top to bottom flow of five boxes. Define the problem: what happened, when and how many users. Gather evidence: logs, metrics and change history. Build the causal chain with five whys and a fishbone diagram, highlighted in yellow. Verify the cause: reproduce it and test the fix. And finally, in black, fix and confirm that the problem stays gone.](../images/sre-root-cause-analysis-rca/1796025366863-640762569.png)

*Evidence comes before theories, and verification comes before the fix is called done.*

1. **Define the problem precisely:** class-api returned 5xx errors from 19:02 to 19:14 IST on six weekdays, about 9,000 students affected each time.
2. **Gather evidence** before forming opinions: pod status, kernel logs, metrics and change history.
3. **Build the causal chain** with five whys, and use a fishbone diagram to make sure no category is ignored.
4. **Verify** by reproducing the failure and showing the fix removes it.
5. **Fix and confirm** in production, then watch the next few peaks.

---

## 4. Gathering Evidence

Ruhi started with the pods themselves. The outputs below are from the team's Amazon EKS cluster; your names and numbers will differ.

#### How did the pods die?

```bash
kubectl get pods -n prod -l app=class-api
kubectl describe pod class-api-7d9c6b5f8-2xkqp -n prod | grep -A 16 "State:"
```

*The restart count tells you it keeps happening. `describe` tells you why the last container stopped.*

```plaintext
NAME                        READY   STATUS    RESTARTS      AGE
class-api-7d9c6b5f8-2xkqp   1/1     Running   3 (21m ago)   9h
class-api-7d9c6b5f8-8hd4w   1/1     Running   3 (21m ago)   9h
class-api-7d9c6b5f8-qm7tz   1/1     Running   2 (20m ago)   9h

    State:          Running
      Started:      Tue, 18 Nov 2026 19:03:11 +0530
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Tue, 18 Nov 2026 18:40:02 +0530
      Finished:     Tue, 18 Nov 2026 19:02:58 +0530
    Ready:          True
    Restart Count:  3
    Limits:
      cpu:     1
      memory:  1Gi
    Requests:
      cpu:      500m
      memory:   1Gi
```

`OOMKilled` with exit code 137 (128 plus signal 9, SIGKILL) means the Linux kernel killed the process because the container went over its memory limit. That moves the question from "traffic" to "memory".

#### What did the kernel see?

On the worker node, reached through AWS Systems Manager Session Manager, the kernel log confirmed it:

```bash
sudo journalctl -k --since "2026-11-18 19:00" --until "2026-11-18 19:05" | grep -i "out of memory"
```

```plaintext
Nov 18 19:02:58 ip-10-0-2-41 kernel: Memory cgroup out of memory: Killed process 48213 (java) total-vm:3712444kB, anon-rss:1027104kB, file-rss:19212kB, shmem-rss:0kB, UID:1001 pgtables:2624kB oom_score_adj:936
```

About 1,022 MiB resident when killed, right at the 1,024 MiB limit. Java was using more than the heap alone, because thread stacks, metaspace, code cache and network buffers all live outside the heap.

#### What changed?

The service had been fine for a year, so the next question was what had changed around three weeks earlier. Helm keeps a history of every release:

```bash
helm history class-api -n prod --max 3
diff <(helm get values class-api -n prod --revision 57) <(helm get values class-api -n prod --revision 58)
```

*`helm get values --revision` prints the values used for an older release, so a diff shows exactly what changed.*

```plaintext
REVISION  UPDATED                   STATUS      CHART            APP VERSION  DESCRIPTION
57        Wed Oct 29 16:20:11 2026  superseded  class-api-3.4.0  2.18.1       Upgrade complete
58        Thu Oct 30 11:05:47 2026  superseded  class-api-3.4.1  2.18.1       Upgrade complete
59        Mon Nov 17 15:42:09 2026  deployed    class-api-3.4.1  2.19.0       Upgrade complete

14c14
<     memory: 2Gi
---
>     memory: 1Gi
```

Revision 58, on 30 October, cut the memory limit from 2 GiB to 1 GiB. The first 7 PM crash was on 31 October. Change analysis like this, asking *what is different between when it worked and when it failed*, solves a large share of incidents on its own.

---

## 5. Five Whys: Following One Chain

Five whys means asking "why?" repeatedly, where each answer becomes the next question, until you reach something the team can change in its system or process. Five is a guide, not a rule. Stop when the answer is actionable and systemic.

![The five whys chain in two rows. Top row from left to right: Why 1, the pods restarted. Why 2, the OOM killer killed java. Why 3, the heap equals the limit. Bottom row: Why 4, highlighted in yellow, a cost PR cut the limits, leading to the black root cause box: no check between heap size and limit.](../images/sre-root-cause-analysis-rca/1796025367605-301765738.png)

*Each answer is backed by evidence from the previous section, not by opinion.*

```plaintext
Problem: class-api failed for 12 minutes at 19:02 IST, 9,000 students dropped

Why 1: Why did requests fail?
       All three pods restarted at the same time (kubectl get pods)
Why 2: Why did they restart?
       The kernel OOM killed java at the 1 GiB limit (describe, journalctl)
Why 3: Why did java exceed 1 GiB?
       JAVA_OPTS sets -Xmx1g, so heap alone can fill the limit,
       and off heap memory pushes it over at peak load
Why 4: Why was the limit 1 GiB with a 1 GiB heap?
       A cost saving PR on 30 Oct cut limits on 30 services
       without checking JVM settings (helm history and diff)
Why 5: Why was that not caught?
       No check links heap size to the limit, staging never sees
       evening load, and no alert fires near the memory limit
```

Notice where the chain stopped. It did not end at "the engineer who raised the cost PR made a mistake". That person was asked by finance to cut the AWS bill by 20% and did it the way the process allowed. The systemic causes are the missing guard rails.

---

## 6. Fishbone Diagrams: Checking Every Category

Five whys follows one path, which is its weakness. A fishbone, or Ishikawa, diagram puts the problem at the head and lists possible causes under fixed categories, so the team does not tunnel into the first theory. Ruhi ran it as a table on a shared screen in 20 minutes.

| Category | Candidate cause | Evidence | Verdict |
|---|---|---|---|
| Code | Memory leak in release 2.19.0 | Crashes began 17 days before 2.19.0 | Ruled out |
| Configuration | Memory limit cut to 1 GiB, heap still 1 GiB | helm diff, OOMKilled at about 1,022 MiB | Root cause |
| Infrastructure | Noisy neighbour on the node | Crashes on three different nodes | Ruled out |
| Traffic | Unusual spike or bot traffic | Peak same as last month, about 40,000 | Trigger only |
| Monitoring | No alert on memory near limit | Alert rules had CPU only | Contributing |
| Process | Limit changes not reviewed against JVM flags | Cost PR approved with one review | Contributing |

The fishbone showed the two theories other engineers had been arguing for, a memory leak and a bad node, were wrong. That saved days of chasing them.

---

## 7. Verifying and Fixing

A cause is only confirmed when you can switch the failure on and off. Ruhi ran a load test in staging at 40,000 simulated users with the 1 GiB limit and saw `OOMKilled` within 6 minutes. Then the fix went in, and the same test ran for an hour with no restarts.

The fix tied the heap to the container limit instead of a fixed number. `-XX:MaxRAMPercentage` tells the JVM to size its heap as a share of the memory the container is allowed, leaving room for off heap memory.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: class-api
  namespace: prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: class-api
  template:
    metadata:
      labels:
        app: class-api
    spec:
      containers:
        - name: class-api
          image: registry.example.com/class-api:2.19.0
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=70.0"
          resources:
            requests:
              cpu: 500m
              memory: 1536Mi
            limits:
              cpu: "1"
              memory: 1536Mi
```

*The heap can now use at most about 1,075 MiB of the 1,536 MiB limit, leaving about 460 MiB for everything outside the heap.*

For the contributing factor, an alert now fires before the kernel steps in:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: memory-near-limit
  namespace: monitoring
spec:
  groups:
    - name: memory
      rules:
        - alert: ContainerMemoryNearLimit
          expr: |
            max by (namespace, pod, container) (container_memory_working_set_bytes{container!=""})
              / max by (namespace, pod, container) (kube_pod_container_resource_limits{resource="memory"})
              > 0.9
          for: 5m
          labels:
            severity: warning
          annotations:
            summary: "{{ $labels.pod }} is above 90% of its memory limit"
```

*A Prometheus Operator rule. It needs cAdvisor metrics from the kubelet and kube-state-metrics, both standard in kube-prometheus-stack.*

> 💡 **Ask the counterfactual**
> 
> Before you accept a root cause, ask: if this had been fixed before the incident, would the incident still have happened? For "high traffic" the answer was yes. For "heap not tied to the limit" the answer was no. That test separates real causes from convenient stories.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: most outages have a root cause plus several contributing factors.
- Reality: human error is where the investigation starts, not where it ends.
- Reality: a cause is confirmed only when you can reproduce and remove it.
- Reality: change analysis often finds the answer faster than any theory.

**❌ Cons**

- Myth: every incident has exactly one root cause.
- Myth: "engineer made a mistake" is a valid root cause.
- Myth: if the restart fixed it, the cause does not matter.
- Myth: you need fancy tools before you can do RCA.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Stopping at the trigger | "High traffic" fixes nothing | Ask what changed or what was missing |
| Theory before evidence | Days spent chasing a memory leak that does not exist | Collect pod status, logs and change history first |
| Ending at a person | People hide information next time | Ask why the system allowed the error |
| Skipping verification | The fix does not work and the outage returns | Reproduce the failure, then show the fix removes it |
| Ignoring contributing factors | Detection and recovery stay slow | Fix the alert and process gaps too |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is root cause analysis? | Symptom to systemic cause, evidence based, fix prevents recurrence |
| Explain the five whys. | Each answer becomes the next question, stop at an actionable systemic cause, never at a person |
| What are the limits of five whys? | Follows one path, can miss parallel causes; pair it with a fishbone or change analysis |
| What does OOMKilled with exit code 137 mean? | Kernel killed the process over its cgroup memory limit, 128 plus SIGKILL |
| How do you know you found the real cause? | Counterfactual test, reproduce and remove the failure, watch the next peaks |

#### A weak answer and a strong one

> RCA is finding out why something broke. We usually restart the service and then check the logs to see what the error was.

> RCA traces an incident from symptom to the systemic conditions behind it, backed by evidence. I gather pod status, kernel logs and change history first, then use five whys and a fishbone to avoid tunnel vision. In one case pods were OOMKilled at 7 PM. Helm history showed a limit cut from 2 GiB to 1 GiB with a fixed 1 GiB heap. We tied the heap to the limit with MaxRAMPercentage, added a memory alert, reproduced and verified it under load, and the crashes stopped.

The strong answer shows a method, real commands, a verified fix and a contributing factor, all in under a minute.

---

## 10. Ruhi's Outcome

The fix went live on 20 November. The next ten evening peaks ran with zero restarts, and memory sat at about 72% of the new limit at 7 PM. The cost saving PR was not reverted blindly either. Ruhi checked the other 29 services it touched, found four more Java services with the same mismatch, and fixed them before they ever failed.

The extra 512 MiB per pod across three pods cost about ₹1,500 a month in EC2 capacity. Six outages had cost the company two angry partners and thousands of support calls. The RCA also produced a new rule in the team's pull request template: any change to a memory limit must show the runtime's memory settings next to it.

---

## 11. Try This Today

Practise a full RCA on a free local cluster in about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster`.
- **Cause an OOM:** run a pod with the `polinux/stress` image, a 100Mi memory limit and args `--vm 1 --vm-bytes 200M`.
- **Investigate:** use `kubectl get pods`, `kubectl describe pod` and `kubectl get events` to find `OOMKilled` and exit code 137.
- **Write it up:** write a five whys chain and a small fishbone table, then fix the limit and confirm the restarts stop.

---

## 12. Key Takeaways

- RCA traces an incident from its symptom to the system conditions that allowed it.
- Separate symptom, trigger, proximate cause, root cause and contributing factors.
- Gather evidence first: pod status, kernel logs, metrics and change history.
- Use five whys for depth and a fishbone for breadth, and never stop at a person.
- A root cause is confirmed only when you can reproduce the failure and remove it.
- Next up is **Infrastructure as Code**, which shows how SREs define servers and networks in code so environments can be rebuilt, reviewed and recovered reliably.
