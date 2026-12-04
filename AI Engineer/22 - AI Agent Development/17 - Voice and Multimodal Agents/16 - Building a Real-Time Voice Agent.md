# Building a Real-Time Voice Agent

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-a-real-time-voice-agent

Each lesson in this module covered one part of a voice agent. A real one runs them all inside every turn of a live call. **Building a real time voice agent** means wiring those parts together so the call feels natural and stays safe. The agent listens and decides when the caller has finished. It hears the words and checks them against rules. It keeps the facts in state and calls tools while a filler covers the wait. Replies are shaped for the ear and streamed sentence by sentence. It stops when the caller cuts in and remembers only what was heard. Every stage is timed on every turn.

![Listen and find the end of the turn. Hear with checks. Use state and tools. Shape the reply for the ear. Stream the voice and allow barge in. Log the time of every stage](../images/aad-building-a-real-time-voice-agent/overview.png)

*Every lesson of the module has a place in one turn.*

This lesson maps each part to the lesson that covered it and gives a safe build order. A Python example then runs a full slot booking call with a correction and a barge in and a booking.

---

## 1. Understanding the Full Agent

These words describe a complete voice agent.

- **Audio loop:** The fast loop that reads and cleans audio every 20 milliseconds.
- **Turn:** One stretch of caller speech followed by one agent reply.
- **Hearing step:** Speech to text plus alternatives and rule checks and number cleanup.
- **Call state:** The slots and last question and status saved after every turn.
- **Speaking step:** Text prepared for listening and sent to the voice one sentence at a time.
- **Turn log:** The time spent in every stage of every turn.

> 💡 **Think of It Like This**
> 
> Think of the slot booking desk at a cotton market yard in Adilabad during the buying season. A good clerk listens until the farmer finishes. He repeats the number of quintals back. On a card he writes the booking and checks the slot board and the rate at the same time.
> 
> He answers in short plain words and stops when the farmer cuts in. He writes each booking once.
> 
> **Listening till the end is voice detection and repeating the quintals is the read back. The card is call state. Checking board and rate together is parallel tools. Stopping when cut off is barge in and writing once is the booking key.**

---

## 2. A Real Story: Every Shortcut at Once

Adilabad in northern Telangana is a major cotton district. Farmers bring their cotton by tractor to the market yards to sell at the support price.

### 2.1 The Setup

The market yard in Adilabad wanted farmers to book selling slots by phone so tractors did not queue for days. Market secretary Prakash Rathod wanted it live before the season opened. Developer Haritha Naik connected the yard's chat agent to a phone line in a week.

### 2.2 What Went Wrong

The agent trusted the top transcript so forty quintals often became fourteen. It had a fixed long silence and slow tools called one by one and a full reply made before speaking. Each turn took about four seconds. Farmers who cut in were ignored and dropped calls lost every detail.

On the first day of the season 120 tractors arrived for slots that were booked with the wrong quantity or day. The yard had to turn many of them away.

![A chatbot was put on a phone line with every shortcut. The top transcript was trusted and there was no barge in. Turns took four seconds with no saved state. 120 tractors arrived for slots that were wrong](../images/aad-building-a-real-time-voice-agent/shortcuts.png)

*Each missing part let a different mistake through.*

### 2.3 Building the Whole Agent

Haritha rebuilt the line with every part from this module.

> 💡 **Step by Step**
> 
> - An audio loop cleaned frames and a detector with a hangover found the end of each turn.
> - Speech to text returned alternatives and the yard's lot rule ruled out impossible quantities.
> - Facts went into call state and were read back before booking.
> - Checks for free slots and the day's rate ran together while a filler played.
> - Replies were written for the ear and streamed sentence by sentence.
> - Barge in stopped the voice and trimmed the history to what was heard.
> - The booking carried a key so a retry could not book twice.
> - Every stage was timed and the slowest turns were watched.

---

## 3. Design of the Agent

Each part was covered earlier in this module.

| Part | Decision | Lesson |
|---|---|---|
| Overall shape | Listen and hear and think and speak | Introduction to Voice Agents |
| Shared core | One core with a voice front end | Voice Agents vs Text-Based Agents |
| Hearing | Alternatives and hints and number checks | Speech-to-Text Integration |
| Speaking | Indian numbers and pronunciations and caching | Text-to-Speech Integration |
| Audio | Jitter buffer and echo removal and two loops | Real-Time Audio Processing |
| Flow | Stream every stage | Streaming Conversations |
| Turn taking | Noise floor and hangover and word checks | Voice Activity Detection |
| Interruptions | Ignore backchannels and trim history | Handling Interruptions and Barge-In |
| Memory | Slots and confirmed flags and resume | Managing Conversation State |
| Tools | Fillers and parallel lookups and keys | Tool Calling in Voice Agents |
| Other inputs | Router and media store | Multimodal Agent Architecture |
| Photos | Quality checks and a second look | Image Understanding |
| Documents | Every page and arithmetic checks | Document and PDF Processing |
| Video | Frames by change with times | Video and Frame Analysis |
| Speed | Budgets and the 95th percentile | Latency Optimization |

