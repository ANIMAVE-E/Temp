# Offline Message Delivery

*Master High Level Design › Real-Time Systems*

Source: https://algorithmxlr8.io/hld/offline-message-delivery

A doctor appointment app in Bastar lets patients in remote villages chat with clinics in Jagdalpur. Many patients live where the mobile signal comes and goes. A message from the clinic often reaches a patient's phone hours later when they walk to a spot with signal.

The first version kept undelivered messages in server memory and tried to push them when the phone reconnected. When a server restarted for a deploy every waiting message vanished. Some patients missed appointment changes and travelled two hours to a closed clinic. Other times a phone reconnected through a different server that knew nothing about its waiting messages.

The team rebuilt **offline delivery** on a simple rule. Every message is written to the database before anything else happens. Phones remember the id of the last message they received. When a phone reconnects it asks for everything after that id. A push notification wakes the phone when something important arrives. Since the change no message has been lost and patients see clinic updates as soon as their phone finds signal.

![The sender phone sends to the chat service which saves the message to the message store first and then checks whether the receiver is connected and if yes pushes over WebSocket now and if not sends a push notification through FCM or APNs so the phone wakes and syncs from its last id](../images/offline-message-delivery/flow.png)

*Save first and then deliver live or wake the phone to sync*

This topic explains **offline message delivery**. You will learn why messages must be stored before delivery and how sync by last id works. You will also learn push notifications and acknowledgements and delivery ticks. Finally you will see multi device sync and how long to keep undelivered messages and how real chat apps handle phones that go offline.

---

## 1. Why Offline Delivery Is Hard

Mobile users are offline far more than people think.

| Situation | Effect |
|---|---|
| Weak or no signal | Phone cannot keep a connection |
| App in the background | The operating system pauses or kills the connection |
| Phone switched off | Hours or days without contact |
| Network switches | Wi-Fi to mobile data drops the connection |
| Server restarts | Connections move to other servers |

Android and iOS both limit background work to save battery. An app cannot keep a socket open all day in the background. Delivery must work even when the app is not running.

> 💡 **Think of a Post Office Box**
> 
> A family in a village may not be home when the postman comes. The post office keeps their letters in a box with their name. When someone visits the post office they collect everything that arrived since their last visit.
> 
> For urgent letters the postmaster sends a message to the village headman asking the family to come and collect. The letter itself stays safe in the box until then.
> 
> **The message store is the post office box. The push notification is the message to the headman. Syncing is collecting everything since the last visit.**

---

## 2. Store Before Delivery

The single most important rule is to write the message to durable storage before trying to deliver it.

1. The sender's phone sends the message with a client id.
2. The chat service saves it to the message store.
3. The service acknowledges the sender. The sender now sees one tick for sent.
4. The service tries live delivery if the receiver is connected.
5. If not it sends a push notification and waits for the receiver to sync.

### 2.1 What the Sender Sees

The sender's phone keeps the message locally with a clock icon until the server confirms it was saved. If the sender itself is offline the message waits on the phone and is sent automatically when signal returns. The client id makes this retry safe. From the sender's point of view sending never fails. It is only delayed.

Because the message is saved first a server crash or deploy cannot lose it. Delivery becomes a matter of time rather than luck. The **Chat Message Storage** topic explains how to store messages for fast range reads.

---

## 3. Sync by Last Received Id

Each phone keeps a small cursor. It is the id of the last message it received for each conversation or for the whole account.

![The phone reconnects with last received id m 5520 and the chat service fetches messages after m 5520 from the message store which returns 37 new messages that are sent to the phone in a batch and the phone acks up to m 5557 so the service marks them delivered and sends blue ticks to senders](../images/offline-message-delivery/sync.png)

*The phone asks for everything after the last message it has*

- **Time ordered ids make this easy:** fetch messages with id greater than the cursor.
- **Any server can answer:** the state is in the store and the phone and not in server memory.
- **Batches:** send messages in pages of 50 or 100 for phones offline for days.
- **Ack updates the cursor:** the phone saves the new last id only after storing messages locally.

This design is stateless on the server side. It does not matter which server the phone reconnects to or how long it was gone.

### 3.1 Per User Inbox Queue

Some systems also keep a per user queue of message ids waiting for delivery. When the phone acks the ids are removed. This makes it cheap to answer the question of what this user is missing without scanning every conversation. WhatsApp style systems that delete messages after delivery work this way.

---

## 4. Push Notifications

A closed app cannot sync by itself. Push notifications wake it.

| Service | Platform |
|---|---|
| Firebase Cloud Messaging | Android and also iOS and web |
| Apple Push Notification service | iPhone and iPad and Mac |
| Web Push | Browsers |

- **Notification message:** shows text to the user such as New message from Jagdalpur clinic.
- **Data message:** silently wakes the app to sync in the background.
- **Collapse keys:** ten messages from one chat collapse into one notification.
- **Priority:** high priority for chats and normal for promotions so phones save battery.
- **Token management:** remove device tokens that the push service reports as invalid.

### 4.1 Silent Pushes and Background Sync

A data message lets the app fetch new messages in the background before the user even opens it. When the user taps the notification the chat is already up to date. Both Android and iOS limit how often apps may wake in the background so the app should fetch quickly and go back to sleep. On iOS silent pushes are throttled when they are sent too often.

Push delivery is best effort. Phones in battery saver mode may delay notifications. That is why the push only says something is waiting and the real messages always come from the store. For end to end encrypted apps the push carries no readable message text.

---

## 5. Acknowledgements and Ticks

Users want to know where their message is.

