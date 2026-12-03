# Fuzzy Search

*Master High Level Design › Search Systems*

Source: https://algorithmxlr8.io/hld/fuzzy-search

A bus ticket app in Belagavi lets travellers search for towns across Karnataka and Goa. People type quickly on small phone keyboards and many town names have several spellings. Someone types darwad instead of Dharwad. Another types Bangalor or Hubli or the old name Belgaum.

The first search matched only exact spellings. A query for darwad returned nothing. The traveller assumed there were no buses and booked with a competitor. Analytics showed that about 12% of searches returned no results and most of those were tiny typos away from a real town.

The towns were in the database. The app simply gave up the moment a letter was wrong.

![A user types darwad and if no exact term exists a fuzzy lookup within 1 edit finds dharwad and the app shows Dharwad bus stops](../images/fuzzy-search/overview.png)

*Fuzzy search finds the intended word despite a typo*

This topic explains **fuzzy search**. You will learn edit distance and how search engines search millions of terms within a few edits quickly. You will also learn trigram and phonetic matching and spelling suggestions and how to rank fuzzy results so they help instead of confusing users.

---

## 1. What Is Fuzzy Search?

Fuzzy search finds results that are close to the query even when they do not match exactly. It tolerates typos and spelling variants and small differences in how words are written.

A large share of real search queries contain mistakes. Often it is around one in ten. Without fuzzy matching every one of them is a likely dead end.

> 💡 **Think of a Bus Conductor**
> 
> A passenger climbs onto a bus and says one ticket to Darwad please. The conductor does not reply that no such place exists. He hears something very close to Dharwad and hands over the right ticket.
> 
> If the passenger says something far from any stop he asks again. Close enough is fine and too far is a question.
> 
> **Fuzzy search is that conductor. It accepts small slips and still knows when a query is too far from anything real.**

---

## 2. Kinds of Mistakes

Different mistakes need different techniques.

| Mistake | Example | Best Technique |
|---|---|---|
| Missing letter | darwad for dharwad | Edit distance |
| Extra letter | hubballli for hubballi | Edit distance |
| Wrong letter | bangalire for bangalore | Edit distance |
| Swapped letters | mysuur for mysuru | Edit distance with transpositions |
| Sounds alike | Laxmi and Lakshmi | Phonetic matching or synonyms |
| Different name | Belgaum and Belagavi | Aliases |
| Spacing | newdelhi and new delhi | Tokenizer rules or n-grams |

---

## 3. Edit Distance

The **Levenshtein distance** between two words is the smallest number of single letter changes needed to turn one into the other. A change is inserting or deleting or replacing one letter. The **Damerau Levenshtein** version also counts swapping two neighbouring letters as one change.

| Pair | Distance | Change Needed |
|---|---|---|
| darwad and dharwad | 1 | Insert h |
| bangalor and bangalore | 1 | Insert e |
| belgam and belgaum | 1 | Insert u |
| mysuur and mysuru | 2 or 1 with swaps | Swap the last two letters |
| belgaum and belagavi | 3 | Too far for normal fuzzy matching |

### 3.1 Computing It

Edit distance is computed with a table. Each cell holds the distance between the first part of one word and the first part of the other. Every cell takes the smallest of three options from its neighbours. Coming from above means deleting a letter. Coming from the left means inserting one. Coming diagonally means keeping a matching letter for free or replacing a different one at a cost of 1.

![An edit distance table with rows for darwad and columns for dharwad where the highlighted path keeps d then inserts h then keeps a r w a d and the bottom right cell shows a distance of 1](../images/fuzzy-search/edit-table.png)

*The edit distance table for darwad and dharwad*

The highlighted path keeps d and then inserts h and then keeps every remaining letter. The bottom right cell holds the answer which is 1. The table has one cell per pair of letter positions so comparing two short words is fast.

Not all edits are equally likely. On a phone keyboard pressing a neighbouring key is the most common slip so bangalire is a more natural typo than bangalxre. Weighted edit distance gives cheaper costs to likely mistakes such as neighbouring keys and common sound swaps. Spelling correctors often use it to rank candidates.

---

## 4. Making It Fast at Scale

Comparing the query against every one of millions of terms would be far too slow. Search engines avoid that.

- **Levenshtein automata:** Lucene builds a small state machine that accepts every word within the allowed distance of the query. It walks this machine over the sorted term dictionary and skips large ranges that cannot match. Lucene 4.0 introduced this in 2012 and made fuzzy queries dramatically faster.
- **Small edit limits:** engines allow at most 2 edits because the number of nearby words explodes beyond that.
- **Prefix length:** requiring the first one or two letters to match exactly cuts the search space a lot since typos are less common at the start.
- **Expansion limit:** a fuzzy query rewrites into the closest matching terms up to a cap so a short query cannot expand into thousands of terms.

