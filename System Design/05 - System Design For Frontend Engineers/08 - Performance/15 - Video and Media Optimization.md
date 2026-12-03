# Video and Media Optimization

*System Design For Frontend Engineers › Performance*

Source: https://algorithmxlr8.io/frontend-system-design/video-and-media-optimization

One video can weigh more than the rest of the page together. A hero loop or a class preview often downloads before anyone presses play. **Video and media optimization** means choosing the right format and loading only what the viewer needs and streaming at a quality the network can carry.

![Four levers for video. Real video files instead of GIFs and no preload before play. A light poster image first and adaptive streaming that follows the network](../images/video-and-media-optimization/overview.png)

*Each lever saves bytes in a different moment.*

This lesson covers formats and the preload attribute and posters and adaptive streaming. A Gadag fitness company shows the fix and a Node demo compares the bytes. **Lazy Loading Images and Iframes** already covered facades for video embeds.

---

## 1. Understanding Media Terms

Video has its own vocabulary.

- **Codec:** How frames are compressed. H.264 and VP9 and AV1 are common.
- **Container:** The file wrapper such as MP4 or WebM that holds video and audio tracks.
- **Bitrate:** How many kilobits each second of video needs.
- **Poster:** The still image shown before the video plays.
- **Adaptive streaming:** Video cut into short pieces at a few quality levels so the player can switch mid stream.

> 💡 **Think of It Like This**
> 
> A water tanker comes to a colony with one narrow lane. A huge tanker gets stuck at the corner and nobody gets water. A smaller one gets through and makes more trips when the lane is busy.
> 
> On an empty Sunday morning the big tanker passes easily. A smart driver checks the lane before choosing the truck.
> 
> **The lane is the network. The tanker size is the video quality. Adaptive streaming is the driver who checks the lane before every trip.**

---

## 2. Replace GIFs With Video

Animated GIFs store every frame as a full picture. A short loop can be several MB.

![An animated GIF stores every frame and a 6 second loop is about 6.2 MB. A muted looping video stores only the changes and the same loop is about 0.4 to 0.8 MB](../images/video-and-media-optimization/gif.png)

*Video codecs are built for motion and GIF is not.*

```html
<video autoplay muted loop playsinline width="1280" height="720" poster="/img/hero-poster.avif">
  <source src="/video/hero-loop.av1.mp4" type="video/mp4; codecs=av01.0.05M.08">
  <source src="/video/hero-loop.h264.mp4" type="video/mp4">
</video>
```

- Browsers allow autoplay only when the video is muted. `playsinline` stops phones going full screen.
- The browser plays the first source it supports. AV1 first and H.264 as the safe fallback.
- Width and height reserve the space so nothing shifts.

---

## 3. Load Nothing Before Play

The `preload` attribute tells the browser how much to fetch before the viewer presses play.

| preload | What It Fetches | Use It For |
|---|---|---|
| auto | Possibly a large part of the file | A video that is the whole point of the page |
| metadata | Duration and size only | Lists of videos where duration is shown |
| none | Nothing until play | Long videos most visitors may skip |

The poster image is often the largest thing on the first screen so it can be the LCP element. Treat it like any hero image. Make it small and in a modern format. **Image Optimization** covered how.

For autoplay loops further down the page start playback only when the video scrolls into view. An `IntersectionObserver` can call play and pause.

> **Golden Rule**
> 
> Never let a long video download on page load. Use preload none or metadata and a light poster until the viewer asks to watch.

---

## 4. Stream at the Right Quality

A single 1080p file stalls on a busy phone network. Adaptive streaming with HLS or DASH cuts the video into short segments at several qualities called a ladder.

![The player loads a manifest file and measures the download speed of each segment. It picks the best rung that fits and fetches the next few seconds and then measures again](../images/video-and-media-optimization/abr.png)

*The quality follows the network every few seconds.*

- **Single File**: Simple to host. Fine for short clips. Long videos stall or waste data on slow links.
- **Adaptive Stream**: Needs encoding into a ladder and a player library on most browsers. Plays smoothly on any network.

- Safari plays HLS natively. Other browsers usually need a player library built on Media Source Extensions.
- Load that player library only when the viewer opens a video. **Code Splitting, Lazy Loading and Tree Shaking** showed how.
- Audio follows the same rules. Compressed formats at a sensible bitrate and preload none for podcasts.
- Add a captions `track` element. It costs little and helps viewers with sound off.

---

## 5. A Real Story: The Fitness Classes That Kept Buffering

Gadag in north Karnataka is a small city. A company there runs online fitness classes in Kannada and English for women across the state. Most of them watch on phones over mobile data.

Founder Rekha Badiger heard that the landing page felt heavy and classes kept buffering. Developer Prashant Sunkad found three problems in one afternoon.

> 💡 **Step by Step**
> 
> - The hero was a 6.2 MB animated GIF. It became a muted AV1 loop with an H.264 fallback and a small poster.
> - Class videos used `preload="auto"` and fetched about 2.4 MB each before play. They moved to `preload="none"`.
> - Classes were single 1080p files. They were encoded into a five rung ladder and played with HLS.
> - Tech lead Shilpa Kambar deferred the player library until a class opened.
> - Data saver users started on the 240p rung.

