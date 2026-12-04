# Real-Time Audio Processing

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-real-time-audio-processing

A live call is a stream of tiny pieces of sound. On a phone line a new piece arrives every 20 milliseconds whether the agent is ready or not. **Real time audio processing** is the work done on those pieces as they flow. Packets must be put back in order and decoded into plain samples. Whatever the agent says must be removed from what the microphone picks up. Quiet and loud callers must be brought to an even level. All of this has to finish well inside 20 milliseconds for each piece or the audio falls behind.

![Phone packets arrive every 20 milliseconds. A jitter buffer puts them in order. They are decoded and the agent echo is removed. Then the level is evened out. Clean frames go to the listener](../images/aad-real-time-audio-processing/overview.png)

*Each step runs on every 20 millisecond piece.*

This lesson covers frames and buffers and decoding and echo and level. It also covers keeping audio work apart from slow agent work. A Python example then runs each step on one second of phone audio.

---

## 1. Understanding Real Time Audio

These words describe audio as it flows through a voice agent.

- **Frame:** A short slice of audio such as 20 milliseconds. At 8,000 samples a second that is 160 samples.
- **Packet:** A frame sent over the network with a sequence number.
- **Jitter buffer:** A small holding area that puts packets back in order and covers gaps.
- **Codec:** The way audio is packed for sending. Phone lines often use G.711 mu law at one byte for each sample.
- **Echo:** The agent's own voice coming back through the caller's speaker and microphone.
- **Real time:** Each frame is processed faster than the time it covers.

> 💡 **Think of It Like This**
> 
> Think of a coconut loading yard in Pollachi where trucks bring sacks on a steady schedule. A clerk at the gate sorts trucks that arrive out of turn. Sacks are opened and cleaned and weighed as they come.
> 
> The yard never stops the gate to wait for the accountant. The accountant works from a pile of weighed sacks at his own speed.
> 
> **Sacks are frames and the gate clerk is the jitter buffer. Cleaning and weighing are decoding and echo removal and level control. The separate accountant is the agent loop that never holds up the gate.**

---

## 2. A Real Story: The Agent That Talked to Itself

Pollachi in Tamil Nadu is one of India's largest coconut markets. Traders call wholesalers all day to book loads of copra and tender coconut.

### 2.1 The Setup

A coconut wholesaler in Pollachi let traders book loads through a voice agent. Owner Senthil Kandasamy wanted bookings taken while his staff were busy in the yard. Developer Nithya Balan wrote one loop that read audio and then called the speech service and the model before reading more.

### 2.2 What Went Wrong

Whenever the model took a second to answer the loop stopped reading. Audio piled up and then got dropped so words in the middle of sentences went missing. Many traders called from speakerphones in the noisy market. Its replies came back through their phones and the agent treated them as the trader speaking.

Calls fell into loops where the agent answered its own sentences. Quiet callers were too faint for speech to text. In the first week one call in four broke down before a booking was made.

![One loop read audio and waited for the model. Audio piled up and words were chopped. The agent heard its own voice back. One call in four broke down](../images/aad-real-time-audio-processing/one-loop.png)

*Audio cannot wait for anything slow.*

### 2.3 Processing Audio as It Flows

Nithya split the work and cleaned every frame.

> 💡 **Step by Step**
> 
> - An audio loop handled one 20 millisecond frame at a time and never waited on the model.
> - A jitter buffer put packets in order and filled lost ones with silence.
> - Phone audio was decoded from mu law into plain samples.
> - What the agent played out was used to cancel its echo.
> - The level was raised for quiet callers with a cap so noise was not boosted too much.
> - Clean frames went into a queue that the agent loop read at its own pace.

---

## 3. Steps on Every Frame

Each step fixes one problem of live audio.

| Step | Problem | How |
|---|---|---|
| Jitter buffer | Packets arrive late or out of order or never | Hold a few frames and reorder and fill gaps |
| Decode | Phone audio is compressed | Turn codec bytes into plain samples |
| Resample | Model wants a different rate | Convert the rate once per frame |
| Echo removal | Agent hears its own voice | Subtract the playback the agent knows it sent |
| Noise reduction | Market noise and fans and traffic | Lower steady background sound |
| Level control | Callers too quiet or too loud | Scale to a target level with a cap |

