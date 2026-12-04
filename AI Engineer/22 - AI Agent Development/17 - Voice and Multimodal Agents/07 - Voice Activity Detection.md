# Voice Activity Detection

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-voice-activity-detection

A voice agent has to know when someone is talking. It must also know when they have finished. **Voice activity detection** is the part that labels each short frame of audio as speech or not speech. It is often shortened to VAD. On top of those labels sits **endpointing**. That is the decision that a pause is the end of the turn and not just a breath between words. Get it wrong one way and the agent cuts people off. Get it wrong the other way and it waits forever while background noise keeps the turn open.

![Each 20 millisecond frame is compared with the noise floor. If it is loud long enough to be speech the turn starts with a little audio from before. When it is quiet long enough the turn ends](../images/aad-voice-activity-detection/overview.png)

*Find the start and the end of each turn.*

This lesson covers how detection decides and which settings matter. It also covers how to end a turn well. A Python example then runs four detectors on noisy harbour audio with a click and a pause in the middle of a sentence.

---

## 1. Understanding Voice Activity Detection

These words describe how agents find speech in audio.

- **Voice activity detection:** Marking every frame as voice or background.
- **Noise floor:** The level of steady background sound when nobody is talking.
- **Minimum speech length:** How long sound must last before it counts as speech.
- **Hangover:** How long quiet must last before speech is treated as ended.
- **Pre roll:** A little audio kept from before speech started so the first sound is not lost.
- **Endpointing:** Deciding that the turn is over and the agent may reply.

> 💡 **Think of It Like This**
> 
> Think of the radio operator at the Karaikal fishing harbour. Boat engines hum all day so he tunes his ear to that hum and ignores it. A single clang from the jetty does not make him reply. When a skipper pauses in the middle of a call sign he waits a moment before answering.
> 
> If the skipper says my number is and stops he waits a little longer because the number is clearly coming.
> 
> **Ignoring the hum is the noise floor and ignoring the clang is the minimum speech length. Waiting through the pause is the hangover. Waiting longer after my number is shows endpointing that reads the words.**

---

## 2. A Real Story: The Engines That Never Stopped

Karaikal is a coastal town in the Union Territory of Puducherry. Hundreds of fishing boats leave its harbour each morning and must log their departure for safety.

### 2.1 The Setup

The harbour office in Karaikal let skippers log departures by phone through a voice agent. Harbour officer Ravichandran Sivam wanted the queue at the office window gone. Developer Fathima Rasheed used a simple detector with one fixed loudness limit and a 200 millisecond pause to end each turn.

### 2.2 What Went Wrong

Skippers called from boats with engines idling. The engine noise was louder than the fixed limit so the agent thought the skipper was still talking and never replied. On quieter calls skippers paused while reading their registration numbers. Each short pause ended the turn and the agent replied after half a number.

A slammed hatch once started a turn on its own and the agent answered nothing. At the end of the season the office found 140 departures logged with half recorded boat numbers.

![A fixed loudness limit let engine noise keep the turn open. Short pauses cut callers off. 140 departures were logged with half numbers](../images/aad-voice-activity-detection/engines.png)

*One fixed number cannot fit every line.*

### 2.3 A Better Detector

Fathima rebuilt the detector with settings that adapt.

> 💡 **Step by Step**
> 
> - The first 200 milliseconds of each call measured the noise floor.
> - Speech meant three times louder than that floor and the floor kept adjusting during quiet.
> - Sound had to last 100 milliseconds to count so clicks and clangs were ignored.
> - The turn ended only after 600 milliseconds of quiet.
> - If the words so far ended with is or and the agent waited up to 1200 milliseconds.
> - 200 milliseconds of audio before the start of speech was kept for speech to text.

---

## 3. Settings That Matter

Each setting prevents one kind of mistake.

| Setting | Too Low | Too High |
|---|---|---|
| Loudness limit | Noise counts as speech | Soft voices are missed |
| Minimum speech length | Clicks start turns | Short answers such as yes are missed |
| Hangover | Callers are cut off at pauses | Replies feel slow |
| Pre roll | First sound of a word is lost | Extra noise sent to speech to text |
| Noise floor update | Floor falls behind changing noise | Speech raises the floor |

