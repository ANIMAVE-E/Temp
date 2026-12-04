# Audio APIs

*AI Engineer › Prompting & APIs › OpenAI APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/audio-apis

The previous lessons covered vision and image generation both visual modalities. This lesson covers audio APIs extending capability further to speech: converting spoken audio into text and text into spoken audio.

![Spoken audio or written text converted between the two formats by an audio API resulting in text transcribed from speech or speech generated from text](../images/audio-apis/1785911685661-557587276.png)

*This is exactly what audio APIs provide: converting reliably between spoken audio and written text in either direction.*

---

## 1. Introduction

### 1.1 What is it?

Audio APIs let an application convert between spoken audio and written text. Speech to text (transcription) turns a recording into text. Text to speech (TTS) turns text into a spoken audio file.

In the OpenAI Python SDK these live under client.audio. client.audio.transcriptions.create handles speech to text with models such as gpt-4o-transcribe and gpt-4o-mini-transcribe and the older open source based whisper-1. client.audio.translations.create turns speech in another language into English text. client.audio.speech.create handles text to speech with models such as gpt-4o-mini-tts and the older tts-1 and tts-1-hd.

### 1.2 Why does it exist?

A lot of useful information is spoken. Support calls and meetings and lectures and voice notes on WhatsApp all start as audio. Text models cannot read audio directly so you first turn it into text. In the other direction many users prefer to listen. Drivers and people with low vision and users in a hurry all benefit when an app can speak its answer.

### 1.3 Why should you learn it?

Voice features are everywhere in Indian products. Call centre analytics and meeting notes and voice search in regional languages all rely on these endpoints. Knowing the file limits and the response formats and the cost model lets you build them without surprises.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A meeting transcriptionist converting spoken conversation into a written record or a voice actor reading a script aloud both perform conversions between speech and text that audio APIs now automate.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed to transcribe hours of recorded customer support calls for analysis a task too time-consuming to do manually. Using the audio API's transcription capability automated the process reliably and quickly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Vision API and image generation both covered earlier in this module extended capability into the visual domain. Audio APIs extend that same multimodal capability into speech.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Transcription | Converting spoken audio into written text in the same language |
| Translation (audio) | Converting speech in another language into English text. Only whisper-1 supports this endpoint |
| Text-to-speech | Converting written text into spoken audio |
| Voice | A named speaker style for TTS output such as alloy or coral or nova |
| instructions | A TTS parameter for gpt-4o-mini-tts that steers tone and pace and emotion |
| response_format | The output format. For transcription json or text or srt or vtt or verbose_json. For TTS mp3 or wav or opus or aac or flac or pcm |
| Timestamps | Start and end times for each segment or word. Returned by whisper-1 with verbose_json |

### 3.2 Fundamental principles

Text-only interaction is limited to typed input and output. Audio APIs instead add speech-to-text and text-to-speech capability.

![Text-only interaction being limited to typed input and output compared with audio APIs adding speech-to-text and text-to-speech capability](../images/audio-apis/1785911687529-984246338.png)

*This comparison shows exactly what audio APIs add: genuine spoken language capability beyond text-only interaction.*

### 3.3 Important components

- The transcriptions endpoint which takes an uploaded audio file and returns text.
- The translations endpoint which returns English text from speech in another language.
- The speech endpoint which takes text plus a voice and returns audio bytes.
- Limits you must respect. Uploads must be 25 MB or smaller in formats such as mp3 or m4a or wav or webm. TTS input is limited to 4096 characters per request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide which direction speech to text or text to speech.
> - Send the audio or text to the corresponding endpoint.
> - The model processes the conversion accurately.
> - The application receives the converted text or audio output.

### 4.2 Internal processing

Speech to text models first turn the waveform into a spectrogram. That is a picture of which frequencies are loud at each moment. A transformer encoder reads that picture and a decoder writes out text tokens one by one. This is the design of Whisper and the newer GPT-4o based transcription models build on the same idea with a stronger language model behind them.

Text to speech runs the other way. The model reads the text and predicts audio tokens and a decoder turns those into a waveform. Because gpt-4o-mini-tts is built on a language model it can follow plain English instructions such as "sound calm and apologetic".

![Deciding which direction sending the audio or text to the corresponding endpoint model processing the conversion accurately application receiving the converted output](../images/audio-apis/1785911689239-364964742.png)

*This flow is exactly the practical process behind reliably converting between speech and text using an audio API.*

### 4.3 Data flow

