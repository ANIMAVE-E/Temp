# Introduction to Voice Agents

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-voice-agents

Many people would rather talk than type. A farmer in a field or a driver on the road or an elder who cannot read small text all find a phone call easier than an app. A **voice agent** is an agent that people talk to. It listens to speech and works out when the person has finished. It turns the speech into text and thinks with the same tools a text agent uses. Then it shapes the reply for the ear and speaks it back. The thinking part is familiar from earlier modules. The new parts are listening and speaking and the strict timing of a live conversation.

![Listen and spot the end of speech. Turn speech into text. The agent thinks and uses tools. Shape the reply for the ear. Speak the reply and listen again](../images/aad-introduction-to-voice-agents/overview.png)

*A voice agent wraps a familiar agent in ears and a voice.*

This lesson introduces the parts of a voice agent and what makes talking different from typing. A Python example then runs one full turn on a real audio file. It finds the end of the caller's speech and turns a screen style reply into a short spoken one.

---

## 1. Understanding Voice Agents

These words appear in every lesson of this module.

- **Voice agent:** An agent that takes speech in and gives speech out.
- **Speech to text:** A model that turns audio into written words. It is also called STT or speech recognition.
- **Text to speech:** A model that turns written words into audio. It is also called TTS.
- **Turn:** One person speaking until they stop and hand over to the other.
- **End of speech:** The moment the agent decides the caller has finished talking.
- **Latency:** The gap between the caller stopping and the agent starting to speak.

> 💡 **Think of It Like This**
> 
> Think of a helpful shopkeeper at a mango market in Krishnagiri who answers the phone. He listens until the caller stops. He hears the words and thinks about the answer. Then he replies in a few plain words.
> 
> He does not read his price ledger aloud line by line. He says the one price the caller asked about and offers more.
> 
> **Listening till the caller stops is end of speech detection. Hearing the words is speech to text. Saying a short answer instead of reading the ledger is shaping the reply for the ear.**

---

## 2. A Real Story: The Chatbot on the Phone

Krishnagiri in Tamil Nadu is one of the biggest mango growing districts in India. During the season farmers check the market price every morning before they pick.

### 2.1 The Setup

A farmer producer company in Krishnagiri had a text chatbot that gave daily mango prices on its website. Chief executive Murugesan Gounder wanted farmers to get the same answers by phone. Developer Revathi Krishnan connected the chatbot to a phone line. She added a speech to text model in front and a text to speech voice behind it.

### 2.2 What Went Wrong

The chatbot wrote its answers for a screen. The voice read out the stars of bold text and the dashes of each bullet. It spelled out a web link letter by letter. One answer about Alphonso prices took twelve seconds to speak.

The phone line also waited a fixed four seconds of silence before it replied. Callers thought the line had dropped and spoke again over the reply. In the first week almost half the callers hung up before they heard a price.

![A text chatbot was put on a phone line. It read stars and links aloud and left long silences before replies. Farmers hung up before hearing the price](../images/aad-introduction-to-voice-agents/chatbot-on-phone.png)

*A screen answer is not a spoken answer.*

### 2.3 Building a Real Voice Agent

Revathi rebuilt the phone service as a voice agent.

> 💡 **Step by Step**
> 
> - The agent listened for half a second of quiet to know the caller had finished.
> - Speech to text turned the question into words with a confidence score.
> - The same price tool answered the question.
> - A shaping step removed marks and links and kept the first two points.
> - The voice spoke the short answer and offered to tell more.

---

## 3. The Parts of a Voice Agent

Every voice agent has the same chain of parts. The next few lessons in this module take these parts one at a time. Later lessons then add interruptions and conversation state and images and documents.

![Audio comes in from a microphone or phone. Voice activity detection finds speech. Speech to text writes the words. The agent uses tools and state. Text to speech turns the reply into audio that goes out](../images/aad-introduction-to-voice-agents/parts.png)

*Six parts and the agent sits in the middle.*

| Part | Job | What Goes Wrong Without Care |
|---|---|---|
| Audio in | Capture the caller's voice | Noise and echo and poor phone lines |
| Voice activity detection | Find where speech starts and stops | Cuts people off or waits too long |
| Speech to text | Turn audio into words | Wrong words for names and numbers |
| Agent | Think and call tools | Answers written for a screen |
| Text to speech | Turn the reply into audio | Odd reading of symbols and amounts |
| Audio out | Play the reply | Talks over the caller |

