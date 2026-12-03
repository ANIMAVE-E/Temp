# WebRTC Basics for the Frontend

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/webrtc-basics-for-the-frontend

In **Real Time Charts and Tickers** the server pushed numbers to many screens. Video calls are different. Two browsers must swap audio and video with very low delay. WebRTC lets them talk directly.

![Ask for camera and microphone then create a peer connection and swap the offer and the answer so ICE finds a path and media flows between browsers](../images/webrtc-basics-for-the-frontend/overview.png)

*Every WebRTC call follows these five steps.*

This lesson covers the browser APIs and the handshake. Then come STUN and TURN and topologies and the UI work around a call. A Node script runs a fake handshake.

---

## 1. Understanding the Terms

Learn these words first.

- **WebRTC:** Browser APIs for peer to peer audio and video and data with low latency.
- **Peer connection:** The object that owns one call between two browsers.
- **Signalling:** Swapping setup messages through your own server before the call starts.
- **SDP:** A text summary of codecs and tracks that each side offers.
- **ICE candidate:** One possible network address where a peer can be reached.
- **STUN and TURN:** Servers that find your public address or relay traffic.

> 💡 **Think of It Like This**
> 
> Picture two families in a small town who want to discuss a marriage but have never met.
> 
> A matchmaker carries their details back and forth. Once both sides agree she steps aside and the families meet directly.
> 
> Sometimes one family lives in a gated colony that turns away strangers. Then both meet at a relative's house in between.
> 
> **The matchmaker is signalling and the direct meeting is peer to peer. A relative's house is a TURN server.**

---

## 2. When to Pick WebRTC

WebRTC is for media and very low delay data between users.

Media is encrypted by default with DTLS and SRTP. Use it for video calls and screen sharing and game input and file transfer. Chat and notifications and dashboards still belong on the channels from **Polling vs Long Polling vs SSE vs WebSocket on the Client**.

| Browser API | What it gives you |
|---|---|
| `getUserMedia` | Camera and microphone after a permission prompt and only on HTTPS |
| `getDisplayMedia` | A screen or window or tab chosen by the user |
| `RTCPeerConnection` | The call itself with tracks and encryption and ICE |
| `RTCDataChannel` | Text or binary messages over the same connection |

Constraints ask for a size or a device id. Mute sets `track.enabled` to false so the track stays live and sends silence.

---

## 3. Signalling and the Offer and Answer

WebRTC does not say how peers find each other.

Most apps reuse the socket from **WebSocket Client, Reconnect and Heartbeat** and add offer and answer and candidate messages. The server only relays them to the right room.

![Caller A creates an offer and sets it locally then sends it while callee B sets it as remote and answers and then both trickle ICE candidates](../images/webrtc-basics-for-the-frontend/handshake.png)

*Each side sets one local and one remote description.*

```js
const pc = new RTCPeerConnection({
  iceServers: [
    { urls: "stun:stun.example.in:3478" },
    { urls: "turn:turn.example.in:3478", username: user, credential: token },
  ],
});

const stream = await navigator.mediaDevices.getUserMedia({
  audio: { echoCancellation: true },
  video: { width: 1280, height: 720 },
});
stream.getTracks().forEach((track) => pc.addTrack(track, stream));

pc.onicecandidate = (e) => e.candidate && socket.send(JSON.stringify({ type: "candidate", candidate: e.candidate }));
pc.ontrack = (e) => { remoteVideo.srcObject = e.streams[0]; };

const offer = await pc.createOffer();
await pc.setLocalDescription(offer);
socket.send(JSON.stringify({ type: "offer", sdp: pc.localDescription }));
```

With trickle ICE each candidate is sent the moment it is found. The call can start before gathering ends. Queue early candidates until the remote description exists.

---

## 4. NAT Traversal with STUN and TURN

Most devices sit behind a router that hides their real address.

A STUN server tells the browser its public address as a server reflexive candidate. Some networks use a symmetric NAT that blocks direct paths. Then traffic goes through a TURN relay.

![Host candidates work on the same network and server reflexive ones come from STUN while relay candidates on TURN work behind symmetric NAT but cost bandwidth](../images/webrtc-basics-for-the-frontend/candidates.png)

*ICE tries the cheapest pair first and falls back to the relay.*

A share of real calls always needs TURN and it costs real bandwidth. The frontend only configures it in `iceServers` with short lived credentials fetched from your API.

> **Golden Rule**
> 
> Golden Rule: Always ship a TURN server in production. Without it a share of your users will see a call that never connects.

---

## 5. Connection State and Topologies

The connection changes state during the call and the UI must follow.

Watch `connectionState` and `iceConnectionState`. A short disconnected state often recovers alone so show a soft banner. On failed call `restartIce`.

```js
pc.onconnectionstatechange = () => {
  banner.textContent = {
    connecting: "Connecting",
    disconnected: "Reconnecting",
    failed: "Call dropped",
  }[pc.connectionState] ?? "";
  if (pc.connectionState === "failed") pc.restartIce();
};

function leaveCall() {
  stream.getTracks().forEach((track) => track.stop());
  pc.close();
}
```

