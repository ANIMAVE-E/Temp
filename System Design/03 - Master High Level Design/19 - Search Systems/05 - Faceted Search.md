# Faceted Search

*Master High Level Design › Search Systems*

Source: https://algorithmxlr8.io/hld/faceted-search

A used car marketplace in Ludhiana lists about 300,000 cars from dealers across Punjab and Haryana. Buyers filter by brand and fuel and price and year and city. The filter panel shows how many cars match each option so buyers know where to click.

The first version ran a separate SQL GROUP BY query for each filter group on every search. With eight filter groups each page load took almost three seconds. The counts were also wrong in confusing ways. After a buyer ticked Maruti every other brand showed zero so there was no way to add Hyundai. Ticking two brands returned nothing at all because the code required a car to be both.

Buyers wanted to explore. The filters were blocking them instead.

![A filter panel with Maruti 600 and Hyundai 440 ticked and Tata 330 unticked and diesel ticked and 3 to 5 lakh ticked feeding a results area showing 1,040 cars](../images/faceted-search/ui.png)

*Faceted search shows filters with live counts*

This topic explains **faceted search**. You will learn the kinds of facets and how search engines count them quickly with aggregations. You will also learn the multi select rule that keeps counts useful and how to keep facets fast and accurate at scale.

---

## 1. What Is Faceted Search?

Faceted search lets users narrow results by attributes such as brand or price. Each attribute is a **facet**. Each option within it shows how many results it would give. The counts update as the user searches and filters.

Facets turn search into exploration. A buyer who does not know exactly what they want can start broad and drill down while always seeing what is available.

> 💡 **Think of a Wholesale Cloth Market**
> 
> A buyer walks into a big cloth market. Signs above each lane say cotton or silk or synthetic. Inside each lane boards say how many shops sell each colour and price range.
> 
> The buyer picks cotton then sees there are 40 shops with white cotton and only 3 with orange. They never walk into an empty lane.
> 
> **Facets are those signs and boards. They show the options and how much lies behind each one before you commit.**

---

## 2. Facets Versus Plain Filters

Facets look like filters but do more.

| Feature | Plain Filter | Facet |
|---|---|---|
| Narrows results | Yes | Yes |
| Shows counts for each option | No | Yes |
| Options change with the query | No | Yes because counts follow the current results |
| Helps users discover options | Little | A lot |

---

## 3. Kinds of Facets

Different attributes need different facet types.

| Type | Example | How Counts Work |
|---|---|---|
| Terms | Brand and fuel and city | Count per distinct value |
| Range | Price buckets such as under 3 lakh | Count per fixed range |
| Histogram | Year of manufacture | Count per equal sized bucket |
| Date range | Listed in the last 7 days | Count per date window |
| Hierarchical | Cars then SUVs then compact SUVs | Counts at each level of a tree |
| Boolean | Has service history | Count of true and false |
| Geo distance | Within 10 km and 25 km and 50 km | Count per distance ring |

---

## 4. How Counts Are Computed

Search engines compute facets with **aggregations** that run alongside the query.

![The 2,300 cars matching diesel under 5 lakh are overlapped with Maruti and Hyundai and Tata listings giving 820 and 610 and 470 which become the brand facet counts](../images/faceted-search/counting.png)

*Facet counts come from overlapping results with each value*

1. The query runs and produces the set of matching documents.
2. For a terms facet the engine walks through the matching documents and reads each one's brand.
3. It adds one to the counter for that brand.
4. Each shard does this for its own documents and the coordinating node merges the counts.

Reading the brand of each document quickly needs a column style store. Elasticsearch keeps **doc values** on disk for keyword and numeric fields. They store one field for all documents together so the engine can scan brands for thousands of documents without loading whole documents.

Facets must use keyword fields and not analysed text. Faceting an analysed brand field would count tokens such as maruti and suzuki separately instead of the brand Maruti Suzuki.

---

## 5. Clean Facet Values

Facets show your data quality to every user. Messy values become duplicate options.

