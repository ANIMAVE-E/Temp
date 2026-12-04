# Speech-to-Text Integration

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-speech-to-text-integration

Every voice agent depends on its ears. **Speech to text** is the model that turns audio into words. Integrating it well takes more than sending audio and reading back a string. The audio must be in the format the model expects. Names and product words the model rarely hears need hints. Many services can return several possible transcripts with a confidence score for each. Spoken numbers must become digits before the agent can use them. A team also needs a way to measure how often the transcript is wrong.

![Caller audio has its format checked and fixed. A recogniser with phrase hints returns several options with confidence. The best one is picked and its numbers are turned into digits. Clean text goes to the agent](../images/aad-speech-to-text-integration/overview.png)

*Good ears need more than one call to a model.*

This lesson covers audio formats and what a speech service returns. It also covers how to improve accuracy and how to measure it. A Python example then fixes phone audio and picks the right transcript of an order.

---

## 1. Understanding Speech to Text

These words come up whenever speech is turned into text.

- **Sample rate:** How many audio samples are recorded each second. Phone audio is usually 8,000 and many models expect 16,000.
- **Transcript:** The words the model heard.
- **Alternatives:** Other possible transcripts the model ranked lower. They are also called the n best list.
- **Phrase hints:** Words and names given to the model or used afterwards to favour the right spelling.
- **Normalisation:** Turning spoken forms such as fifteen hundred into written forms such as 1500.
- **Word error rate:** The share of words that were wrong or missing or extra. It is also called WER.

> 💡 **Think of It Like This**
> 
> Think of an order clerk at a calendar press in Sivakasi taking orders over a crackly phone. He keeps a card of the press's product names next to the phone. When he is unsure he thinks about what the caller most likely said.
> 
> He writes quantities in figures and not words. If a number sounds odd such as fifty hundred he knows nobody says that and asks again.
> 
> **The product card is the phrase hints and thinking of what else was said is the list of alternatives. Writing figures is normalisation and spotting the odd number is a sanity check.**

---

## 2. A Real Story: Fifty Hundred Calendars

Sivakasi in Tamil Nadu is known for fireworks and printing. Its presses print most of the calendars and diaries sold in India before each new year.

### 2.1 The Setup

A calendar press in Sivakasi took dealer orders through a phone voice agent. Owner Pandiarajan Subbiah wanted orders taken at any hour during the busy season. Developer Meenakshi Sundaram connected the phone line to a speech to text service and passed the top transcript to the order agent.

### 2.2 What Went Wrong

The phone line sent audio at 8,000 samples a second. The code labelled it as 16,000 so the model heard fast squeaky speech. Accuracy dropped badly for days before anyone checked the format.

Even after that fix the agent trusted the top transcript. One dealer asked for fifteen hundred wall calendars. The top result said fifty hundred and the agent wrote down 5,000. So the press printed 3,500 extra calendars that nobody had ordered.

![Phone audio was sent at the wrong rate. The top result was trusted blindly. Fifteen hundred was heard as fifty hundred and 3,500 extra calendars were printed](../images/aad-speech-to-text-integration/top-result.png)

*The first answer from the model is only a guess.*

### 2.3 Careful Integration

Meenakshi rebuilt the step between the phone and the agent.

> 💡 **Step by Step**
> 
> - Audio was checked for rate and channels and sample size and converted if needed.
> - The service was asked for several alternatives instead of one.
> - Product names were given as phrase hints.
> - Number phrases that nobody says such as fifty hundred were ruled out.
> - Spoken numbers were turned into digits and quantities were read back to the dealer.
> - Recorded test calls were scored for word error rate every week.

---

## 3. What a Speech Service Returns

Most speech to text services return more than one string. Use everything they give you.

| Field | Meaning | Use |
|---|---|---|
| Transcript | The most likely words | Starting point for the agent |
| Confidence | How sure the model is from 0 to 1 | Decide when to read back |
| Alternatives | Other likely transcripts | Rescue names and numbers |
| Word timings | When each word started and ended | Line up with interruptions |
| Is final | Whether more audio may change the result | Act only on final results |
| Language | The language the model detected | Route to the right agent |

---

## 4. Audio Format and Two Ways to Send It

A wrong format quietly ruins accuracy. Check it before every request.

