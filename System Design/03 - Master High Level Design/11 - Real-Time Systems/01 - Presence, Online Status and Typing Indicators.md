# Presence, Online Status and Typing Indicators

*Master High Level Design › Real-Time Systems*

Source: https://algorithmxlr8.io/hld/presence-and-typing-indicators

A college community chat app in Bareilly connects about 2 lakh students across Uttar Pradesh. It shows a green dot when friends are online and a typing label inside chats. In the first version every app called the server every 5 seconds to say I am here and every typing keystroke sent an event to all chat members.

During the evening rush this created more traffic than the actual messages. Presence updates alone reached about 12,000 writes a second to the database. When the database slowed down messages arrived late. Worse still students who lost signal in metro tunnels stayed online with a green dot for hours because no one marked them offline. Friends wondered why their messages were not being answered.

The team redesigned **presence** and **typing indicators**. Phones now send a light heartbeat twice a minute over the existing connection. Presence lives in Redis with an expiry so silent users go offline automatically. Updates are sent only to people who can actually see that user. Typing events are throttled and expire on their own. Presence traffic fell by more than 80 percent and green dots became honest.

![The phone app sends a heartbeat every 30 seconds to the gateway which sets user 42 online in the presence store with a 75 second expiry then the network drops on a train and after 75 seconds without a heartbeat the key expires so the gateway learns user 42 is offline and friends see last seen 7:42 PM](../images/presence-and-typing-indicators/heartbeat.png)

*Heartbeats keep a user online and silence lets them expire*

This topic explains **presence** and **typing indicators**. You will learn how heartbeats and expiry decide online status and how to store presence at scale. You will also learn who should receive presence updates and how to make typing indicators cheap. Finally you will see privacy settings and multi device handling and how large chat apps do it.

---

## 1. What Presence Means

Presence answers a simple question. Is this person reachable right now?

| State | Meaning |
|---|---|
| Online | App is open and connected |
| Away or idle | Connected but no activity for a while |
| Offline | No connection |
| Last seen | Time of the last activity shown when offline |
| Typing | Writing a message in a specific chat right now |

Presence looks small on screen but it is one of the busiest parts of a chat system. Every user generates presence events all day even when they send no messages.

> 💡 **Think of an Office Attendance Board**
> 
> Some offices have a board near the entrance with a magnet for each employee. Move it to In when you arrive and Out when you leave. People often forget to move it out so the board says someone is in when they went home hours ago.
> 
> A better system is a door card that must be tapped every hour. If no tap comes the board marks the person away on its own. Nobody has to remember to sign out.
> 
> **Presence with heartbeats and expiry is that self updating board. Silence means away and nobody has to sign out manually.**

---

## 2. Heartbeats and Expiry

A connection can vanish without warning. Phones lose signal and batteries die. The server cannot rely on a goodbye message.

1. The app sends a small heartbeat on a fixed interval through its open WebSocket or MQTT connection.
2. The server sets a presence key with an expiry such as 75 seconds.
3. Each heartbeat refreshes the expiry.
4. If heartbeats stop the key expires and the user becomes offline.
5. A clean logout or app close deletes the key at once.

The expiry should cover about two to three heartbeats. One missed heartbeat on a weak network should not flip the user offline. A much longer expiry keeps ghost users online well after they leave.

### 2.1 Choosing the Interval

| Heartbeat Every | Battery and Data | Offline Detected After |
|---|---|---|
| 5 seconds | Heavy | About 15 seconds |
| 30 seconds | Light | About 75 seconds |
| 5 minutes | Very light | About 12 minutes |

Mobile apps usually choose 25 to 60 seconds. Many mobile networks close idle connections after a minute or two so the heartbeat also keeps the connection alive. The **Connection Management** topic covers keepalives in detail.

---

## 3. Storing Presence

Presence is read and written constantly but losing it is harmless. It does not belong in the main database.

