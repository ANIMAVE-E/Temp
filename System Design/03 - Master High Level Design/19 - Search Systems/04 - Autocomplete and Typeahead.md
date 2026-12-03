# Autocomplete and Typeahead

*Master High Level Design › Search Systems*

Source: https://algorithmxlr8.io/hld/autocomplete-and-typeahead

A ticket booking app in Raipur sells seats for movies and plays and concerts across Chhattisgarh. Its search box suggests results as people type. The first version ran a database query with a LIKE match for every single keystroke.

On a Friday evening thousands of people type at once. Each word typed sends five or six queries. The database slows down and suggestions take almost a second to appear. Worse they arrive out of order. A user types raip and sees suggestions for ra flash on screen after the right ones. Many users give up on the search box and scroll the home page instead.

Autocomplete has to feel instant or it is worse than no autocomplete at all.

![A user types r and a and i and the app waits 150 ms after the last key before asking the suggest service for rai which returns Raipur shows and theatres so five suggestions appear about 60 ms later](../images/autocomplete-and-typeahead/overview.png)

*Autocomplete waits for a pause in typing and answers fast*

This topic explains **autocomplete** and **typeahead**. You will learn the latency budget and the client tricks that keep it smooth. You will also learn tries and the search engine features behind suggestions and how to rank and cache them so millions of keystrokes stay cheap.

---

## 1. What Is Autocomplete?

Autocomplete suggests completions while the user is still typing. It saves typing and fixes spelling and guides people toward things that exist.

| Style | What It Shows | Example |
|---|---|---|
| Query completion | Popular full searches that start with the typed text | rai shows raipur movies and raipur concerts |
| Instant results | Actual items such as movies or theatres | rai shows the Raipur theatre names with logos |
| Mixed | A few completions and a few items grouped by type | Movies then theatres then events |

> 💡 **Think of a Helpful Shopkeeper**
> 
> You walk into a bakery and start saying I would like a choc. Before you finish the shopkeeper says chocolate truffle or chocolate pastry. He has heard the same start thousands of times and knows the two most likely endings.
> 
> He does not list every cake in the shop. He offers the few that people usually want and he answers before you finish the word.
> 
> **Autocomplete is that shopkeeper. It guesses the most likely endings quickly from what many people asked before.**

---

## 2. The Latency Budget

Autocomplete races against the user's fingers. People type a character roughly every 150 to 300 ms. Suggestions that arrive after the next keystroke are already stale.

- **Target:** suggestions on screen within about 100 ms of the user pausing.
- **Server budget:** the suggest service itself should answer in 10 to 20 ms so network time fits in the rest.
- **Mobile networks:** a round trip on 4G can be 50 to 100 ms so caching close to the user matters.

A normal search page can take 300 ms and feel fine. Autocomplete at 300 ms feels broken. This budget shapes every design choice below.

---

## 3. Smart Client Behaviour

Half of good autocomplete happens in the app.

- **Debounce:** wait for a short pause such as 150 ms before sending a request. Fast typists send far fewer requests.
- **Minimum length:** start suggesting after one or two characters depending on the catalogue.
- **Cancel stale requests:** when a new request starts abort the previous one. Browsers support this with AbortController.
- **Ignore late answers:** tag each request with an increasing number and drop any response older than the latest shown.
- **Cache locally:** keep recent prefix results in memory so backspacing from raip to rai shows results instantly.
- **Filter locally:** if ra returned 10 items and the user types rai the app can often filter those 10 while waiting.
- **Keyboard support:** arrow keys and enter should work and the list should be readable by screen readers.

The out of order flicker in the Raipur story came from slow responses for ra arriving after fast responses for raip. Request cancellation and sequence numbers fix it completely.

---

## 4. Data Structures

Two structures power most autocomplete systems.

### 4.1 The Trie

A **trie** or prefix tree stores strings letter by letter. Every path from the root spells a prefix. All words that start with ra live under the ra node.

![A trie goes from start to r to ra where the top 3 suggestions raipur and ramayana show and rajnandgaon are cached and then branches to rai and raj and ram leading to raipur and rajnandgaon and ramayana show](../images/autocomplete-and-typeahead/trie.png)

*A trie with the top suggestions cached at each node*

Finding all words under a node can still mean walking many branches. The usual trick is to **store the top K suggestions at every node**. Looking up ra then means walking two letters and reading a ready list. Lookups take time based on the prefix length and not on the number of words.

