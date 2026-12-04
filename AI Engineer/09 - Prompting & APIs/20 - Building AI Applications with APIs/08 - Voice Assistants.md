# Voice Assistants

*AI Engineer › Prompting & APIs › Building AI Applications with APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/voice-assistants

The previous lesson covered multi agent systems where several agents work together on one task. This lesson covers voice assistants. Here the user talks instead of typing and the application listens thinks and talks back fast enough to feel like a real conversation.

![A spoken user request handled by a voice assistant that converts speech to text reasons and speaks back resulting in a natural spoken interaction completed end to end](../images/voice-assistants/1785916092103-232534214.png)

*This is exactly what a voice assistant does: converting speech to text reasoning over it and speaking a reply back all in one natural interaction.*

---

## 1. Introduction

### 1.1 What is it?

A voice assistant is an application that takes spoken input and gives spoken output. The classic design is a cascade of three stages. Speech to text (STT) turns the user's audio into text. An LLM reads that text and writes a reply. Text to speech (TTS) turns the reply into audio that is played back to the user.

A newer design is speech to speech. Here one realtime model such as OpenAI's gpt-realtime takes audio in and sends audio out over a single streaming connection. It skips the separate STT and TTS calls and so it usually answers faster. Both designs are covered in this lesson.

### 1.2 Why does it exist?

Speaking is often faster and easier than typing. Think of a driver asking for directions or a delivery partner checking the next order with both hands busy. Many users across India are also more comfortable speaking in Hindi or a regional language than typing it. Phone support lines are another big reason because millions of customers still call a number instead of opening a chat window.

### 1.3 Why should you learn it?

You already used the audio APIs in the OpenAI APIs module to transcribe audio and generate speech. A voice assistant joins those calls with an LLM in a loop. It also adds problems that a text chatbot never has: latency you can hear noisy and mixed language input knowing when the user has finished speaking and letting the user interrupt. Solving these is what makes a voice product feel natural.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of calling your bank's helpline. The old IVR says press 1 for balance and press 2 for card services. A voice assistant lets you just say mera card block karna hai and it understands. It asks one short question to confirm the card and then does the job. No menu and no waiting for an agent.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery company gets thousands of calls a day asking where is my order. Each call costs agent time and most have the same answer. A voice assistant that can read the order status from an API and say it aloud in the caller's language handles the common calls. Agents are left with the hard cases. The catch is that it must reply in about a second and must handle traffic noise in the background.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lessons built chatbots agents and multi agent systems that all exchange text. Voice changes the interface and that changes the engineering. Every extra half second of delay is heard as an awkward pause. A wrong transcription silently changes what the model answers. Long replies with bullet points sound robotic when read aloud. This lesson shows how to handle these issues.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Speech to text (STT) | Converting spoken audio into written text. Also called automatic speech recognition (ASR) |
| Text to speech (TTS) | Converting the model's written reply into spoken audio |
| Voice activity detection (VAD) | Detecting which parts of the audio contain speech and which are silence or noise |
| Endpointing | Deciding that the user has finished their turn so the assistant can start replying |
| Turn taking | Managing who speaks when so the user and the assistant do not talk over each other |
| Barge in | Letting the user interrupt while the assistant is speaking. Playback stops and the assistant listens again |
| Time to first audio | Time from the end of the user's speech to the first sound of the reply. The main latency number for voice |
| Speech to speech | A single realtime model that takes audio in and gives audio out without separate STT and TTS calls |

### 3.2 Fundamental principles

A text assistant receives a complete typed message and has no time pressure. A voice assistant receives a continuous audio stream. It must decide when the message has ended and it must start talking back quickly. It must also write replies for the ear: short sentences with no markdown no tables and no long lists of numbers.

![Text-based assistant having interaction happen entirely through typed messages compared with a voice assistant having interaction happen through spoken audio in both directions](../images/voice-assistants/1785916094058-991614695.png)

*This comparison shows exactly what makes a voice assistant different: genuinely spoken interaction not typed text.*

### 3.3 Important components