For transcription you upload the file as multipart form data and get back JSON with a text field. With whisper-1 and response_format verbose_json you also get segments with start and end times. For translation the flow is the same but the output is always English. For TTS you send JSON with model and voice and input and get raw audio bytes back. You can stream those bytes to a file or straight to a speaker as they arrive.

![Core audio API capabilities including transcription converting speech to text text-to-speech converting text to spoken audio and translation converting speech in one language to text in another](../images/audio-apis/1785911690927-634245517.png)

*Recognizing these capabilities together is exactly what a developer needs to build a genuinely useful voice-enabled application.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A voice-enabled application needing speech capability sends audio to transcription or text to speech generation. The model performs the accurate conversion and the application uses the converted output to power a voice feature.

![A voice-enabled application needing speech capability audio sent to transcription or text sent to speech generation model performing accurate conversion application using converted output to power a voice feature](../images/audio-apis/1785911692573-299927676.png)

*This end-to-end view is exactly how audio APIs fit into a real voice-enabled application.*

### 5.2 Component interaction

- The next lesson covers the embeddings API converting text into numeric vectors.
- This connects directly to the vision API and image generation covered earlier in this module and extends multimodal capability into speech.
- It also connects to speech models from the Multimodal Deep Learning module of Deep Learning Fundamentals which explains the models behind these endpoints.
- For live two way voice conversations OpenAI also has a Realtime API that streams audio in and out over one connection. This lesson covers the simpler file based endpoints.

### 5.3 Scalability considerations

Transcription cost and latency grow with audio duration. A one hour recording can take a while to process so run it in a background job. Files over 25 MB must be compressed or split. Split on silences where possible so you do not cut a word in half. For TTS long text must be split into chunks of at most 4096 characters and the audio pieces joined.

### 5.4 Where it fits in production

Production uses include call transcription for quality review and meeting notes and subtitles for videos and voice replies in chat assistants and accessibility features that read content aloud.

---

## 6. Examples

### 6.1 Beginner example

Transcribe a short voice memo. Open the file in binary mode and pass it to the transcriptions endpoint.

```python
from openai import OpenAI

client = OpenAI()

with open("voice_memo.m4a", "rb") as audio_file:
    transcript = client.audio.transcriptions.create(
        model="gpt-4o-transcribe",
        file=audio_file,
        language="en",
    )

print(transcript.text)
```

### 6.2 Intermediate example

Give a chat assistant a voice. The streaming response writes the audio to disk as it arrives instead of holding it all in memory. The instructions parameter works with gpt-4o-mini-tts and is ignored by older TTS models.

```python
from openai import OpenAI

client = OpenAI()

with client.audio.speech.with_streaming_response.create(
    model="gpt-4o-mini-tts",
    voice="coral",
    input="Namaste! Your order has shipped and will reach you by Friday.",
    instructions="Speak in a warm and friendly tone at a calm pace.",
    response_format="mp3",
) as response:
    response.stream_to_file("order_update.mp3")
```

Two more useful options. The translations endpoint turns a Hindi call into English text in one step. verbose_json with whisper-1 returns timestamps which you need for subtitles.

```python
from openai import OpenAI

client = OpenAI()

with open("hindi_call.mp3", "rb") as audio_file:
    english = client.audio.translations.create(model="whisper-1", file=audio_file)
print(english.text)

with open("support_call.mp3", "rb") as audio_file:
    detailed = client.audio.transcriptions.create(
        model="whisper-1",
        file=audio_file,
        response_format="verbose_json",
        timestamp_granularities=["segment"],
    )
for segment in detailed.segments:
    print(f"{segment.start:7.1f}s  {segment.text}")
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform transcribes every recorded support call automatically feeding the text into downstream analysis and quality review saving significant manual transcription effort.

---

## 7. Code Implementation

### 7.1 Complete implementation

The API call is one line. The real work is everything around it. The code below runs offline and handles the parts that break in production. It checks upload format and size and plans how many chunks a long recording needs and splits long text into TTS sized pieces. It also writes a small WAV file with the standard wave module so you can test with a real audio file.

```python
import math
import re
import struct
import wave
from pathlib import Path

MAX_UPLOAD_MB = 25
SUPPORTED = {".mp3", ".mp4", ".mpeg", ".mpga", ".m4a", ".wav", ".webm"}
TTS_MAX_CHARS = 4096


