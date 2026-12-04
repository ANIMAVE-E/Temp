# Latency Optimization

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-latency-optimization

Speed decides whether a voice agent feels like a person or a machine. In normal talk the gap between turns is usually around 200 milliseconds. A pause of a second already feels long. A voice agent adds up the wait for the end of speech and speech to text and the network. On top of that come the model and the voice. Left alone those can reach four seconds or more. **Latency optimization** means measuring each stage and cutting the biggest ones. It also means watching the slowest turns and not only the average. A turn that is fast on most calls but slow on some still loses callers.

![End of speech takes 450 milliseconds. Speech to text takes 180. Network takes 60. The model's first words take 420 and the voice's first audio 140. That is about 1.25 seconds in total](../images/aad-latency-optimization/overview.png)

*A budget for every stage of the turn.*

This lesson covers where the time goes and how to measure it properly. It also covers the main ways to cut it. A Python example then builds a latency budget over 500 turns before and after the fixes.

---

## 1. Understanding Latency

These words describe speed in a voice agent.

- **Turn latency:** The time from the caller stopping to the agent's first sound.
- **Latency budget:** The time allowed for each stage so the total stays under a target.
- **Median:** The middle value. Half the turns are faster. It is also called p50.
- **95th percentile:** The time that 95 percent of turns beat. It is also called p95.
- **Time to first token:** How long the model takes to send its first words.
- **Warm connection:** A link to a service that is already open so no setup time is spent.

> 💡 **Think of It Like This**
> 
> Think of a busy medical lab counter in Mahbubnagar at morning rush. The manager times each step of serving a patient. Finding the record and taking the payment and printing the slip all take time. He fixes the slowest step first.
> 
> He also watches the worst cases. If one patient in twenty waits ten minutes the queue feels slow even when most are quick.
> 
> **Timing each step is the latency budget. Fixing the slowest step first is cutting the biggest stage. Watching the worst cases is tracking the 95th percentile.**

---

## 2. A Real Story: Fast in the Office

Mahbubnagar is a district town in southern Telangana. Diagnostic labs there send staff to villages to collect blood samples from homes.

### 2.1 The Setup

A diagnostic lab in Mahbubnagar took home collection bookings through a voice agent. Owner Raghavender Rao wanted bookings at any hour. Developer Sravani Yadav tested the agent from a quiet office and looked at the average reply time.

### 2.2 What Went Wrong

The servers ran in a region far from India. The agent used a large model and waited 800 milliseconds of silence before replying. It made the whole reply before the voice spoke. On real calls each turn took about four seconds and one caller in three hung up.

A later fix brought the average down. The complaints went on. The turns that checked free collection slots still took nearly three seconds and those were the turns that mattered most.

![The agent was tested in a quiet office on average. Far away servers and a big model gave four seconds each turn. One caller in three hung up](../images/aad-latency-optimization/average.png)

*An average from the office hides the real calls.*

### 2.3 Cutting the Delay

Sravani measured every stage and worked on the biggest.

> 💡 **Step by Step**
> 
> - Every turn logged the time spent in each stage.
> - Servers moved to a region in India and connections were kept open.
> - Speech to text streamed and the silence before replying dropped to 450 milliseconds.
> - A smaller model handled simple turns and the prompt was shortened.
> - The voice started on the first sentence and common lines were cached.
> - Slot checks got a filler line and a cache of today's free slots.
> - The dashboard showed the 95th percentile next to the median.

---

## 3. Where the Time Goes

Each stage has its own fix.

| Stage | Before | After | Fix |
|---|---|---|---|
| End of speech wait | 800 ms | 450 ms | Shorter wait with word checks |
| Speech to text | 600 ms | 180 ms | Streaming results |
| Network | 240 ms | 60 ms | Nearby region and warm connections |
| Model first words | 1100 ms | 420 ms | Smaller model and shorter prompt and caching |
| Rest of reply | 900 ms | 0 ms | Speak the first sentence at once |
| Voice first audio | 480 ms | 140 ms | Stream the voice and cache common lines |

> **Golden Rule**
> 
> Log the time of every stage on every turn. You cannot cut a delay you have not measured.

---

## 4. Watch the Slow Turns

Averages hide the turns that make callers hang up.

![The mean of 1,370 milliseconds looks fine. A median of 1,246 milliseconds means half the turns are faster. The 95th percentile of 2,717 milliseconds means one turn in twenty feels broken](../images/aad-latency-optimization/tail.png)

*Report the tail and not only the middle.*

- **Report percentiles:** Show the median and the 95th percentile on every dashboard.
- **Split by turn type:** Tool turns and simple turns have different speeds.
- **Test real conditions:** Use phone lines and the places and hours callers really use. Phone networks add their own delay that a laptop test in the office never shows.
- **Set a target:** For example 95 percent of turns under 1.5 seconds.

---

## 5. Ways to Cut Latency

Most gains come from a handful of changes.

- **Stream everything:** Speech to text and the model and the voice.
- **Smarter end of turn:** A turn detection model that reads the words can end the turn early when a sentence is clearly complete and wait longer when it is not. This cuts the fixed silence wait without cutting callers off.
- **Move closer:** Run services in a region near the callers.
- **Keep connections warm:** Open links to services before the call needs them.
- **Use the right model:** A small fast model for simple turns and a larger one only when needed.
- **Shorten prompts:** Fewer tokens to read means faster first words. Prompt caching helps too.
- **Start early:** Begin likely lookups before the caller finishes.
- **Cache answers:** Common replies and today's data can be ready in advance.
- **Consider speech to speech:** Realtime models that take audio in and give audio out skip the separate speech to text and voice stages. You get lower latency but less control over each step.

