# Real-Time News Assistant

*AI Engineer › RAG & Vector Search › RAG System Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/real-time-news-assistant

The previous lesson covered healthcare assistants designing a system for medical information support. This lesson covers real-time news assistants designing a RAG system for current events where content freshness is the central challenge.

![Continuously updated news sources with RAG retrieving the most current information so answers reflect what is happening right now](../images/real-time-news-assistant/1785845559446-896997972.png)

*This is exactly what a real-time news assistant does: it uses RAG over continuously updated sources to stay current.*

---

## 1. Introduction

### 1.1 What is it?

A real-time news assistant is a RAG system that indexes and answers questions about current events. It keeps its knowledge base updated within seconds or minutes of publication. Ask it what the RBI decided in today's policy review and it should answer from articles published in the last hour. It should also say when its information was last updated so the reader knows how fresh the answer is.

### 1.2 Why does it exist?

A real-time news assistant exists because current events change constantly and a system with stale outdated information would provide little value for this specific use case.

### 1.3 Why should you learn it?

A real-time news assistant showcases real-time updates and incremental indexing both covered in the production RAG module as the absolutely central design requirement.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A live news broadcast updates its coverage continuously as a story develops rather than reporting only what was known hours earlier. A real-time news assistant needs this same continuous freshness in its knowledge base.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user wants to understand a rapidly developing news story but a RAG system with stale indexing provides only outdated coverage from hours or days earlier. A real-time news assistant solves this by keeping its index current within seconds or minutes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without genuinely real-time updates a news assistant would quickly become useless for its core purpose since outdated news coverage defeats the entire point of the tool.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Real-time news assistant | A RAG system for current events prioritizing content freshness |
| Indexing latency | The time between an article being published and it becoming searchable |
| Recency weighting | Ranking newer content more highly than older content |
| Half-life | The age at which an article's recency score falls to half |
| Query deserves freshness | Detecting whether a query actually wants recent results since a question like what is repo rate does not |
| Near-duplicate | The same wire story republished by many outlets with small wording changes |
| Multi-source synthesis | Combining coverage from several sources into one balanced summary |

### 3.2 Fundamental principles

When a new article is published the real-time update pipeline from the production RAG module picks it up. Incremental indexing then adds it to the search index without a full rebuild so it becomes searchable within seconds.

![A new article published triggering real-time update covered in earlier module incremental index covered in earlier module becoming searchable within seconds](../images/real-time-news-assistant/1785799128925-294795092.png)

*This near-instant pipeline is exactly what makes a real-time news assistant distinct from most other RAG applications that can tolerate much longer update latency.*

### 3.3 Important components

- A real-time content ingestion pipeline covered in an earlier module detecting new articles quickly.
- Incremental indexing covered in an earlier module adding new content without full reindexing delay.
- Recency-aware ranking weighting newer content more heavily in search results.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Continuously monitor news sources for newly published content.
> - Immediately chunk embed and incrementally index new articles as they appear.
> - Rank search results considering both semantic relevance and recency.
> - Synthesize coverage from multiple sources into a balanced well-cited summary for the user.

### 4.2 Internal processing

Ranking combines three factors. Semantic relevance says how well an article matches the question. Recency gives newer articles a higher score. Source credibility pushes down unverified sources so a rumour does not outrank an agency report.

![Ranking factors including semantic relevance covered in earlier module recency newer articles weighted higher and source credibility](../images/real-time-news-assistant/1785799130526-838437225.png)

*Combining these factors together is exactly what produces genuinely useful news search results rather than relevance alone which could surface outdated coverage.*

### 4.3 Data flow

A slow update pipeline means users get outdated breaking news. A fast real-time pipeline means users get current accurate coverage.

![A slow update pipeline meaning users get outdated breaking news and a fast real-time pipeline meaning users get current accurate coverage](../images/real-time-news-assistant/1785799132045-528136266.png)

*This freshness gap is exactly the central risk that real-time updates and incremental indexing both covered in an earlier module directly address for this specific application.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multiple sources covering the same event get synthesized into a balanced well-cited summary giving users a fuller picture than any single source alone.

![Multiple sources covering same event synthesized into balanced well-cited summary](../images/real-time-news-assistant/1785799133662-589902136.png)

*This multi-source synthesis is exactly what makes a news assistant genuinely useful avoiding the bias risk of relying on just one source for a developing story.*

### 5.2 Component interaction

- A real-time news assistant relies heavily on real-time updates and incremental indexing both covered in an earlier module.
- It uses recency-aware ranking extending the re-ranking concepts covered in an earlier module with a time-based factor.
- Multi-agent RAG systems covered in the next lesson could use specialized agents for different news categories or sources.