def check_upload(path):
    path = Path(path)
    if path.suffix.lower() not in SUPPORTED:
        return f"{path.name}: unsupported format {path.suffix}"
    size_mb = path.stat().st_size / (1024 * 1024)
    if size_mb > MAX_UPLOAD_MB:
        return f"{path.name}: {size_mb:.1f} MB is over the {MAX_UPLOAD_MB} MB limit"
    return f"{path.name}: ok ({size_mb:.2f} MB)"


def plan_chunks(duration_seconds, bitrate_kbps, limit_mb=24):
    bytes_per_second = bitrate_kbps * 1000 / 8
    max_seconds = int(limit_mb * 1024 * 1024 / bytes_per_second)
    count = math.ceil(duration_seconds / max_seconds)
    return count, max_seconds


def split_for_tts(text, max_chars=TTS_MAX_CHARS):
    sentences = re.split(r"(?<=[.!?])\s+", text.strip())
    chunks, current = [], ""
    for sentence in sentences:
        if current and len(current) + 1 + len(sentence) > max_chars:
            chunks.append(current)
            current = sentence
        else:
            current = f"{current} {sentence}".strip()
    if current:
        chunks.append(current)
    return chunks


def write_test_tone(path, seconds=2, rate=16000):
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(rate)
        frames = b"".join(
            struct.pack("<h", int(8000 * math.sin(2 * math.pi * 440 * i / rate)))
            for i in range(seconds * rate)
        )
        wav.writeframes(frames)
    with wave.open(str(path), "rb") as wav:
        return wav.getnframes() / wav.getframerate()


if __name__ == "__main__":
    print("Duration:", write_test_tone("tone.wav"), "seconds")
    print(check_upload("tone.wav"))
    Path("notes.txt").write_text("hello")
    print(check_upload("notes.txt"))

    count, seconds = plan_chunks(duration_seconds=2 * 60 * 60, bitrate_kbps=64)
    print(f"2 hour call at 64 kbps: {count} chunks of up to {seconds} seconds")

    long_reply = "Your order has shipped. " * 300
    parts = split_for_tts(long_reply, max_chars=4096)
    print(len(long_reply), "characters ->", len(parts), "TTS requests", [len(p) for p in parts])