- **Redis with expiry:** SET presence user 42 with EX 75 on each heartbeat.
- **Connection registry:** the gateway that holds a connection already knows the user is online.
- **Last seen:** write to the database only when the user goes offline and not on every heartbeat.
- **Sharding:** spread presence keys across Redis nodes by user id.

### 3.1 Reading Presence

When a chat screen opens it asks for presence of the people shown. A single Redis MGET reads twenty keys in one round trip. A missing key means offline and the app then shows the last seen time from the database. The read path stays fast because it never scans and never touches the main database for online users.

Writing last seen only on transitions instead of every heartbeat cut presence database writes by more than 95 percent in the Bareilly app.

---

## 4. Who Should Hear About It

Sending every presence change to every contact is the biggest mistake. A user with 500 contacts going online would trigger 500 messages.

![When user 42 goes online the presence service decides who should know and pushes the update to about 20 subscribers who have the chat open or the contact visible while everyone else fetches presence lazily when they open the chat](../images/presence-and-typing-indicators/fanout.png)

*Push only to people who are looking and let others fetch on demand*

| Approach | How It Works | Cost |
|---|---|---|
| Push to all contacts | Notify every friend on each change | Very high |
| Push to subscribers | Notify only people with the chat or list open | Low |
| Pull on open | Fetch presence when a screen opens | Very low |
| Batch and delay | Group changes and send every few seconds | Low with small delay |

Most large apps combine the last three. A screen subscribes to presence for the people it shows and unsubscribes when it closes. Big group chats often skip member presence entirely. The **Fan-Out and Fan-In** topic explains why fan out must be controlled.

### 4.1 Smoothing Flapping

A user in a moving bus may connect and disconnect every few seconds. Without care friends see the dot blink. Wait a few seconds before announcing offline and announce online only after the connection has stayed up briefly. This is called debouncing.

---

## 5. Typing Indicators

Typing indicators are presence for a single chat that lasts a few seconds.

![Asha's phone sends typing started in chat 7 to the chat gateway which tells Ravi's phone Asha is typing and while she keeps typing her phone sends a refresh every 3 seconds then when the message is sent the gateway delivers it and clears typing and if no refresh comes for 5 seconds the label hides itself](../images/presence-and-typing-indicators/typing.png)

*Typing is a short lived signal refreshed every few seconds*

- **Throttle:** send typing at most once every 3 seconds and not on every keystroke.
- **Auto expire:** the receiver hides the label if no refresh comes within about 5 seconds.
- **Clear on send:** the message itself clears the indicator.
- **Never store:** typing events are not saved anywhere.
- **Only to the open chat:** do not send typing to users who are not viewing that chat.

In group chats several people may type at once. Show a short summary such as Asha and Ravi are typing or several people are typing instead of a long list. Very large groups often hide typing entirely because the signal adds noise and traffic without helping anyone.

Auto expiry handles every kind of failure. If Asha's phone loses signal mid sentence Ravi's label disappears on its own after a few seconds.

---

## 6. Multiple Devices

One person may be logged in on a phone and a laptop and a tablet.

- **Per device keys:** presence user 42 phone and presence user 42 web.
- **Combined status:** online if any device is online.
- **Best activity wins:** active on phone beats idle on laptop.
- **Last seen:** the latest activity across all devices.

A Redis hash per user with one field per device works well. Each field carries its own timestamp and a small job or the gateway removes stale devices.

---

## 7. Privacy

Presence reveals personal behaviour such as when someone wakes up or how late they stay online.

| Setting | Effect |
|---|---|
| Hide last seen | Others see no time |
| Contacts only | Only saved contacts see presence |
| Mutual rule | If you hide yours you cannot see others |
| Hide typing in groups | Reduces noise and exposure |

Apply privacy rules on the server before sending. Never send hidden presence to the phone and rely on the app to hide it because a modified app could show it. The **Data Masking and PII Protection** topic covers similar rules for personal data.

---

## 8. Scaling the Presence Service

At large scale presence becomes its own service.