> **Golden Rule**
> 
> Build the ears of the agent first and test them on real phone calls. Every later part depends on knowing when the caller has finished.

---

## 4. A Safe Build Order

Build from the sound outwards so each stage rests on a tested one.

![First the audio loop and voice detection. Next speech in and out. Then state and tools. Then streaming and barge in. Last latency tuning and other inputs](../images/aad-building-a-real-time-voice-agent/build-order.png)

*Ears first and polish last.*

- **Audio first:** Clean frames and a detector tuned on real calls.
- **Speech in and out:** Checked transcripts and replies written for the ear.
- **State and tools:** Slots and read backs and safe actions.
- **Streaming and barge in:** Overlapping stages and clean stops.
- **Tuning and more inputs:** Latency work and photos and documents when needed.

---

## 5. Running It Over Time

A voice agent needs regular care like any front desk.

- **Listen to real calls:** With consent review a sample of recordings every week.
- **Track word error rate:** Score a fixed set of calls after every change.
- **Watch the slow turns:** Keep the 95th percentile on the dashboard.
- **Grow the pronunciation list:** Add names callers hear wrongly.
- **Keep a way to a person:** Callers who struggle must reach staff with a summary.

---

## 6. Build the Voice Agent in Python

This example runs one slot booking call through every part of the module. It finds the end of the farmer's turn with a pause in the middle. It picks a transcript using the yard's lot rule and fills call state. Slot and rate lookups run together behind a filler. The reply is written with Indian number words and timed sentence by sentence. Midway the farmer cuts in to change the quantity. The agent trims its history and reads back the new amount and books once with a key.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Speech and voice and tools are stand ins with fixed timings so the output stays the same.