- **Sample rate:** Match what the model expects or convert the audio.
- **Channels:** Most models want one channel. Mix stereo down first.
- **Sample size:** Plain audio is usually 16 bits for each sample.
- **Encoding:** Phone systems often send compressed audio that must be decoded first.

There are also two ways to send audio. Batch sends a whole recording and gets one result. Streaming sends small chunks while the person talks and gets partial words as they come.

![Batch sends a whole recording and waits for it to end before one final transcript. Streaming sends small chunks as they come and returns partial words while speaking and a final transcript at the end of speech](../images/aad-speech-to-text-integration/batch-stream.png)

*Live calls need streaming. Recordings can use batch.*

Live voice agents use streaming because waiting for the whole recording adds seconds. Batch suits voice notes and call recordings that are processed later.

---

## 5. Improving and Measuring Accuracy

Accuracy improves through small steps around the model.

- **Phrase hints:** List product names and place names and staff names.
- **Use alternatives:** A lower ranked option often has the right name.
- **Sanity checks:** Rule out numbers and dates that cannot be right.
- **Normalise:** Turn spoken numbers and amounts into digits before the agent reads them.
- **Measure word error rate:** Score a fixed set of recorded calls after every change.
- **Test real audio:** Use phone lines and noisy places and the accents of real callers.

> **Golden Rule**
> 
> Never trust the top transcript for names and numbers. Use alternatives and phrase hints and sanity checks and read the key facts back.

---

## 6. Integrate Speech to Text in Python

This example writes two seconds of phone audio at 8,000 samples a second. A loader spots the wrong rate and converts it to 16,000. A stand in recogniser returns three alternatives for a dealer's order. The code scores each with phrase hints and a number check. It measures word error rate for each choice and turns the spoken numbers into digits.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Some real services such as Google Cloud Speech-to-Text return a list of alternatives with confidence when you ask for more than one. Others return only the top transcript. Then phrase hints and number checks and read backs matter even more.

```python
import array
import math
import tempfile
import wave
from pathlib import Path

MODEL_RATE = 16000
PHRASES = ["wall calendar", "daily sheet calendar", "diary", "matchbox label"]
UNITS = {"one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8, "nine": 9,
         "ten": 10, "twelve": 12, "fifteen": 15, "twenty": 20, "thirty": 30, "forty": 40, "fifty": 50}


def phone_audio(path):
    samples = array.array("h", (int(6000 * math.sin(2 * math.pi * 300 * n / 8000)) for n in range(8000 * 2)))
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(8000)
        out.writeframes(samples.tobytes())


def load_for_model(path):
    with wave.open(str(path), "rb") as src:
        rate, channels, width = src.getframerate(), src.getnchannels(), src.getsampwidth()
        samples = array.array("h")
        samples.frombytes(src.readframes(src.getnframes()))
    problems = []
    if channels != 1:
        problems.append(f"{channels} channels")
    if width != 2:
        problems.append(f"{8 * width} bit samples")
    if rate != MODEL_RATE:
        problems.append(f"{rate} Hz")
        step = rate / MODEL_RATE
        samples = array.array("h", (
            int(samples[int(i * step)] + (samples[min(int(i * step) + 1, len(samples) - 1)] - samples[int(i * step)]) * (i * step % 1))
            for i in range(int(len(samples) / step))))
    return samples, problems


def recognise(samples):
    return [
        ("send fifteen hundred wall calender and fifty dairy", 0.62),
        ("send fifty hundred wall calendar and fifty diary", 0.58),
        ("send fifteen hundred wall calendar and fifty diary", 0.55),
    ]


def hint_score(text):
    return sum(text.count(phrase) for phrase in PHRASES)


def numbers_ok(text):
    words = text.split()
    return all(not (word == "hundred" and (i == 0 or UNITS.get(words[i - 1], 0) >= 20)) for i, word in enumerate(words))


def pick(alternatives, check_numbers):
    return max(alternatives, key=lambda alt: (numbers_ok(alt[0]) if check_numbers else True, hint_score(alt[0]), alt[1]))


def to_number(words):
    total, current = 0, 0
    for word in words:
        if word == "hundred":
            current *= 100
        elif word == "thousand":
            total, current = total + current * 1000, 0
        else:
            current += UNITS[word]
    return total + current


def normalise(text):
    out, run = [], []
    for word in text.split() + [""]:
        if word in UNITS or (run and word in ("hundred", "thousand")):
            run.append(word)
            continue
        if run:
            out.append(str(to_number(run)))
            run = []
        if word:
            out.append(word)
    return " ".join(out)


def wer(reference, hypothesis):
    ref, hyp = reference.split(), hypothesis.split()
    row = list(range(len(hyp) + 1))
    for i, r in enumerate(ref, 1):
        prev, row[0] = row[0], i
        for j, h in enumerate(hyp, 1):
            prev, row[j] = row[j], min(row[j] + 1, row[j - 1] + 1, prev + (r != h))
    return row[-1] / len(ref)


def main():
    reference = "send fifteen hundred wall calendar and fifty diary"
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "order.wav"
        phone_audio(path)
        samples, problems = load_for_model(path)
        print(f"audio      fixed {problems} -> {len(samples)} samples at {MODEL_RATE} Hz")
        alternatives = recognise(samples)
        top = alternatives[0]
        for text, confidence in alternatives:
            print(f"  option   {confidence:.2f}  hints {hint_score(text)}  numbers ok {numbers_ok(text)}  {text}")
        hinted = pick(alternatives, False)
        chosen = pick(alternatives, True)
        print(f"top only   WER {wer(reference, top[0]):.2f}  {normalise(top[0])}")
        print(f"hints      WER {wer(reference, hinted[0]):.2f}  {normalise(hinted[0])}")
        print(f"hints and number check  WER {wer(reference, chosen[0]):.2f}  {normalise(chosen[0])}")


main()
```

