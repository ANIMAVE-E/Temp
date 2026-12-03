# Text Analysis (Tokenization, Stemming, Stop Words)

*Master High Level Design › Search Systems*

Source: https://algorithmxlr8.io/hld/text-analysis

A clothing marketplace in Tiruppur sells cotton garments from hundreds of local makers. Sellers type their own product titles. One writes Cotton Kurtis. Another writes COTTON KURTI. A third writes Kurti's in pure cotton. Shoppers type queries just as freely.

The first search engine matched words exactly as typed. A shopper searching cotton kurti found none of the three products above. Searching T Shirt missed every title that said T-shirt or tshirt. The team found that 18% of searches returned no results at all even though matching products existed.

The products and the queries used the same words. They were just written differently and the search engine did not know they were the same.

![Raw text Men's Cotton KURTIS and Tops passes through character filters and a tokenizer and lowercase and stop word filters and a stemmer to become the terms men cotton kurti top](../images/text-analysis/pipeline.png)

*Text analysis turns messy text into clean search terms*

This topic explains **text analysis**. You will learn how search engines break text into tokens and normalise them and remove stop words and reduce words to their stems. You will also learn about synonyms and n-grams and why the same analysis must run when indexing and when searching.

---

## 1. What Is Text Analysis?

Text analysis is the process that turns raw text into the terms a search engine stores and matches. It runs when documents are indexed and again when queries arrive. If both sides produce the same terms they match even when the original text looked different.

In Elasticsearch and OpenSearch and Solr this process is called an **analyzer**. Every text field has one. The **Elasticsearch and Search Systems** topic covers the overall engine and this topic zooms into the analyzer.

> 💡 **Think of a Library Catalogue Clerk**
> 
> Readers ask for books in many ways. Some say Ramayana and some say Ramayan and some say the RAMAYANA by Valmiki.
> 
> A good clerk writes catalogue cards in one standard form. Lowercase and the usual spelling and no little words such as the. When a reader asks the clerk converts the request to the same form before looking it up.
> 
> **An analyzer is that clerk. It writes both the catalogue and the questions in one shared form so they can match.**

---

## 2. Why Terms Must Match Exactly

Search engines use an **inverted index**. It maps each term to the list of documents that contain it. Finding documents for a query means looking up each query term in this map.

![An inverted index maps cotton to products 12 and 45 and 88 and 130 and kurti to 12 and 88 and 91 and 204 so a query for both terms finds products 12 and 88](../images/text-analysis/inverted-index.png)

*The inverted index maps each term to the documents that contain it*

Lookups are exact. The term Kurtis and the term kurti are different keys. Text analysis exists so that the terms written into the index and the terms looked up at query time come out identical for text that means the same thing.

---

## 3. The Analysis Pipeline

Every analyzer has three stages that run in order.

| Stage | Job | Examples |
|---|---|---|
| Character filters | Change the raw character stream before splitting | Strip HTML tags or spell out the & sign |
| Tokenizer | Split the text into tokens | Split on spaces and punctuation using Unicode rules |
| Token filters | Change or remove or add tokens | Lowercase and stop words and stemming and synonyms |

An analyzer has zero or more character filters and exactly one tokenizer and zero or more token filters. The order of token filters matters. Lowercasing before a stop word filter means The and the are both removed. Stemming before synonyms means synonyms must be written in stemmed form.

---

## 4. Tokenization

The tokenizer decides where one word ends and the next begins. That sounds easy and is full of edge cases.

| Text | Standard Tokenizer Output | What to Notice |
|---|---|---|
| Men's Cotton Kurti | Men's / Cotton / Kurti | The apostrophe stays inside the word |
| T-shirt size L | T / shirt / size / L | The hyphen splits the word in two |
| iPhone15 Pro | iPhone15 / Pro | Letters and digits stay joined |
| price 1299.50 | price / 1299.50 | Decimal numbers stay whole |

A plain whitespace tokenizer splits only on spaces. It would keep T-shirt as one token and leave any trailing punctuation attached to words.

The standard tokenizer follows Unicode text segmentation rules and works well for most languages that use spaces. It still leaves product style tokens such as iPhone15 joined. A word delimiter filter can split on case and digit changes so iPhone15 also produces iphone and 15.

### 4.1 Languages Without Spaces

Chinese and Japanese text has no spaces between words. Analyzers either split into overlapping pairs of characters or use dictionary based tokenizers. Indian scripts such as Devanagari and Tamil use spaces but need special normalisation for combining marks. The ICU analysis plugin and language analyzers such as Lucene's Hindi analyzer handle these.

---

## 5. Normalisation

Normalisation makes tokens that look different but mean the same thing identical.

- **Lowercasing:** Kurti and KURTI and kurti all become kurti.
- **ASCII folding:** café becomes cafe and naïve becomes naive.
- **Unicode normalisation:** characters that look the same but use different code points become one form.
- **Punctuation handling:** spellings such as t-shirt or tshirt can be made to produce the same tokens.

Lowercasing is almost always right. Some fields are exceptions. A product code field where ABC and abc are different products should keep its original letters. Use a separate field with no analysis for those.

---

## 6. Stop Words

Stop words are very common words such as the or is or of. Many analyzers can remove them.

| Keep Stop Words | Remove Stop Words |
|---|---|
| Phrases such as to be or not to be still work | The index is a little smaller |
| Names such as The Who or a band called Yes still match | Queries skip very common terms |
| Queries such as IT jobs keep the word it | Older engines ran faster |

Modern relevance scoring already gives common words very little weight as the **Relevance Scoring** topic explains. Removing them saves less than it used to and breaks some queries. The Elasticsearch standard analyzer keeps stop words unless told otherwise. Remove them only for fields where you have checked that it helps.

---

## 7. Stemming and Lemmatisation

Stemming reduces words to a common root so different forms match. Kurtis and kurti become kurti. Running and runs and run all become run.

| Approach | How It Works | Example | Risk |
|---|---|---|---|
| Algorithmic stemmer | Rules strip common endings | Porter turns ponies into poni | Over stemming such as university and universe both becoming univers |
| Light stemmer | Removes only plurals and a few endings | kurtis to kurti and shoes to shoe | Misses some forms |
| Lemmatisation | A dictionary maps words to their base form | better to good and ran to run | Needs language data and is slower |

The Porter stemmer was published by Martin Porter in 1980 and its successor Snowball covers many languages. Aggressive stemming finds more matches and also more wrong ones. For product search light stemming that handles plurals is often the best balance. A shopper searching for shoes wants shoe and does not want shoemaker.

---

## 8. Synonyms and Spelling Variants

Different words can mean the same thing. A synonym filter adds equivalent terms.

- **Equivalents:** tee and tshirt.
- **Regional spellings:** colour and color and saree and sari.
- **Transliteration:** shoppers type Indian words in Roman letters in many ways such as dupatta and duppata.
- **One way rules:** a search for footwear should find sandals but a search for sandals should not return every shoe.

Synonyms can be applied when indexing or when querying. Query time synonyms are usually better because the synonym list can change without reindexing every document. Index time synonyms make queries slightly faster but every change needs a full reindex.

Misspellings such as kurtti are handled differently. They need fuzzy matching as the **Fuzzy Search** topic explains.

---

## 9. Positions and Phrases

An analyzer does more than produce terms. It records the position of each token in the text. Positions make phrase search possible.

- **Phrase queries:** a search for pure cotton in quotes matches only when cotton sits right after pure.
- **Slop:** a phrase query can allow a gap of a word or two so pure organic cotton still matches.
- **Stop word gaps:** removing stop words leaves gaps in positions which can make phrases match or fail unexpectedly.
- **Multi word synonyms:** a rule such as t shirt equals tee changes token counts. Graph aware synonym filters keep positions correct so phrases still work.

---

## 10. Indian Languages and Mixed Queries

Indian shoppers search in many scripts and often mix languages in one query.

- **Several scripts:** the same word may arrive in Devanagari or Tamil script or in Roman letters.
- **Mixed language queries:** many queries mix English words with Indian words typed in Roman letters.
- **Spelling freedom in Roman letters:** one word can be typed several ways so synonym lists and fuzzy matching both help.
- **Language specific fields:** index text into separate sub fields with a Hindi or Tamil analyzer and search them together.
- **Script detection:** detect the script of the query and give more weight to the matching language field.

Search logs are the best guide. They show which spellings shoppers really use so the team can add them as synonyms.

---

## 11. N-grams for Partial Matches

Some features need to match parts of words. N-gram filters split tokens into overlapping pieces.

| Filter | Output for kurti | Use |
|---|---|---|
| N-grams of length 3 | kur / urt / rti | Matching inside words and some typo tolerance |
| Edge n-grams | k / ku / kur / kurt / kurti | Search as you type |

N-grams make the index much larger because each word produces many terms. Apply them only to fields that need partial matching and usually only at index time. The **Autocomplete and Typeahead** topic covers edge n-grams in depth.

---

## 12. Index Time and Query Time

The golden rule of text analysis is that index time and query time analysis must produce compatible terms.

![A product title at index time and a query at search time both pass through the same analyzer so the terms men cotton kurti in the inverted index match the query terms](../images/text-analysis/index-query.png)

*The same analyzer on both sides makes terms match*

There are deliberate exceptions. Edge n-grams are applied when indexing so that a query for kur matches stored prefixes. The query itself is not split into n-grams. Synonyms are often applied only at query time. Every exception must be thought through so both sides still meet.

---

## 13. One Field Many Ways

One piece of text often needs several analyses. Search engines let you index the same text into several sub fields.

| Sub Field | Analysis | Used For |
|---|---|---|
| title | Standard tokenizer with lowercase and light stemming | Main search |
| title.exact | No analysis and stored as one keyword | Sorting and exact filters |
| title.prefix | Edge n-grams | Autocomplete |
| title.tamil | Tamil language analyzer | Shoppers searching in Tamil |

A query can search several sub fields at once and give higher weight to exact matches. A title that matches exactly then ranks above one that only matches after stemming.

---

## 14. Testing and Changing Analyzers

Analyzers are easy to get subtly wrong. Test them on real text.

- **Use the analyze API:** Elasticsearch shows exactly which tokens an analyzer produces for any text.
- **Build a test set:** collect real queries with the products shoppers expected and check results after every change.
- **Watch zero result searches:** they point straight at missing synonyms and tokenization problems.
- **Reindex to change analysis:** stored terms do not change when an analyzer changes. Build a new index and switch an alias to it once it is ready.

Keep analyzers lean. Every filter runs on every document at index time and on every query. N-gram filters can multiply the number of terms several times over. Measure index size and indexing speed before and after each change.

---

## 15. A Worked Example

The Tiruppur marketplace has 2 million products and handles about 400 searches per second. Before the change 18% of searches returned nothing.

> 💡 **Dry Run**
> 
> - **Lowercasing and ASCII folding:** titles in capitals and mixed case now match lowercase queries.
> - **Word delimiter rules:** T-shirt and tshirt and T Shirt now all produce t and shirt and also tshirt.
> - **Light English stemming:** kurtis and kurti match and tops and top match.
> - **Synonyms at query time:** a list of 1,200 equivalents built from search logs such as saree and sari and dupatta and duppata.
> - **Stop words kept:** the team tested removal and found queries such as top for girls worked better with all words kept.
> - **Reindex:** a new index is built in about 40 minutes and an alias switch moves traffic with no downtime.
> - **Result:** zero result searches fall from 18% to about 4%. Most of the rest are real misspellings handled next with fuzzy search.

| Query | Before | After |
|---|---|---|
| cotton kurti | 0 results | About 3,400 results |
| T Shirt | Only titles with exactly T Shirt | Every t-shirt and tee listing |
| sari | Only titles spelt sari | Saree and sari titles |
| Zero result searches | 18% | About 4% |

---

## 16. Common Mistakes

Analysis bugs quietly hide good results.

- **Different analysis at index and query time:** terms never meet and results vanish.
- **Aggressive stemming everywhere:** unrelated words collapse together and results get noisy.
- **Removing stop words blindly:** phrases and names stop matching.
- **Analysing ID and code fields:** SKU codes get split and lowercased into wrong matches.
- **Index time synonyms that change often:** every update needs a full reindex.
- **N-grams on every field:** the index balloons in size.
- **Changing an analyzer without reindexing:** old documents keep old terms.

---

## 17. Questions Interviewers Ask

Text analysis comes up in designs for product search and document search and log search. These answers cover the usual follow ups.

- **What does an analyzer do?** It turns text into terms through character filters and a tokenizer and token filters.
- **Why must index and query analysis match?** The inverted index looks up exact terms so both sides must produce the same terms.
- **Stemming or lemmatisation?** Stemming is fast and rule based. Lemmatisation uses a dictionary and is more accurate but slower.
- **Should you remove stop words?** Usually not today. Scoring already down weights them and removal breaks phrases.
- **Where should synonyms go?** Usually at query time so the list can change without reindexing.
- **How do you support search as you type?** Edge n-grams on a dedicated sub field at index time.

> **Golden Rule**
> 
> Write the index and the queries in one shared form. Normalise case and spelling and word endings the same way on both sides and test the result with real searches.

---

## 18. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Analyzer | Character filters then tokenizer then token filters |
| Inverted index | Term to list of documents with exact lookups |
| Tokenizer | Splits text into tokens with many edge cases |
| Normalise | Lowercase and fold accents and unify punctuation |
| Stop words | Usually kept in modern search |
| Stemming | Rules strip endings and light stemming suits products |
| Lemmatisation | Dictionary based base forms |
| Synonyms | Prefer query time |
| N-grams | Partial matches at the cost of index size |
| Golden rule | Index and query analysis must meet |
| Changes | Reindex and switch an alias |
