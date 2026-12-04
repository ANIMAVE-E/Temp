# Voice Agents vs Text-Based Agents

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-voice-agents-vs-text-based-agents

A team that already has a good text agent often wants a voice version next. The tools and the rules and the knowledge can stay the same. Almost everything around them has to change. A reader can scan a list of nine items in a second. Someone listening has to hold each one in memory. Typed numbers are exact while spoken ones may be misheard. Chat users wait happily while a typing dot shows. A caller who hears nothing for two seconds thinks the line is dead. This lesson compares the two so that a voice agent is designed for talk and not copied from chat.

![Typed messages and spoken words after transcription both reach a shared agent core with tools and rules. A text front end shows full lists and marks. A voice front end keeps replies short and confirms what it heard](../images/aad-voice-agents-vs-text-based-agents/overview.png)

*Share the core and build a separate front end for each channel.*

It covers the main differences in input and output and timing and errors. A Python example then sends the same three answers down both channels and prints them side by side.

---

## 1. Understanding the Two Channels

These words describe how the two kinds of agent differ.

- **Channel:** The way a person reaches the agent such as chat or a phone call.
- **Agent core:** The part with tools and rules and memory that both channels can share.
- **Front end:** The layer that turns the core's answer into text or speech for one channel.
- **Transcription error:** A word the speech model heard wrongly.
- **Read back:** Saying a heard fact back to the caller to check it.
- **Filler:** A short phrase such as one moment that fills silence while a tool works.

> 💡 **Think of It Like This**
> 
> Think of the auction clerk at the Cuddalore fishing harbour. Traders who come to his desk see the full price board on the wall. Boat owners who phone him get a different service.
> 
> On the phone he names the three prices they care about and asks if they want more. He repeats every boat number back before he writes it in his book. When he has to check the ledger he says one moment so the caller does not hang up.
> 
> **The price board is the text front end and the phone talk is the voice front end. Repeating the boat number is the read back. Saying one moment is the filler.**

---

## 2. A Real Story: The Chat Flow on a Call

Cuddalore is a port town on the Tamil Nadu coast. Fishing boats from the villages around it land their catch at the harbour every morning.

### 2.1 The Setup

A fishermen's cooperative in Cuddalore ran a chat agent on its website. Members used it to check which landing centres were open and to log catch slips against their boat number. Secretary Arumugam Pillai wanted members at sea to use it by phone. Developer Jothi Lakshmanan put speech to text and a voice on the same chat flow.

### 2.2 What Went Wrong

Asked which centres were open the agent read out nine village names in a row. Most callers forgot the first by the time the last one came. When a caller gave his boat number the speech model sometimes swapped two digits. The chat flow had never needed to check a typed number so it saved the wrong one.

In one month sixty catch slips were logged against the wrong boats. Payments for those slips went to other members and took weeks to sort out.

![The chat flow was reused as it was on a call. Nine names were read out in a row. A misheard boat number was saved without a check. Sixty catch slips went on the wrong boats](../images/aad-voice-agents-vs-text-based-agents/same-flow.png)

*A flow that suits typing can hurt a caller.*

### 2.3 One Core With Two Front Ends

Jothi kept the agent core and built a separate voice front end.

> 💡 **Step by Step**
> 
> - The core returned structured answers such as a list or a field or a fact.
> - Chat kept showing full lists with bold titles.
> - The voice front end named the first three items and offered the rest.
> - Boat numbers heard with low confidence were read back digit by digit.
> - A short filler played whenever a tool lookup would take more than a second.

---

## 3. How the Two Channels Differ

The same answer needs different handling on each channel.

| Area | Text Agent | Voice Agent |
|---|---|---|
| Input | Exact typed words | Transcribed words that may be wrong |
| Lists | Show every item | Name a few and offer more |
| Formatting | Bold and bullets and links | Plain spoken sentences |
| Numbers | Shown as typed | Read back when they matter |
| Waiting | A typing dot is fine | Silence over a second feels broken |
| Mistakes | User sees and edits the text | Agent must confirm and allow a redo |
| Interruptions | Rare | Common and must stop the voice |
| Length | A paragraph is fine | Two short sentences at a time |