> **Golden Rule**
> 
> Write every reply for the ear before it reaches the voice. Symbols and links and long lists that look fine on a screen sound broken when spoken.

---

## 4. Why Talking Is Different From Typing

The agent in the middle can be the same one. The conversation around it changes a lot.

- **Timing matters:** People expect a reply within about a second. A few seconds of silence feels like a dropped call.
- **No scrolling back:** A listener cannot reread an answer so replies must be short.
- **No formatting:** Bold and bullets and tables do not exist in speech.
- **Mishearing happens:** Speech to text can get names and numbers wrong so key facts need confirming.
- **People interrupt:** Callers speak over the agent and expect it to stop and listen.
- **Turns overlap:** The agent must decide when the caller has really finished.

---

## 5. Run One Voice Turn in Python

This example writes a real audio file with quiet then a burst of sound then quiet. A listener measures the loudness of each short frame to find the start and end of speech. Words come from a stand in transcriber. The price agent replies with a screen style answer. A shaping step turns it into a short spoken reply. Last a stand in voice writes audio files whose length matches the speaking time.

### 5.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Real systems swap the stand in transcriber and voice for speech models. Later lessons in this module cover them.

```python
import array
import math
import re
import tempfile
import wave
from pathlib import Path

RATE = 16000
FRAME_MS = 20
WORDS_PER_SECOND = 2.5

PRICES = {"alphonso": 42, "totapuri": 18, "banganapalli": 35}


def caller_audio():
    samples = array.array("h")
    for second, loud in ((0.4, False), (1.6, True), (0.9, False)):
        for n in range(int(second * RATE)):
            t = n / RATE
            wave_value = 0.5 * math.sin(2 * math.pi * 180 * t) + 0.3 * math.sin(2 * math.pi * 420 * t)
            level = 9000 if loud else 120
            samples.append(int(level * wave_value))
    return samples


def write_wav(path, samples):
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(samples.tobytes())


def read_wav(path):
    with wave.open(str(path), "rb") as src:
        samples = array.array("h")
        samples.frombytes(src.readframes(src.getnframes()))
        return samples, src.getframerate()


def listen(samples, rate, threshold=1000, end_silence_ms=500):
    size = rate * FRAME_MS // 1000
    start = None
    quiet = 0
    for index in range(0, len(samples) - size + 1, size):
        frame = samples[index:index + size]
        rms = math.sqrt(sum(v * v for v in frame) / size)
        now_ms = index * 1000 // rate
        if rms >= threshold:
            if start is None:
                start = now_ms
            quiet = 0
        elif start is not None:
            quiet += FRAME_MS
            if quiet >= end_silence_ms:
                return start, now_ms - quiet + FRAME_MS, now_ms + FRAME_MS
    return start, None, None


def transcribe(clip_name):
    scripted = {"caller.wav": ("what is the alphonso price today", 0.93)}
    return scripted[clip_name]


def agent(text):
    variety = next((name for name in PRICES if name in text), None)
    if variety is None:
        return "**Sorry.** I could not find that variety. See https://mandi.example/krishnagiri for the full list."
    price = PRICES[variety]
    return (f"**{variety.title()} today**\n- Rs {price}/kg at the Krishnagiri market\n- Rs {price - 4}/kg at the farm gate\n"
            f"- Arrivals are high so prices may fall\nSee https://mandi.example/krishnagiri for the full table.")


def for_speech(text, keep=2):
    text = re.sub(r"https?://\S+", "", text)
    text = re.sub(r"See\s+for the full \w+\.", "", text)
    text = text.replace("**", "").replace("- ", "")
    text = re.sub(r"Rs (\d+)/kg", r"\1 rupees a kilo", text)
    parts = [part.strip(" .") for part in re.split(r"[\n.]+", text) if part.strip(" .")]
    spoken = ". ".join(parts[:keep]) + "."
    if len(parts) > keep:
        spoken += " Shall I tell you more?"
    return spoken


def speak(text, folder, name):
    seconds = round(len(text.split()) / WORDS_PER_SECOND, 1)
    samples = array.array("h", [0] * int(seconds * RATE))
    write_wav(folder / name, samples)
    return seconds


def main():
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        write_wav(folder / "caller.wav", caller_audio())
        samples, rate = read_wav(folder / "caller.wav")
        start, end, decided = listen(samples, rate)
        print(f"listen     speech from {start} ms to {end} ms  turn ended at {decided} ms")
        text, confidence = transcribe("caller.wav")
        print(f"transcribe '{text}'  confidence {confidence}")
        reply = agent(text)
        print("agent      text reply written for a screen:")
        for line in reply.splitlines():
            print(f"             {line}")
        raw_seconds = speak(reply, folder, "raw.wav")
        spoken = for_speech(reply)
        voice_seconds = speak(spoken, folder, "reply.wav")
        marks = f"stars {reply.count('*')}  dashes {reply.count(chr(10) + '- ')}  links {len(re.findall(r'https?://', reply))}"
        print(f"speak raw  {raw_seconds} s and the voice reads out {marks}")
        print(f"for speech '{spoken}'")
        print(f"speak      {voice_seconds} s")
        print(f"files      {sorted(p.name for p in folder.iterdir())}")


main()
```