![Before the fix the hero was a 6.2 MB GIF and class videos fetched about 2.4 MB before play and a 1080p file stalled on busy 4G. After it the hero was an AV1 video and nothing loaded before play and classes streamed at 480p](../images/video-and-media-optimization/story.png)

*Three fixes for three different moments.*

---

## 6. Compare the Bytes in JavaScript

This demo compares formats and preload modes and picks a ladder rung for three networks. Sizes are made up but plausible. It needs Node.js 18 or newer and no packages.

```js
const CLIP = [
  { format: "animated GIF", kb: 6200 },
  { format: "MP4 H.264", kb: 780 },
  { format: "WebM VP9", kb: 520 },
  { format: "MP4 AV1", kb: 410 },
];

const PRELOAD = [
  { mode: "auto", kb: 2400, note: "browser may fetch a big chunk" },
  { mode: "metadata", kb: 60, note: "duration and size only" },
  { mode: "none", kb: 0, note: "nothing until play" },
];

const LADDER = [
  { height: 240, kbps: 400 },
  { height: 360, kbps: 800 },
  { height: 480, kbps: 1400 },
  { height: 720, kbps: 2800 },
  { height: 1080, kbps: 5000 },
];

const NETWORKS = [
  { name: "slow 3G", kbps: 700 },
  { name: "busy 4G", kbps: 2200 },
  { name: "home fibre", kbps: 20000 },
];

const SAFETY = 0.8;
const pad = (v, n) => String(v).padEnd(n);

console.log("Part 1: one 6 second looping hero clip");
for (const c of CLIP) console.log(`  ${pad(c.format, 14)}${pad(`${c.kb} KB`, 10)}${Math.round((1 - c.kb / CLIP[0].kb) * 100)} percent smaller than the GIF`);

console.log("\nPart 2: bytes before the visitor presses play on a 4 minute class video");
for (const p of PRELOAD) console.log(`  preload ${pad(p.mode, 10)}${pad(`${p.kb} KB`, 10)}${p.note}`);

console.log("\nPart 3: adaptive streaming picks the highest rung under 80 percent of the measured speed");
for (const n of NETWORKS) {
  const budget = n.kbps * SAFETY;
  const rung = [...LADDER].reverse().find((r) => r.kbps <= budget) ?? LADDER[0];
  const fixed = LADDER[LADDER.length - 1];
  const stall = fixed.kbps > n.kbps ? "stalls" : "plays";
  console.log(`  ${pad(n.name, 12)}${pad(`${n.kbps} kbps`, 12)}adaptive ${pad(`${rung.height}p`, 7)}single 1080p file ${stall}`);
}
console.log("\nrough model with made up sizes");
```

Save it as video_bytes.mjs and run `node video_bytes.mjs` in a terminal.

```plaintext
Part 1: one 6 second looping hero clip
  animated GIF  6200 KB   0 percent smaller than the GIF
  MP4 H.264     780 KB    87 percent smaller than the GIF
  WebM VP9      520 KB    92 percent smaller than the GIF
  MP4 AV1       410 KB    93 percent smaller than the GIF

Part 2: bytes before the visitor presses play on a 4 minute class video
  preload auto      2400 KB   browser may fetch a big chunk
  preload metadata  60 KB     duration and size only
  preload none      0 KB      nothing until play

Part 3: adaptive streaming picks the highest rung under 80 percent of the measured speed
  slow 3G     700 kbps    adaptive 240p   single 1080p file stalls
  busy 4G     2200 kbps   adaptive 480p   single 1080p file stalls
  home fibre  20000 kbps  adaptive 1080p  single 1080p file plays

rough model with made up sizes
```

The AV1 loop is 93 percent smaller than the GIF. Preload none saves 2400 KB for every visitor who never presses play. On busy 4G the adaptive player drops to 480p while the single 1080p file stalls. It is a rough model and not a real player.

---

## 7. Common Mistakes

Video problems hide because the page looks fine on office WiFi.

- **Animated GIFs for motion.** Use a muted looping video.
- **Autoplay with sound.** Browsers block it and the video sits frozen.
- **A heavy poster.** It can be the LCP element and slow the whole page.
- **Preload auto everywhere.** Visitors pay for videos they never watch.
- **One quality for all.** A big file stalls on slow links and a small one looks blurry on fast ones.

---

## 8. Interview Questions

These check that you think about the viewer's network.

| Question | Short Answer |
|---|---|
| Why replace a GIF with video? | Video codecs store changes between frames so the file is many times smaller. |
| Which preload value do you use? | None or metadata unless the video is the main content. |
| Why can a poster hurt LCP? | It is often the largest element on the first screen. |
| How does adaptive streaming work? | Short pieces in a ladder of qualities and the player picks by measured speed. |
| How do you autoplay safely? | Muted with playsinline and started by an observer when it scrolls in. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Swap GIFs for muted looping video with a fallback source.
- Use preload none or metadata and a light poster.
- Start autoplay loops only when they are in view.
- Stream long videos with an adaptive ladder.
- Load the player library only when a video opens.

Text often waits on web fonts. The next lesson **Font Loading** keeps it visible while fonts arrive.