---

## 4. Confirming What Was Heard

Text agents trust their input. Voice agents cannot.

![A key fact is heard from speech. If confidence is below 0.85 the agent reads it back and asks and saves after a yes. Otherwise it saves and says what was saved](../images/aad-voice-agents-vs-text-based-agents/confirm.png)

*Check the facts that are costly to get wrong.*

- **Pick key facts:** Names and amounts and numbers and dates need checks. Small talk does not.
- **Use the confidence score:** Speech models give one for each result. Low scores trigger a read back.
- **Read back slowly:** Say digits one at a time so the caller can spot a swap.
- **Always say what was saved:** Even confident results are repeated once in short form.

> **Golden Rule**
> 
> Keep one agent core and build a separate front end for voice. Copying a chat flow onto a call carries over habits that only work on a screen.

---

## 5. Compare the Two Channels in Python

This example has one agent core that answers three questions. The first lists open landing centres. Next comes a boat number that the speech model heard with low confidence. The third gives a fish price after a tool lookup. Each answer is shaped once for the screen and once for the ear. Timing and word counts are printed for both.

### 5.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Confidence scores and tool times are fixed values so the output stays the same on every run.

```python
import re

CENTRES = ["Devanampattinam", "Thazhanguda", "Sothikuppam", "Rasapettai", "Chithiraipettai",
           "Pudhupettai", "Samiyarpettai", "Parangipettai", "Annankoil"]
PRICES = {"seer fish": 780, "pomfret": 640, "sardine": 120}
DIGITS = "zero one two three four five six seven eight nine".split()
TOOL_SECONDS = 1.4
TTS_START_SECONDS = 0.3


def core(intent, value=None):
    if intent == "open_centres":
        return {"kind": "list", "title": "Landing centres open today", "items": CENTRES}
    if intent == "boat":
        return {"kind": "field", "name": "boat number", "value": value}
    if intent == "price":
        return {"kind": "fact", "text": f"{value.capitalize()} is Rs {PRICES[value]}/kg at the Cuddalore harbour today."}


def as_text(answer):
    if answer["kind"] == "list":
        return f"**{answer['title']}**\n" + "\n".join(f"- {item}" for item in answer["items"])
    if answer["kind"] == "field":
        return f"Saved {answer['name']} {answer['value']}."
    return answer["text"]


def spell(code):
    parts = []
    for ch in code.replace("-", " ").split():
        parts.append(" ".join(DIGITS[int(c)] if c.isdigit() else c for c in ch))
    return " ".join(parts)


def as_voice(answer, confidence=1.0):
    if answer["kind"] == "list":
        first = " and ".join(answer["items"][:3])
        return f"{len(answer['items'])} centres are open. The first three are {first}. Shall I read the rest?"
    if answer["kind"] == "field":
        if confidence < 0.85:
            return f"I heard {spell(answer['value'])}. Is that right?"
        return f"Got it. Boat {spell(answer['value'])}."
    return re.sub(r"Rs (\d+)/kg", r"\1 rupees a kilo", answer["text"])


def timing(channel, needs_tool):
    wait = TOOL_SECONDS if needs_tool else 0.2
    if channel == "text":
        return f"answer shown after {wait + 0.4:.1f} s with a typing dot"
    if needs_tool:
        return f"says 'One moment' at {TTS_START_SECONDS:.1f} s and the answer at {wait + TTS_START_SECONDS:.1f} s"
    return f"answer starts at {wait + TTS_START_SECONDS:.1f} s"


def show(label, text):
    lines = text.splitlines()
    print(f"  {label:<6}{lines[0]}")
    for line in lines[1:]:
        print(f"  {'':<6}{line}")


def main():
    turns = [
        ("Which landing centres are open today?", core("open_centres"), 1.0, True),
        ("Boat number TN-07-MF-1234", core("boat", "TN-07-MF-1243"), 0.71, False),
        ("What is the seer fish price?", core("price", "seer fish"), 0.95, True),
    ]
    for question, answer, confidence, needs_tool in turns:
        print(f"user: {question}")
        typed = dict(answer, value="TN-07-MF-1234") if answer["kind"] == "field" else answer
        show("text", as_text(typed))
        show("voice", as_voice(answer, confidence))
        print(f"  {'time':<6}text {timing('text', needs_tool)}")
        print(f"  {'':<6}voice {timing('voice', needs_tool)}")
        words_text = len(as_text(typed).split())
        words_voice = len(as_voice(answer, confidence).split())
        print(f"  {'words':<6}text {words_text}  voice {words_voice}  confidence {confidence}")
        print()


main()
```