### 5.2 What You Will See

Save the file as voice_turn.py and run `python voice_turn.py`.

```text
listen     speech from 400 ms to 2000 ms  turn ended at 2500 ms
transcribe 'what is the alphonso price today'  confidence 0.93
agent      text reply written for a screen:
             **Alphonso today**
             - Rs 42/kg at the Krishnagiri market
             - Rs 38/kg at the farm gate
             - Arrivals are high so prices may fall
             See https://mandi.example/krishnagiri for the full table.
speak raw  12.0 s and the voice reads out stars 4  dashes 3  links 1
for speech 'Alphonso today. 42 rupees a kilo at the Krishnagiri market. Shall I tell you more?'
speak      6.0 s
files      ['caller.wav', 'raw.wav', 'reply.wav']
```

### 5.3 How the Code Works

1. **caller_audio.** Makes 0.4 seconds of quiet and 1.6 seconds of loud sound and 0.9 seconds of quiet at 16,000 samples a second.
2. **write_wav and read_wav.** Save and load a real WAV file with the wave module.
3. **listen.** Measures loudness in 20 millisecond frames and ends the turn after 500 milliseconds of quiet.
4. **transcribe.** A stand in for speech to text that returns words and a confidence score.
5. **agent.** Looks up the price and writes a reply with bold text and bullets and a link.
6. **for_speech.** Removes marks and links and says rupees a kilo and keeps two points and offers more.
7. **speak.** Works out speaking time at 2.5 words a second and writes a silent audio file of that length.

Look at the turn line. Speech ran from 400 to 2000 milliseconds and the turn ended at 2500 after half a second of quiet. The screen reply would have taken 12 seconds and read out marks and a link. The spoken reply took 6 seconds and still ended with an offer to tell more.

### 5.4 Try These Changes Yourself

1. Change end_silence_ms to 1500 and see how much later the turn ends.
2. Ask about Totapuri by changing the scripted words.
3. Set keep to 3 in for_speech and compare the speaking time.

---

## 6. Common Mistakes

These mistakes come from treating a voice agent as a chatbot with a speaker.

### 6.1 Mistakes Teams Make

- Sending screen formatted replies to the voice.
- Reading out every item in a long list.
- Waiting a fixed few seconds before every reply.
- Never confirming names and numbers that were heard.
- Ignoring callers who speak over the agent.
- Testing only with clean audio in a quiet room.

> **Golden Rule**
> 
> Measure the gap between the caller stopping and the agent starting to speak. That one number decides whether the call feels natural.

---

## 7. Interview Questions

These questions check whether you understand voice agents.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a voice agent? | An agent that takes speech in and gives speech out. |
| What are its main parts? | Audio in and voice detection and speech to text and the agent and text to speech and audio out. |
| Why shape replies for speech? | Marks and links and long lists sound broken when spoken. |
| What is end of speech detection? | Deciding when the caller has finished talking. |
| Why does latency matter so much? | Long silence feels like a dropped call. |
| Why confirm names and numbers? | Speech to text can mishear them. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A voice agent listens and transcribes and thinks and speaks.
- The agent in the middle can be the same as a text agent.
- Replies must be short and plain for the ear.
- Timing and turn taking decide how natural it feels.
- Key facts heard from speech need confirming.

### 8.2 What Comes Next

Voice changes a lot more than the input and output. The next lesson **Voice Agents vs Text-Based Agents** compares the two side by side.