```

Output:

```text
Duration: 2.0 seconds
tone.wav: ok (0.06 MB)
notes.txt: unsupported format .txt
2 hour call at 64 kbps: 3 chunks of up to 3145 seconds
7200 characters -> 2 TTS requests [4079, 3119]
```

### 7.2 Code explanation

- check_upload rejects formats the API does not accept and files over the 25 MB limit before any upload happens.
- plan_chunks works out how many seconds of audio fit under a safe 24 MB at a given bitrate. A 2 hour call at 64 kbps needs 3 chunks.
- split_for_tts cuts text at sentence boundaries so each piece stays under 4096 characters and no sentence is broken in the middle.
- write_test_tone creates a 2 second 440 Hz test tone and reads back its duration which is handy for testing an upload pipeline without real recordings.
- In real use you would pass each checked file to client.audio.transcriptions.create and each text chunk to client.audio.speech.create.

### 7.3 Best coding practices

- Always open audio files in binary mode ("rb") before uploading.
- Pass the language parameter when you know it. It improves accuracy and speed.
- Validate size and format and text length in your own code before calling the API.
- Choose a TTS voice and instructions that match your product's tone and keep them consistent.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai Python SDK for transcription and translation and speech.
- pydub or ffmpeg for converting and compressing and splitting audio before upload.
- The open source whisper and faster-whisper packages if you want to run transcription on your own hardware.

### 8.2 Frameworks

Voice agent frameworks such as LiveKit Agents and Pipecat connect speech to text and an LLM and text to speech into a live conversation loop. They handle microphone input and turn taking so you do not build that plumbing yourself.

### 8.3 Tools

ffmpeg is the standard command line tool for converting and trimming audio. Audacity is a free editor that helps you listen to problem recordings and check noise levels.

### 8.4 When to use each

Use transcriptions for same language text and translations when you need English text from another language. Use whisper-1 with verbose_json when you need timestamps. Use the speech endpoint for spoken output from text. Use the Realtime API instead when users talk to your app live and expect a reply within a second.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Voice features that once needed a speech team are now a single API call.
- Hours of manual transcription become minutes of processing.
- TTS lets any text content be offered as audio for accessibility and convenience.

### 9.2 Drawbacks

- Transcription accuracy drops with background noise and heavy accents and people talking over each other and poor microphones.
- Names and product terms and code mixed Hindi and English can be transcribed wrongly. The prompt parameter can help with spellings.
- TTS voices sound natural but can still mispronounce Indian names and places.

### 9.3 Trade-offs

Audio APIs trade some accuracy sensitivity to audio quality for genuinely useful automated speech-text conversion capability.

### 9.4 Common mistakes

- Uploading a file over 25 MB and getting an error instead of compressing or splitting it first.
- Sending more than 4096 characters to TTS in one request.
- Expecting timestamps or the translations endpoint from gpt-4o-transcribe models. Those features need whisper-1.
- Opening the audio file in text mode instead of binary mode.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses reasonably high-quality audio input for transcription and selects text-to-speech voices deliberately matching the application's tone.

### 10.2 Optimization techniques

Trim silence and reduce noise before transcription. Convert to mono and a modest bitrate such as 64 kbps to cut file size without hurting accuracy much. Use the mini models for high volume jobs and the larger models where accuracy matters most.

### 10.3 Performance recommendations

Test transcription accuracy specifically against the real-world audio conditions your application will actually encounter.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud offers Speech-to-Text and Text-to-Speech APIs with support for many Indian languages.

### 11.2 OpenAI

OpenAI released Whisper as an open source speech model in 2022. Its API offers whisper-1 plus newer GPT-4o based transcription and TTS models.

### 11.3 Meta

Meta has released open speech research models such as SeamlessM4T for speech translation and MMS which covers more than a thousand languages.

### 11.4 Zoom

Video meeting tools such as Zoom offer automatic transcripts and AI meeting summaries built on speech to text.

### 11.5 Amazon

AWS offers Amazon Transcribe for speech to text and Amazon Polly for text to speech.

### 11.6 Microsoft

Microsoft offers Azure AI Speech for transcription and neural text to speech and also serves OpenAI's audio models through Azure OpenAI.

### 11.7 Production architecture

A typical production voice-enabled architecture combines transcription and text-to-speech endpoints handling audio preprocessing and voice selection deliberately.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a call note tool. It takes a support call recording and checks and splits it and transcribes each part and joins the text. Then it reads a short summary aloud with TTS. Start from the offline helpers in section 7.

### 12.2 Step-by-step implementation

1. Run check_upload on the recording and convert it with ffmpeg if the format or size is wrong.
2. Use plan_chunks to decide how many parts you need and split the audio.
3. Transcribe each part with client.audio.transcriptions.create and join the text in order.
4. Write a short summary and pass it through split_for_tts.
5. Generate speech for each chunk with client.audio.speech and save the files.
6. Try a noisy recording and note how the transcript changes.

### 12.3 Production-ready approach

A production-ready approach preprocesses audio for quality selects appropriate voices deliberately and tests accuracy against real-world audio conditions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are 413 or 400 errors for files over 25 MB and unsupported formats such as .ogg files renamed without converting and TTS requests over 4096 characters. Another is cutting audio at a fixed time and splitting a word across two chunks.

### 13.2 Debugging techniques

When transcription accuracy is poor check the audio quality format and whether background noise could be affecting results.

### 13.3 Monitoring

Monitor transcription accuracy and text-to-speech quality over time especially as real-world usage patterns and audio conditions vary.

### 13.4 Logging

Log audio processing requests and their outcomes supporting debugging of quality issues.

### 13.5 Security

Recordings often contain names and phone numbers and account details. Get user consent before recording and store audio and transcripts encrypted and delete them when no longer needed. Tell users when a voice is AI generated.

### 13.6 Cost optimization

Transcription is billed by audio duration or audio tokens so trimming silence directly saves money. TTS is billed by input characters or tokens. Cache spoken versions of fixed messages such as greetings instead of generating them every time.

---

## 14. Summary

### 14.1 Key takeaways

- Audio APIs convert speech to text and text to speech through client.audio.
- Transcription uploads are limited to 25 MB and TTS input to 4096 characters.
- whisper-1 adds translation to English and timestamps. GPT-4o based models give better accuracy and steerable voices.
- Audio quality and format strongly affect transcription accuracy.

### 14.2 Important points to remember

- Use reasonably high-quality audio input for accurate transcription.
- Select text-to-speech voices deliberately for the application's tone.
- The next lesson covers embeddings API converting text into numeric vectors.

### 14.3 Quick revision

Audio APIs convert between spoken audio and written text enabling transcription and text-to-speech capabilities for voice-based applications. The next lesson covers embeddings API converting text into numeric vectors.