- **Normalise names:** dealers type Maruti and Maruti Suzuki and maruti. Map them to one brand when indexing.
- **Normalise units:** 48000 km and 48,000 kms and 48k must become one number so range facets work.
- **Derive buckets from raw numbers:** store the exact price and let the range facet group it. Never store a text label for the price band on each listing.
- **Use controlled lists:** pick fuel and transmission from fixed choices in the listing form instead of free text.

Fixing values at index time is far cheaper than explaining to buyers why Maruti appears three times in the brand list.

---

## 6. The Multi Select Rule

This is where most faceted search goes wrong. Users expect two simple behaviours.

- **OR within a facet:** ticking Maruti and Hyundai means either brand.
- **AND across facets:** ticking Maruti and diesel means a Maruti that runs on diesel.

The counts need one more rule. **Each facet's counts ignore that facet's own selection** but apply every other selection. Otherwise ticking Maruti would drop every other brand to zero and the user could never add a second brand.

![With Maruti or Hyundai and diesel selected the result list uses every selection while brand counts use every selection except brand so Tata still shows 330 and fuel counts use every selection except fuel](../images/faceted-search/multi-select.png)

*Each facet counts with every filter except its own*

### 6.1 Doing It in Elasticsearch

1. Run the text query normally.
2. Put the facet selections in a post filter. A post filter narrows the result list after aggregations have run.
3. For each facet add an aggregation wrapped in a filter that applies all other facets' selections.

This gives correct counts for every facet in one request. It costs a little more than a plain query because each facet applies a slightly different filter.

---

## 7. Accuracy at Scale

On a sharded index some facet numbers are estimates.

- **Top values per shard:** a terms aggregation asking for the top 10 brands asks each shard for a few more than 10 and merges them. A brand that just misses the top list on several shards can be undercounted. Elasticsearch reports an error bound and lets you raise the shard size for accuracy.
- **Distinct counts:** counting unique sellers uses HyperLogLog so the number is close but not exact.
- **Small facets are exact:** fields with a handful of values such as fuel type are always counted exactly.

For most shopping filters small errors on long tail values do not matter. For reports and billing use exact methods instead.

---

## 8. Keeping Facets Fast

Facets can be the slowest part of a search page. A few practices keep them quick.

- **Limit facets per page:** compute only the facets the page shows and fetch others when a user opens them.
- **Watch high cardinality:** a model facet with 5,000 values costs much more than fuel with 4. Show the top values and search within the facet for the rest.
- **Use keyword and numeric fields:** doc values make scanning cheap.
- **Cache common facet requests:** landing pages such as all cars in Ludhiana get identical facet requests and can be cached for a minute.
- **Precompute global counts:** category pages without a query can use counts updated every few minutes.

Facets always count every matching result and not just the current page. Sorting and pagination change which cars appear on screen but never change the counts. That is why facet work grows with the number of matches and why broad queries such as all cars are the most expensive to facet.

---

## 9. Faceting in a Relational Database

Small catalogues can facet in SQL. Each facet becomes a GROUP BY over the filtered rows. PostgreSQL's GROUPING SETS can compute several groupings in one pass which helps.

Correct multi select counts make SQL harder because each facet needs a different set of filters. That means one query per facet. With large catalogues and many facets this gets slow as the Ludhiana team found. Search engines are built for this pattern with columnar doc values and parallel shards. Many teams keep the source of truth in a relational database and sync listings to a search engine for search and facets.

---

## 10. Facets That Depend on Category

Cars and bikes and tractors have different attributes. A bike has engine size and no seating capacity. A fixed list of facets for everything gives odd empty filters.

- **Store attributes flexibly:** keep attributes as name and value pairs or in a flattened field so new attributes need no schema change.
- **Choose facets by category:** a configuration table lists which facets to show for each category.
- **Pick facets from results:** some sites show the attributes most common in the current results.

Name and value pairs need nested aggregations so that a filter on engine size 150 cc does not match a different attribute that happens to be 150.

---

## 11. Range Facets Done Well

Price and year and mileage need ranges. Badly chosen ranges hide most of the data in one bucket.

- **Pick buckets from the data:** look at the price distribution and choose edges so each bucket holds a reasonable share of listings.
- **Adapt to the query:** buses and hatchbacks have very different price spreads. A stats aggregation gives the minimum and maximum for the current results so buckets can follow them.
- **Offer a slider:** a histogram aggregation draws a small bar chart above the slider so buyers see where most cars sit.