The cost is memory and update work. Every word appears in the top lists of all its prefixes. When popularity changes those lists must be rebuilt. Systems usually rebuild the whole structure periodically instead of updating it in place.

A rough size check helps. One million suggestions of about 20 characters each create at most 20 million trie nodes. A top 10 list of 4 byte IDs at every node adds about 40 bytes per node or about 800 MB before any node overhead. Real systems shrink this by sharing nodes and by keeping top lists only for prefixes up to around 10 characters. Longer prefixes are rare and can be answered by a normal search.

### 4.2 Finite State Transducers

Lucene's completion suggester stores suggestions in a finite state transducer. It is a compressed relative of the trie that shares common prefixes and suffixes and stores weights. It lives in memory and answers prefix lookups in well under a millisecond.

---

## 5. Search Engine Options

Elasticsearch and OpenSearch offer several ways to build autocomplete. Each trades speed against flexibility.

| Option | How It Works | Strength | Weakness |
|---|---|---|---|
| Completion suggester | An in memory FST of suggestions with weights | Extremely fast with built in fuzzy and context filters | Matches only from the start of the suggestion and needs a separate field |
| Edge n-gram field | Index every prefix of every word | Matches the start of any word such as khan in a long title | Bigger index and normal query speed |
| Search as you type field | A ready made field with prefix and shingle sub fields | Easy setup and good word order handling | Larger index |
| Prefix query on a keyword | Scan terms that start with the text | Simple | Slow on large term sets |

A common pattern uses two. The completion suggester gives very fast query completions from the start of popular searches. An edge n-gram field powers instant results that match any word in a title so a user typing khan finds Shah Rukh Khan.

---

## 6. Ranking Suggestions

A short prefix can match thousands of items. Only five to ten fit on screen. Ranking decides which ones.

- **Popularity:** how often each suggestion was searched or clicked or booked recently.
- **Trending:** a big release this Friday deserves a boost before its long term counts catch up.
- **Location:** Raipur theatres before Bhilai theatres for a user in Raipur.
- **Personal history:** past searches and bookings by this user.
- **Freshness:** a show that ended last week should drop out quickly.

A simple score might add the logarithm of searches in the last 7 days to boosts for location and trending. The logarithm stops a few huge hits from crowding out all the others. Completion suggesters store this number as the weight of each suggestion.

---

## 7. Building the Suggestion Set

Suggestions come from two sources.

1. **The catalogue:** every movie and theatre and event that can be booked.
2. **Query logs:** what people actually type and then click such as raipur movies this weekend.

Query logs need cleaning before they become suggestions. Remove searches that returned no results. Require a minimum count so one odd search does not appear. Filter offensive and personal text so a phone number or a name typed once never shows up for others. Rebuild the set on a schedule such as hourly and update trending items more often.

---

## 8. Designing the Suggest API

A clear API keeps the app simple and the cache effective.

- **Request:** the prefix and the city and a limit such as 8 and a language code. Keep personal details out of the URL so responses can be cached.
- **Response:** a list of items each with a type such as movie or theatre and a label and a link and the matched character ranges for highlighting.
- **Highlighting:** bold the typed part of each suggestion so users see why it matched.
- **Empty box:** when the box is focused but empty show recent searches from the device and trending items for the city.

Recent searches belong on the device or in a private per user store. They must never leak into the shared suggestion list.

---

## 9. Scaling and Caching

Autocomplete creates many requests per search. Caching is what makes it cheap.

![The app sends prefixes through a CDN that caches each prefix for 60 s to the suggest API which reads the top 10 per prefix from memory while an hourly job builds suggestions from search logs and ticket sales](../images/autocomplete-and-typeahead/architecture.png)

*Caching and precomputed lists keep autocomplete cheap*

- **Short prefixes repeat:** there are only 26 one letter prefixes and a few hundred common two letter ones. Their answers are the same for every user in a city.
- **CDN caching:** a suggest URL such as suggest with q set to ra and city set to raipur can be cached for 60 seconds at the edge.
- **Precomputed lists:** top results for hot prefixes can sit in Redis or in memory inside the suggest service.
- **Personalisation on top:** fetch the shared list from cache and blend in a few personal items on the client or in a thin service.
- **Sharding:** very large suggestion sets can be split by first letter or by language.

---

