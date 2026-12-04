# Tool Calling in Voice Agents

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-calling-in-voice-agents

Voice agents use tools just like text agents. They look up seats and prices and book trips and send payment links. On a call every tool runs while a person waits in silence. A slow tool feels like a dead line. Any result spoken before the tool returns may be wrong. A retry after a network blip may book the same trip twice. **Tool calling in voice agents** keeps the caller informed while tools run. Lookups run side by side with a cap on each and results are spoken in plain words. Every action that costs money is confirmed out loud and runs only once.

![The caller asks and hears a short filler line. Lookups run together with time limits. A reply is built from the results. After a spoken yes the action runs once with a key](../images/aad-tool-calling-in-voice-agents/overview.png)

*Fill the wait and act only once.*

This lesson covers the difference between lookups and actions and how to fill the wait. It also covers how to speak results and handle payments safely. A Python example then books a jeep safari with three lookups and a retried booking.

---

## 1. Understanding Tools on a Call

These words describe tool use in a live conversation.

- **Lookup:** A tool that only reads such as checking seats or price.
- **Action:** A tool that changes something such as booking a jeep or charging money.
- **Filler:** A short line such as let me check that covers the wait.
- **Parallel calls:** Running independent tools at the same time.
- **Time limit:** The longest a tool may take before the agent moves on without it.
- **Idempotency key:** A fixed label for an action so a repeat returns the first result instead of acting again.

> 💡 **Think of It Like This**
> 
> Think of a jeep safari desk in Idukki taking a booking by phone. The clerk says one moment let me check. He asks the driver and the office about seats and price at the same time. If the weather office does not pick up he does not keep the caller waiting.
> 
> He reads the seats and price in plain words and asks the caller to say yes before he writes the booking. He writes each booking once in the register with the caller's number.
> 
> **Saying one moment is the filler and asking both at once is parallel calls. Not waiting on the weather office is the time limit. Writing once with the number is the idempotency key.**

---

## 2. A Real Story: Two Jeeps for One Family

Idukki district in Kerala holds the hill station of Munnar and its tea gardens. Jeep safaris take visitors up to the Kolukkumalai estate for the sunrise.

### 2.1 The Setup

A jeep safari operator in Idukki took bookings through a voice agent. Owner Jose Kurian wanted bookings taken at night when his staff were off. Developer Anjali Thomas gave the agent tools for seats and price and weather and booking.

### 2.2 What Went Wrong

The agent called the tools one after another with no time limit. The weather service sometimes took eight seconds and the caller heard nothing. Callers then spoke into the silence and the agent restarted its turn. That sent the booking call again and the same family got two jeeps.

On some calls the model spoke before the seats tool returned. It said seats were free when the trip was full. Over one holiday weekend there were 30 double bookings to sort out by hand.

![Tools were called one by one with no time limit. There was long silence while the weather hung. A retry booked the jeep twice. There were 30 double bookings in one weekend](../images/aad-tool-calling-in-voice-agents/safari.png)

*Slow tools and repeated actions are worse on a call.*

### 2.3 Tools Built for a Call

Anjali changed how the agent used its tools.

> 💡 **Step by Step**
> 
> - A short filler played as soon as a slow tool was needed.
> - Seats and price and weather ran at the same time.
> - Each lookup had a time limit and the reply skipped any that missed it.
> - Results were spoken only after the tools returned.
> - Booking waited for a spoken yes and carried a key made from the phone number and trip.
> - Payment went by an SMS link and never by reading card numbers aloud.

---

## 3. Lookups and Actions

The two kinds of tool need different rules.

| Kind | Examples | Rules |
|---|---|---|
| Lookup | Seats and price and weather | Run early and in parallel with time limits |
| Action | Book and cancel and charge | Spoken yes first and a key so it runs once |
| Slow lookup | A distant partner service | Filler line and a fallback sentence |
| Sensitive action | Payment | Send a link by SMS instead of taking details by voice |

The key in the example is built from the phone number and trip so it is easy to read. In production create the key once when the caller says yes and save it in the call state. A random id works well. A key made only from the phone and trip would also block a family that really wants a second jeep on the same day.

