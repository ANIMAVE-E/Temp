# Streaming Conversations

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-streaming-conversations

A voice agent chains three slow services. Speech to text turns audio into words. The model writes a reply. Text to speech turns it into audio. If each one waits for the one before it to finish the delays add up to several seconds of silence. **Streaming conversations** pass partial results down the chain as soon as they exist. Words arrive while the caller is still talking. The reply arrives a few tokens at a time. Each finished sentence goes to the voice at once and plays while the next sentence is still being made.

![Speech arrives in small chunks. Partial words then final words come out. The model streams its reply which is cut at the end of each sentence. The voice makes each sentence and it plays while the next one is made](../images/aad-streaming-conversations/overview.png)

*Every stage starts before the one before it ends.*

This lesson covers what streams at each stage and how to treat partial results. It also covers how to cut a stream into sentences and how to cancel it. A Python example then times one turn with and without streaming.

---

## 1. Understanding Streaming

These words describe passing work along before it is complete.

- **Streaming:** Sending results in small pieces as they are produced.
- **Partial transcript:** Words heard so far that may still change.
- **Final transcript:** Words the speech model will not change.
- **Token streaming:** The model sending its reply a few words at a time.
- **Sentence cutting:** Collecting streamed words until a sentence ends and then sending it on.
- **Pipeline:** Stages that work at the same time on different parts of one turn.

> 💡 **Think of It Like This**
> 
> Think of a silk weaving house in Kanchipuram that takes a big wedding order. A slow house waits for the whole design before buying thread. It waits for all the thread before weaving and for all the weaving before showing anything.
> 
> A smart house starts buying thread as soon as the colours are fixed. It begins the border while the body is still being designed and shows the family the first finished saree while the next is on the loom.
> 
> **Starting before the design is complete is acting on final parts as they arrive. Showing the first saree while weaving the next is sentence by sentence playback.**

---

## 2. A Real Story: Four Seconds of Silence

Kanchipuram in Tamil Nadu is famous for its silk sarees. Families call showrooms from across South India to hold sarees before a wedding visit.

### 2.1 The Setup

A silk showroom in Kanchipuram let callers check stock and hold sarees through a voice agent. Owner Sundaresan Mudaliar wanted calls answered during the wedding season rush. Developer Kalaivani Rajan built each stage to wait. Speech to text finished first. Then the model wrote the full reply and the voice made all of it before playing.

### 2.2 What Went Wrong

Every turn opened with a gap of about four seconds. Callers thought the line had dropped and said hello into the gap. That hello was heard as a new question and the agent answered twice.

Kalaivani then tried acting on partial words to save time. One caller said two silk sarees in maroon. The agent held two sarees as soon as it heard two silk and placed a hold on the wrong colour. In the busiest week nearly a third of callers hung up.

![Each stage waited for the one before to finish. There were four seconds of silence each turn. Callers said hello into the silence. The agent answered twice and calls were dropped](../images/aad-streaming-conversations/waiting.png)

*Waiting at every stage adds the delays together.*

### 2.3 Streaming Every Stage

Kalaivani rebuilt the turn as a pipeline.

> 💡 **Step by Step**
> 
> - Speech to text streamed partial words but actions waited for the final words.
> - The model was asked to stream its reply token by token.
> - Streamed words were cut into sentences at each full stop or question mark.
> - Each sentence went to the voice as soon as it was complete.
> - Audio played while the next sentence was being made.
> - If the caller spoke again everything still queued was cancelled.

---

## 3. What Streams at Each Stage

Each stage has its own pieces and its own risk.

| Stage | What Streams | What to Watch |
|---|---|---|
| Speech to text | Partial then final words | Partials can change |
| Model | Tokens of the reply | Tool calls must finish before speaking about them |
| Sentence cutter | Whole sentences | Numbers such as 18.5 must not be cut |
| Text to speech | Audio for each sentence | Voice and pace must match across sentences |
| Playback | Audio chunks | Stop at once if the caller speaks |

---

## 4. Partial and Final Results

Partial words are useful but not safe to act on.

- **Show or prepare:** Use partials to look up likely data or warm up a tool.
- **Act on finals:** Holds and payments and bookings wait for the final transcript.
- **Stable prefixes:** Some services mark words that will not change. Those can be used earlier.
- **Tool calls first:** Speak about a result only after the tool has returned it.

> **Golden Rule**
> 
> Never take an action on a partial transcript. The next partial can change the item or the number or the colour.

---

## 5. Timing With and Without Streaming

The gain comes from overlapping the stages.

![Without streaming the final words arrive at 1.20 seconds and the whole reply is written and voiced before the first audio at 3.39 seconds. With streaming the first sentence is ready at 2.05 seconds and voiced alone so the first audio plays at 2.41 seconds](../images/aad-streaming-conversations/compare.png)

*The caller hears the first sentence a full second sooner.*

- **Measure first audio:** The time from the end of speech to the first sound matters most.
- **Short first sentence:** Ask the model to open with a short sentence so it is ready sooner.
- **Overlap voice and playback:** Make the next sentence while the current one plays.
- **Cancel cleanly:** Stop the model stream and clear queued audio when the turn ends early.

---

## 6. Stream a Turn in Python

This example uses asyncio queues to join three stages. A stand in speech model sends three partials and then the final words. A stand in model streams its reply word by word after a short delay. Words are cut into sentences and each goes to a stand in voice. The timeline shows when each sentence is ready and when its audio starts. The same turn is also run with every stage waiting and the two first audio times are compared.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Each event carries its own time so the output stays the same on every run.