## 10. Typos and Languages

Users make typos while typing fast. A completion suggester with a fuzzy option lets bnag still suggest Bangalore. The **Fuzzy Search** topic covers the details.

Many Indian users type names in Roman letters with varied spellings or switch to Hindi script. Index common spellings and transliterations as extra inputs for the same suggestion. A movie can be found by its Hindi title typed in Devanagari and by two or three Roman spellings.

### 10.1 Safety

Suggestions speak for your brand. Keep a blocklist for offensive and harmful completions and review new popular suggestions before they appear. Provide a quick way for staff to remove a suggestion when someone reports it. Public autocomplete has caused real legal trouble for large companies when it suggested damaging phrases about named people.

---

## 11. A Worked Example

The Raipur app sees 20,000 searches a minute on Friday evening. The average search involves typing 6 characters.

> 💡 **Dry Run**
> 
> - **Without debounce:** 6 requests per search × 20,000 searches = 120,000 requests a minute or 2,000 per second.
> - **With a 150 ms debounce:** typical typing produces about 3 requests per search. That is 60,000 a minute or 1,000 per second.
> - **CDN caching:** prefixes of 1 to 3 characters cover most requests and repeat across users. About 80% are served from the edge.
> - **Origin load:** about 200 requests per second reach the suggest service.
> - **Service speed:** each lookup reads a precomputed list from memory in under 2 ms. Including network the p99 at origin is about 40 ms.
> - **Freshness:** the hourly rebuild plus a 60 second edge cache means a newly listed show appears in suggestions within about an hour. Urgent releases can be pushed immediately.
> - **No flicker:** the app cancels stale requests and drops responses older than the latest one shown.

| Measure | LIKE Query per Keystroke | Debounced and Cached |
|---|---|---|
| Requests per second at peak | About 2,000 to the database | About 200 to the suggest service |
| Suggestion latency | Up to about 1 second | Under 100 ms for most users |
| Out of order flicker | Common | Gone |
| Database load from autocomplete | Heavy | None |

---

## 12. Measuring Autocomplete

Track whether suggestions actually help.

- **Suggestion click rate:** how often users pick a suggestion instead of typing the full query.
- **Characters saved:** how many fewer characters users type on average.
- **Position of the clicked suggestion:** clicks on the first one or two mean ranking works.
- **Latency at p95 and p99:** slow tails make autocomplete feel broken.
- **Searches with no suggestion shown:** gaps in the suggestion list.

---

## 13. Common Mistakes

Autocomplete fails in a few predictable ways.

- **Querying the main database on every keystroke:** slow suggestions and a strained database.
- **No debounce or cancellation:** wasted requests and flickering results.
- **LIKE with a leading wildcard:** cannot use normal indexes and scans the table.
- **Raw query logs as suggestions:** typos and offensive text and private data appear for everyone.
- **Ranking by all time popularity only:** this weekend's big release never shows up.
- **No caching for short prefixes:** the busiest and most repetitive requests hit the origin every time.

---

## 14. Questions Interviewers Ask

Autocomplete is a classic system design question by itself. These answers cover the usual follow ups.

- **What data structure suits autocomplete?** A trie with the top K suggestions stored at each node or an FST as in Lucene.
- **How do you keep latency low?** Precomputed lists in memory and CDN caching of short prefixes plus client debounce.
- **How do you rank suggestions?** Recent popularity and trending boosts and location and personal history.
- **Where do suggestions come from?** The catalogue plus cleaned query logs with minimum counts and filters.
- **How do you stop flicker?** Cancel stale requests and ignore responses older than the latest shown.
- **How do you handle typos?** Fuzzy prefix matching in the suggester with a small edit limit.

> **Golden Rule**
> 
> Precompute the few best answers for every prefix and serve them from memory or the edge. Let the app debounce and cancel so only the latest keystroke matters.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Goal | Useful suggestions within about 100 ms |
| Client | Debounce and cancel and drop late answers |
| Trie | Prefix tree with top K at each node |
| FST | Compressed in memory structure in Lucene |
| Completion suggester | Fastest and prefix of the whole suggestion only |
| Edge n-grams | Match the start of any word |
| Ranking | Recent popularity and trending and location |
| Sources | Catalogue plus cleaned query logs |
| Caching | Short prefixes at the CDN and lists in memory |
| Typos | Fuzzy prefix with small edits |