### 5.3 Scalability considerations

Volume is bursty. A big event such as an election result or a cricket final can bring thousands of articles and updates in a few minutes. Use a queue such as Kafka in front of the embedding workers so bursts are absorbed and scale the workers on queue lag. Most stories are also rewritten many times so upsert by article ID instead of appending a new copy each time.

### 5.4 Where it fits in production

A real-time news assistant fits well into applications specifically about current events where content freshness is the defining non-negotiable requirement.

---

## 6. Examples

### 6.1 Beginner example

Start with recency weighting on top of a relevance score. The snippet uses an exponential decay with a 6 hour half-life. Without the recency weight a day old article outranks breaking coverage. With a weight of 0.4 the fresh article comes first.

```python
def recency_score(age_hours, half_life_hours=6):
    return 0.5 ** (age_hours / half_life_hours)

articles = [
    {"title": "Monsoon reaches Kerala, IMD says", "relevance": 0.92, "age_hours": 30},
    {"title": "Monsoon covers Mumbai two days early", "relevance": 0.85, "age_hours": 1},
    {"title": "Explainer: how IMD declares monsoon onset", "relevance": 0.88, "age_hours": 72},
]

for weight in (0.0, 0.4):
    ranked = sorted(articles, key=lambda a: (1 - weight) * a["relevance"] + weight * recency_score(a["age_hours"]), reverse=True)
    print(f"weight={weight}:", [a["title"] for a in ranked])

print([round(recency_score(h), 3) for h in (0, 6, 12, 24)])
```

```text
weight=0.0: ['Monsoon reaches Kerala, IMD says', 'Explainer: how IMD declares monsoon onset', 'Monsoon covers Mumbai two days early']
weight=0.4: ['Monsoon covers Mumbai two days early', 'Monsoon reaches Kerala, IMD says', 'Explainer: how IMD declares monsoon onset']
[1.0, 0.5, 0.25, 0.062]
```

### 6.2 Intermediate example

Next make ingestion incremental. Developing stories are edited many times so the index upserts by article ID and ignores an older copy that arrives late from a slow feed. It also reports how many seconds passed between publication and the article becoming searchable.

```python
import re
from datetime import datetime, timezone

class LiveIndex:
    def __init__(self):
        self.docs = {}

    def upsert(self, article, now):
        old = self.docs.get(article["id"])
        if old and old["updated_at"] >= article["updated_at"]:
            return "skipped older copy"
        self.docs[article["id"]] = {**article, "tokens": set(re.findall(r"[a-z0-9]+", article["text"].lower()))}
        lag = (now - article["updated_at"]).total_seconds()
        return f"{'updated' if old else 'added'} {article['id']} searchable {lag:.0f}s after publish"

    def search(self, query):
        q = set(re.findall(r"[a-z0-9]+", query.lower()))
        hits = [d for d in self.docs.values() if q & d["tokens"]]
        return [(d["id"], d["text"]) for d in sorted(hits, key=lambda d: len(q & d["tokens"]), reverse=True)]

def t(hh, mm, ss=0):
    return datetime(2026, 11, 30, hh, mm, ss, tzinfo=timezone.utc)

index = LiveIndex()
print(index.upsert({"id": "a1", "updated_at": t(9, 0), "text": "Flight delays at Delhi airport due to fog"}, now=t(9, 0, 4)))
print(index.upsert({"id": "a1", "updated_at": t(9, 40), "text": "Fog clears at Delhi airport, flight delays easing"}, now=t(9, 40, 3)))
print(index.upsert({"id": "a1", "updated_at": t(9, 0), "text": "Flight delays at Delhi airport due to fog"}, now=t(9, 41)))
print(index.search("delhi airport delays"))
```

```text
added a1 searchable 4s after publish
updated a1 searchable 3s after publish
skipped older copy
[('a1', 'Fog clears at Delhi airport, flight delays easing')]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google News groups many publishers' reports of one event under Full Coverage and ChatGPT search and Perplexity show linked sources for every news answer. In each case a story becomes searchable minutes after publication and duplicate wire copies are grouped instead of shown again and again.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable ranking stage for a news assistant. It detects whether the query wants fresh results and blends BM25 relevance with recency and source credibility. It then collapses near-duplicate wire copies and returns an as of time. NOW is fixed so the output is repeatable.

```python
import re
from datetime import datetime, timezone
from rank_bm25 import BM25Okapi