> **Golden Rule**
> 
> Run an action only after a spoken yes and give it a key. A caller who talks over the agent can trigger a retry and the key stops a second booking.

---

## 4. Filling the Wait

Every tool second is a second of silence unless the agent plans for it.

![Calling seats then price one after another gives an answer after 1.5 seconds. Calling seats and price and weather together with weather cut at 1.0 second gives an answer after 1.2 seconds](../images/aad-tool-calling-in-voice-agents/parallel.png)

*Run independent lookups together and cap the slow ones.*

- **Filler first:** Speak a short line as soon as a tool will take more than about a second.
- **Parallel lookups:** Start every independent lookup together.
- **Time limits:** Give each lookup a limit and a sentence to use if it misses.
- **Start early:** Begin a likely lookup while the caller is still finishing the sentence.
- **Long jobs:** For work over a few seconds offer to call back or send an SMS.

With a speech to speech API the same rules apply but the tool call arrives as events. In the OpenAI Realtime API the model streams the call arguments and sends response.function_call_arguments.done. Your code runs the tool and adds the result as a function_call_output item. It then sends response.create so the model speaks the answer. The caller hears nothing between those steps unless the model already said a filler line.

---

## 5. Speaking Results Safely

Tool output is data and not speech.

- **Never read raw output:** Field names and brackets sound like nonsense.
- **Speak only real results:** The model must wait for the tool before stating a fact.
- **Spell codes:** Read booking codes letter by letter and digit by digit.
- **Keep it short:** Seats and price and one extra fact are enough for one turn.
- **Protect payment details:** Use links and one time codes and never take card numbers by voice.

---

## 6. Call Tools From a Voice Agent in Python

This example times seats and price called one after another. Then it runs a call. The agent speaks a filler and starts seats and price and weather at once with a cap on each. Weather misses its limit and the reply uses a fallback sentence. After a yes the booking runs and is retried with the same key. Last a payment link goes by SMS.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Tools are stand ins that sleep for a scaled time.

