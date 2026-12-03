# Video Streaming (Adaptive Bitrate, HLS, DASH)

*Master High Level Design › Content Delivery and Media*

Source: https://algorithmxlr8.io/hld/video-streaming

A small streaming app in Thiruvananthapuram offers Malayalam films. At launch each film is a single 1080p MP4 file of about 4 GB. The app simply points the video player at that file on a CDN.

Viewers in the city on fibre are happy. Viewers on trains and in hill towns are not. Their connection gives about 1 Mbps while the file needs 5 Mbps so the film stops every few seconds to buffer. People who watch ten minutes and quit have often downloaded far more than ten minutes. The CDN bill grows faster than the number of happy viewers.

The film needed to arrive in a quality each viewer's connection could carry and change quality as that connection changed.

![A master film is transcoded into 5 qualities then cut into 4 second segments with a playlist and cached on a CDN where the player chooses a quality for each segment](../images/video-streaming/overview.png)

*The adaptive streaming pipeline from upload to player*

This topic explains **video streaming** with **adaptive bitrate**. You will learn how videos are encoded and cut into segments and how HLS and DASH describe them and how the player decides which quality to fetch. You will also learn about live streaming and content protection and the numbers that measure viewer experience.

---

## 1. What Is Video Streaming?

Video streaming means playing a video while it downloads instead of waiting for the whole file. There are two main ways to do it.

| Method | How It Works | Problem |
|---|---|---|
| Progressive download | The player downloads one file from start to end and plays as it goes | One fixed quality for every viewer and wasted data when viewers quit |
| Adaptive bitrate streaming | The video exists in several qualities cut into small segments and the player picks one segment at a time | More work at encoding time but it fits every connection |

Almost every large service uses adaptive bitrate streaming or ABR. YouTube and Netflix and Hotstar and every OTT app work this way.

> 💡 **Think of a Water Tanker Delivery**
> 
> A housing society orders water by tanker. The road to some buildings is narrow so a huge tanker gets stuck and blocks everyone.
> 
> A smart supplier keeps tankers of several sizes. Each trip it checks the road conditions and sends the biggest tanker that will get through today. On a jammed day it sends small tankers more often and the taps never run dry.
> 
> **Adaptive streaming is that supplier. Each segment is one trip and the player picks the biggest quality the road can carry right now.**

---

## 2. Why One File Is Not Enough

A single high quality file fails in several ways.

- **Connections vary:** one viewer has 100 Mbps fibre and another has 1 Mbps on a moving train.
- **Connections change:** the same viewer moves from Wi-Fi to mobile data or into a tunnel during one film.
- **Devices vary:** a phone screen gains nothing from 4K while a large TV looks blurry at 360p.
- **Waste:** a viewer who quits after ten minutes should not have downloaded an hour of video.
- **Seeking:** jumping to minute 90 should fetch only a few seconds near minute 90.

---

## 3. Building Blocks

A few terms appear everywhere in video systems.

| Term | Meaning |
|---|---|
| Codec | The method that compresses video such as H.264 or HEVC or VP9 or AV1 |
| Container | The file format that holds video and audio such as MP4 or MPEG TS |
| Bitrate | Data per second of video such as 2.8 Mbps for 720p |
| Resolution | Width and height in pixels such as 1280 × 720 |
| Keyframe | A full picture that does not depend on earlier frames |
| GOP | Group of pictures from one keyframe to the next |

### 3.1 Codecs

| Codec | Compression Versus H.264 | Support |
|---|---|---|
| H.264 or AVC | The baseline | Plays on almost every device ever made |
| H.265 or HEVC | Roughly half the bitrate for similar quality | Strong on Apple and TVs and has licensing costs |
| VP9 | Similar to HEVC | Chrome and Android and YouTube and royalty free |
| AV1 | Around 30% better than HEVC or VP9 | Newer devices with hardware decoding and royalty free |

Most services encode in H.264 for reach and add HEVC or AV1 for devices that support them. Better codecs save bandwidth but cost far more computing time to encode.

---

## 4. The Encoding Ladder

