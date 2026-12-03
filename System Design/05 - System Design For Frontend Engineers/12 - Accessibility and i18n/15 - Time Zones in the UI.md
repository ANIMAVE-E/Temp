# Time Zones in the UI

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/time-zones-in-the-ui

A timestamp only means something once you know whose clock is reading it.

![Four kinds of time on the left with what the frontend should store for each on the right](../images/time-zones-in-the-ui/overview.png)

*Decide what kind of time a value is before you decide how to show it.*

This lesson builds on **Date, Time and Number Formatting** and skips the formatting basics. It covers storage and zone choice and daylight saving and ends with a Node demo.

---

## 1. Understanding the Terms

These words keep time bugs out of design reviews.

- **Instant:** One exact moment on the global timeline. A payment happens at an instant.
- **Wall clock time:** What a clock on the wall shows in one place. A shop opens at 9 am local time.
- **Plain date:** A calendar day with no zone. A birthday is the same date everywhere.
- **Offset:** The gap from UTC right now. India is UTC plus 5:30.
- **IANA zone:** A named region with its full rule history such as `Asia/Kolkata` or `America/New_York`.

> 💡 **Think of It Like This**
> 
> Picture a family video call with a cousin in Toronto. Your mother writes 8 pm in the group chat and the cousin joins late.
> 
> The call itself starts at one moment for everyone. Each phone shows that moment on its own clock. The cousin's birthday still falls on the same date in both homes.
> 
> **The call is an instant. Each phone screen is a wall clock view. The birthday is a plain date that no zone should ever shift.**

---

## 2. Store Instants and Zone Names

Most time bugs start in the data model and not in the view.

Store instants in UTC as an ISO string ending in `Z` or as epoch milliseconds. Store the user's zone as an IANA name and never as a fixed offset. India has one zone and no daylight saving so an offset looks safe. New York swings between two offsets and a stored one is wrong for half the year.

| Value | Store as | Why |
|---|---|---|
| Payment time | `2026-03-04T09:15:00Z` | One moment for every viewer |
| Shop opening hour | `09:00` plus `Asia/Dubai` | Must stay 9 am even after rule changes |
| Birthday | `2026-03-04` | No zone should move it |
| User zone | `America/New_York` | Carries the daylight saving rules |

> **Golden Rule**
> 
> Golden Rule: Decide the kind of time first. Instants travel as UTC. Wall clock times travel with a zone name. Plain dates travel as plain strings.

---

## 3. Picking and Showing the Zone

The JavaScript `Date` object knows only UTC and the device zone.

It cannot show a time in Dubai by itself. Pass the `timeZone` option to `Intl.DateTimeFormat` every time. Detect a starting zone with `Intl.DateTimeFormat().resolvedOptions().timeZone` and save it in the profile. Then let users change it because people travel and laptops lie.

![A UTC instant from the server is formatted with the saved zone or the zone the browser reports](../images/time-zones-in-the-ui/flow.png)

*The profile setting wins and the browser zone is only a starting guess.*

Your Indian users share one zone but your servers and customers may not.

---

## 4. Daylight Saving Traps

Countries with daylight saving break simple clock maths twice a year.

![New York clocks before and after the March 2026 change with one missing hour and one repeated hour in November](../images/time-zones-in-the-ui/dst.png)

*Adding 24 hours is not the same as adding one calendar day.*

On 8 March 2026 New York skips from 2 am straight to 3 am. On 1 November the hour from 1 am to 2 am happens twice. Adding 24 hours of milliseconds lands at a different clock time. For a daily alarm add one calendar day in the user zone instead.

---

## 5. Date Only Values and Deadlines

Plain dates cause the most common bug in this whole area.

The call `new Date("2026-03-04")` treats the string as UTC midnight. A user in Los Angeles is eight hours behind and sees 3 March. Keep birthdays as plain strings and never convert them.

![A date only string is parsed as UTC midnight and shows the previous day for users behind UTC](../images/time-zones-in-the-ui/dateonly.png)

*A plain date must never pass through an instant.*

Deadlines need one more decision. Ends at midnight on 31 March must name a zone. Say it on the screen as 11:59 pm IST or show the cut off in the user zone with the zone label next to it.

---

## 6. Scheduling Across Zones

Meetings and classes are where users feel time bugs most.

- Show the time in both zones when two people are involved.
- Say whose time it is with a short zone label next to every time.
- Offer a small converter for planners.
- Store a repeating event as a wall clock time plus the host zone.

Server rendering adds the same trap seen in the last lesson. The server formats in its own zone and the browser formats in the user zone. Send the user zone with the page or render the time only on the client.

---

## 7. Temporal Gives Clean Types

The `Temporal` API is now shipping in browsers and models each kind of time directly.

| Type | Represents | Example use |
|---|---|---|
| `Temporal.Instant` | One exact moment | Payment and log times |
| `Temporal.ZonedDateTime` | A moment in a named zone | Meetings and reminders |
| `Temporal.PlainDate` | A day with no zone | Birthdays and due dates |

Adding one day to a `ZonedDateTime` respects daylight saving. Keep a polyfill for older browsers.

---

## 8. A Real Story: The Tutor App Crosses Oceans

A small startup in Kasaragod in Kerala runs online Malayalam and maths classes for children in the Gulf and the US.

Frontend lead Shibin Kodoth owned the timetable. Engineer Thasni Musthafa built the booking screens and support lead Nihal Rahiman handled parent complaints.