> **Golden Rule**
> 
> Measure the noise floor on every call and set the limit relative to it. A fixed loudness number that works in an office fails on a boat.

---

## 4. Ending a Turn Well

A pause can mean done or can mean thinking. The words help tell them apart.

![After 600 milliseconds of quiet the agent checks whether the words look complete. If yes it ends the turn. If not it waits up to 1200 milliseconds and then ends it](../images/aad-voice-activity-detection/endpoint.png)

*Read the words before deciding the pause is the end.*

- **Fixed silence:** End after a set quiet time. Simple but slow or jumpy.
- **Adaptive silence:** Shorten the wait for yes and no answers and lengthen it for numbers and addresses.
- **Word aware:** Wait longer when the words end with joining words such as and or is.
- **Model based:** Some services offer turn detection models that judge if a sentence sounds finished.

---

## 5. Simple and Model Based Detectors

There are two broad kinds of detector.

- **Energy detectors:** Compare loudness with the noise floor. Fast and easy to understand.
- **Model detectors:** Learn what speech sounds like instead of only how loud it is. Silero VAD is a small neural network. The older WebRTC VAD uses a statistical model of speech and noise. Both tell speech from steady noise by its sound and do better in busy places than a loudness limit.
- **Combine them:** A model labels frames and the hangover and pre roll and word checks sit on top.
- **Tune on real calls:** Record calls from the real places callers use and test settings on them.

---

## 6. Detect Speech in Python

This example builds five seconds of harbour audio with a steady engine hum and noise. It adds a click and then speech with a short pause in the middle and quiet at the end. Each 20 millisecond frame's loudness is measured. Four detectors run on the same frames. A last check shows the wait growing when the words end in the middle of a number.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A fixed random seed keeps the noise the same on every run.

```python
import math
import random

RATE = 16000
FRAME_MS = 20
SIZE = RATE * FRAME_MS // 1000


def build_audio():
    random.seed(11)
    plan = [("quiet", 600), ("click", 40), ("quiet", 500), ("speech", 1100), ("quiet", 320),
            ("speech", 700), ("quiet", 1400)]
    samples = []
    for kind, ms in plan:
        for n in range(RATE * ms // 1000):
            t = len(samples) / RATE
            engine = 700 * math.sin(2 * math.pi * 90 * t) + random.gauss(0, 350)
            if kind == "speech":
                envelope = 0.6 + 0.4 * math.sin(2 * math.pi * 4 * t)
                engine += envelope * (5000 * math.sin(2 * math.pi * 210 * t) + 2500 * math.sin(2 * math.pi * 630 * t))
            if kind == "click":
                engine += random.choice((-1, 1)) * 12000
            samples.append(engine)
    return samples


def frame_levels(samples):
    return [math.sqrt(sum(s * s for s in samples[i:i + SIZE]) / SIZE) for i in range(0, len(samples) - SIZE + 1, SIZE)]


def detect(levels, threshold=None, floor_frames=10, ratio=3.0, min_speech_ms=100, hangover_ms=600, preroll_ms=200):
    floor = sum(levels[:floor_frames]) / floor_frames
    limit = threshold if threshold is not None else floor * ratio
    segments, start, loud_run, quiet_run = [], None, 0, 0
    for index, level in enumerate(levels):
        if level >= limit:
            loud_run += 1
            quiet_run = 0
            if start is None and loud_run * FRAME_MS >= min_speech_ms:
                start = index - loud_run + 1
        else:
            loud_run = 0
            if start is None:
                floor = 0.95 * floor + 0.05 * level
                limit = threshold if threshold is not None else floor * ratio
            else:
                quiet_run += 1
                if quiet_run * FRAME_MS >= hangover_ms:
                    segments.append((max(0, start * FRAME_MS - preroll_ms), (index - quiet_run + 1) * FRAME_MS, (index + 1) * FRAME_MS))
                    start, quiet_run = None, 0
    if start is not None:
        segments.append((max(0, start * FRAME_MS - preroll_ms), None, None))
    return segments, limit


def looks_complete(text):
    return text.split()[-1] not in {"is", "and", "the", "to", "my", "number"}


def show(name, result):
    segments, limit = result
    parts = []
    for begin, end, decided in segments:
        parts.append(f"{begin} to {end} ms then turn ends at {decided}" if end is not None else f"from {begin} ms and never ends")
    print(f"{name}\n    limit {limit:.0f}  turns {len(segments)}  " + "  |  ".join(parts))


def main():
    levels = frame_levels(build_audio())
    print(f"{len(levels)} frames of {FRAME_MS} ms  engine noise level about {sum(levels[:10]) / 10:.0f}")
    show("fixed limit below the engine noise", detect(levels, threshold=500))
    show("click counted as speech", detect(levels, min_speech_ms=20))
    show("hangover 200 ms", detect(levels, hangover_ms=200))
    show("adaptive floor and 600 ms hangover", detect(levels))
    for text in ("my boat number is", "my boat number is TN 05 AK 2231"):
        wait = 600 if looks_complete(text) else 1200
        print(f"'{text}' -> {'complete' if wait == 600 else 'not complete'}  wait {wait} ms of quiet")


main()
```