The transcoder turns the master file into several versions called **renditions**. The full set is called the encoding ladder or bitrate ladder.

| Rendition | Resolution | Video Bitrate with H.264 | Good For |
|---|---|---|---|
| 240p | 426 × 240 | About 400 kbps | Very weak 3G and 2G connections |
| 360p | 640 × 360 | About 800 kbps | Slow mobile data |
| 480p | 854 × 480 | About 1.4 Mbps | Average mobile data |
| 720p | 1280 × 720 | About 2.8 Mbps | Good 4G and most phones |
| 1080p | 1920 × 1080 | About 5 Mbps | Wi-Fi and TVs and laptops |

A fixed ladder wastes bits on simple content. A cartoon with flat colours looks perfect at a much lower bitrate than a cricket match full of motion. Netflix introduced **per title encoding** in 2015 which builds a custom ladder for each title. Later systems tune the ladder per scene.

Audio is encoded separately usually as AAC at around 64 to 128 kbps. Separate audio tracks also make it easy to offer several languages for the same film.

---

## 5. Segments

Each rendition is cut into short segments that usually last 2 to 6 seconds. Apple's guidelines suggest 6 seconds and many services use 4.

- **Each segment starts with a keyframe** so the player can begin decoding there without earlier data.
- **Segments line up across renditions.** Segment 37 covers the same seconds of the film in every quality. The player can switch from 720p to 360p at any segment boundary without a glitch.
- **Segments are plain files** such as seg_37.m4s. Any web server or CDN can serve and cache them.

Segment length is a trade off. Short segments let the player adapt faster and reduce live latency. Long segments compress a little better and mean fewer requests. A two hour film with 4 second segments has 1,800 segments per rendition.

---

## 6. HLS and DASH

The player needs a map of all renditions and segments. That map is the **manifest**. Two standards dominate.

| Feature | HLS | MPEG DASH |
|---|---|---|
| Created by | Apple in 2009 and later published as RFC 8216 | MPEG as an international standard |
| Manifest | Playlist files ending in .m3u8 | One XML file ending in .mpd |
| Segments | MPEG TS or fragmented MP4 | Fragmented MP4 mostly |
| Apple devices | Native support everywhere | Needs extra work on iPhone |
| Codec rules | Historically stricter | Codec agnostic |

HLS uses two levels of playlists. A **master playlist** lists every rendition with its bitrate and resolution. Each **media playlist** lists the segment files for one rendition in order. The player reads the master first and then the media playlist for the quality it chooses.

Storing everything twice for HLS and DASH would double storage. **CMAF** removes that cost. It defines one fragmented MP4 segment format that both HLS and DASH playlists can point to. Many services now store one set of CMAF segments with both kinds of manifest on top.

---

## 7. How the Player Adapts

The player decides the quality of every segment. This logic is called the ABR algorithm and it is the heart of adaptive streaming.

![The player fetches the master playlist then starts at 360p climbs to 720p and 1080p while speed is 6 Mbps and drops to 360p when a tunnel cuts speed to 1 Mbps while the buffer keeps playback going](../images/video-streaming/abr.png)

*The player chooses the quality of every segment*

### 7.1 Inputs

- **Measured throughput:** how fast recent segments downloaded.
- **Buffer level:** how many seconds of video are downloaded but not yet played.
- **Screen size:** no point fetching 1080p for a small window.
- **Device limits:** a weak phone may drop frames at high resolutions.

### 7.2 Common Strategies

| Strategy | Idea | Weakness |
|---|---|---|
| Throughput based | Pick the highest bitrate below recent measured speed with a safety margin | Speed estimates jump around on mobile networks |
| Buffer based | Pick low quality when the buffer is small and climb as it fills | Slow to reach high quality at the start |
| Hybrid | Combine speed and buffer and plan a few segments ahead | More complex to tune |

Netflix and Stanford researchers published a well known buffer based approach in 2014. The open source dash.js player uses an algorithm called BOLA that is also buffer based. Most production players use hybrids.

### 7.3 Typical Behaviour