```python
import asyncio
import json
import time

SCALE = 0.5
BOOKINGS = {}


async def pause(seconds):
    await asyncio.sleep(seconds * SCALE)


async def check_seats(trip, date, people):
    await pause(1.2)
    return {"trip": trip, "date": date, "free": 6, "jeeps": 2}


async def get_price(trip, people):
    await pause(0.3)
    return {"per_person": 950, "total": 950 * people}


async def get_weather(place):
    await pause(2.5)
    return {"place": place, "rain_chance": 0.2}


async def book(trip, date, people, key):
    await pause(0.8)
    if key not in BOOKINGS:
        BOOKINGS[key] = f"IDK-{len(BOOKINGS) + 101}"
    return {"booking": BOOKINGS[key], "people": people}


async def send_payment_sms(phone, amount):
    await pause(0.2)
    return {"sent_to": phone, "amount": amount}


def spoken(code):
    digits = "zero one two three four five six seven eight nine".split()
    return " ".join(digits[int(c)] if c.isdigit() else c for c in code.replace("-", ""))


class Call:
    def __init__(self):
        self.start = time.perf_counter()

    def at(self):
        return f"{(time.perf_counter() - self.start) / SCALE:4.1f} s"

    def say(self, text):
        print(f"  {self.at()}  agent: {text}")


async def safe(call, coro, seconds, name):
    try:
        return await asyncio.wait_for(coro, seconds * SCALE)
    except asyncio.TimeoutError:
        print(f"  {call.at()}  {name} gave no answer in {seconds} s and was skipped")
        return None


async def main():
    started = time.perf_counter()
    await check_seats("Kolukkumalai", "tomorrow", 4)
    await get_price("Kolukkumalai", 4)
    one_by_one = (time.perf_counter() - started) / SCALE
    print(f"seats then price one after another took {one_by_one:.1f} s")

    call = Call()
    print("caller: Jeep safari to Kolukkumalai tomorrow for four people?")
    call.say("Let me check the jeeps for tomorrow.")
    seats, price, weather = await asyncio.gather(
        safe(call, check_seats("Kolukkumalai", "tomorrow", 4), 2.0, "seats"),
        safe(call, get_price("Kolukkumalai", 4), 2.0, "price"),
        safe(call, get_weather("Kolukkumalai"), 1.0, "weather"),
    )
    print(f"  {call.at()}  tool results {json.dumps({'seats': seats, 'price': price, 'weather': weather})[:88]}...")
    sky = "I could not get the weather just now."
    if weather:
        sky = f"Rain chance is {int(weather['rain_chance'] * 100)} percent."
    call.say(f"Yes there are {seats['free']} seats tomorrow. Four people cost {price['total']} rupees. {sky} Shall I book it?")
    print("caller: yes")
    key = "98470 55512-Kolukkumalai-tomorrow-4"
    first = await book("Kolukkumalai", "tomorrow", 4, key)
    retry = await book("Kolukkumalai", "tomorrow", 4, key)
    print(f"  {call.at()}  booked {first['booking']}  retry after a network blip gave {retry['booking']}  bookings held {len(BOOKINGS)}")
    sms = await send_payment_sms("98470 55512", price["total"])
    call.say(f"Booked. Your number is {spoken(first['booking'])}. I have sent a payment link for {sms['amount']} rupees by SMS.")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as voice_tools.py and run `python voice_tools.py`.

```text
seats then price one after another took 1.5 s
caller: Jeep safari to Kolukkumalai tomorrow for four people?
   0.0 s  agent: Let me check the jeeps for tomorrow.
   1.0 s  weather gave no answer in 1.0 s and was skipped
   1.2 s  tool results {"seats": {"trip": "Kolukkumalai", "date": "tomorrow", "free": 6, "jeeps": 2}, "price": ...
   1.2 s  agent: Yes there are 6 seats tomorrow. Four people cost 3800 rupees. I could not get the weather just now. Shall I book it?
caller: yes
   2.8 s  booked IDK-101  retry after a network blip gave IDK-101  bookings held 1
   3.0 s  agent: Booked. Your number is I D K one zero one. I have sent a payment link for 3800 rupees by SMS.
```

### 6.3 How the Code Works

1. **The tools.** Seats takes 1.2 seconds and price 0.3 and weather 2.5 and booking 0.8.
2. **book.** Stores each booking under its key and returns the same code for a repeat.
3. **safe.** Wraps a tool in a time limit and reports a skip when it runs out.
4. **asyncio.gather.** Runs the three lookups together.
5. **The reply.** Uses plain words and a fallback sentence for the missing weather.
6. **spoken.** Reads the booking code letter by letter and digit by digit.

Look at the times. One after another the two lookups took 1.5 seconds. Together the answer came at 1.2 seconds even with a weather tool that would have taken 2.5. The retried booking returned the same code and only one booking was held.

### 6.4 Try These Changes Yourself

1. Raise the weather time limit to 3 and see the reply wait for it.
2. Give the retry a different key and count the bookings.
3. Make seats return zero free and change the reply to offer another day.

---

## 7. Common Mistakes

These mistakes make tool use painful on a call.

### 7.1 Mistakes Teams Make

- Calling independent lookups one by one.
- Leaving tools without time limits.
- Speaking a result before the tool returns.
- Reading raw tool output aloud.
- Booking without a spoken yes or a key.
- Taking card numbers by voice.

> **Golden Rule**
> 
> Speak a filler the moment a slow tool starts. A short line keeps the caller on the call while the real answer comes.

---

## 8. Interview Questions

These questions check whether you can use tools in a voice agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why use a filler line? | So the caller knows the agent is working. |
| Why run lookups in parallel? | Their waits overlap instead of adding up. |
| What should happen when a tool is too slow? | Skip it after a limit and say so briefly. |
| Why use an idempotency key? | So a retried action runs only once. |
| When should an action run? | After the caller says yes. |
| How should payments work by voice? | Send a link by SMS and never take card numbers aloud. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Fill the wait with a short line.
- Run lookups at once and cap each one.
- Speak only real results in plain words.
- Confirm actions aloud and give them a key.
- Move payments to a link.

### 9.2 What Comes Next

Voice is one kind of input. The next lesson **Multimodal Agent Architecture** covers agents that also see images and documents and video.