A mesh where every peer sends to every other peer is fine for two to four people. Larger calls send one stream to an SFU server that forwards it to the others.

![In a mesh every peer sends to every other peer and upload grows with each person while an SFU takes one upload and forwards it so large calls work](../images/webrtc-basics-for-the-frontend/topology.png)

*Pick mesh for small calls and an SFU beyond four people.*

WebRTC adapts bitrate to the network. With simulcast the sender uploads three sizes and the SFU picks one for each viewer.

---

## 6. UI Concerns for a Call

Most call bugs users notice are UI bugs.

| Need | What the UI does |
|---|---|
| Device picker | List devices with `enumerateDevices` and switch on `devicechange` |
| Mute and camera off | Clear icons for each person that match the track state |
| Pre call check | Preview video and a mic level bar before joining |
| Permission denied | A help card with steps to allow access in the browser |
| Leave the call | Stop every track so the camera light turns off |

Remote mute icons reuse ideas from **Presence and Typing Indicators**. To debug a call open `chrome://webrtc-internals` to see candidates and bitrate and state changes.

---

## 7. A Real Story: The Village Vet Call

A dairy tech startup in Neemuch in Madhya Pradesh runs a web app where farmers video call a vet.

Frontend engineer Kshitij Porwal owned the call screen. Nandita Jhanwar ran the signalling server and Ravindra Pancholi handled farmer support.

> 💡 **Step by Step**
> 
> - Ravindra heard that calls on mobile data never connected. Kshitij saw only host and srflx candidates in the internals page.
> - Nandita set up a TURN server and Kshitij added it to iceServers with tokens from the API.
> - Some farmers had tapped Block on the prompt and saw a blank screen. Kshitij added a help card for denied permission.
> - Farmers said the phone camera light stayed on after a call. He now stops every track before closing the connection.
> - He added a pre call check with a mic bar so farmers could test first.

![Three bugs in the Neemuch vet call app with the root cause and the fix for each](../images/webrtc-basics-for-the-frontend/story.png)

*TURN and a permission card and stopping tracks fixed the vet calls.*

---

## 8. Simulating the Handshake in Node

This Node.js 18 script uses no packages and fake SDP summaries.

```js
const log = (role, msg) => console.log(`[${role.padEnd(6)}] ${msg}`);

class SignallingServer {
  constructor() {
    this.peers = new Map();
  }
  join(peer) {
    this.peers.set(peer.name, peer);
    peer.server = this;
  }
  relay(from, to, message) {
    log("server", `relay ${message.type} from ${from} to ${to}`);
    this.peers.get(to).onSignal(from, message);
  }
}

const NAT = { A: "open", B: "symmetric" };

class FakePeer {
  constructor(name, other, ip, publicIp) {
    this.name = name;
    this.other = other;
    this.ip = ip;
    this.publicIp = publicIp;
    this.local = null;
    this.remote = null;
    this.localCandidates = [];
    this.remoteCandidates = [];
    this.connectionState = "new";
    this.inbox = [];
    log(name, `connectionState ${this.connectionState}`);
  }
  setState(state) {
    this.connectionState = state;
    log(this.name, `connectionState ${state}`);
  }
  send(message) {
    this.server.relay(this.name, this.other, message);
  }
  createOffer() {
    return { type: "offer", sdp: `${this.name} audio video datachannel` };
  }
  createAnswer() {
    return { type: "answer", sdp: `${this.name} accepts audio video datachannel` };
  }
  setLocalDescription(desc) {
    this.local = desc;
    log(this.name, `setLocalDescription ${desc.type} (${desc.sdp})`);
  }
  setRemoteDescription(desc) {
    this.remote = desc;
    log(this.name, `setRemoteDescription ${desc.type} (${desc.sdp})`);
  }
  gather() {
    const list = [
      { type: "host", addr: `${this.ip}:50000`, via: "local network card" },
      { type: "srflx", addr: `${this.publicIp}:61000`, via: "STUN reply" },
      { type: "relay", addr: "turn.example.in:3478", via: "TURN allocation" },
    ];
    for (const c of list) {
      this.localCandidates.push(c);
      log(this.name, `gathered ${c.type} ${c.addr} from ${c.via}`);
      this.send({ type: "candidate", candidate: c });
    }
  }
  onSignal(from, message) {
    if (message.type === "offer") {
      this.setRemoteDescription(message);
      const answer = this.createAnswer();
      this.setLocalDescription(answer);
      this.send(answer);
      this.gather();
    } else if (message.type === "answer") {
      this.setRemoteDescription(message);
    } else if (message.type === "candidate") {
      this.remoteCandidates.push(message.candidate);
      log(this.name, `addIceCandidate ${message.candidate.type} from ${from}`);
    }
  }
}

function pairWorks(local, remote) {
  if (local.type === "relay" || remote.type === "relay") return true;
  if (NAT.A === "symmetric" || NAT.B === "symmetric") return false;
  return true;
}

function connectivityCheck(a, b) {
  a.setState("connecting");
  b.setState("connecting");
  const order = ["host", "srflx", "relay"];
  for (const t of order) {
    const local = a.localCandidates.find((c) => c.type === t);
    const remote = b.localCandidates.find((c) => c.type === t);
    const ok = pairWorks(local, remote);
    log("check", `${t} pair ${local.addr} to ${remote.addr} ${ok ? "succeeded" : "failed"}`);
    if (ok) return t;
  }
  return null;
}

const server = new SignallingServer();
const a = new FakePeer("A", "B", "192.168.1.10", "49.36.10.20");
const b = new FakePeer("B", "A", "10.0.0.7", "106.200.5.9");
server.join(a);
server.join(b);

log("A", "getUserMedia granted with audio and video tracks");
const offer = a.createOffer();
a.setLocalDescription(offer);
a.send(offer);
a.gather();

console.log(`[info  ] A has ${a.remoteCandidates.length} remote candidates and B has ${b.remoteCandidates.length}`);
console.log(`[info  ] NAT for A is ${NAT.A} and NAT for B is ${NAT.B}`);

const chosen = connectivityCheck(a, b);
if (chosen) {
  a.setState("connected");
  b.setState("connected");
  log("info", `selected pair uses ${chosen}`);
}

const channel = { label: "chat", open: true };
const text = "Hello from A, the call is live";
log("A", `datachannel ${channel.label} send "${text}"`);
b.inbox.push(text);
log("B", `datachannel ${channel.label} message "${b.inbox[0]}"`);
```