> **Golden Rule**
> 
> Keep a copy of the audio the agent plays and feed it to the echo remover. An agent that cannot tell its own voice from the caller will answer itself.

---

## 4. Keep Audio Work Apart From Agent Work

Audio must keep moving even when the model is slow.

![An audio loop runs every 20 milliseconds and puts clean frames into a queue. It never waits for anything slow. An agent loop reads the queue and runs speech to text and the model. Reply audio goes into a playback queue](../images/aad-real-time-audio-processing/two-loops.png)

*Two loops joined by queues.*

- **Audio loop:** Small and fast. It reads and cleans and queues frames and plays queued replies.
- **Agent loop:** Reads frames from the queue and calls slow services.
- **Queues between them:** Each side moves at its own pace.
- **Watch the time:** Measure processing time for each frame and alert when it nears 20 milliseconds.
- **Small buffers:** Every frame held adds delay so keep the jitter buffer short.

---

## 5. Process Live Audio in Python

This example makes one second of phone audio and packs it as mu law bytes. It decodes them back and splits them into 20 millisecond frames. Packets are shuffled and one is lost and one arrives too late. A jitter buffer sorts them out. Then the agent's echo is removed using the playback it sent and a quiet caller is raised to a steady level. Last it times the level step on every frame and checks that the average stays under 20 milliseconds.

### 5.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The mu law coder follows the G.711 rules used on phone lines.

```python
import math
import random
import time

RATE = 8000
FRAME = RATE * 20 // 1000
BIAS = 0x84


def ulaw_encode(sample):
    sign = 0x80 if sample < 0 else 0
    sample = min(abs(sample), 32635) + BIAS
    exponent = max(0, sample.bit_length() - 8)
    mantissa = (sample >> (exponent + 3)) & 0x0F
    return ~(sign | (exponent << 4) | mantissa) & 0xFF


def ulaw_decode(byte):
    byte = ~byte & 0xFF
    sign, exponent, mantissa = byte & 0x80, (byte >> 4) & 0x07, byte & 0x0F
    sample = (((mantissa << 3) + BIAS) << exponent) - BIAS
    return -sample if sign else sample


def tone(freq, level, seconds, phase=0.0):
    return [int(level * math.sin(2 * math.pi * freq * n / RATE + phase)) for n in range(int(seconds * RATE))]


def rms(samples):
    return math.sqrt(sum(s * s for s in samples) / len(samples)) or 1.0


def jitter_buffer(packets, depth=3):
    expected, held, out, late = 0, {}, [], 0
    for seq, frame in packets:
        if seq < expected:
            late += 1
            continue
        held[seq] = frame
        while len(held) > depth or expected in held:
            out.append(held.pop(expected, [0] * FRAME))
            expected += 1
    while held:
        out.append(held.pop(expected, [0] * FRAME))
        expected += 1
    return out, late


def cancel_echo(mic, playback, delay):
    ref = [0] * delay + playback[:len(mic) - delay]
    gain = sum(m * r for m, r in zip(mic, ref)) / sum(r * r for r in ref)
    return [int(m - gain * r) for m, r in zip(mic, ref)], gain


def normalise(samples, target=6000):
    gain = min(target / rms(samples), 8.0)
    return [max(-32768, min(32767, int(s * gain))) for s in samples], gain


def main():
    random.seed(7)
    caller = tone(220, 900, 1.0)
    wire = bytes(ulaw_encode(s) for s in caller)
    decoded = [ulaw_decode(b) for b in wire]
    error = rms([a - b for a, b in zip(caller, decoded)]) / rms(caller)
    print(f"decode     {len(wire)} bytes of phone audio -> {len(decoded)} samples  error {error:.1%}")

    frames = [decoded[i:i + FRAME] for i in range(0, len(decoded), FRAME)]
    packets = list(enumerate(frames))
    del packets[17]
    for i in range(0, len(packets) - 1, 6):
        packets[i], packets[i + 1] = packets[i + 1], packets[i]
    packets.append((2, frames[2]))
    highest, reordered = -1, 0
    for seq, _ in packets:
        reordered += seq < highest
        highest = max(highest, seq)
    ordered, late = jitter_buffer(packets)
    filled = sum(1 for f in ordered if not any(f))
    print(f"jitter     {len(frames)} frames of 20 ms  {reordered} arrived out of order  "
          f"{filled} lost and filled with silence  {late} too late and dropped  {len(ordered)} played")

    agent_voice = tone(500, 8000, 1.0, 0.3)
    echo = [0] * 240 + agent_voice[:len(caller) - 240]
    mic = [c + int(0.45 * e) for c, e in zip(caller, echo)]
    cleaned, gain = cancel_echo(mic, agent_voice, 240)
    left = rms([c - o for c, o in zip(cleaned, caller)])
    before = rms([m - o for m, o in zip(mic, caller)])
    print(f"echo       agent voice heard at gain {gain:.2f}  echo cut by {20 * math.log10(before / left):.0f} dB")

    louder, boost = normalise(cleaned)
    print(f"level      caller rms {rms(cleaned):.0f} -> {rms(louder):.0f}  boost x{boost:.1f}")

    start = time.perf_counter()
    for i in range(0, len(louder), FRAME):
        normalise(louder[i:i + FRAME])
    per_frame = (time.perf_counter() - start) / (len(louder) / FRAME)
    print(f"real time  each 20 ms frame processed well inside 20 ms: {per_frame < 0.020}")


main()
```