1. Start at a low or middle quality so the first frame appears quickly.
2. Climb one or two steps at a time as speed and buffer allow.
3. Drop quickly when speed falls so the buffer never runs dry.
4. Avoid switching back and forth every few seconds because constant changes annoy viewers.

![Bars show quality per 4 second segment climbing from 360p to 1080p at 6 Mbps then dropping to 360p during a 1 Mbps tunnel and climbing again](../images/video-streaming/bitrate-chart.png)

*Quality follows the network one segment at a time*

Players such as hls.js and dash.js and Shaka Player on the web and Media3 ExoPlayer on Android and AVPlayer on Apple devices all include this logic. Most teams tune them rather than writing their own.

---

## 8. Delivering Through a CDN

Segments and playlists are just files so CDNs deliver video the same way they deliver images.

- **On demand segments never change** so they get very long cache lifetimes.
- **Live playlists change every few seconds** so they get lifetimes of about one segment duration or less.
- **Popular titles reach hit rates near 99%** because millions of viewers request the same segments.
- **An origin shield** adds a middle cache layer so edges do not all hit the origin when a new episode drops.
- **Request collapsing** sends one origin request when thousands ask for a fresh live segment at once as the **Request Coalescing** topic explains.

Very large services go further. Netflix places its own cache servers called Open Connect inside internet providers' networks so most video never crosses the wider internet.

---

## 9. Live Streaming

Live video uses the same segments and manifests with a pipeline that runs in real time.

1. **Ingest:** the camera or encoder sends one high quality stream to the platform usually over RTMP or the newer SRT protocol.
2. **Transcode:** servers create the full ladder in real time.
3. **Package:** each new few seconds becomes a segment and the media playlist is updated to list it.
4. **Deliver:** the CDN serves the new segment to every viewer who asks.

| Approach | Typical Delay Behind Real Life | Used For |
|---|---|---|
| Standard HLS or DASH | About 15 to 30 seconds | Most live events |
| Low Latency HLS or Low Latency DASH | About 2 to 5 seconds | Sports and live shopping |
| WebRTC | Under one second | Video calls and interactive streams |

Standard live HLS is slow because players keep about three segments of buffer for safety. Low latency versions split segments into small parts that can be fetched before the full segment is finished. Lower latency always means less buffer and more risk of stalls.

---

## 10. Protecting Content

Paid video needs protection at two levels.

- **Access control:** only paying users should fetch segments. Signed cookies are the usual tool as the **Signed URLs and Signed Cookies** topic explains.
- **Encryption:** HLS can encrypt segments with AES 128 and give the key only to authorised players.
- **DRM:** studios usually require digital rights management. Widevine covers Chrome and Android. FairPlay covers Apple devices. PlayReady covers Windows and many TVs.

Common Encryption lets one set of encrypted segments work with several DRM systems. The player asks a licence server for a key after the app confirms the user's subscription.

---

## 11. Measuring Viewer Experience

Streaming teams track quality of experience metrics for every session.

| Metric | Meaning | Healthy Target |
|---|---|---|
| Startup time | From pressing play to the first frame | Under about 2 seconds |
| Rebuffering ratio | Share of watch time spent stalled | Well under 1% |
| Average bitrate | Quality the viewer actually saw | As high as the network allows |
| Video start failures | Plays that never started | Close to zero |
| Exits before start | Viewers who gave up while waiting | As low as possible |

Studies of real viewers have found that people start abandoning a video after about two seconds of startup delay. Rebuffering hurts even more because it interrupts something the viewer already cares about.

---

## 12. A Worked Example

The Thiruvananthapuram app has 2,000 films averaging 2 hours. It moves to the five step ladder from section 4 with 4 second CMAF segments behind a CDN.