---

## 12. Design and Usability

Good facets are as much about the screen as the backend.

- **Order values by count** or by a natural order for sizes and years.
- **Show the top values first** with a show more link.
- **Handle zero counts:** hide options with no results or show them greyed out so users know why.
- **Show selections as chips** above results with an easy way to remove each.
- **Keep selections in the URL** so pages can be shared and the back button works.
- **Range sliders with a small histogram** show where most prices sit.

Search engines crawl facet URLs too. Every combination of filters can create a new URL and crawlers can get lost in millions of near duplicate pages. Let only a few useful combinations such as used diesel cars in Ludhiana be indexed and mark the rest as not to be indexed.

Measure facet use. Track which facets people open and which values they pick and how often a facet click leads to a contact with the seller. Move popular facets up and drop facets nobody uses. Some sites reorder facets per category automatically from this data.

---

## 13. A Worked Example

The Ludhiana marketplace has 300,000 active listings and eight facets. It moves search and facets to Elasticsearch with listings synced from its PostgreSQL database.

> 💡 **Dry Run**
> 
> - **Before:** eight GROUP BY queries at about 300 ms each make about 2.4 seconds of database time per page.
> - **After:** one search request returns results and all eight facets in about 60 ms.
> - **Multi select:** ticking Maruti and Hyundai now shows cars of either brand and Tata still shows 330 so buyers can add it.
> - **Correct counts:** with diesel and 3 to 5 lakh selected the result header says 1,040 and the ticked brands add up to it with Maruti at 600 and Hyundai at 440.
> - **High cardinality model facet:** shows the top 15 models with a search box for the remaining 1,800.
> - **Caching:** facet requests for the ten busiest city landing pages are cached for 60 seconds which removes about a third of facet work.
> - **Sync delay:** a new listing appears in search within about two seconds of being saved.

| Measure | SQL GROUP BY | Search Engine Aggregations |
|---|---|---|
| Facet time per page | About 2.4 seconds | About 60 ms |
| Second brand selectable | No because counts dropped to zero | Yes |
| Two brands ticked | Zero results | Either brand |
| Requests per page | Nine | One |

---

## 14. Common Mistakes

Faceted search problems are easy for users to spot.

- **AND within a facet:** ticking two brands returns nothing.
- **Counts that include the facet's own selection:** other options fall to zero and cannot be added.
- **Faceting analysed text:** brand names split into tokens and counts make no sense.
- **Every facet on every page:** slow searches for filters nobody opens.
- **Huge facets shown in full:** a list of thousands of models nobody can scan.
- **Letting crawlers index every combination:** millions of thin duplicate pages.

---

## 15. Questions Interviewers Ask

Faceted search comes up in designs for e-commerce and classifieds and job portals. These answers cover the usual follow ups.

- **What is a facet?** An attribute filter that shows a count of matching results for each option.
- **How are facet counts computed?** Aggregations scan doc values of matching documents on each shard and merge the counts.
- **How do you handle multi select?** Use OR inside one facet and use AND between facets. Count each facet without its own selection.
- **Why not compute facets in SQL?** One grouped query per facet gets slow on large catalogues and correct multi select counts multiply queries.
- **Are facet counts exact?** Small facets are. Top values on sharded indexes and distinct counts can be approximate.
- **How do you keep facets fast?** Keyword fields with doc values and fewer facets per page and caching of popular requests.

> **Golden Rule**
> 
> Let users combine options inside a facet with OR and across facets with AND. Count each facet with every filter except its own so users can always see what else is available.

---

## 16. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Facet | A filter with live counts per option |
| Types | Terms and range and histogram and hierarchy and geo |
| Computing | Aggregations over doc values per shard |
| Fields | Keyword or numeric and never analysed text |
| Within a facet | OR |
| Across facets | AND |
| Counts | All other selections apply and the facet's own does not |
| Elasticsearch | Post filter plus filtered aggregations |
| Accuracy | Top values and distinct counts can be estimates |
| Speed | Fewer facets and caching and top values first |
| SEO | Index only useful combinations |
