# Video and Frame Analysis

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-video-and-frame-analysis

Video is a long row of pictures. A yard camera at ten frames a second makes 36,000 of them every hour. Sending all of them to a model is slow and very costly. Sending one now and then misses anything that happens between them. **Video and frame analysis** picks the few frames that matter and stamps each with its time. It asks the model about events and not single pictures. It then takes a closer look around anything important. Answers carry times so a person can jump to that point in the footage and check.

![Video is cut down to the frames that change. Each is stamped with its time. The model looks at a few frames and returns events with times. Then a closer look is taken around each event](../images/aad-video-and-frame-analysis/overview.png)

*Pick frames by change and answer with times.*

This lesson covers ways to choose frames and how to ask about video. It also covers long recordings and privacy. A Python example then compares three ways of picking frames from two minutes of yard footage.

---

## 1. Understanding Video Analysis

These words describe how agents read video.

- **Frame rate:** How many pictures the camera takes each second.
- **Sampling:** Choosing which frames to send to the model.
- **Key frame:** A frame kept because the scene changed.
- **Change score:** How different one frame is from the one kept before it.
- **Timestamp:** The time in the video each frame comes from.
- **Segment:** A short stretch of video handled as one piece.

> 💡 **Think of It Like This**
> 
> Think of a night watchman at a rice mill yard in Nalgonda. He does not stare at the gate every second. Whenever he hears an engine or sees lights move he looks up. He writes the time of each arrival and departure in his book.
> 
> When something odd happens he walks over to look closely.
> 
> **Looking up at a change is keeping key frames. Writing the time is the timestamp. Walking over to look closely is the second look around an event.**

---

## 2. A Real Story: The Pickup Between Two Frames

Nalgonda district in Telangana has a big cluster of rice mills around Miryalaguda. Trucks load bags of rice at their yards day and night.

### 2.1 The Setup

A rice mill in Nalgonda wanted an agent to list every vehicle that loaded at its yard overnight. Owner Srinivas Reddy wanted a morning report instead of staff watching hours of footage. Developer Swathi Goud first sent every frame of the night to a vision model.

### 2.2 What Went Wrong

The model bill after one week was far higher than the mill could pay. Swathi then sent one frame every two minutes. One night a pickup drove in and loaded 40 bags and left within 90 seconds. No frame caught it.

The report also gave no times so staff could not check anything against the footage. The missing bags were found only during the monthly stock count.

![Every frame was sent for a week. The bill was too high so one frame was sent every two minutes. A pickup came in and left within 90 seconds. 40 bags were gone with no record](../images/aad-video-and-frame-analysis/missed-pickup.png)

*Fixed gaps miss short events.*

### 2.3 Choosing Frames by Change

Swathi rebuilt the pipeline around changes in the scene.

> 💡 **Step by Step**
> 
> - Each frame was compared with the last kept frame.
> - Frames that changed past a limit were kept with at least one second between them.
> - Each kept frame carried its timestamp.
> - The model was asked to list arrivals and departures with times.
> - Around each event more frames were sent for a closer look at the loading.
> - The morning report gave every event with a time to jump to.

---

## 3. Ways to Choose Frames

Each method trades cost against the chance of missing something.

| Method | Cost | Risk |
|---|---|---|
| Every frame | Very high | None but rarely affordable |
| Fixed interval | Low and steady | Misses short events between samples |
| On change | Low when the scene is quiet | Slow changes such as light at dawn need care |
| Motion in a zone | Lowest | Only watches the area you chose |
| Mixed | Low | Change based plus a frame every few minutes as a safety net |

The example later in this lesson shows the difference on the same footage. In real projects OpenCV can read frames in Python. The ffmpeg tool can keep only changed frames with its scene filter such as select='gt(scene,0.3)'. Many cameras and video recorders also flag motion on their own.

![Every frame means 1,200 frames and about 312,000 tokens. One frame every 10 seconds means 12 frames and truck B is missed. Keeping frames on change means 5 frames and both trucks with times](../images/aad-video-and-frame-analysis/three-ways.png)

*Change based picking saw both trucks at the lowest cost.*

> **Golden Rule**
> 
> Keep frames when the scene changes and not on a fixed clock. Short events slip between fixed samples.

---

## 4. Asking About Video

A model reads frames best when it knows they are a sequence.

- **Native video input:** Some models such as Gemini accept a whole video file and sample it themselves at about one frame a second by default. That is simple for short clips. A three second stop still gets only a few frames and every second of video costs tokens.
- **Send in order with times:** Label every frame with its timestamp.
- **Ask about events:** A request for arrivals and departures with times beats a request to describe the scene.
- **Use the sound:** A transcript of the audio track adds speech and alarms.
- **Crop to the zone:** Send only the gate or the counter if that is what matters.
- **Look closer:** Around an event send denser frames to count or read details.

---

## 5. Long Recordings and Privacy

Hours of footage need structure.

- **Segment first:** Split long video into short segments and summarise each.
- **Build an event list:** Keep a list of events with times across all segments.
- **Answer from the list:** Questions about the night use the event list and only fetch frames when needed.
- **Protect people:** Blur faces and number plates that the task does not need.
- **Keep footage private:** Store frames for a short time and limit who can see them.

---

## 6. Pick Frames From Video in Python

