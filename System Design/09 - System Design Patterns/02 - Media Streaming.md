# Media Streaming

Difficulty: **Medium** · Plan: algorithmxlr8+ · By Himanshu Singour

> Deliver video and audio at scale using adaptive bitrate streaming and distributed CDN edge nodes.

Source: https://algorithmxlr8.io/system-design/interview-pattern/media-streaming

50 million people around the world open Netflix at the same moment. They all press play within the same hour.

**Each** one expects their show to start in under 2 seconds, buffer-free, in crisp HD whether they're in a Mumbai apartment, a Norwegian farmhouse, or a São Paulo café on shaky 4G.

This is not a Twitter-scale read traffic problem. It's a fundamentally different beast. A tweet is 1 KB of text.

A single HD movie is **6 gigabytes.** You cannot put that in Redis. You cannot serve it from one origin server.

The raw physics of data transfer over the internet make that impossible.

Media streaming systems are where every technique from web architecture gets pushed to its absolute limits and where several completely new problems emerge that don't exist anywhere else.

Let's build it from scratch, the way Netflix's engineers did.

![](images/media-streaming/1778585509877-435252249.png)

This changes everything. You can't serve a 6 GB file the way you serve a web page.

You need an architecture built around the physics of enormous binary data flowing continuously to millions of simultaneous viewers. Let's walk through every piece.

---

## 1. Before a single user even presses play: Transcoding

When a studio delivers a film to Netflix, it arrives as a massive raw file sometimes 100+ GB of uncompressed footage.

That file is completely useless for direct streaming. It first goes through a **transcoding pipeline**, which is one of the most computationally expensive operations in the entire system.

Transcoding is the process of taking one raw video and producing 50–100 derivative versions of it different resolutions, different codecs, different audio tracks, different subtitle files.

![](images/media-streaming/1778585511433-947497642.png)

Why chop it into 2–6 second segments?

Because this is what enables two magic tricks that make streaming feel seamless: adaptive bitrate streaming** and parallel delivery**. We'll get to both shortly.

The encoding farm is enormous. Netflix uses thousands of cloud compute instances working in parallel.

A single 2-hour film might take 10,000 CPU-hours to encode into all its variants.

It runs continuously in the background by the time you search for a movie, all its versions have been pre-encoded and sitting in storage for days or weeks.

---

## 2. The CDN: "Stop crossing the ocean for a video"

Now the files are encoded and sitting in object storage (say, AWS S3 in Virginia).

A user in Mumbai presses play. If their video data had to travel

> Virginia → Atlantic → Europe → Middle East → India every time,

The round-trip alone is 300ms. For video that needs 5 Mbps of continuous data, even a 1-second hiccup means buffering.

The solution is a **video CDN** but media CDNs are far more extreme than the web CDNs we saw in the read traffic guide. Netflix's CDN, called **Open Connect**, is one of the largest private CDNs in the world.

![](images/media-streaming/1778585511931-277529461.png)

Netflix's secret weapon: they don't just cache content at CDN edge nodes.

They literally **place their own physical server appliances inside the ISPs** inside Jio, Airtel, BT, Comcast so video data never even leaves the local telecom network.

A user in Mumbai is getting their video from a server that's physically inside Jio's data centre, probably just 5ms away. The data never touched the ocean.

Every night, Netflix's algorithms analyse what each region is likely to watch the next day and **pre-load** those titles onto the nearby OCAs.

By the time you press play, the video is already sitting one hop away, ready to go.

---

## 3. Adaptive Bitrate Streaming (ABR): "The smartest buffering prevention"

Here's the problem every streaming engineer loses sleep over: network conditions change constantly.

Your WiFi drops for 2 seconds. You walk into a lift. You switch from 5G to 4G. If the player is downloading a fixed-quality video and the network slows down, you get buffering.

The fix is **Adaptive Bitrate Streaming (ABR)** and it's the single most important innovation in modern video delivery.

Remember those 2–6 second chunks from the transcoding stage? This is why they exist.

The player doesn't download the whole movie as one file.

It downloads one tiny chunk at a time and before downloading each chunk, it measures the current network speed and picks the right quality version.

![](images/media-streaming/1778585512695-13966645.png)

What the player is doing right now

Strong connection. Full HD 1080p. Player has downloaded 15–30 seconds of buffer ahead. Casual speed fluctuations have zero impact on your viewing.

Drag the slider to see exactly how the player responds to network conditions every 4 seconds it re-measures and picks the best quality the current speed can support without risking a stall.

The player doesn't just react it **predicts**.

Modern ABR algorithms (Netflix uses a machine-learning based one called "Pensieve") model your network, your buffer level, and the complexity of upcoming video scenes together to make the optimal quality decision.

A simple action scene can be compressed to 1/3 the bitrate of a busy visual scene. The algorithm knows this and plans ahead.

---

## 4. The Manifest File: "The table of contents"

Before any video chunk is downloaded, the player fetches a tiny text file called a **manifest** (`.m3u8` in HLS, `.mpd` in DASH).

This is the table of contents for the entire video it lists every chunk, every quality level, and every URL to fetch them from.

![](images/media-streaming/1778585513234-32953417.png)

The manifest is tiny a few kilobytes. It lives on the CDN too. When you press play, the sequence is:

- Fetch manifest from CDN (1ms)
- Read the quality options
- Measure current bandwidth
- Fetch the first chunk at the appropriate quality from CDN (10–50ms)
- Start playing while downloading the next chunk in parallel
- Repeat every 4 seconds, re-evaluating network speed each time

