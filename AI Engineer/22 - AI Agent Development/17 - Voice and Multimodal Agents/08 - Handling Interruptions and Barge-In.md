# Handling Interruptions and Barge-In

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-interruptions-and-barge-in

People talk over each other all the time. A caller hears the first bus time and asks for the evening one before the agent has finished. **Barge in** is when the caller starts talking before the reply is over. A good voice agent notices quickly and stops. It drops the rest of what it planned to say and listens. It must also tell a real interruption apart from a cough or a hmm that only means go on. After stopping it must remember only the part of its reply that the caller actually heard.

![While the agent is speaking the caller makes a sound. If it is not a real interruption the agent keeps speaking. If it is the agent stops its voice and cancels the reply and saves only what was heard](../images/aad-handling-interruptions-and-barge-in/overview.png)

*Stop for real interruptions and ignore the rest.*

This lesson covers the kinds of sound callers make during a reply and how to tell them apart. It also covers how to stop cleanly and keep the history honest. A Python example then runs three barge in policies on the same call.

---

## 1. Understanding Barge In

These words describe what happens when callers talk during a reply.

- **Barge in:** The caller speaking while the agent is still talking.
- **Backchannel:** Small sounds such as hmm or okay that show the caller is listening.
- **Confirmation window:** How long caller speech must last before the agent treats it as an interruption.
- **Echo cancellation:** Removing the agent's own voice from the microphone audio so it is never mistaken for caller speech.
- **Stop time:** How quickly the voice goes quiet after an interruption is confirmed.
- **Truncation:** Cutting the saved reply down to the words that were played.
- **Cancellation:** Stopping the model stream and dropping queued audio.

> 💡 **Think of It Like This**
> 
> Think of a booking clerk at the bus stand in Ramanathapuram reading out timings to a pilgrim. When the pilgrim nods and says hmm the clerk carries on. A blaring bus horn does not stop him either.
> 
> When the pilgrim asks for the evening one instead the clerk stops at once. He does not finish the list. He also remembers that he never got to the evening time and tells it now.
> 
> **Carrying on after hmm is ignoring a backchannel. Stopping at no wait is barge in. Remembering what he never said is truncating the history.**

---

## 2. A Real Story: The Wrong Bus to Rameswaram

Ramanathapuram in Tamil Nadu is the gateway to Rameswaram. Pilgrims book buses and stays there before the big festival days.

### 2.1 The Setup

A travel firm in Ramanathapuram took bus bookings through a voice agent. Owner Jeyakumar Sethu wanted the phones answered through the festival rush. Developer Banu Priya Ganesan built the first version so that it spoke each reply to the end.

### 2.2 What Went Wrong

Callers who asked for the evening bus midway were simply ignored while the agent read every timing. Their words were lost and calls dragged on. Banu Priya then made the voice stop at any sound. Now a cough or a hmm cut the agent off and it rarely finished a sentence.

Both versions saved the full reply in the history even when it was cut. The agent believed the caller had heard every timing. It booked whichever bus was mentioned last. Over one festival weekend 70 pilgrims were booked on the wrong bus.

![The first version talked over every caller. The second version stopped at every hmm. The history said the whole reply was heard. 70 pilgrims were booked on the wrong bus](../images/aad-handling-interruptions-and-barge-in/two-failures.png)

*Stopping is only half of barge in.*

### 2.3 Barge In Done Properly

Banu Priya rebuilt the way the agent handled sound during a reply.

> 💡 **Step by Step**
> 
> - The agent kept listening while it spoke using audio with its own echo removed.
> - Caller speech had to last 300 milliseconds and contain real words to count.
> - Backchannels such as hmm and okay and short noises were ignored.
> - On a real interruption the voice stopped within 150 milliseconds.
> - The model stream and queued sentences were cancelled.
> - The history kept only the part of the reply that had played.

---

## 3. Sounds During a Reply

Not every sound from the caller means stop.

| Sound | Example | Action |
|---|---|---|
| Backchannel | hmm or okay or yes | Keep speaking |
| Short noise | A cough or a horn | Keep speaking |
| Agent echo | Its own voice through a speaker | Remove before detection |
| Real interruption | No I want the evening bus | Stop and listen |
| Urgent word | Stop or cancel | Stop at once |