### 5.2 What You Will See

Save the file as live_audio.py and run `python live_audio.py`.

```text
decode     8000 bytes of phone audio -> 8000 samples  error 1.7%
jitter     50 frames of 20 ms  9 arrived out of order  1 lost and filled with silence  1 too late and dropped  50 played
echo       agent voice heard at gain 0.45  echo cut by 71 dB
level      caller rms 636 -> 5084  boost x8.0
real time  each 20 ms frame processed well inside 20 ms: True
```

### 5.3 How the Code Works

1. **ulaw_encode and ulaw_decode.** Pack each sample into one byte and back.
2. **jitter_buffer.** Holds up to three frames and plays them in sequence. A missing frame becomes silence and a frame that comes after its turn is dropped.
3. **cancel_echo.** Lines up the reply audio with the microphone and works out how loud the echo is. Then it subtracts it. Real echo cancellers such as the one in WebRTC use an adaptive filter that keeps learning the delay and the room as the call goes on.
4. **normalise.** Scales toward a target level but never by more than eight times.
5. **The timing loop.** Runs the level step on each 20 millisecond frame and checks that the average time is below the frame length.

Look at each line. Packing into mu law and back added an error of only 1.7 percent of the signal level. Nine packets came out of order and were fixed while one lost frame became silence. The echo was found at its true strength of 0.45 and removed. The quiet caller was raised eight times and the cap stopped it there. Real rooms with moving phones give far less echo reduction than this clean example.

### 5.4 Try These Changes Yourself

1. Set the jitter buffer depth to 1 and count how many frames arrive too late.
2. Raise the boost cap to 20 and think about what happens to background noise.
3. Change the echo delay given to cancel_echo to 200 and see the result get worse.

---

## 6. Common Mistakes

These mistakes make calls choppy or confusing.

### 6.1 Mistakes Teams Make

- Reading audio in the same loop that waits for the model.
- Feeding phone bytes to a model without decoding them.
- Ignoring echo from speakerphones.
- Boosting quiet audio with no cap.
- Using a big jitter buffer that adds delay.
- Never measuring time spent on each frame.

> **Golden Rule**
> 
> Measure how long each frame takes and alert well before it reaches the frame length. Audio that falls behind never catches up on its own.

---

## 7. Interview Questions

These questions check whether you can handle live audio.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a frame? | A short slice of audio such as 20 milliseconds. |
| What does a jitter buffer do? | Reorders packets and fills gaps before playback. |
| Why remove echo? | So the agent does not hear and answer its own voice. |
| How is echo removed? | Subtract the known playback at the right delay and strength. |
| Why keep audio and agent loops apart? | So slow model calls never stop the audio. |
| What does real time mean here? | Work on a frame ends before the next frame arrives. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Audio arrives every 20 milliseconds and cannot wait.
- Reorder and decode and clean every frame.
- Use the agent's playback to cancel echo.
- Even out levels with a cap.
- Join a fast audio loop and a slow agent loop with queues.

### 8.2 What Comes Next

Clean audio can now flow both ways. The next lesson **Streaming Conversations** covers passing partial results through every stage.