Save it as webrtc.mjs and run `node webrtc.mjs` to see this output.

```plaintext
[A     ] connectionState new
[B     ] connectionState new
[A     ] getUserMedia granted with audio and video tracks
[A     ] setLocalDescription offer (A audio video datachannel)
[server] relay offer from A to B
[B     ] setRemoteDescription offer (A audio video datachannel)
[B     ] setLocalDescription answer (B accepts audio video datachannel)
[server] relay answer from B to A
[A     ] setRemoteDescription answer (B accepts audio video datachannel)
[B     ] gathered host 10.0.0.7:50000 from local network card
[server] relay candidate from B to A
[A     ] addIceCandidate host from B
[B     ] gathered srflx 106.200.5.9:61000 from STUN reply
[server] relay candidate from B to A
[A     ] addIceCandidate srflx from B
[B     ] gathered relay turn.example.in:3478 from TURN allocation
[server] relay candidate from B to A
[A     ] addIceCandidate relay from B
[A     ] gathered host 192.168.1.10:50000 from local network card
[server] relay candidate from A to B
[B     ] addIceCandidate host from A
[A     ] gathered srflx 49.36.10.20:61000 from STUN reply
[server] relay candidate from A to B
[B     ] addIceCandidate srflx from A
[A     ] gathered relay turn.example.in:3478 from TURN allocation
[server] relay candidate from A to B
[B     ] addIceCandidate relay from A
[info  ] A has 3 remote candidates and B has 3
[info  ] NAT for A is open and NAT for B is symmetric
[A     ] connectionState connecting
[B     ] connectionState connecting
[check ] host pair 192.168.1.10:50000 to 10.0.0.7:50000 failed
[check ] srflx pair 49.36.10.20:61000 to 106.200.5.9:61000 failed
[check ] relay pair turn.example.in:3478 to turn.example.in:3478 succeeded
[A     ] connectionState connected
[B     ] connectionState connected
[info  ] selected pair uses relay
[A     ] datachannel chat send "Hello from A, the call is live"
[B     ] datachannel chat message "Hello from A, the call is live"
```

Both peers trickle three candidates after the offer and answer. Peer B sits behind a symmetric NAT so only the relay pair works. The state reaches connected and the data channel delivers its message.

---

## 9. Common Mistakes

These show up in many first video call builds.

- **No TURN server.** Calls work in the office and fail on mobile networks.
- **Testing over plain HTTP.** The camera API is missing outside localhost.
- **Ignoring denied permission.** Users stare at a blank tile with no help.
- **Forgetting to stop tracks.** The camera light stays on and users lose trust.

---

## 10. Interview Questions

Expect these in video call and meeting app rounds.

| Question | Short Answer |
|---|---|
| Is signalling part of WebRTC? | No. You send offers and answers and candidates over your own channel. |
| Why do you need TURN? | Some NATs block direct paths so traffic must be relayed. |
| What is trickle ICE? | Sending each candidate as soon as it is found so calls start faster. |
| How do you mute without renegotiating? | Set enabled to false on the audio track. |
| Mesh or SFU for ten people? | An SFU because mesh upload grows with every person. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- WebRTC sends encrypted media and data directly between browsers.
- Signalling is yours and usually rides on a WebSocket.
- Each side sets a local and a remote description and trickles candidates.
- STUN finds the public address and TURN relays when direct paths fail.
- Use mesh for up to four people and an SFU beyond that.
- Handle permissions and devices and stop tracks on leave.

This completes the Real Time UI module and the **Frontend System Design** course. Practise with the course MCQs and revisit earlier modules to keep the ideas fresh.