### 6.2 What You Will See

Save the file as speech_to_text.py and run `python speech_to_text.py`.

```text
audio      fixed ['8000 Hz'] -> 32000 samples at 16000 Hz
  option   0.62  hints 0  numbers ok True  send fifteen hundred wall calender and fifty dairy
  option   0.58  hints 2  numbers ok False  send fifty hundred wall calendar and fifty diary
  option   0.55  hints 2  numbers ok True  send fifteen hundred wall calendar and fifty diary
top only   WER 0.25  send 1500 wall calender and 50 dairy
hints      WER 0.12  send 5000 wall calendar and 50 diary
hints and number check  WER 0.00  send 1500 wall calendar and 50 diary
```

### 6.3 How the Code Works

1. **load_for_model.** Reads the WAV file and reports any wrong rate or channels or size. It converts the rate by blending neighbouring samples.
2. **recognise.** A stand in that returns three alternatives with confidence scores.
3. **hint_score.** Counts known product phrases in each option.
4. **numbers_ok.** Rules out a hundred that follows a word of twenty or more.
5. **pick.** Prefers options that pass the number check then hints then confidence.
6. **normalise.** Turns runs of number words into digits.
7. **wer.** Counts word edits against the true words using edit distance.

Look at the three result lines. The top option misspelled both products. Hints alone fixed the names but chose fifty hundred and gave 5000. Hints with the number check found the right order with a word error rate of zero.

### 6.4 Try These Changes Yourself

1. Remove diary from PHRASES and see which option wins.
2. Write the audio at 16,000 and see the problems list go empty.
3. Add an alternative that says two thousand wall calendar and check the normalised text.

---

## 7. Common Mistakes

These mistakes make the agent act on words nobody said.

### 7.1 Mistakes Teams Make

- Sending audio in a format the model does not expect.
- Using only the top transcript.
- Giving no hints for product and place names.
- Passing spoken numbers to the agent as words.
- Measuring accuracy on clean studio audio only.
- Acting on partial results before the final one arrives.

> **Golden Rule**
> 
> Keep a set of real recorded calls with their true words. Score word error rate on them after every change to the speech step.

---

## 8. Interview Questions

These questions check whether you can integrate speech to text.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why check the sample rate? | A wrong rate makes the model hear distorted speech. |
| What are alternatives? | Other likely transcripts ranked below the top one. |
| What do phrase hints do? | Favour names and words the model rarely hears. |
| What is normalisation? | Turning spoken forms such as fifteen hundred into 1500. |
| What is word error rate? | The share of words that were wrong or missing or extra. |
| When should you use streaming? | For live calls where waiting for the whole recording is too slow. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Check the audio format before every request.
- Ask for alternatives and use phrase hints.
- Rule out impossible numbers and read key facts back.
- Turn spoken numbers into digits.
- Measure word error rate on real calls.

### 9.2 What Comes Next

The agent can now hear. The next lesson **Text-to-Speech Integration** covers how it speaks.