### 6.2 What You Will See

Save the file as voice_activity.py and run `python voice_activity.py`.

```text
233 frames of 20 ms  engine noise level about 611
fixed limit below the engine noise
    limit 500  turns 1  from 0 ms and never ends
click counted as speech
    limit 1811  turns 2  400 to 640 ms then turn ends at 1240  |  1040 to 3260 ms then turn ends at 3860
hangover 200 ms
    limit 1843  turns 2  1040 to 2120 ms then turn ends at 2320  |  2560 to 3120 ms then turn ends at 3320
adaptive floor and 600 ms hangover
    limit 1876  turns 1  1040 to 3260 ms then turn ends at 3860
'my boat number is' -> not complete  wait 1200 ms of quiet
'my boat number is TN 05 AK 2231' -> complete  wait 600 ms of quiet
```

### 6.3 How the Code Works

1. **build_audio.** Mixes engine hum and noise with a click and two stretches of speech.
2. **frame_levels.** Works out the loudness of every 20 millisecond frame.
3. **detect.** Learns the noise floor and sets the limit three times above it. It needs 100 milliseconds of loud frames to start and 600 of quiet to end and keeps 200 before the start.
4. **looks_complete.** Treats words ending with a joining word such as is or and or my as unfinished.
5. **show.** Prints the limit and each turn with its start and end and when the turn was closed.

Look at the four detectors. A fixed limit below the engine noise never ended. Letting 20 milliseconds count made the click a turn. A 200 millisecond hangover split one sentence into two turns. The adaptive detector found one turn from 1040 to 3260 milliseconds. It ended that turn at 3860.

### 6.4 Try These Changes Yourself

1. Set ratio to 1.5 and see what the engine noise does.
2. Lengthen the middle pause to 800 milliseconds and find the hangover that still joins it.
3. Set preroll_ms to 0 and think about which sound of the first word would be lost.

---

## 7. Common Mistakes

These mistakes make agents rude or slow.

### 7.1 Mistakes Teams Make

- Using one fixed loudness limit for every call.
- Ending turns after very short pauses.
- Letting single clicks start a turn.
- Dropping the first sound of each word.
- Waiting the same time after every kind of answer.
- Tuning only on quiet office recordings.

> **Golden Rule**
> 
> Wait longer when the words so far look unfinished. A caller reading a number pauses often and should not be cut off.

---

## 8. Interview Questions

These questions check whether you can tune voice detection.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is voice activity detection? | Labelling each audio frame as speech or not speech. |
| What is the noise floor? | The level of background sound when nobody talks. |
| What does the hangover do? | Keeps speech going through short pauses. |
| Why keep pre roll audio? | So the first sound of a word reaches speech to text. |
| What is endpointing? | Deciding that the turn is over. |
| How can words help endpointing? | Unfinished words such as is or and mean wait longer. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Measure the noise floor and set the limit above it.
- Ignore sounds shorter than real speech.
- Bridge short pauses with a hangover.
- Keep a little audio from before the start.
- Read the words before ending a turn.

### 9.2 What Comes Next

Callers do not always wait for the agent to finish. The next lesson **Handling Interruptions and Barge-In** covers what to do when they talk over it.

