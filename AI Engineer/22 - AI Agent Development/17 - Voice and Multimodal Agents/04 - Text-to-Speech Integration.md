# Text-to-Speech Integration

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-text-to-speech-integration

A voice agent is judged by how it sounds. **Text to speech** is the model that turns the agent's written reply into audio. Modern voices sound natural on plain sentences. They still stumble on things people write but never say. Prices with symbols and dates with slashes and short forms such as approx all need care. Local place names often come out wrong. Speed matters too because the caller hears nothing until the first audio is ready. Integrating text to speech well means preparing the text and choosing how to send it.

![The agent reply as text has numbers and dates written as words. A pronunciation list fixes names. Markup adds sentences and pauses. The voice speaks sentence by sentence and the audio matches the line's rate](../images/aad-text-to-speech-integration/overview.png)

*Most of the work happens before the voice model sees the text.*

This lesson covers how to prepare text for a voice and how to fix names. It also covers markup and speed and cost. A Python example then turns an auction price reply into speakable text and measures how soon the voice starts.

---

## 1. Understanding Text to Speech

These words describe turning text into a voice.

- **Voice:** A named speaker style offered by the speech service.
- **Text normalisation:** Rewriting numbers and dates and symbols and short forms as spoken words.
- **Pronunciation list:** A list of hard words with a spelling that sounds right. It is also called a lexicon.
- **SSML:** Speech Synthesis Markup Language. Tags that add pauses and stress and pronunciations.
- **Time to first audio:** How long the caller waits before hearing the first sound.
- **Phrase cache:** Saved audio for sentences the agent says often.

> 💡 **Think of It Like This**
> 
> Think of the announcer at a cardamom auction hall in Theni who reads the day's results on local radio. He does not read the price sheet as printed. He writes 2,450 out in full words on his script.
> 
> He keeps a note on how to say each estate name. He starts reading the first line while his helper is still writing the rest. His opening greeting is recorded once and played every day.
> 
> **Writing the price in words is text normalisation and the note on names is the pronunciation list. Reading while the rest is written is sentence streaming. The recorded greeting is the phrase cache.**

---

## 2. A Real Story: The Price That Sounded Wrong

Theni district in Tamil Nadu sits at the foot of the Western Ghats. Cardamom from its hill estates is sold through e-auctions at Bodinayakanur.

### 2.1 The Setup

A growers association in Theni set up a phone line that read out the day's auction results. President Chinnasamy Muthaiah wanted small growers to hear prices before local traders called them. Developer Saranya Velmurugan sent the agent's text replies straight to a text to speech service.

### 2.2 What Went Wrong

The replies were written for a screen. The voice read Rs 2,450/kg as R S two four five zero slash K G. Even the date 14/11 came out as fourteen slash eleven. Bodinayakanur was mangled so badly that callers were unsure which auction it meant.

Some growers heard those four digits and thought the price had crashed. A few sold to local traders that afternoon at far below the auction rate. Each reply also took almost two seconds to start because the whole answer was made before any of it played.

![The reply was sent to the voice as written. The price was read digit by digit. The town name was mangled. Growers sold cheap thinking prices had fallen](../images/aad-text-to-speech-integration/raw-text.png)

*Written forms are not spoken forms.*

### 2.3 Preparing Text for the Voice

Saranya added a preparation step between the agent and the voice.

> 💡 **Step by Step**
> 
> - Prices and weights and dates were rewritten as words in the Indian number system.
> - Short forms such as Avg and approx were expanded.
> - A pronunciation list gave easy spellings for town and estate names.
> - The reply was split into sentences with short pauses between them.
> - The first sentence was sent alone so audio started at once.
> - Common lines such as the greeting were cached.

---

## 3. Preparing Text for a Voice

Every written form that a voice might misread needs a rule.

| Written | Spoken | Rule |
|---|---|---|
| Rs 2,450/kg | two thousand four hundred fifty rupees a kilo | Price with unit |
| 1,20,000 kg | one lakh twenty thousand kilos | Indian number system |
| 14/11 | fourteen November | Day and month |
| Avg. | Average | Short form |
| Bodinayakanur | Bodi naaya ka noor | Pronunciation list |
| 9840012345 | nine eight four and so on one digit at a time | Phone numbers digit by digit |

> **Golden Rule**
> 
> Rewrite numbers and dates and symbols as words before the text reaches the voice. Never leave the reading of a price to chance.

---

## 4. Markup and Pronunciation

Many cloud voices such as Google Cloud Text-to-Speech and Azure AI Speech and Amazon Polly accept SSML. It gives control that plain text cannot. Some newer voice APIs take plain text only. With those the preparation step in section 3 does all the work.

- **Sentences:** Mark each sentence so the voice pauses in the right places.
- **Breaks:** Add a short pause before key facts such as a price.
- **Say as:** Tell the voice to read a value as digits or a date or a phone number.
- **Phonemes:** Give the exact sounds for a name when a respelling is not enough.
- **One voice:** Fix the voice name in settings so it never changes between calls.

---

## 5. Speed and Cost

Callers wait for the first sound. Making the whole reply first wastes that time.

![Sending the whole reply at once means the voice makes all four sentences and the first sound comes after 1.85 seconds. Sending the first sentence alone lets it play while the rest are made and the first sound comes after 0.20 seconds](../images/aad-text-to-speech-integration/first-audio.png)

*Start speaking as soon as the first sentence is ready.*

- **Stream by sentence:** Send the first sentence as soon as it is ready.
- **Cache common lines:** Greetings and goodbyes and fixed prompts need making only once.
- **Match the line:** Ask for audio at the phone line's rate so nothing needs converting.
- **Keep replies short:** Every word costs time and money.

---

## 6. Integrate Text to Speech in Python

This example takes an auction reply written for a screen. It rewrites the price and the date and the weight as words using lakh and thousand. Short forms are expanded and the town name is respelled. It builds SSML with pauses between sentences. A stand in voice then times the first sound for a whole reply and for sentence by sentence. A cache is checked on the same reply again and the audio is written at the phone line's rate.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The stand in voice uses fixed timings so the output stays the same.

```python
import array
import re
import tempfile
import wave
from pathlib import Path

ONES = ("zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen "
        "sixteen seventeen eighteen nineteen").split()
TENS = "_ _ twenty thirty forty fifty sixty seventy eighty ninety".split()
MONTHS = "January February March April May June July August September October November December".split()
LEXICON = {"Bodinayakanur": "Bodi naaya ka noor", "Kumily": "Koo mi lee"}
ABBREVIATIONS = {"Avg.": "Average", "approx.": "about"}
PHONE_RATE = 8000


def below_hundred(n):
    return ONES[n] if n < 20 else TENS[n // 10] + ("" if n % 10 == 0 else " " + ONES[n % 10])


def in_words(n):
    parts = []
    for size, name in ((10000000, "crore"), (100000, "lakh"), (1000, "thousand"), (100, "hundred")):
        if n >= size:
            parts.append(f"{in_words(n // size)} {name}")
            n %= size
    if n or not parts:
        parts.append(below_hundred(n))
    return " ".join(parts)


def for_voice(text):
    text = re.sub(r"Rs ([\d,]+)/kg", lambda m: f"{in_words(int(m.group(1).replace(',', '')))} rupees a kilo", text)
    text = re.sub(r"(\d{1,2})/(\d{1,2})", lambda m: f"{in_words(int(m.group(1)))} {MONTHS[int(m.group(2)) - 1]}", text)
    text = re.sub(r"([\d,]+) kg", lambda m: f"{in_words(int(m.group(1).replace(',', '')))} kilos", text)
    for short, full in ABBREVIATIONS.items():
        text = text.replace(short, full)
    for word, said in LEXICON.items():
        text = text.replace(word, said)
    return text


def to_ssml(text):
    sentences = [s.strip() for s in re.split(r"(?<=\.)\s+", text) if s.strip()]
    return "<speak>" + '<break time="300ms"/>'.join(f"<s>{s}</s>" for s in sentences) + "</speak>", sentences


class StandInVoice:
    def __init__(self, voice):
        self.voice = voice
        self.calls = 0

    def synth(self, sentence):
        self.calls += 1
        words = len(sentence.split())
        return 0.15 + 0.05 * words, words / 2.5


def speak_whole(voice, sentences):
    make, _ = voice.synth(" ".join(sentences))
    return make


def speak_streamed(voice, sentences, cache):
    first = None
    for sentence in sentences:
        key = (voice.voice, sentence)
        if key not in cache:
            cache[key] = voice.synth(sentence)
            make = cache[key][0]
        else:
            make = 0.0
        if first is None:
            first = make
    return first


def write_phone_wav(folder, name, seconds):
    with wave.open(str(folder / name), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(PHONE_RATE)
        out.writeframes(array.array("h", [0] * int(seconds * PHONE_RATE)).tobytes())
    with wave.open(str(folder / name), "rb") as back:
        return back.getframerate(), round(back.getnframes() / back.getframerate(), 1)


def main():
    reply = ("Hello. Avg. price at Bodinayakanur on 14/11 was Rs 2,450/kg. "
             "Arrivals were approx. 1,20,000 kg. Shall I read the top lot?")
    spoken = for_voice(reply)
    ssml, sentences = to_ssml(spoken)
    print(f"text   {reply}")
    print(f"spoken {spoken}")
    print(f"ssml   {ssml[:96]}...")
    voice = StandInVoice("ta-IN female 2")
    print(f"whole reply first audio after {speak_whole(voice, sentences):.2f} s")
    cache = {}
    print(f"sentence by sentence first audio after {speak_streamed(voice, sentences, cache):.2f} s")
    before = voice.calls
    speak_streamed(voice, sentences, cache)
    print(f"same reply again  new synth calls {voice.calls - before}  cache size {len(cache)}")
    total = sum(cache[(voice.voice, s)][1] for s in sentences)
    with tempfile.TemporaryDirectory() as tmp:
        rate, seconds = write_phone_wav(Path(tmp), "reply.wav", total)
        print(f"audio  {seconds} s at {rate} Hz for the phone line")


main()
```

### 6.2 What You Will See

Save the file as text_to_speech.py and run `python text_to_speech.py`.

```text
text   Hello. Avg. price at Bodinayakanur on 14/11 was Rs 2,450/kg. Arrivals were approx. 1,20,000 kg. Shall I read the top lot?
spoken Hello. Average price at Bodi naaya ka noor on fourteen November was two thousand four hundred fifty rupees a kilo. Arrivals were about one lakh twenty thousand kilos. Shall I read the top lot?
ssml   <speak><s>Hello.</s><break time="300ms"/><s>Average price at Bodi naaya ka noor on fourteen Nove...
whole reply first audio after 1.85 s
sentence by sentence first audio after 0.20 s
same reply again  new synth calls 0  cache size 4
audio  13.6 s at 8000 Hz for the phone line
```

### 6.3 How the Code Works

1. **in_words.** Writes a number as words with crore and lakh and thousand and hundred.
2. **for_voice.** Rewrites prices and dates and weights and expands short forms and applies the pronunciation list.
3. **to_ssml.** Splits sentences and joins them with 300 millisecond breaks.
4. **StandInVoice.** Takes 0.15 seconds plus 0.05 seconds a word to make audio and counts calls.
5. **speak_streamed.** Makes one sentence at a time and reuses cached sentences.
6. **write_phone_wav.** Writes audio at 8,000 samples a second for the phone line.

Look at the spoken line. The price became plain words with rupees a kilo and the town name was respelled. First audio dropped from 1.85 seconds to 0.20 seconds when sentences were sent one by one. The same reply again needed no new calls to the voice.

### 6.4 Try These Changes Yourself

1. Add Kumily to the reply and see how the pronunciation list changes the spoken line.
2. Change the price to Rs 12,500/kg and check the words.
3. Make the first sentence longer and see the first sound come later.

---

## 7. Common Mistakes

These mistakes make a good voice sound careless.

### 7.1 Mistakes Teams Make

- Sending screen text with symbols to the voice.
- Using the western number system for Indian amounts.
- Letting the voice guess local names.
- Making the whole reply before playing any of it.
- Paying again for the same greeting on every call.
- Letting the voice change when the service changes its defaults.

> **Golden Rule**
> 
> Keep a list of the twenty words your callers hear most and listen to each one. Fix the bad ones in the pronunciation list before launch.

---

## 8. Interview Questions

These questions check whether you can integrate text to speech.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is text normalisation? | Rewriting numbers and dates and symbols as spoken words. |
| How do you fix a misread name? | Add it to a pronunciation list or give phonemes in SSML. |
| What is SSML for? | Pauses and stress and how values and names are read. |
| How do you cut time to first audio? | Send the first sentence alone and play it while the rest are made. |
| Why cache phrases? | Common lines need making only once. |
| Why match the audio rate to the line? | So no conversion is needed and quality stays good. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Prepare text for the ear before the voice sees it.
- Use the Indian number system for Indian amounts.
- Keep a pronunciation list for names.
- Stream by sentence to start speaking sooner.
- Cache common lines and keep one fixed voice.

### 9.2 What Comes Next

Hearing and speaking both work on raw audio. The next lesson **Real-Time Audio Processing** covers handling that audio as it flows.