- Audio input: a microphone in an app or browser or a phone call that arrives through a telephony provider.
- Voice activity detection and endpointing that decide when the user has stopped speaking.
- Speech to text that turns the audio into text and in many APIs also gives timing or confidence information.
- An LLM with a system prompt written for speech plus the conversation history and any tools it can call.
- Text to speech that turns the reply into audio and streams it back in small chunks.
- A turn manager that handles interruptions silence timeouts and handing over to a human agent.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The user speaks and audio frames stream to the server.
> - VAD notices a pause long enough to treat as the end of the turn.
> - STT returns the transcript of that turn.
> - If the transcript is empty or unclear the assistant asks the user to repeat.
> - The LLM gets the transcript and the history and streams its reply.
> - As soon as the first full sentence is ready it is sent to TTS.
> - TTS audio chunks are played while later sentences are still being generated.
> - If the user starts speaking during playback the audio stops and the loop starts again.

### 4.2 Internal processing

The trick that makes voice feel fast is overlap. The stages do not wait for each other to finish completely. The LLM streams tokens. Your code cuts the stream at sentence boundaries and sends each sentence to TTS. The first sentence is already playing while the model is still writing the second one.

| Stage | Without streaming | With streaming |
|---|---|---|
| Speech to text | 300 ms | 300 ms |
| LLM reply | 1400 ms for the whole reply | 450 ms for the first sentence |
| Text to speech | 600 ms for the whole reply | 200 ms for the first audio chunk |
| Time to first audio | 2300 ms | 950 ms |

These numbers are illustrative but the pattern is real. Human conversation usually has gaps of a few hundred milliseconds between turns. Many teams aim to keep time to first audio near one second or lower.

![User speaking a request audio API transcribing the spoken request into text model reasoning over the transcribed text and producing a reply audio API converting the reply back into spoken audio](../images/voice-assistants/1785916095801-837335713.png)

*This flow is exactly the practical process behind holding a natural end-to-end spoken conversation.*

### 4.3 Data flow

Microphone audio is usually captured as small frames of 20 to 100 milliseconds. Many speech models work at 16 kHz or 24 kHz sample rates and phone calls are often only 8 kHz. Audio flows from the client to the server over a WebSocket or WebRTC connection. The transcript and reply move as text inside the server. TTS audio flows back in chunks so playback can begin before the whole reply exists. Logs should store the transcript and the reply text. Raw audio should be stored only if you have consent and a clear retention period.

![Building blocks of a voice assistant including speech-to-text converting the user spoken request into text a reasoning model producing an appropriate reply and text-to-speech converting the reply back into spoken audio](../images/voice-assistants/1785916097516-877909993.png)

*Recognizing these building blocks together is exactly what a developer needs to build a complete voice assistant.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production voice assistant has a client side such as a mobile app a web page or a phone line. Audio reaches a voice server over WebRTC or a telephony bridge. The server runs VAD then STT then the LLM with its tools then TTS and streams audio back. A speech to speech realtime model can replace the STT LLM and TTS boxes with one streaming connection while the same tools and business APIs stay behind it.

![An application needing natural spoken interaction with users spoken request transcribed to text via the audio API reasoning model processing the text and producing a reply reply converted back into spoken audio for the user to hear](../images/voice-assistants/1785916099175-431022328.png)

*This end-to-end view is exactly how a voice assistant fits into a real application needing natural spoken interaction.*

### 5.2 Component interaction

- The next lesson covers AI automation systems using AI to trigger and run automated tasks.
- This builds directly on audio APIs covered in the OpenAI APIs module.
- It also connects to streaming covered in the OpenAI APIs module since a responsive voice assistant often streams its reply for lower latency.

### 5.3 Scalability considerations

Voice is less forgiving than text because every extra delay is heard as silence. Each live call also keeps a streaming connection open for the whole conversation. So you plan capacity in concurrent calls rather than requests per second. Keep the servers close to your users. An Indian user talking to a server in another continent can lose a noticeable part of the latency budget to network round trips alone. Use smaller faster models for routine turns and keep the bigger model for hard questions.