### 4.1 Elasticsearch Settings

| Setting | Default | Meaning |
|---|---|---|
| fuzziness AUTO | On when fuzziness is set to AUTO | No edits for terms of 1 to 2 letters and 1 edit for 3 to 5 letters and 2 edits for longer terms |
| prefix_length | 0 | Letters at the start that must match exactly |
| max_expansions | 50 | Most terms one fuzzy term can expand into |
| transpositions | true | Count swapped neighbouring letters as one edit |

AUTO is a sensible starting point. It stops very short words from matching everything. A two letter query with one allowed edit would match almost every two letter word.

---

## 5. Trigram Matching

Another approach compares words by their overlapping three letter pieces called trigrams. Words that share many trigrams are probably similar.

PostgreSQL's pg_trgm extension pads each word with spaces and splits it into trigrams. Belgaum and belgam share 5 trigrams out of 10 distinct ones across both words so their similarity is 0.5. The default threshold for the similarity operator is 0.3 so they match. A GIN or GiST index on the trigrams makes these searches fast.

| Approach | Strength | Weakness |
|---|---|---|
| Edit distance | Precise control over how many mistakes are allowed | Limited to small numbers of edits |
| Trigram similarity | Handles longer words and partial matches and works inside PostgreSQL | Less precise for very short words |

---

## 6. Phonetic Matching

Some mistakes come from spelling a word the way it sounds. Phonetic algorithms reduce words to a code based on pronunciation so words that sound alike share a code.

- **Soundex** dates back to the early 1900s and keeps the first letter plus three digits for consonant sounds.
- **Metaphone and Double Metaphone** use more detailed English pronunciation rules.
- **Indian names** such as Laxmi and Lakshmi or Chowdhury and Choudhary follow patterns English algorithms miss. Custom rules or curated synonym lists work better.

Phonetic codes match broadly and can pull in unrelated words. Use them as an extra signal with a lower weight rather than as the main match.

---

## 7. Aliases Are Not Typos

Many Indian cities were renamed. Bangalore is now Bengaluru and Belgaum is Belagavi and Gurgaon is Gurugram. The old and new names are several edits apart so fuzzy matching will not connect them. Nor should it.

Handle renamed places and common abbreviations as **aliases** or synonyms. A curated list maps Belgaum and Belgam to Belagavi and Blr to Bengaluru. The **Text Analysis** topic covers synonym filters.

---

## 8. Did You Mean

Sometimes the best answer is a suggestion instead of silent correction.

1. Run the query as typed.
2. If results are few or none look for terms close to each query word.
3. Prefer suggestions that are common in the index or in past successful searches.
4. Show results for the best suggestion with a message such as showing results for dharwad and a link to search for the original spelling.

Popularity matters a lot. Hubli and Hubali are both one edit from Hubbli but Hubli is searched thousands of times a day. Peter Norvig's well known spelling corrector combines edit distance with word frequency for exactly this reason. Elasticsearch offers term and phrase suggesters that work the same way.

---

## 9. Ranking Fuzzy Results

Fuzzy matches should help without pushing exact matches down.

![A layered strategy tries an exact match for hubballi then an alias from Hubli to Hubballi then a fuzzy match for hubbali within 1 edit and finally a did you mean suggestion](../images/fuzzy-search/layers.png)

*Try exact first and then aliases and then fuzzy matching*

- **Boost exact matches:** run exact and fuzzy queries together and give the exact one a much higher weight.
- **Prefer fewer edits:** a match within 1 edit should rank above one within 2.
- **Fall back only when needed:** some systems run fuzzy matching only when the exact search returns too few results.
- **Skip fuzzy for codes and numbers:** PNR numbers and pin codes must match exactly. A one digit difference is a different booking.
- **Respect short words:** allowing an edit on short words like goa turns it into boa and gok.

---

## 10. Fuzzy Matching Beyond the Search Box

The same ideas help in two other places that most products have.

### 10.1 Typo Tolerant Autocomplete

Users make typos while typing too. A completion that waits for perfect spelling helps nobody who types bnaga. The Elasticsearch completion suggester accepts a fuzzy option so prefixes within an edit still suggest Bangalore. The **Autocomplete and Typeahead** topic covers this in depth.

### 10.2 Matching Records and Names