This example makes two minutes of yard footage at ten frames a second. Truck A parks from 20 to 62 seconds with a loading arm moving. Truck B stops for only three seconds from 84 to 87. Three methods pick frames. The first sends every frame and the second one every ten seconds. The third keeps frames that differ from the last kept one. Each prints the frames and an estimate of tokens and the trucks seen.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The token figure assumes a fixed cost for each small frame.

```python
import random

FPS = 10
SECONDS = 120
W, H = 32, 24
TOKENS_PER_FRAME = 260


def scene(t):
    if 20 <= t < 62:
        return "truck A"
    if 84 <= t < 87:
        return "truck B"
    return "empty bay"


def frame(n, rng):
    t = n / FPS
    base = [[40 + rng.randint(-3, 3) for _ in range(W)] for _ in range(H)]
    if scene(t) != "empty bay":
        left = 4 if scene(t) == "truck A" else 18
        for y in range(8, 20):
            for x in range(left, left + 10):
                base[y][x] = 200 + rng.randint(-3, 3)
        if scene(t) == "truck A" and 25 <= t < 60:
            arm = 8 + int(t * 2) % 12
            for y in range(arm, arm + 2):
                for x in range(left + 10, left + 14):
                    base[y][x] = 150
    return base


def difference(a, b):
    return sum(abs(a[y][x] - b[y][x]) for y in range(H) for x in range(W)) / (W * H)


def every_n_seconds(frames, step):
    return list(range(0, len(frames), FPS * step))


def on_change(frames, threshold=8.0, min_gap=FPS):
    kept = [0]
    for n in range(1, len(frames)):
        if n - kept[-1] >= min_gap and difference(frames[n], frames[kept[-1]]) > threshold:
            kept.append(n)
    return kept


def events_seen(indexes):
    return sorted({scene(n / FPS) for n in indexes} - {"empty bay"})


def report(name, indexes):
    stamps = " ".join(f"{n / FPS:.0f}s" for n in indexes) if len(indexes) <= 16 else f"{len(indexes)} frames"
    print(f"{name:<22} {len(indexes):>5} frames  about {len(indexes) * TOKENS_PER_FRAME:>7,} tokens  "
          f"trucks seen {events_seen(indexes)}")
    print(f"{'':<22} at {stamps}")


def main():
    rng = random.Random(3)
    frames = [frame(n, rng) for n in range(FPS * SECONDS)]
    print(f"{SECONDS} s of yard camera at {FPS} frames a second")
    report("every frame", list(range(len(frames))))
    report("one frame every 10 s", every_n_seconds(frames, 10))
    kept = on_change(frames)
    report("frames that change", kept)
    times = [n / FPS for n in kept]
    first_b = next(t for t in times if scene(t) == "truck B")
    print(f"truck B kept at {first_b:.0f} s  so the answer can say: second truck at {int(first_b // 60)} min {first_b % 60:.0f} s")


main()
```

### 6.2 What You Will See

Save the file as video_frames.py and run `python video_frames.py`.

```text
120 s of yard camera at 10 frames a second
every frame             1200 frames  about 312,000 tokens  trucks seen ['truck A', 'truck B']
                       at 1200 frames
one frame every 10 s      12 frames  about   3,120 tokens  trucks seen ['truck A']
                       at 0s 10s 20s 30s 40s 50s 60s 70s 80s 90s 100s 110s
frames that change         5 frames  about   1,300 tokens  trucks seen ['truck A', 'truck B']
                       at 0s 20s 62s 84s 87s
truck B kept at 84 s  so the answer can say: second truck at 1 min 24 s
```

### 6.3 How the Code Works

1. **scene.** Says what is in the bay at each time.
2. **frame.** Draws a small grey frame with noise and a bright truck shape and a moving arm.
3. **difference.** Gives the average pixel change between two frames.
4. **every_n_seconds.** Picks frames on a fixed clock.
5. **on_change.** Keeps a frame when it differs enough from the last kept one and at least a second has passed.
6. **report.** Prints frames and tokens and the trucks the chosen frames show.

Look at the three lines. Every frame cost about 312,000 tokens. One frame every ten seconds was cheap but missed truck B. Change based picking kept five frames for about 1,300 tokens and caught both trucks with the times they came and went.

### 6.4 Try These Changes Yourself

1. Raise the threshold to 40 and see which events are lost.
2. Make truck B stay for one second and set min_gap to 2 seconds.
3. Add a frame every 30 seconds as a safety net to on_change.

---

## 7. Common Mistakes

These mistakes waste money or miss events.

### 7.1 Mistakes Teams Make

- Sending every frame of long video.
- Sampling only on a fixed clock.
- Sending frames without timestamps.
- Asking for a description instead of events.
- Ignoring the audio track.
- Keeping faces and number plates that are not needed.

> **Golden Rule**
> 
> Return every event with its time. A person can then open the footage at that moment and check the agent in seconds.

---

## 8. Interview Questions

These questions check whether you can analyse video.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not send every frame? | It is slow and very costly. |
| What is wrong with a fixed interval? | Short events fall between samples. |
| How are key frames chosen? | By how much the scene changed since the last kept frame. |
| Why add timestamps? | So events can be checked in the footage. |
| How do you handle hours of video? | Split into segments and build an event list. |
| What does a second look do? | Sends denser frames around an event for detail. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Pick frames by change with a safety net.
- Stamp every frame with its time.
- Ask for events and use the audio.
- Look closer around important events.
- Blur what the task does not need.

### 9.2 What Comes Next

Every step in this module adds delay. The next lesson **Latency Optimization** covers making a voice agent respond fast.