### 5.4 Where it fits in production

Common production uses are customer support phone lines appointment booking and reminders order status calls voice search inside apps in car assistants and accessibility features for users who cannot easily type or read a screen. In India voice is especially useful for users who prefer Hindi Tamil Bengali or another regional language over typing English.

---

## 6. Examples

### 6.1 Beginner example

A single turn voice assistant. It transcribes a recorded question with the OpenAI SDK asks a model for a short reply and saves the spoken answer as an MP3 file. You need an OPENAI_API_KEY and a question.mp3 file next to the script.

```python
from openai import OpenAI

client = OpenAI()

with open("question.mp3", "rb") as audio_file:
    transcript = client.audio.transcriptions.create(
        model="gpt-4o-mini-transcribe",
        file=audio_file,
    )

reply = client.responses.create(
    model="gpt-5-mini",
    instructions="You are a voice assistant. Answer in at most two short spoken sentences. Never use lists or markdown.",
    input=transcript.text,
)

with client.audio.speech.with_streaming_response.create(
    model="gpt-4o-mini-tts",
    voice="alloy",
    input=reply.output_text,
) as speech:
    speech.stream_to_file("answer.mp3")

print("You said:", transcript.text)
print("Assistant:", reply.output_text)
```

Notice the instruction to answer in at most two spoken sentences with no markdown. Without it the model may reply with headings and bullet points that sound strange when read aloud.

### 6.2 Intermediate example

A multi turn assistant that keeps context across turns. The Responses API links each turn to the previous one with previous_response_id so you do not resend the whole history yourself. Empty transcripts get a polite retry instead of a model call.

```python
from openai import OpenAI

client = OpenAI()

INSTRUCTIONS = (
    "You are the voice assistant of an online clothing store. "
    "Reply in one or two short sentences that sound natural when spoken. "
    "If the request is unclear ask one short question to clarify."
)


def listen(path):
    with open(path, "rb") as audio_file:
        result = client.audio.transcriptions.create(model="gpt-4o-mini-transcribe", file=audio_file)
    return result.text


def speak(text, path):
    with client.audio.speech.with_streaming_response.create(
        model="gpt-4o-mini-tts", voice="alloy", input=text
    ) as speech:
        speech.stream_to_file(path)


previous_id = None
for turn, clip in enumerate(["turn1.wav", "turn2.wav", "turn3.wav"], start=1):
    heard = listen(clip)
    if not heard.strip():
        speak("Sorry. I did not hear anything. Please try again.", f"reply{turn}.mp3")
        continue
    response = client.responses.create(
        model="gpt-5-mini",
        instructions=INSTRUCTIONS,
        input=heard,
        previous_response_id=previous_id,
    )
    previous_id = response.id
    speak(response.output_text, f"reply{turn}.mp3")
    print(f"turn {turn} heard: {heard}")
    print(f"turn {turn} reply: {response.output_text}")
```

This is still a cascade of separate calls so it waits for each stage to finish. For live conversation you would stream the LLM output into TTS sentence by sentence or switch to a realtime speech to speech model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's ChatGPT voice mode lets users talk to the assistant in real time and interrupt it mid sentence. It runs on a speech to speech model rather than a slow STT then LLM then TTS chain. That is why replies start quickly and the voice can carry tone. The same kind of model is offered to developers through OpenAI's Realtime API.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete voice assistant turn loop that runs offline. The audio stages are simulated so you can focus on the logic around them: confidence checks conversation history splitting a reply into sentences for streaming TTS and measuring time to first audio.