> 💡 **Dry Run**
> 
> - **Storage per hour:** the ladder adds up to 0.4 + 0.8 + 1.4 + 2.8 + 5 = 10.4 Mbps. One hour is 10.4 × 3,600 = 37,440 megabits or about 4.7 GB for all renditions.
> - **Whole catalogue:** a 2 hour film needs about 9.4 GB. 2,000 films need about 19 TB. One CMAF copy serves both HLS and DASH so there is no second copy to store.
> - **Segment count:** 7,200 seconds ÷ 4 = 1,800 segments per rendition and 9,000 per film.
> - **A viewer on a 1 Mbps train connection:** the player chooses 360p at 800 kbps which fits with room to spare. The film plays smoothly instead of stalling every few seconds.
> - **Startup:** a first segment at 360p is 0.8 Mbps × 4 s = 3.2 megabits or 400 KB. On 5 Mbps that takes about 0.6 seconds. A 1080p first segment would be 2.5 MB and take about 4 seconds.
> - **Early quitters:** the player keeps about 30 seconds of buffer. A viewer who quits after 10 minutes has downloaded about 10.5 minutes of video instead of a large part of a 4 GB file.
> - **Release night:** 50,000 viewers at an average of 3 Mbps need 150 Gbps from the CDN. With a 98% hit rate the origin sends about 3 Gbps.

| Measure | Single 1080p MP4 | Adaptive Streaming |
|---|---|---|
| Plays on 1 Mbps | Constant buffering | Smooth at 360p |
| First frame on 5 Mbps | Several seconds | About 0.6 s of transfer |
| Data for 10 minutes watched | Often much more than 10 minutes | About 10.5 minutes |
| Storage per film | About 4 GB | About 9.4 GB for five qualities |

Storage more than doubled but bandwidth fell and every viewer could watch. Bandwidth is the larger cost for streaming services so the trade is clearly worth it.

---

## 13. Common Mistakes

Video systems fail in a few familiar ways.

- **Serving one big MP4:** slow connections stall and fast ones get no better quality.
- **Keyframes not aligned with segments:** quality switches glitch or fail.
- **A ladder with gaps:** jumping from 360p straight to 1080p makes the player bounce between the two.
- **Starting at the highest quality:** the first frame takes seconds and many viewers leave.
- **Long cache lifetimes on live playlists:** viewers see a frozen stream.
- **Signing every segment URL:** playlists must be rewritten per user and CDN caching suffers. Use signed cookies.
- **Measuring only bitrate:** rebuffering and startup time matter more to viewers.

---

## 14. Questions Interviewers Ask

Video streaming appears in designs for YouTube and Netflix and live sports apps. These answers cover the usual follow ups.

- **How does adaptive bitrate streaming work?** The video is encoded in several qualities and cut into aligned segments. The player picks a quality for each segment based on speed and buffer.
- **What is the difference between HLS and DASH?** HLS is Apple's playlist based format and DASH is an MPEG standard with an XML manifest. CMAF lets both share one set of segments.
- **How do you choose segment length?** Shorter segments adapt faster and cut live delay. Longer ones mean fewer requests. Four to six seconds is common.
- **How do you serve millions of viewers?** Segments are static files cached on CDNs with origin shields and request collapsing for live.
- **How do you reduce live latency?** Use low latency HLS or DASH with partial segments or WebRTC for sub second needs.
- **How do you protect paid content?** Signed cookies for access and DRM such as Widevine and FairPlay and PlayReady for the content itself.

> **Golden Rule**
> 
> Encode once into a ladder of qualities and cut it into aligned segments. Let the player choose segment by segment so every viewer gets the best quality their connection can carry right now.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| ABR | Several qualities and the player picks per segment |
| Ladder | Renditions from about 240p to 1080p or higher |
| Segments | 2 to 6 seconds each starting with a keyframe |
| HLS | Apple format with m3u8 master and media playlists |
| DASH | MPEG standard with an XML mpd manifest |
| CMAF | One segment format shared by HLS and DASH |
| Player inputs | Throughput and buffer level and screen size |
| Codecs | H.264 for reach with HEVC or VP9 or AV1 for savings |
| Delivery | CDN with long TTL for segments and short TTL for live playlists |
| Live delay | 15 to 30 s standard and 2 to 5 s low latency |
| Protection | Signed cookies plus Widevine and FairPlay and PlayReady |
| Key metrics | Startup time and rebuffering ratio |