Context also matters. A yes while the agent is reading out a list is a backchannel. A yes right after Shall I book one? is an answer and must be acted on. Newer turn detection models look at the words as well as the sound so they can tell these two apart better than a timer alone.

> **Golden Rule**
> 
> Wait for a short burst of real words before stopping. Stopping at every sound makes the agent unable to finish a sentence.

---

## 4. Stopping Cleanly

Once an interruption is confirmed several things must happen together.

![Stop playback within 150 milliseconds. Cancel the model stream. Clear queued sentences. Trim the history to what the caller heard. Answer the new request](../images/aad-handling-interruptions-and-barge-in/stop-steps.png)

*Every stage of the stream must stop.*

- **Stop fast:** Callers expect the voice to go quiet in well under half a second.
- **Cancel upstream:** A model still writing the old reply wastes money and may leak old words.
- **Clear queues:** Sentences already voiced but not played must be thrown away.
- **Keep the new words:** The audio that caused the stop is the start of the next turn.

You rarely build all of this from scratch. Real voice platforms give you the pieces.

- **OpenAI Realtime API:** Its turn detection setting has an interrupt_response option that cancels the reply when the caller starts speaking. The server sends an input_audio_buffer.speech_started event. Your app stops local playback and sends a conversation.item.truncate event with audio_end_ms set to how much audio really played. The saved reply then matches what the caller heard.
- **Agent frameworks:** LiveKit Agents and Pipecat let you turn interruptions on or off and set how long caller speech must last before it counts. They cancel the model and voice streams for you.
- **Telephony:** On a phone line the audio already sent to the carrier may still play for a moment. Track the played position on your side and not the generated position.

---

## 5. Keeping the History True

The model only knows what the history tells it.

- **Track playback:** Know which word was playing when the voice stopped.
- **Save what was heard:** Store the reply up to that word and mark it as cut off.
- **Repeat missed facts:** If key facts were not heard the next reply should include them.
- **Never assume:** A booking must use a choice the caller made after hearing the options.

---

## 6. Handle Barge In With Python

This example gives each word of a bus timings reply a start time at 2.5 words a second. The caller says hmm at 1.2 seconds and coughs at 3.0. At 4.4 seconds the caller says no wait the evening bus. Three policies run on the same call. Each prints when the voice stopped and what was ignored and what was saved in the history. The smart policy then builds the next reply from what was really heard.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
REPLY = ("Two buses run from Ramanathapuram to Rameswaram tomorrow. The morning bus leaves at 6 10 from the "
         "new stand and costs 85 rupees. The evening bus leaves at 5 40 and costs 95 rupees. Shall I book one?")
WORDS_PER_SECOND = 2.5
BACKCHANNEL = {"hmm", "okay", "yes", "right", "mm"}
CALLER = [
    (1.2, 0.3, "hmm"),
    (3.0, 0.15, None),
    (4.4, 1.2, "no wait the evening bus"),
]
CONFIRM_MS = 300
STOP_MS = 150


def timed_words(text):
    return [(index / WORDS_PER_SECOND, word) for index, word in enumerate(text.split())]


def no_barge_in(event):
    return False


def stop_on_any_sound(event):
    return True


def smart(event):
    start, length, words = event
    if length * 1000 < CONFIRM_MS:
        return False
    if words is None:
        return False
    return not set(words.split()) <= BACKCHANNEL


def run(policy):
    words = timed_words(REPLY)
    end = len(words) / WORDS_PER_SECOND
    for event in CALLER:
        if policy(event):
            detect = event[0] + (CONFIRM_MS / 1000 if policy is smart else 0.02)
            stopped = round(detect + STOP_MS / 1000, 2)
            heard = [w for t, w in words if t < stopped]
            return stopped, heard, event[2]
    return round(end, 2), [w for _, w in words], None


def ignored(policy, stopped):
    return [e[2] or "cough" for e in CALLER if e[0] < stopped and not policy(e)]


def history_entry(heard):
    if len(heard) == len(REPLY.split()):
        return " ".join(heard)
    return " ".join(heard) + " [cut off here]"