```python
import re
from dataclasses import dataclass


@dataclass
class Transcript:
    text: str
    confidence: float


SAMPLE_CLIPS = {
    "clip_1": Transcript("what is your return policy", 0.94),
    "clip_2": Transcript("please cancel my order for the blue kurta", 0.91),
    "clip_3": Transcript("uh return the mmm", 0.42),
}

ANSWERS = {
    "return": "You can return most items within 30 days. Open My Orders and tap Return.",
    "cancel": "I have cancelled that order. The refund reaches your account in 5 to 7 working days.",
}


def transcribe(clip_id):
    return SAMPLE_CLIPS[clip_id]


def generate_reply(text, history):
    for keyword, answer in ANSWERS.items():
        if keyword in text:
            return answer
    return "Sorry. I can help with returns and cancellations."


def split_for_speech(reply):
    return [part for part in re.split(r"(?<=[.?!])\s+", reply.strip()) if part]


def handle_turn(clip_id, history, min_confidence=0.6):
    heard = transcribe(clip_id)
    if heard.confidence < min_confidence:
        reply = "Sorry. I did not catch that. Could you say it again?"
    else:
        reply = generate_reply(heard.text, history)
        history.append({"role": "user", "content": heard.text})
        history.append({"role": "assistant", "content": reply})
    return heard, split_for_speech(reply)


def time_to_first_audio(stt_ms, llm_ms, tts_ms):
    return stt_ms + llm_ms + tts_ms


if __name__ == "__main__":
    history = []
    for clip_id in ["clip_1", "clip_2", "clip_3"]:
        heard, chunks = handle_turn(clip_id, history)
        print(f"heard ({heard.confidence:.2f}): {heard.text}")
        for number, chunk in enumerate(chunks, 1):
            print(f"  speak chunk {number}: {chunk}")
    print("turns kept in history:", len(history) // 2)
    streamed = time_to_first_audio(stt_ms=300, llm_ms=450, tts_ms=200)
    waited = time_to_first_audio(stt_ms=300, llm_ms=1400, tts_ms=600)
    print(f"time to first audio: {streamed} ms streamed vs {waited} ms without streaming")
```

Running it prints:

```text
heard (0.94): what is your return policy
  speak chunk 1: You can return most items within 30 days.
  speak chunk 2: Open My Orders and tap Return.
heard (0.91): please cancel my order for the blue kurta
  speak chunk 1: I have cancelled that order.
  speak chunk 2: The refund reaches your account in 5 to 7 working days.
heard (0.42): uh return the mmm
  speak chunk 1: Sorry.
  speak chunk 2: I did not catch that.
  speak chunk 3: Could you say it again?
turns kept in history: 2
time to first audio: 950 ms streamed vs 2300 ms without streaming
```

### 7.2 Code explanation

- transcribe stands in for an STT call. Real STT APIs return text and some also return confidence scores or log probabilities that you can use like the confidence field here.
- handle_turn refuses to answer when confidence is below 0.6. It asks the user to repeat instead of guessing. The unclear turn is also kept out of history.
- generate_reply stands in for the LLM. In a real system you would send the history along with the new text to the model.
- split_for_speech cuts the reply at sentence ends. Each chunk can go to TTS as soon as it is ready which is how streaming pipelines start speaking early.
- time_to_first_audio adds the stage delays. The two runs show why streaming cuts the waiting time from 2300 ms to 950 ms in this example.

### 7.3 Best coding practices

- Measure time to first audio for every turn and treat it as your main performance number.
- Stream the LLM output and send complete sentences to TTS instead of waiting for the full reply.
- Write a system prompt for speech: short sentences no markdown numbers and dates said the way people say them.
- Treat empty or low confidence transcripts as a reason to ask again not as input to the model.
- Stop playback immediately when the user barges in and cancel the pending LLM and TTS work.
- Put timeouts on every external call so a slow API does not leave the caller in silence.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The OpenAI SDK for audio transcriptions speech generation and the Realtime API for speech to speech.
- Whisper an open source speech recognition model you can run on your own GPU.
- Deepgram AssemblyAI and ElevenLabs which offer streaming STT or natural sounding TTS.
- Sarvam AI and the AI4Bharat models which focus on Indian languages and mixed Hindi English speech.
- Silero VAD a small open source voice activity detection model.

### 8.2 Frameworks