> 💡 **Step by Step**
> 
> - Dubai parents joined classes ninety minutes late. The timetable printed Indian times with no label.
> - Thasni saved each parent's IANA zone at signup and formatted every class with it plus a label.
> - In March parents in New Jersey said the weekly class had moved by one hour. The class was stored as a fixed UTC instant.
> - Shibin changed repeating classes to a wall clock time plus the teacher's zone.
> - Invoices in California showed the fee due a day early. The due date went through `new Date` as UTC midnight.
> - Thasni kept due dates as plain strings and added the line due by 11:59 pm IST.

![Three time zone problems in the Kasaragod tutor app with what families saw and what the team changed](../images/time-zones-in-the-ui/story.png)

*Each fix came from naming the kind of time first.*

---

## 9. One Instant in Many Zones with Node

This Node.js 18 script uses only the built in `Intl` object. Every call passes `timeZone` so the output is the same on any machine.

```js
const clean = (s) => s.replace(/[‎‏]/g, "").replace(/[  ]/g, " ");

const show = (instant, timeZone, extra = {}) =>
  clean(new Intl.DateTimeFormat("en-IN", {
    timeZone,
    dateStyle: "medium",
    timeStyle: "short",
    hour12: true,
    ...extra,
  }).format(instant));

const label = (instant, timeZone) =>
  clean(new Intl.DateTimeFormat("en-US", {
    timeZone,
    weekday: "short",
    hour: "numeric",
    minute: "2-digit",
    timeZoneName: "short",
  }).format(instant));

const payment = new Date("2026-03-04T09:15:00Z");
console.log("One instant: " + payment.toISOString());
console.log("Epoch ms:    " + payment.getTime());
for (const zone of ["Asia/Kolkata", "America/New_York", "Europe/London", "Asia/Dubai"]) {
  console.log("  " + zone.padEnd(18) + show(payment, zone));
}
console.log("");

const birthday = new Date("2026-03-04");
console.log("Date only bug: new Date(\"2026-03-04\")");
console.log("  parsed as     " + birthday.toISOString());
console.log("  Los Angeles   " + show(birthday, "America/Los_Angeles", { timeStyle: undefined }));
console.log("  as UTC        " + show(birthday, "UTC", { timeStyle: undefined }));
console.log("");

const before = new Date("2026-03-07T14:00:00Z");
const after = new Date(before.getTime() + 24 * 60 * 60 * 1000);
console.log("24 hours across the New York DST start on 8 Mar 2026");
console.log("  start         " + label(before, "America/New_York"));
console.log("  plus 24 hours " + label(after, "America/New_York"));
console.log("  Kolkata start " + label(before, "Asia/Kolkata"));
console.log("  Kolkata after " + label(after, "Asia/Kolkata"));
console.log("");

const meeting = new Date("2026-12-03T14:00:00Z");
console.log("Meeting invite stored as " + meeting.toISOString());
console.log("  Host (Asia/Kolkata):        " + label(meeting, "Asia/Kolkata"));
console.log("  Guest (America/New_York):   " + label(meeting, "America/New_York"));
```

Save it as zones.mjs and run `node zones.mjs` to see this output.

```plaintext
One instant: 2026-03-04T09:15:00.000Z
Epoch ms:    1772615700000
  Asia/Kolkata      4 Mar 2026, 2:45 pm
  America/New_York  4 Mar 2026, 4:15 am
  Europe/London     4 Mar 2026, 9:15 am
  Asia/Dubai        4 Mar 2026, 1:15 pm

Date only bug: new Date("2026-03-04")
  parsed as     2026-03-04T00:00:00.000Z
  Los Angeles   3 Mar 2026
  as UTC        4 Mar 2026

24 hours across the New York DST start on 8 Mar 2026
  start         Sat, 9:00 AM EST
  plus 24 hours Sun, 10:00 AM EDT
  Kolkata start Sat, 7:30 PM GMT+5:30
  Kolkata after Sun, 7:30 PM GMT+5:30

Meeting invite stored as 2026-12-03T14:00:00.000Z
  Host (Asia/Kolkata):        Thu, 7:30 PM GMT+5:30
  Guest (America/New_York):   Thu, 9:00 AM EST
```

After exactly 24 hours New York moves from 9 am to 10 am while Kolkata stays at 7:30 pm.

---

## 10. Common Mistakes

These show up in most first versions of a scheduling screen.

- **Storing offsets.** A saved offset breaks when daylight saving begins.
- **Parsing plain dates.** Birthdays shift by a day for users behind UTC.
- **Times with no label.** Users cannot tell whose 8 pm it is.

---

## 11. Interview Questions

Panels ask these when a design includes bookings or deadlines.

| Question | Short Answer |
|---|---|
| How do you store a payment time? | As a UTC ISO string with Z or as epoch milliseconds. |
| Why store a zone name and not an offset? | Offsets change with daylight saving and the name carries the rules. |
| Why does a birthday show a day early? | The date string is parsed as UTC midnight. Keep it a plain date. |
| How do you show a meeting to two people? | Show both zones with labels and say whose time it is. |
| What does Temporal add? | Separate types for instants and zoned times and plain dates. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Name the kind of time before you store it.
- Store instants in UTC and zones as IANA names.
- Format with `Intl.DateTimeFormat` and an explicit `timeZone`.
- Detect the zone once and let users change it.
- Keep plain dates as strings and name the zone for every deadline.

The next lesson is **Translating Dynamic Content**.