- **Gateways track connections:** each gateway knows which users are connected to it.
- **Presence service aggregates:** it listens to connect and disconnect events from gateways.
- **Pub sub for delivery:** subscribers get updates through a channel per user or per chat.
- **Gateway failure:** when a gateway dies all its users must be marked offline or reconnect elsewhere.

Presence data can also feed other features. A notification service may skip a push notification when the user is already online with the chat open. A support system may route a chat to an agent who is currently active. Keep presence reads cheap so these features can use it freely.

If a gateway crashes its users reconnect to another gateway within seconds. Expiry handles the rest. Users who do not reconnect simply expire and go offline.

---

## 9. A Worked Example

Here is the Bareilly chat app after the change.

> 💡 **Dry Run**
> 
> - **Users:** about 2 lakh students with about 60,000 online at the evening peak.
> - **Before:** HTTP pings every 5 seconds made about 12,000 requests a second plus database writes for every ping.
> - **Heartbeat:** one tiny WebSocket frame per user each half minute so about 2,000 frames a second.
> - **Store:** Redis keys with a 75 second expiry. Last seen written only on going offline.
> - **Fan out:** updates go only to users who have the chat or contact list open. Average about 8 receivers per change.
> - **Debounce:** offline announced after 10 seconds without reconnect.
> - **Typing:** at most one event every 3 seconds and labels expire after 5 seconds.
> - **Ghost users:** students in metro tunnels now go offline within about 75 seconds instead of hours.
> - **Result:** presence traffic fell by more than 80 percent and message delivery stayed under 200 ms at peak.

| Measure | Before | After |
|---|---|---|
| Presence requests at peak | About 12,000 a second | About 2,000 frames a second |
| Database writes for presence | About 12,000 a second | A few hundred a second |
| Ghost online users | Hours | About 75 seconds |
| Typing events per message | One per keystroke | About two |

---

## 10. Real World Examples

Every chat app solves presence in a similar way.

| Example | Practice |
|---|---|
| WhatsApp | Last seen and online with privacy controls and typing shown only in open chats |
| Slack | Presence for workspace members with subscriptions per visible user |
| Discord | Gateway connections with heartbeats and presence updates to relevant guild members |
| Facebook Messenger | Active status with an option to turn it off |
| XMPP | A standard presence protocol used by many chat systems |

---

## 11. Common Mistakes

These mistakes make presence expensive or wrong.

- **Relying on logout events:** dead phones never say goodbye.
- **Writing presence to the main database:** huge write load for data nobody needs to keep.
- **Pushing to all contacts:** fan out explodes for popular users.
- **Typing on every keystroke:** floods the network.
- **No auto expiry on typing:** labels stick forever after a disconnect.
- **No debounce:** dots blink as networks flap.
- **Client side privacy only:** hidden data still reaches the phone.

---

## 12. Questions Interviewers Ask

Presence comes up in every chat system design.

- **How do you detect that a user went offline?** Heartbeats with an expiry so silence means offline.
- **Where do you store presence?** In memory such as Redis with expiry and not the main database.
- **How do you avoid fan out explosions?** Push only to subscribers who are viewing and let others pull.
- **How do typing indicators work?** Throttled events that expire on the receiver after a few seconds.
- **How do you handle many devices?** Per device keys combined into one status.
- **How do you stop flickering?** Debounce before announcing changes.
- **How do you apply privacy?** Filter on the server before sending.
- **What happens when a gateway dies?** Users reconnect elsewhere and the rest expire.

> **Golden Rule**
> 
> Let silence decide offline through heartbeats and expiry. Send presence just to the people who are looking and let typing signals fade on their own.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Heartbeat | Every 25 to 60 seconds |
| Expiry | Two to three heartbeats |
| Store | Redis with expiry |
| Last seen | Written on going offline |
| Fan out | Only to viewers |
| Pull | Fetch when a screen opens |
| Debounce | Wait before announcing changes |
| Typing | Throttle to every 3 seconds |
| Typing expiry | Hide after about 5 seconds |
| Devices | Online if any device is online |
| Privacy | Filter on the server |
| Gateway crash | Reconnect and expire |