Fuzzy matching also cleans data. A bank merging customer lists must decide whether Ramesh Kumar Gupta and R K Gupta at the same address are one person. Record matching uses similarity measures such as Jaro Winkler which gives extra weight to matching first letters and suits short names. Comparing every pair of millions of records is impossible so systems first group records by a blocking key such as pin code and compare only within each group. Pairs above a high threshold merge automatically and borderline pairs go to a person for review.

---

## 11. Cost and Performance

Fuzzy matching costs more than exact matching.

- **More terms per query:** each fuzzy term expands into many index terms that all need scoring.
- **Higher latency:** heavy fuzzy queries on large indexes can take several times longer than exact ones.
- **Tuning levers:** raise prefix length and lower max expansions and use AUTO fuzziness.
- **Separate fields:** apply fuzziness only to fields where typos are common such as names and not to long descriptions.

---

## 12. Measuring Success

Track whether fuzzy matching helps real users.

- **Zero result rate:** the share of searches with no results should drop.
- **Clicks after correction:** users who see a corrected result should click it about as often as normal results.
- **Retyped searches:** users who immediately retype a query are telling you the first results were wrong.
- **Sampled reviews:** read a sample of fuzzy matches each week and look for false matches.

---

## 13. A Worked Example

The Belagavi app has about 40,000 towns and bus stops and handles 5 million searches a day. About 12% of searches returned nothing before the change.

> 💡 **Dry Run**
> 
> - **Zero result searches before:** 12% of 5 million is 600,000 failed searches a day.
> - **Aliases first:** a list of 300 old names and common short forms such as Belgaum and Blr and Hubli fixes about a third of the failures.
> - **Fuzzy matching with AUTO and a prefix length of 1:** darwad finds dharwad and bangalor finds bangalore.
> - **Exact boost:** a search for Hubballi always shows Hubballi first even though Hubbali Cross is one edit away.
> - **Did you mean:** queries still empty after fuzzy matching get a suggestion based on the most searched nearby term.
> - **Codes excluded:** PNR and pin code searches use exact matching only.
> - **Result:** zero result searches drop to about 2% which is about 100,000 a day. That recovers around 500,000 searches daily that used to fail.
> - **Latency:** median search time rises from 12 ms to 18 ms which users do not notice.

| Measure | Before | After |
|---|---|---|
| Zero result searches | About 12% | About 2% |
| Failed searches per day | About 600,000 | About 100,000 |
| Median latency | 12 ms | 18 ms |
| Exact matches ranked first | Yes | Yes with a boost |

---

## 14. Common Mistakes

Fuzzy search goes wrong when it is too eager or too timid.

- **Fuzzy on very short words:** two and three letter queries match unrelated words.
- **Fuzzy matches above exact ones:** the right result slips below a near miss.
- **Fuzzy on identifiers:** booking codes and phone numbers match the wrong record.
- **Expecting fuzziness to handle renames:** old and new city names are too far apart.
- **Ignoring popularity in suggestions:** rare words are suggested over the obvious common one.
- **Unlimited expansions:** slow queries that hit every term in the index.

---

## 15. Questions Interviewers Ask

Fuzzy search comes up in designs for search bars and autocomplete and name matching. These answers cover the usual follow ups.

- **What is edit distance?** The fewest single letter insertions and deletions and replacements needed to turn one word into another.
- **How do search engines make fuzzy search fast?** Levenshtein automata over the sorted term dictionary plus limits on edits and expansions and a required prefix.
- **How many edits should you allow?** Usually AUTO which means none for very short words and one or two for longer ones.
- **How do you handle renamed cities?** With aliases or synonyms because they are too many edits apart.
- **How do you rank fuzzy matches?** Boost exact matches and prefer fewer edits and fall back to fuzzy only when needed.
- **How does did you mean work?** Find nearby terms and pick the most popular one from the index or query logs.

> **Golden Rule**
> 
> Forgive small slips and never let them beat an exact match. Use aliases for real alternate names and keep codes and numbers exact.

---

## 16. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Fuzzy search | Match despite typos and variants |
| Levenshtein | Insert and delete and replace one letter |
| Damerau | Also counts swapped neighbours |
| Speed | Levenshtein automata and edit limits and prefix length |
| AUTO | 0 then 1 then 2 edits by word length |
| Trigrams | Shared three letter pieces as in pg_trgm |
| Phonetic | Soundex and Metaphone with a low weight |
| Aliases | Renamed cities are not typos |
| Did you mean | Nearby terms ranked by popularity |
| Ranking | Exact first then fewer edits |
| Exclusions | Codes and numbers stay exact |
| Record matching | Jaro Winkler with blocking and review |