![A message moves from sent saved on server to delivered when the receiver phone acks to read when the receiver opens the chat while a phone that is offline puts the message in a waiting state with a push notification sent until it is delivered](../images/offline-message-delivery/ticks.png)

*Each tick reflects a real acknowledgement*

| State | Triggered By |
|---|---|
| Sent | Server saved the message |
| Delivered | Receiver's phone stored it and sent an ack |
| Read | Receiver opened the chat and sent a read receipt |

Delivery and read receipts are themselves small messages that travel back to the sender. If the sender is offline they wait in the same way. Batching receipts saves traffic because one receipt can say read up to message m 5557. The **Message Acknowledgments** topic covers acks in queue systems.

---

## 6. Duplicates and Ordering

Retries on weak networks create duplicates.

- **Client ids:** the server ignores a second send with the same client id.
- **Idempotent sync:** receiving a message twice is harmless because the phone stores by message id.
- **Order by server id:** messages are shown in the order of their server ids.
- **Local pending messages:** the phone shows unsent messages with a clock icon until the server confirms.

The **Idempotency** and **Message Ordering** topics explain these ideas in depth.

---

## 7. Many Devices

A user may have a phone and a laptop and a tablet. Each device keeps its own cursor.

- **Per device cursor:** the laptop may be days behind while the phone is current.
- **Deliver to all devices:** a message counts as delivered when the first device acks.
- **Sync own sent messages:** messages sent from the phone must appear on the laptop too.
- **Read state syncs:** reading on the phone clears unread on the laptop.
- **Encryption:** end to end encrypted apps encrypt each message separately for each device.

### 7.1 A Fresh Install

A user who installs the app on a new phone has no cursor at all. Cloud based apps load the recent pages of each conversation and fetch older ones only when the user scrolls. Device based apps restore history from the user's own backup instead. Either way the new device then starts its own cursor from the latest message.

---

## 8. How Long to Keep Undelivered Messages

A phone may never come back. Storage cannot grow forever.

| Policy | Example |
|---|---|
| Keep history forever | Telegram and Slack keep full history in the cloud |
| Keep until delivered | Delete from the server after all devices ack |
| Keep undelivered for a limit | WhatsApp keeps undelivered messages for about 30 days |
| Expire by type | OTP and typing events expire in minutes |

Pick a policy that matches privacy promises and storage cost. Tell users clearly when messages will no longer be delivered.

---

## 9. A Worked Example

Here is the Bastar appointment app after the change.

> 💡 **Dry Run**
> 
> - **Users:** about 80,000 patients and 600 clinic staff.
> - **Offline share:** about 40 percent of patient phones are offline at any moment.
> - **Before:** undelivered messages lived in server memory and were lost on deploys.
> - **Store first:** every message saved to the database before the sender gets a tick.
> - **Cursor:** each phone saves the last message id it stored.
> - **Push:** FCM high priority for clinic messages with a collapse key per chat.
> - **Sync:** on reconnect the phone fetches up to 100 messages per page after its cursor.
> - **Retention:** undelivered messages kept for 60 days and clinics alerted if a patient has not synced for 7 days.
> - **Result:** zero lost messages in six months and the median time from signal returning to message shown is about 3 seconds.

| Measure | Memory Queue | Store and Sync |
|---|---|---|
| Messages lost on deploy | All waiting messages | None |
| Reconnect to a different server | Messages missing | Works normally |
| Time to show messages after signal returns | Unpredictable | About 3 seconds |
| Missed appointment changes | Several a month | None reported |

---

## 10. Real World Examples

Every major messaging app follows this pattern.

| Example | Practice |
|---|---|
| WhatsApp | Stores undelivered messages on servers for a limited time and history on devices |
| Telegram | Cloud history synced to any device from the server |
| Slack | Clients fetch missed events through the API after reconnecting |
| Signal | Encrypted messages queued on the server until each device fetches them |
| Email with IMAP | Clients sync mail since the last known message id |

---

## 11. Common Mistakes

These mistakes lose messages or drain batteries.

- **Delivering before storing:** a crash loses the message.
- **Keeping waiting messages in memory:** deploys erase them.
- **Server side session state:** reconnecting to another server breaks delivery.
- **Message text in push payloads:** leaks private content and breaks encryption.
- **No collapse keys:** a busy group floods the lock screen.
- **Updating the cursor before saving locally:** messages are skipped after a crash.
- **No retention limit:** abandoned devices fill storage.

---

## 12. Questions Interviewers Ask

Offline delivery is a core part of chat system design.

- **How do you make sure messages are not lost?** Write each message to the database first.
- **How does a phone get missed messages?** It reconnects and requests all newer messages using its cursor.
- **Why time ordered ids?** They make fetch after cursor simple and fast.
- **How do you reach a closed app?** Push notifications through FCM or APNs.
- **What do the ticks mean?** Saved and delivered and read based on real acks.
- **How do you prevent duplicates?** Client ids and storing by message id.
- **How do multiple devices work?** Each device has its own cursor.
- **How long do you keep undelivered messages?** A clear limit such as 30 days or until all devices ack.

> **Golden Rule**
> 
> Save every message before you deliver it and let each phone sync from its last id. Use push notifications only to wake the phone and let the store carry the real messages.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Rule | Store before delivery |
| Cursor | Last received message id |
| Sync | Fetch everything after the cursor |
| Servers | Stateless so any server can answer |
| Push | FCM and APNs wake the app |
| Collapse key | One notification per chat |
| Ticks | Sent and delivered and read |
| Receipts | Batched as read up to an id |
| Duplicates | Client ids and store by id |
| Devices | One cursor each |
| Retention | Clear limit for undelivered messages |
| Encryption | No message text in push |