---

## 6. Build a Latency Budget in Python

This example gives each stage a typical time and a spread. It runs 500 turns before the fixes and 500 after. It prints the median for each stage and the mean and median and 95th percentile of the whole turn. Then it adds a slow tool to 8 percent of turns. The mean barely moves while the 95th percentile jumps.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A fixed random seed keeps the numbers the same on every run.

```python
import random
import statistics

TURNS = 500

BEFORE = {
    "end of speech wait": (800, 0),
    "speech to text": (600, 120),
    "network both ways": (240, 60),
    "model first words": (1100, 450),
    "rest of reply": (900, 250),
    "voice first audio": (480, 90),
}
AFTER = {
    "end of speech wait": (450, 0),
    "speech to text": (180, 40),
    "network both ways": (60, 15),
    "model first words": (420, 140),
    "rest of reply": (0, 0),
    "voice first audio": (140, 30),
}


def sample(rng, mean, spread):
    if spread == 0:
        return mean
    return max(0.0, rng.lognormvariate(0, spread / mean) * mean * 0.95)


def run(stages, seed, slow_tool_share=0.0):
    rng = random.Random(seed)
    totals, parts = [], {name: [] for name in stages}
    for _ in range(TURNS):
        total = 0.0
        for name, (mean, spread) in stages.items():
            value = sample(rng, mean, spread)
            parts[name].append(value)
            total += value
        if rng.random() < slow_tool_share:
            total += 1500
        totals.append(total)
    return totals, parts


def pct(values, p):
    ordered = sorted(values)
    return ordered[min(len(ordered) - 1, int(p / 100 * len(ordered)))]


def main():
    before, before_parts = run(BEFORE, 1)
    after, after_parts = run(AFTER, 1)
    print(f"{'stage':<20}{'before p50':>12}{'after p50':>12}")
    for name in BEFORE:
        print(f"{name:<20}{pct(before_parts[name], 50):>10.0f}ms{pct(after_parts[name], 50):>10.0f}ms")
    for label, values in (("before", before), ("after", after)):
        print(f"{label:<7} total  mean {statistics.mean(values):5.0f} ms  p50 {pct(values, 50):5.0f} ms  p95 {pct(values, 95):5.0f} ms")
    slow, _ = run(AFTER, 1, slow_tool_share=0.08)
    print(f"after with a slow tool on 8% of turns  mean {statistics.mean(slow):5.0f} ms  "
          f"p50 {pct(slow, 50):5.0f} ms  p95 {pct(slow, 95):5.0f} ms")
    print(f"turns over 1.5 s: before {sum(v > 1500 for v in before)}  after {sum(v > 1500 for v in after)}  "
          f"after with slow tool {sum(v > 1500 for v in slow)} of {TURNS}")


main()
```

### 6.2 What You Will See

Save the file as latency_budget.py and run `python latency_budget.py`.

```text
stage                 before p50   after p50
end of speech wait         800ms       450ms
speech to text             567ms       172ms
network both ways          225ms        57ms
model first words         1043ms       405ms
rest of reply              878ms         0ms
voice first audio          462ms       130ms
before  total  mean  4085 ms  p50  4008 ms  p95  5160 ms
after   total  mean  1247 ms  p50  1230 ms  p95  1515 ms
after with a slow tool on 8% of turns  mean  1370 ms  p50  1246 ms  p95  2717 ms
turns over 1.5 s: before 500  after 28  after with slow tool 69 of 500
```

### 6.3 How the Code Works

1. **BEFORE and AFTER.** A typical time and spread for every stage.
2. **sample.** Draws a time with a long tail like real network and model delays.
3. **run.** Adds up the stages for 500 turns and can add a 1.5 second slow tool to some.
4. **pct.** Finds a percentile by sorting the times.
5. **main.** Prints the stage table and the totals and counts turns over 1.5 seconds.

Look at the totals. The median turn fell from about four seconds to about 1.2. With the slow tool the mean rose by only about 120 milliseconds. The 95th percentile almost doubled to 2.7 seconds. Turns over 1.5 seconds went from 28 to 69.

### 6.4 Try These Changes Yourself

1. Set the first stage to 300 and see the new totals.
2. Raise slow_tool_share to 20 percent and compare mean and 95th percentile.
3. Add a filler stage and decide whether it counts as first audio.

---

## 7. Common Mistakes

These mistakes leave agents slow without anyone noticing.

### 7.1 Mistakes Teams Make

- Measuring only the average.
- Testing only from a quiet office.
- Running servers far from the callers.
- Using the largest model for every turn.
- Waiting for the whole reply before speaking.
- Ignoring slow tool turns.

> **Golden Rule**
> 
> Put the 95th percentile on the dashboard next to the median. The slowest turns are the ones callers remember.

---

## 8. Interview Questions

These questions check whether you can make a voice agent fast.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is turn latency? | Time from the caller stopping to the first sound. |
| Why track the 95th percentile? | Averages hide the slow turns that lose callers. |
| What is a latency budget? | Time allowed for each stage to meet a total target. |
| How does region choice matter? | Far servers add delay to every request. |
| How can model time be cut? | Smaller models and shorter prompts and caching. |
| What helps slow tool turns? | Fillers and caches and starting lookups early. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Measure every stage on every turn.
- Fix the biggest stage first.
- Stream and move closer and keep links warm.
- Pick model size by turn.
- Watch the 95th percentile.

### 9.2 What Comes Next

Every part of a voice agent is now covered. The last lesson of this module **Building a Real-Time Voice Agent** joins them together.