Pipecat and LiveKit Agents are open source frameworks for real time voice agents. They handle audio transport VAD interruptions and the wiring between STT LLM and TTS providers so you mostly write the conversation logic. The OpenAI Agents SDK also has voice support for building voice agents on top of its agent loop.

### 8.3 Tools

WebRTC carries low latency audio between a browser or app and your server. Telephony providers such as Twilio and Exotel connect phone numbers to your voice server. Tools like ffmpeg convert audio formats and sample rates before sending audio to an API.

### 8.4 When to use each

Use a simple cascade of separate STT LLM and TTS calls when latency is not critical such as voice notes or a recorded question. Use streaming cascades with a framework like Pipecat or LiveKit when you need control over each provider and language. Use a speech to speech realtime model when natural fast conversation matters most and the model supports your languages well.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Users can interact hands free while driving cooking or working.
- Voice supports accessibility for users with low vision limited literacy or difficulty typing.
- Speech in a regional language lowers the barrier for users who are not comfortable typing English.
- A voice assistant on a phone line can handle routine calls at any hour and send hard cases to human agents.

### 9.2 Drawbacks

- Transcription errors silently change the question. Names addresses and order numbers are especially easy to mishear.
- Every stage adds delay and users notice pauses of even a second.
- Spoken replies must be short. Long lists tables and code do not work in audio.
- Background noise accents and mixed languages lower accuracy.
- Streaming connections for every live call make voice more costly to run than text chat.

### 9.3 Trade-offs

A cascade of separate STT LLM and TTS models gives you more control. You can pick the best STT for Hindi and a different TTS voice and you can log the text at every stage. A speech to speech model usually feels faster and more natural but it gives you less control over each step. Many teams also choose short answers over complete ones because in voice a fast short answer usually beats a slow perfect one.

### 9.4 Common mistakes

- Waiting for the full LLM reply before starting TTS which adds seconds of silence.
- Reusing a chat system prompt so the assistant reads out markdown symbols and long bullet lists.
- Setting the end of turn silence too short so the assistant cuts users off mid sentence or too long so it feels slow.
- Ignoring barge in so the assistant keeps talking over the user.
- Reading back an order number or amount without confirming it when the transcript might be wrong.

---

## 10. Best Practices

### 10.1 Industry standards

Production voice teams track time to first audio and word error rate. They confirm important details by repeating them back before acting. They offer a quick path to a human agent and they announce clearly that the caller is talking to an AI assistant. Phone based assistants also follow local rules on call recording and consent.

### 10.2 Optimization techniques

Stream at every stage. Run STT in streaming mode. Stream LLM tokens and cut them into sentences for TTS. Play TTS audio chunks as they arrive. Keep the system prompt short and cache what you can. Choose a small fast model for most turns. Start a short filler phrase such as one moment only when a tool call will take more than a second or two.

### 10.3 Performance recommendations

Test with real recordings not only clean studio audio. Include Indian accents Hinglish traffic noise poor phone lines and people who pause mid sentence. Measure word error rate on these recordings and tune the endpointing silence threshold on them too.

---

## 11. Real Company Usage

### 11.1 OpenAI: Realtime API and ChatGPT voice

OpenAI offers transcription and text to speech models plus a Realtime API with speech to speech models that developers use to build low latency voice agents. ChatGPT's own voice mode lets users speak and interrupt in real time.

### 11.2 Amazon

Amazon has run Alexa for years on a pipeline of wake word detection speech recognition language understanding and speech generation. In 2025 it announced Alexa+ which adds generative AI to make conversations more natural.

### 11.3 Google: Gemini Live

Google is moving its assistant features to Gemini. Gemini Live lets users have a free flowing spoken conversation and interrupt the assistant mid reply.

### 11.4 Apple

Apple's Siri handles spoken requests across iPhone Mac and other Apple devices and can do some speech processing on the device itself.

### 11.5 Sarvam AI

Sarvam AI is an Indian company that builds speech to text and text to speech models for Indian languages. These are used for voice products that need Hindi Tamil Telugu and other regional languages.

### 11.6 Pipecat and LiveKit