NOW = datetime(2026, 11, 30, 12, 0, tzinfo=timezone.utc)
CREDIBILITY = {"PTI": 1.0, "Reuters": 1.0, "CityBlog": 0.5}
FRESH_WORDS = {"latest", "today", "now", "live", "update", "breaking"}

ARTICLES = [
    {"id": "n1", "source": "PTI", "hour": 11, "text": "RBI keeps repo rate unchanged in policy review today"},
    {"id": "n2", "source": "Reuters", "hour": 11, "text": "RBI keeps repo rate unchanged in policy review"},
    {"id": "n3", "source": "CityBlog", "hour": 11, "text": "Rumour: RBI to cut repo rate by one percent next week"},
    {"id": "n4", "source": "PTI", "hour": 2, "text": "Explainer: what the RBI repo rate is and how it affects home loan EMIs"},
]

def tokens(text):
    return re.findall(r"[a-z0-9.]+", text.lower())

def shingles(text, n=3):
    t = tokens(text)
    return {tuple(t[i:i + n]) for i in range(len(t) - n + 1)}

def near_duplicate(a, b, threshold=0.5):
    sa, sb = shingles(a), shingles(b)
    return len(sa & sb) / len(sa | sb) >= threshold

def recency(age_hours, half_life=6):
    return 0.5 ** (age_hours / half_life)

def search_news(query, k=3):
    wants_fresh = bool(FRESH_WORDS & set(tokens(query)))
    weight = 0.4 if wants_fresh else 0.1
    bm25 = BM25Okapi([tokens(a["text"]) for a in ARTICLES])
    raw = bm25.get_scores(tokens(query))
    top = max(raw) or 1.0
    scored = []
    for art, rel in zip(ARTICLES, raw):
        age = (NOW - NOW.replace(hour=art["hour"])).total_seconds() / 3600
        score = ((1 - weight) * rel / top + weight * recency(age)) * CREDIBILITY[art["source"]]
        scored.append((round(float(score), 3), art))
    scored.sort(key=lambda pair: pair[0], reverse=True)
    picked = []
    for score, art in scored:
        dup = next((p for p in picked if near_duplicate(p["text"], art["text"])), None)
        if dup:
            dup["also_reported_by"].append(art["source"])
        elif len(picked) < k:
            picked.append({**art, "score": score, "also_reported_by": []})
    return {"as_of": NOW.strftime("%d %b %Y %H:%M UTC"), "fresh_query": wants_fresh, "results": [
        (p["id"], p["source"], p["also_reported_by"], p["score"]) for p in picked]}