```python
import asyncio
import math
import random
import re

RATE, FRAME_MS = 16000, 20
WORDS = {"fourteen": 14, "forty": 40, "forty five": 45, "fifty": 50}
LOT_RULE = (20, 60)
ONES = ("zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen "
        "seventeen eighteen nineteen").split()
TENS = "_ _ twenty thirty forty fifty sixty seventy eighty ninety".split()
BOOKINGS = {}


def caller_levels(speech_ms, seed):
    rng = random.Random(seed)
    levels = []
    for ms in range(0, 400 + speech_ms + 1200, FRAME_MS):
        loud = 400 <= ms < 400 + speech_ms and not (400 + speech_ms // 2 <= ms < 400 + speech_ms // 2 + 280)
        levels.append((3000 if loud else 300) + rng.uniform(-80, 80))
    return levels


def end_of_turn(levels, hangover_ms=450):
    floor = sum(levels[:10]) / 10
    speaking, quiet = False, 0
    for i, level in enumerate(levels):
        if level > floor * 3:
            speaking, quiet = True, 0
        elif speaking:
            quiet += FRAME_MS
            if quiet >= hangover_ms:
                return (i + 1) * FRAME_MS - quiet, (i + 1) * FRAME_MS
    return None, None


def transcribe(turn):
    options = {
        1: [("book a slot at adilabad yard for fourteen quintals tomorrow", 0.61),
            ("book a slot at adilabad yard for forty quintals tomorrow", 0.58)],
        2: [("make it forty five quintals", 0.9)],
    }[turn]
    def allowed(text):
        found = {}
        understand(text, found)
        return "quintals" not in found or LOT_RULE[0] <= found["quintals"] <= LOT_RULE[1]
    best = max(options, key=lambda o: (allowed(o[0]), o[1]))
    return best[0], [o[0] for o in options if not allowed(o[0])]


def understand(text, slots):
    for words, number in sorted(WORDS.items(), key=lambda kv: -len(kv[0])):
        if words + " quintals" in text:
            slots["quintals"] = number
            break
    if "adilabad" in text:
        slots["place"] = "Adilabad yard"
    if "tomorrow" in text:
        slots["date"] = "tomorrow"


def in_words(n):
    parts = []
    for size, name in ((100000, "lakh"), (1000, "thousand"), (100, "hundred")):
        if n >= size:
            parts.append(f"{in_words(n // size)} {name}")
            n %= size
    if n:
        parts.append(ONES[n] if n < 20 else TENS[n // 10] + ("" if n % 10 == 0 else " " + ONES[n % 10]))
    return " ".join(parts)


async def check_slots(place, date):
    await asyncio.sleep(0)
    return 1.1, {"free": ["9 30", "11 00"]}


async def rate_today():
    await asyncio.sleep(0)
    return 0.3, {"per_quintal": 7650}


async def book(key, slots):
    await asyncio.sleep(0)
    BOOKINGS.setdefault(key, f"ADB{len(BOOKINGS) + 41}")
    return 0.7, BOOKINGS[key]


def speak_plan(reply, start):
    sentences = re.findall(r"[^.?]+[.?]", reply)
    first = start + 0.42 + 0.05 * len(sentences[0].split()) + 0.14
    timed, t = [], first
    for s in sentences:
        for word in s.split():
            timed.append((round(t, 2), word))
            t += 0.4
    return round(first, 2), timed


async def main():
    slots, history, step = {}, [], 0

    def log(stage, text):
        nonlocal step
        step += 1
        print(f"{step:>2}. {stage:<10} {text}")

    levels = caller_levels(2600, 1)
    spoke_end, decided = end_of_turn(levels)
    log("listen", f"speech ends at {spoke_end} ms and the pause in the middle is kept  turn closes at {decided} ms")
    text, ruled_out = transcribe(1)
    log("hear", f"'{text}'")
    log("check", f"top option ruled out by the {LOT_RULE[0]} to {LOT_RULE[1]} quintal lot rule: '{ruled_out[0]}'")
    understand(text, slots)
    log("state", f"{slots}")
    log("filler", "'Let me check the slots for tomorrow.' at 0.30 s")
    (t1, free), (t2, rate) = await asyncio.gather(check_slots(slots["place"], slots["date"]), rate_today())
    log("tools", f"slots and rate together in {max(t1, t2)} s instead of {t1 + t2:.1f} s")
    amount = rate["per_quintal"] * slots["quintals"]
    reply = (f"Tomorrow has slots at {free['free'][0]} and {free['free'][1]}. Today's rate is {in_words(rate['per_quintal'])} "
             f"rupees a quintal. For {in_words(slots['quintals'])} quintals that is about {in_words(amount)} rupees. "
             f"Shall I book the {free['free'][0]} slot?")
    first, timed = speak_plan(reply, 0.18 + max(t1, t2))
    log("speak", f"answer audio at {first} s after the turn closed and the filler covered the wait")
    barge_at = 2.6
    heard = [w for t, w in timed if t < first + barge_at + 0.45]
    history.append(" ".join(heard) + " [cut off]")
    log("barge in", f"caller speaks at {barge_at} s into the reply  voice stops  caller heard {len(heard)} of {len(timed)} words")
    log("history", f"'... {' '.join(heard[-6:])} [cut off]'")
    text, _ = transcribe(2)
    understand(text, slots)
    amount = rate["per_quintal"] * slots["quintals"]
    log("state", f"quintals corrected to {slots['quintals']}")
    reply = (f"Okay {in_words(slots['quintals'])} quintals. That is about {in_words(amount)} rupees. "
             f"Slot at {free['free'][0]} tomorrow. Shall I book it?")
    log("read back", f"'{reply}'")
    log("hear", "'yes'")
    key = f"9440011223-{slots['date']}-{free['free'][0]}"
    _, code = await book(key, slots)
    _, again = await book(key, slots)
    log("book", f"{code}  retry gave {again}  bookings held {len(BOOKINGS)}")
    spelled = " ".join(ONES[int(c)] if c.isdigit() else c for c in code)
    log("speak", f"'Booked. Your number is {spelled}. Please bring your Aadhaar card.'")
    log("latency", f"turn closed {decided - spoke_end} ms after speech  speech to text 180 ms  tools 1100 ms with a filler at 300 ms")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as voice_agent.py and run `python voice_agent.py`.

```text
 1. listen     speech ends at 3000 ms and the pause in the middle is kept  turn closes at 3460 ms
 2. hear       'book a slot at adilabad yard for forty quintals tomorrow'
 3. check      top option ruled out by the 20 to 60 quintal lot rule: 'book a slot at adilabad yard for fourteen quintals tomorrow'
 4. state      {'quintals': 40, 'place': 'Adilabad yard', 'date': 'tomorrow'}
 5. filler     'Let me check the slots for tomorrow.' at 0.30 s
 6. tools      slots and rate together in 1.1 s instead of 1.4 s
 7. speak      answer audio at 2.29 s after the turn closed and the filler covered the wait
 8. barge in   caller speaks at 2.6 s into the reply  voice stops  caller heard 8 of 38 words
 9. history    '... slots at 9 30 and 11 [cut off]'