def main():
    print(f"reply has {len(REPLY.split())} words and takes {len(REPLY.split()) / WORDS_PER_SECOND:.1f} s to speak")
    print("caller sounds: 'hmm' at 1.2 s, a cough at 3.0 s, 'no wait the evening bus' at 4.4 s")
    for name, policy in (("no barge in", no_barge_in), ("stop on any sound", stop_on_any_sound), ("smart barge in", smart)):
        stopped, heard, cause = run(policy)
        print(f"\n{name}")
        print(f"  voice stops at {stopped} s  caller heard {len(heard)} words  stopped by {cause!r}")
        print(f"  ignored while speaking: {ignored(policy, stopped)}")
        print(f"  saved in history: '... {' '.join(history_entry(heard).split()[-7:])}'")
        if cause and "evening" in cause:
            heard_evening = "5" in heard and "40" in heard
            reply = "The evening bus leaves at 5 40 and costs 95 rupees. Shall I book it?"
            print(f"  next reply: '{'Booking the evening bus.' if heard_evening else reply}'")


main()
```

### 6.2 What You Will See

Save the file as barge_in.py and run `python barge_in.py`.

```text
reply has 38 words and takes 15.2 s to speak
caller sounds: 'hmm' at 1.2 s, a cough at 3.0 s, 'no wait the evening bus' at 4.4 s

no barge in
  voice stops at 15.2 s  caller heard 38 words  stopped by None
  ignored while speaking: ['hmm', 'cough', 'no wait the evening bus']
  saved in history: '... costs 95 rupees. Shall I book one?'

stop on any sound
  voice stops at 1.37 s  caller heard 4 words  stopped by 'hmm'
  ignored while speaking: []
  saved in history: '... Two buses run from [cut off here]'

smart barge in
  voice stops at 4.85 s  caller heard 13 words  stopped by 'no wait the evening bus'
  ignored while speaking: ['hmm', 'cough']
  saved in history: '... morning bus leaves at [cut off here]'
  next reply: 'The evening bus leaves at 5 40 and costs 95 rupees. Shall I book it?'
```

### 6.3 How the Code Works

1. **timed_words.** Gives every word of the reply the time it starts playing.
2. **no_barge_in and stop_on_any_sound.** The two broken policies from the story.
3. **smart.** Needs 300 milliseconds of speech with words that are not all backchannels.
4. **run.** Finds the first sound the policy stops for and works out the stop time and the words heard.
5. **history_entry.** Saves only the heard words and marks the cut.
6. **The next reply.** Includes the evening time because the history shows it was never heard.

Look at the three results. With no barge in the caller's request was ignored along with the hmm and the cough. Stopping on any sound cut the reply after four words because of a hmm. The smart policy ignored the hmm and the cough and stopped at 4.85 seconds for the real request. Its history ended at the morning bus so the next reply gave the evening time and price.

### 6.4 Try These Changes Yourself

1. Change the hmm to hmm okay and check that it is still ignored.
2. Lower CONFIRM_MS to 100 and explain why the cough still does not stop the voice.
3. Move the real interruption to 12 seconds and see what the history keeps.

---

## 7. Common Mistakes

These mistakes make agents either deaf or jumpy.

### 7.1 Mistakes Teams Make

- Not listening while the agent speaks.
- Stopping at every small sound.
- Detecting barge in on audio that still has the agent's echo.
- Stopping the voice but letting the model keep writing.
- Saving the full reply when only part was heard.
- Throwing away the words that caused the interruption.

> **Golden Rule**
> 
> Save only the words the caller heard. A history that includes unheard words leads the agent to act on choices nobody made.

---

## 8. Interview Questions

These questions check whether you can handle interruptions.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is barge in? | The caller cutting in before the agent finishes. |
| What is a backchannel? | A small sound such as hmm that means keep going. |
| How do you avoid stopping for coughs? | Require a short burst of real words before stopping. |
| What must stop on barge in? | Playback and the model stream and queued audio. |
| Why trim the history? | So the agent knows which words the caller really heard. |
| Why remove echo before detection? | So the agent does not interrupt itself. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep listening while speaking.
- Ignore backchannels and short noises.
- Stop fast for real interruptions.
- Cancel the stream and clear the queue.
- Save only what was heard.

### 9.2 What Comes Next

Barge in is one reason the history must be handled with care. The next lesson **Managing Conversation State** covers keeping track of a whole call.