print(search_news("latest RBI repo rate decision today"))
print(search_news("what is repo rate and how does it affect EMI"))
```

```text
{'as_of': '30 Nov 2026 12:00 UTC', 'fresh_query': True, 'results': [('n1', 'PTI', ['Reuters'], 0.956), ('n3', 'CityBlog', [], 0.246), ('n4', 'PTI', [], 0.246)]}
{'as_of': '30 Nov 2026 12:00 UTC', 'fresh_query': False, 'results': [('n4', 'PTI', [], 0.931), ('n2', 'Reuters', ['PTI'], 0.138), ('n3', 'CityBlog', [], 0.066)]}
```

### 7.2 Code explanation

- wants_fresh checks for words such as latest and today. Fresh queries get a recency weight of 0.4 and other queries only 0.1 so the explainer still wins for a what is question.
- BM25 scores are divided by the top score so relevance and recency are on the same 0 to 1 scale before blending.
- Every score is multiplied by source credibility so the CityBlog rumour drops well below the agency reports. In production you would also set a minimum credibility for breaking news.
- near_duplicate compares sets of three word shingles. The PTI and Reuters reports of the same decision collapse into one result with the other source listed under also_reported_by.
- as_of tells the user how current the answer is. The generator should repeat it in the final reply.

### 7.3 Best coding practices

- Tune the recency weighting and half-life based on how quickly the specific news domain actually evolves. Markets need hours while policy analysis can use days.
- Apply recency only when the query wants fresh results.
- Upsert by article ID and keep the latest version of a developing story.
- Show an as of time and the publication time of every cited article.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- News APIs and RSS or Atom feeds for structured access to new articles.
- Apache Kafka or a managed queue to absorb bursts between ingestion and embedding workers.
- Search engines such as Elasticsearch and OpenSearch which support near real-time indexing and time decay functions in ranking.

### 8.2 Frameworks

Stream processing frameworks such as Apache Flink or Spark Structured Streaming can clean and enrich articles before they reach the embedding step.

### 8.3 Tools

Keep a source credibility list maintained by editors and use fact check feeds from signatories of the International Fact-Checking Network to flag claims that have already been debunked.

### 8.4 When to use each

Build a real-time news assistant specifically for applications where current events and content freshness are the core value proposition.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides genuinely current useful coverage of rapidly developing events.
- Multi-source synthesis gives users a more balanced complete picture than any single source.

### 9.2 Drawbacks

- Requires significant infrastructure investment for genuinely real-time ingestion and indexing.
- Rapidly evolving stories can still contain contradictory or incomplete early coverage.

### 9.3 Trade-offs

A real-time news assistant trades significant infrastructure complexity for the genuine freshness this specific application absolutely requires.

### 9.4 Common mistakes

- Using batch infrequent update pipelines inappropriate for genuinely time-sensitive news content.
- Not weighting recency at all letting older potentially outdated articles rank above breaking coverage.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses streaming event-driven ingestion pipelines and tunes recency weighting to the specific news domain's pace.

### 10.2 Optimization techniques

Combine relevance recency and source credibility into a single well-tuned ranking formula for the best overall result quality.

### 10.3 Performance recommendations

Monitor update latency closely covered through observability practices in an earlier module ensuring new content becomes searchable within the target time window.

---

## 11. Real Company Usage

### 11.1 Google News Full Coverage

Google News groups reports of one event from many publishers under Full Coverage and shows them on a timeline. This is multi-source synthesis and near-duplicate grouping at very large scale.

### 11.2 ChatGPT search

OpenAI launched ChatGPT search in 2024. It answers current events questions from live web results and links to the news sources it used. OpenAI also signed content deals with publishers such as the Associated Press and Axel Springer.

### 11.3 Perplexity

Perplexity answers questions from fresh web search results with numbered citations next to each claim. Its design is a good public reference for a cited news answer.

### 11.4 Microsoft Grounding with Bing Search

Microsoft lets developers ground Azure AI agents in live Bing search results so answers about recent events come from the current web rather than the model's training data.

### 11.5 Query deserves freshness

Google engineers publicly described a query deserves freshness signal back in 2007. It detects when a topic is suddenly hot and favours fresh pages only for those queries. The fresh_query flag in the code above is a tiny version of the same idea.

### 11.6 Production architecture

A typical production news assistant combines real-time ingestion incremental indexing and recency-aware ranking all covered throughout this course into a cohesive system.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a news assistant with recency-aware ranking and test its behavior on simulated breaking news.

### 12.2 Step-by-step implementation

1. Implement a simple news ingestion pipeline with timestamped articles.
2. Build recency-aware ranking combining relevance and article age.
3. Simulate a new highly relevant article arriving and confirm it ranks appropriately high.
4. Compare results with and without recency weighting to see the practical difference.

### 12.3 Production-ready approach

A production-ready approach uses genuine real-time ingestion infrastructure tuned recency weighting and continuous monitoring of update latency.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is appending every edit of a developing story as a new document. Users then see the first wrong casualty count next to the corrected one. Another is computing article age from the crawl time instead of the publication time so a late crawl looks like breaking news.

### 13.2 Debugging techniques

If coverage seems outdated measure each stage separately. Compare the publication time with the time the feed delivered it and the time it became searchable. The slow stage is usually the feed poll interval or a backed up embedding queue.

### 13.3 Monitoring

Monitor update pipeline latency continuously since this metric directly determines the assistant's core value for time-sensitive content.

### 13.4 Logging

Log ingestion timestamps and indexing latency for every article providing clear visibility into pipeline freshness.

### 13.5 Security

Treat every article as untrusted text. Strip scripts and hidden text before indexing and keep instructions inside articles from reaching the model as commands since a planted article is an easy prompt injection route.

### 13.6 Cost optimization

Balance ingestion frequency against infrastructure cost tuning the update pipeline to genuinely needed freshness rather than excessive polling.

---

## 14. Summary

### 14.1 Key takeaways

- A real-time news assistant indexes and answers questions about current events with minimal update latency.
- It relies heavily on real-time updates and incremental indexing both covered in an earlier module.
- Recency-aware ranking combines relevance with content freshness for the best results.

### 14.2 Important points to remember

- Use streaming event-driven ingestion rather than slow batch updates.
- Combine relevance recency and source credibility for well-rounded ranking.
- The next lesson covers multi-agent RAG systems designing a system with several coordinating agents.

### 14.3 Quick revision

A real-time news assistant indexes current events with minimal update latency relying on real-time updates and incremental indexing combined with recency-aware ranking. The next lesson covers multi-agent RAG systems exploring how to design a system with several specialized coordinating agents.