The player is always **one chunk ahead** downloading the next segment while the current one plays. If the network degrades, the quality drops silently. If it improves, quality rises. You never stop watching.

---

## 5. The full architecture: how all the pieces connect

Now let's zoom out and see every component working together from the moment a user searches for a show to the moment the first frame appears on their screen.

![](images/media-streaming/1778585513856-360857885.png)

Notice there are**two completely separate data paths**.

The API path (left) handles all the app logic login, search results, recommendations, payment. This is a traditional microservices backend with databases and caches.

The video path (right) is pure binary data delivery manifest then chunks, entirely served by the CDN. These paths never mix. The API servers never touch a video byte.

---

## 6. The hardest problems unique to streaming

Beyond the core pipeline, streaming engineers fight battles that web developers rarely encounter.

## 7. Startup latency

The problem is that users leave if a video takes too long to start. Before playing, the app must check login, fetch video details, choose the nearest CDN server, and download the first video chunk. All of this adds delay.

Netflix solves this by preparing things early. When you hover over a thumbnail, Netflix already starts loading the manifest and warming up the CDN connection.

It first sends a tiny low-quality chunk so the video appears instantly, then quickly switches to higher quality. This makes playback feel very fast.

---

## 8. Live streaming

The problem with live streaming is that the video is being created in real time, so it cannot be fully encoded and cached beforehand.

Millions of users may join at the same moment, and latency must stay very low.

Netflix solves this by sending the live camera feed to ingest servers, which cut the video into very small chunks every few seconds.

These chunks are immediately distributed through CDNs around the world before the full stream is even finished. This keeps live delay to only a few seconds.

---

## 9. Device fragmentation

The problem is that videos must work on thousands of different devices like TVs, phones, gaming consoles, and laptops.

Every device supports different codecs, resolutions, and DRM systems.

Netflix solves this by creating many versions of the same video in different qualities and formats.

The app checks what the device supports and only requests compatible streams. That is why the same movie works smoothly on both an old TV and a new iPhone.

---

## 10. DRM and piracy prevention

The problem is that movie studios do not want users downloading or copying videos illegally. Video data must stay encrypted.

Netflix solves this by encrypting video chunks and using DRM systems like Widevine, FairPlay, and PlayReady.

The player requests a temporary license key to decrypt the video during playback. The key expires quickly and is never permanently stored on the device.

---

## 11. CDN cache eviction

The problem is that CDN servers have limited storage, but Netflix’s library is extremely large. Not every movie can stay cached everywhere.

Netflix solves this by keeping popular content in cache and removing less-watched shows.

New releases are proactively pushed to CDN servers before launch. Regional content is mainly stored in the countries where it is popular.

---

## 12. Bitrate cliff problem

The problem is that a bad internet connection can cause sudden quality drops, like from 1080p directly to 240p, which looks terrible.

Netflix solves this using a smooth quality ladder with many bitrate levels such as 1080p → 900p → 720p → 540p.

The changes become gradual and less noticeable. Netflix also buffers ahead so short internet slowdowns do not affect playback immediately.

---

## 13. The recommendation engine: what you watch next

The video delivery pipeline gets content to your screen.

But what determines *which* content appears on your home page?

> This is a separate but equally complex system and it's the reason Netflix's engineering is often as focused on data science as on infrastructure.

**Every interaction you have is recorded: W**hat you watched, where you paused, what you rewound, what you abandoned after 3 minutes, what you searched for but never clicked, what time of day you watch, what device you use.

Netflix processes billions of these events daily through a stream processing pipeline.

![](images/media-streaming/1778585514379-169680178.png)

Two separate pipelines run simultaneously. The real-time pipeline (Apache Flink) updates your watch history and "continue watching" row within seconds of you pressing pause.

The batch pipeline (Apache Spark) runs overnight, training a massive collaborative filtering model on billions of events, and refreshes every user's recommendation scores.

Your homepage tomorrow morning reflects everything you watched today.

---

## 14. The complete picture how everything connects

Here's the mental model to carry with you, told as a story:

You open Netflix on your TV at 9pm.

The app immediately **pre-fetches recommendations** for your account in the background it knows you might want to watch something so it loads your personalised row data before you've even tapped anything.

You hover over a show. The app **pre-fetches the manifest file** for that show a tiny text file listing all available quality streams. By the time you click play, the manifest is already downloaded.

You press play. The app uses the manifest to pick the right **CDN edge node** near you (usually your ISP's own building).

It downloads the **first 2-second chunk** at a lower quality deliberately, to get pixels on screen fast. In under 1 second, the show is playing.

While you watch, the player is **constantly downloading ahead**, always keeping 30 seconds of buffer.

It watches your network speed on every chunk download. When you walk from your desk to the couch and briefly lose WiFi, the player silently drops from 1080p to 720p for two chunks, then climbs back up. You never notice.

The video bytes **never touched Netflix's API servers**, never touched their recommendation databases, never even touched the Atlantic Ocean.

They came from a server inside your ISP's building, where Netflix had placed them the night before.

---

## 15. Interview Tips for media streaming

![](images/media-streaming/1778585514908-370336194.jpeg)

The single most important thing to say in any media streaming interview: video delivery and application logic are completely decoupled.**

The CDN handles bytes; your servers handle business logic. This separation is what makes Netflix-scale possible.