### 5.2 What You Will See

Save the file as two_channels.py and run `python two_channels.py`.

```text
user: Which landing centres are open today?
  text  **Landing centres open today**
        - Devanampattinam
        - Thazhanguda
        - Sothikuppam
        - Rasapettai
        - Chithiraipettai
        - Pudhupettai
        - Samiyarpettai
        - Parangipettai
        - Annankoil
  voice 9 centres are open. The first three are Devanampattinam and Thazhanguda and Sothikuppam. Shall I read the rest?
  time  text answer shown after 1.8 s with a typing dot
        voice says 'One moment' at 0.3 s and the answer at 1.7 s
  words text 22  voice 18  confidence 1.0

user: Boat number TN-07-MF-1234
  text  Saved boat number TN-07-MF-1234.
  voice I heard T N zero seven M F one two four three. Is that right?
  time  text answer shown after 0.6 s with a typing dot
        voice answer starts at 0.5 s
  words text 4  voice 15  confidence 0.71

user: What is the seer fish price?
  text  Seer fish is Rs 780/kg at the Cuddalore harbour today.
  voice Seer fish is 780 rupees a kilo at the Cuddalore harbour today.
  time  text answer shown after 1.8 s with a typing dot
        voice says 'One moment' at 0.3 s and the answer at 1.7 s
  words text 10  voice 12  confidence 0.95
```

### 5.3 How the Code Works

1. **core.** Returns a structured answer of kind list or field or fact.
2. **as_text.** Shows full lists with a bold title and bullets.
3. **as_voice.** Names three items and offers more and reads back low confidence fields and says rupees a kilo.
4. **spell.** Turns a boat number into letters and digit words.
5. **timing.** Shows when each channel starts to answer and adds a filler for slow tool calls on voice.

Look at the boat number turn. Text saved the typed number at once. Voice heard 1243 instead of 1234 with confidence 0.71 so it read the number back and asked. Also look at the first turn. Voice spoke a filler at 0.3 seconds while text simply showed a typing dot.

### 5.4 Try These Changes Yourself

1. Set the boat confidence to 0.92 and see the voice skip the question.
2. Add a fourth turn that asks for a date and read it back.
3. Raise TOOL_SECONDS to 3 and think about whether one filler is enough.

---

## 6. Common Mistakes

These mistakes come from treating both channels alike.

### 6.1 Mistakes Teams Make

- Reusing chat replies word for word on calls.
- Saving spoken numbers without a read back.
- Leaving silence while tools run.
- Building two separate agents with different rules.
- Reading long lists in full.
- Testing the voice flow by typing.

> **Golden Rule**
> 
> Return structured answers from the core and let each front end decide the words. Lists and fields and facts can then be shown or spoken in the right way.

---

## 7. Interview Questions

These questions check whether you can design for both channels.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What can a text and voice agent share? | The core with tools and rules and memory. |
| How should a voice agent handle long lists? | Name a few and offer the rest. |
| Why read back numbers on voice? | Speech to text can swap or drop digits. |
| What is a filler? | A short phrase that covers a slow tool call. |
| Why return structured answers from the core? | So each front end can phrase them for its channel. |
| How long can a voice agent stay silent? | About a second before callers think the line dropped. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Share the core and give voice its own replies.
- Voice replies are short and plain with a few items at a time.
- Key facts heard from speech are read back.
- Silence needs a filler while tools run.
- Test voice flows by speaking to them.

### 8.2 What Comes Next

Every voice agent starts by turning speech into words. The next lesson **Speech-to-Text Integration** covers that step.