```python
import asyncio

PARTIALS = [(0.3, "two silk"), (0.6, "two silk sarees"), (0.9, "two silk sarees in maroon"), (1.2, "two silk sarees in maroon")]
REPLY = ("Yes we have maroon Kanchipuram silk in stock. Two sarees come to 18,400 rupees. "
         "Shall I hold them for you till evening?")
FIRST_TOKEN = 0.5
PER_TOKEN = 0.05
TTS_START = 0.2
TTS_PER_WORD = 0.02


async def speech_to_text(out):
    for at, words in PARTIALS:
        await asyncio.sleep(0)
        await out.put((at, "final" if at == PARTIALS[-1][0] else "partial", words))


async def model_tokens(asked_at):
    for index, word in enumerate(REPLY.split()):
        await asyncio.sleep(0)
        yield asked_at + FIRST_TOKEN + index * PER_TOKEN, word


def voice_time(words):
    return TTS_START + TTS_PER_WORD * words


async def sequential():
    transcripts = asyncio.Queue()
    asyncio.create_task(speech_to_text(transcripts))
    while (event := await transcripts.get())[1] != "final":
        pass
    tokens = [item async for item in model_tokens(event[0])]
    return round(tokens[-1][0] + voice_time(len(tokens)), 2)


async def streaming(log):
    transcripts, sentences = asyncio.Queue(), asyncio.Queue()
    asyncio.create_task(speech_to_text(transcripts))
    while True:
        at, kind, words = await transcripts.get()
        log.append((at, f"{kind:<7} '{words}'"))
        if kind == "final":
            break

    async def think():
        current = []
        async for when, word in model_tokens(at):
            current.append(word)
            if word.endswith((".", "?")):
                await sentences.put((when, " ".join(current)))
                current = []
        await sentences.put(None)

    asyncio.create_task(think())
    voice_free = 0.0
    first_audio = None
    while (item := await sentences.get()) is not None:
        ready, sentence = item
        starts = max(ready + voice_time(len(sentence.split())), voice_free)
        voice_free = starts + len(sentence.split()) / 2.5
        log.append((ready, f"sentence ready '{sentence}'"))
        log.append((starts, f"audio starts for '{sentence.split()[0]} ...'"))
        first_audio = first_audio or round(starts, 2)
    return first_audio


async def main():
    first_wait = await sequential()
    log = []
    first_stream = await streaming(log)
    print("streaming timeline")
    for at, text in sorted(log, key=lambda row: row[0]):
        print(f"  {at:>5.2f} s  {text}")
    print(f"wait for each stage   first audio at {first_wait:.2f} s")
    print(f"stream every stage    first audio at {first_stream:.2f} s")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as streaming_turn.py and run `python streaming_turn.py`.

```text
streaming timeline
   0.30 s  partial 'two silk'
   0.60 s  partial 'two silk sarees'
   0.90 s  partial 'two silk sarees in maroon'
   1.20 s  final   'two silk sarees in maroon'
   2.05 s  sentence ready 'Yes we have maroon Kanchipuram silk in stock.'
   2.35 s  sentence ready 'Two sarees come to 18,400 rupees.'
   2.41 s  audio starts for 'Yes ...'
   2.75 s  sentence ready 'Shall I hold them for you till evening?'
   5.61 s  audio starts for 'Two ...'
   8.01 s  audio starts for 'Shall ...'
wait for each stage   first audio at 3.39 s
stream every stage    first audio at 2.41 s
```

### 6.3 How the Code Works

1. **speech_to_text.** Puts three partial results and one final result on a queue.
2. **model_tokens.** Yields reply words with a first token delay of half a second and 50 milliseconds per word.
3. **sequential.** Waits for the final words and the whole reply and the whole voice.
4. **streaming.** Logs partials and starts the model only on the final words.
5. **think.** Collects words until one ends with a full stop or a question mark and then queues the sentence. It works on whole words so a number such as 18.5 stays in one piece but a short form such as approx. still fools it.
6. **The voice loop.** Starts each sentence when it is made and the one before has finished playing.

Look at the timeline. Partials arrived from 0.30 seconds but nothing acted on them. The first sentence was ready at 2.05 seconds and played at 2.41. The waiting version played its first sound at 3.39 seconds. Later sentences were made while the first one was playing.

### 6.4 Try These Changes Yourself

1. Make the first sentence of REPLY shorter and see first audio move earlier.
2. Raise FIRST_TOKEN to 1.5 and compare both versions.
3. Change the first sentence to Yes we have approx. ten maroon sarees in stock. and see the cutter split it wrongly after approx.

---

## 7. Common Mistakes

These mistakes either waste time or act too soon.

### 7.1 Mistakes Teams Make

- Waiting for each stage to finish before starting the next.
- Acting on partial words.
- Sending the whole reply to the voice at once.
- Cutting sentences inside numbers and short forms.
- Speaking about a tool result before the tool returns.
- Leaving queued audio playing after the caller speaks.

> **Golden Rule**
> 
> Measure the time from the end of the caller's speech to the first sound on every call. Streaming is only working if that number stays low.

---

## 8. Interview Questions

These questions check whether you can stream a voice conversation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why stream each stage? | So the delays overlap instead of adding up. |
| What is a partial transcript? | Words heard so far that may still change. |
| When is it safe to act on words? | When the transcript is final. |
| Why cut the reply into sentences? | So the voice can start on the first one at once. |
| What should happen when the caller speaks again? | Cancel the model stream and clear queued audio. |
| Which time matters most? | From the end of speech to the first sound. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Stream speech and the reply and the voice.
- Use partials to prepare and finals to act.
- Cut the reply into sentences and voice each one.
- Play one sentence while making the next.
- Cancel everything queued when the turn changes.

### 9.2 What Comes Next

Streaming depends on knowing when the caller has finished. The next lesson **Voice Activity Detection** covers how agents find speech and silence.