10. state      quintals corrected to 45
11. read back  'Okay forty five quintals. That is about three lakh forty four thousand two hundred fifty rupees. Slot at 9 30 tomorrow. Shall I book it?'
12. hear       'yes'
13. book       ADB41  retry gave ADB41  bookings held 1
14. speak      'Booked. Your number is A D B four one. Please bring your Aadhaar card.'
15. latency    turn closed 460 ms after speech  speech to text 180 ms  tools 1100 ms with a filler at 300 ms
```

### 6.3 How the Code Works

1. **caller_levels and end_of_turn.** Make frame levels with a short pause in the middle and close the turn after 450 milliseconds of quiet. Frames are 20 milliseconds long so the 450 millisecond hangover is crossed on the 23rd quiet frame and the turn closes 460 milliseconds after the last loud frame.
2. **transcribe.** Picks the best option that passes the 20 to 60 quintal lot rule.
3. **understand.** Fills place and quantity and date into call state.
4. **asyncio.gather.** Runs both lookups at the same time.
5. **in_words and speak_plan.** Write amounts in lakh and thousand and time each word of the streamed reply.
6. **The barge in step.** Keeps only the words played before the voice stopped. That is 2.6 seconds of reply plus about 0.45 seconds for the detector to confirm the caller is really speaking.
7. **book.** Stores the booking under a key so the retry returns the same code.

Look at steps 2 and 3. The top scored transcript said fourteen and the lot rule ruled it out. Steps 8 and 9 show the barge in. The farmer heard only 8 of 38 words so the read back in step 11 repeated the amount. Step 13 shows one booking even after a retry.

### 6.4 Try These Changes Yourself

1. Move the barge in to 9 seconds and see what the history keeps.
2. Change the lot rule to 10 to 60 and see which transcript wins.
3. Make the slot lookup take 2.5 seconds and add a time limit with a spoken fallback.

---

## 7. Common Mistakes

These mistakes come from skipping parts of the turn.

### 7.1 Mistakes Teams Make

- Putting a chat agent on a phone line unchanged.
- Trusting the top transcript for numbers.
- Fixed silences and no barge in.
- Keeping no call state between turns.
- Calling tools one by one with no filler.
- Never timing the stages of a turn.

> **Golden Rule**
> 
> Read back every quantity and date before an action. One repeated number costs a second and saves a wasted trip.

---

## 8. Interview Questions

These questions check whether you can build the whole voice agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What should be built first? | Clean audio and turn detection. |
| How are misheard numbers caught? | Alternatives and business rules and a read back. |
| What covers slow tools? | A filler line and parallel lookups with time limits. |
| What happens on barge in? | Stop the voice and cancel the reply and trim the history. |
| How is a double booking prevented? | An idempotency key on the booking. |
| Which number shows the call feels slow? | The 95th percentile of turn latency. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- Find the end of the turn with care.
- Check what was heard against rules and read it back.
- Keep state and run tools behind a filler.
- Stream replies written for the ear and allow barge in.
- Time every stage and watch the slow turns.

### 9.2 Voice and Multimodal Agents on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to Voice Agents | Listen and hear and think and speak with strict timing |
| Voice Agents vs Text-Based Agents | Share the core and give voice its own front end |
| Speech-to-Text Integration | Right format and alternatives and hints and number checks |
| Text-to-Speech Integration | Write numbers as words and fix names and stream by sentence |
| Real-Time Audio Processing | Clean every frame and keep audio apart from slow work |
| Streaming Conversations | Overlap the stages and act only on final words |
| Voice Activity Detection | Noise floor and hangover and word aware endings |
| Handling Interruptions and Barge-In | Stop for real interruptions and save only what was heard |
| Managing Conversation State | Slots with confirmed flags saved every turn |
| Tool Calling in Voice Agents | Fillers and parallel lookups and actions that run once |
| Multimodal Agent Architecture | Route by type and store media once |
| Image Understanding | Check the photo first and the answer after |
| Document and PDF Processing | Read every page and check the arithmetic |
| Video and Frame Analysis | Pick frames by change and answer with times |
| Latency Optimization | Budget every stage and watch the 95th percentile |
| Building a Real-Time Voice Agent | All the parts joined in a safe order |

### 9.3 What Comes Next

Next comes **AI Agent Security**. It starts with **AI Agent Threat Modeling** where agents are examined for the ways they can be attacked.