Pipecat from Daily and LiveKit Agents are widely used open source frameworks for real time voice agents. They handle streaming audio turn taking and interruptions so teams can plug in their own choice of STT LLM and TTS providers.

### 11.7 Production architecture

A typical production architecture has a client or phone line connected over WebRTC or a telephony bridge to a voice server. The server runs VAD and streaming STT an LLM with tools for business actions and streaming TTS. A transfer path to human agents and tracing of every turn with transcripts and per stage latency complete the setup.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a voice order status assistant for a delivery app. It should answer where is my order cancel an order after confirming the order ID and hand over to a human when the caller asks for one.

### 12.2 Step-by-step implementation

1. Start from the offline turn loop in section 7 and add an order lookup function with three fake orders.
2. Add a confirmation step: before cancelling the assistant repeats the order ID and waits for yes or no.
3. Replace the fake transcribe function with a real STT call on recorded clips including one noisy clip and one Hinglish clip.
4. Stream the LLM reply and send each finished sentence to TTS. Print the time to first audio for every turn.
5. Add a barge in flag that stops playback when new speech is detected and check that pending work is cancelled.

### 12.3 Production-ready approach

A production ready version runs behind a framework such as Pipecat or LiveKit or on a realtime speech to speech model. It logs transcripts and latency per stage and confirms every action that changes data. It has a clear handover to human agents and it is tested on real noisy recordings in the languages your users speak.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bugs are cut off users because the end of turn silence threshold is too short. Others are the assistant talking over the user because barge in is not handled and replies that read out symbols like asterisks because the prompt allowed markdown. Echo is another classic bug. The assistant hears its own voice from the speaker and replies to itself. Echo cancellation on the client fixes this.

### 13.2 Debugging techniques

When a reply seems wrong look at the transcript first. A misheard word such as fifteen versus fifty often explains the whole problem. Then check the timestamps of each stage to see where a delay came from. Replaying the exact audio clip through your pipeline usually reproduces the bug.

### 13.3 Monitoring

Track time to first audio at the median and at the 95th percentile. Also track word error rate on a sample of reviewed calls how often users barge in or repeat themselves the share of calls handed to humans and the rate of calls that end in silence. Break these down by language and by device or phone network.

### 13.4 Logging

Log the transcript the reply the tools called and the latency of each stage for every turn under one call ID. Log raw audio only when the user has agreed and delete it on a fixed schedule.

### 13.5 Security

Voice recordings can contain names addresses account numbers and the user's own voice which is personal data. In India the Digital Personal Data Protection Act applies to this. Get consent before recording mask sensitive numbers in logs and keep retention short. Never treat a voice alone as proof of identity because voices can be cloned. Add an OTP or another check for sensitive actions.

### 13.6 Cost optimization

STT and TTS are usually billed by audio length or characters and realtime models by audio tokens. Trim silence before transcription keep spoken replies short and end idle calls after a timeout. Use cheaper models for simple turns such as greetings and confirmations.

---

## 14. Summary

### 14.1 Key takeaways

- A voice assistant chains speech to text an LLM and text to speech or uses one speech to speech realtime model.
- Time to first audio is the key number. Streaming and sentence by sentence TTS cut it sharply.
- VAD and endpointing decide when the user has finished speaking and barge in lets them interrupt.
- Unclear transcripts should lead to a short clarifying question not a guess.
- Replies must be written for the ear: short sentences and no markdown.

### 14.2 Important points to remember

- Measure latency per stage and stream everything you can.
- Confirm important details like order IDs and amounts before acting.
- Test with real accents noise and mixed languages.
- Treat voice recordings as sensitive personal data.
- The next lesson covers AI automation systems where AI runs tasks automatically from triggers and events.

### 14.3 Quick revision

A voice assistant listens with STT thinks with an LLM and speaks with TTS. Alternatively one realtime speech to speech model does all three. The hard parts are latency turn taking interruptions and noisy input. Stream every stage keep replies short confirm important details and test with real users' audio. The next lesson covers AI automation systems where AI runs tasks automatically from triggers and events.

