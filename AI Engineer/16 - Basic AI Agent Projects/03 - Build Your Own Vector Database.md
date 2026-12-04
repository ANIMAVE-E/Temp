# Build Your Own Vector Database

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-vector-database

A regular database finds rows that match exactly a name an ID an email address. A vector database finds rows that are similar even when nothing about them matches exactly.

That single difference is what makes semantic search recommendations and RAG retrieval possible. Underneath tools like FAISS Qdrant and Chroma are all solving the same handful of problems: store a vector with its metadata find the closest ones to a query and filter along the way.

This project builds a small real vector database that does all of that entirely in plain code so you can see exactly what those bigger tools are doing underneath.

By the end you will have a working class that adds deletes searches and filters plus an inverted index a batch importer a command-line tool and a full test suite around all of it.

![A vector is added to a store along with its metadata. A query vector is compared against every stored vector and the closest matches are returned](images/build-your-own-vector-database/1786044580055-682939611.png)

*What a vector database actually does: store compare return the closest matches.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A support search tool stores every help article in a regular database keyed by title. A user types "how do I get my money back" and the search returns nothing because no article title contains those exact words.
> 
> The article that actually answers the question is titled "Refund Policy." A regular database has no way to know those two phrases mean roughly the same thing.
> 
> A vector database fixes this by comparing meaning instead of exact text. Turn both the search query and every article into vectors and "how do I get my money back" lands close to "Refund Policy" in vector space even though the two share no words at all.

This exact gap shows up everywhere search matters: product catalogs documentation support tickets even code search inside an editor.

A vector database is the piece of infrastructure that closes that gap. It stores vectors instead of rows compares by similarity instead of exact match and returns the closest results instead of only the exact one.

This project builds a small real vector database that does exactly that in plain code readable start to finish so the bigger tools stop feeling like magic.

---

## 2. Core Concepts

Every vector database from a hobby script to a global search engine is really just three moves: store compare filter. This section names each piece before any code gets written.

- Vector: a list of numbers representing something a sentence an image a product. This project treats the numbers as already given however they were produced.
- Similarity: a score for how close two vectors are. This project uses cosine similarity throughout.
- Metadata: extra fields stored alongside a vector like a category or an owner used to filter results before scoring.
- Index: a structure that avoids comparing a query against every single stored vector once there are millions of them.
- Embedding dimension: how many numbers make up each vector. Every vector in a database must share the same dimension.
- Top-k: how many of the closest matches to return sorted by similarity score.
- Exact vs approximate search: exact search checks every candidate and always finds the true closest matches. Approximate search trades a little accuracy for a lot of speed at scale.

Vector and similarity do the heavy lifting. Metadata and index exist to make that heavy lifting fast and precise at real-world scale.

### 2.1 Measuring similarity

Cosine similarity looks at the angle between two vectors not their length. Two vectors pointing in almost the same direction score close to 1 even if one is much longer than the other.

That property matters for text embeddings especially where vector length often reflects nothing more meaningful than how the underlying model happened to scale its output.

![Two vectors are compared by the angle between them that produces a cosine similarity score between -1 and 1](images/build-your-own-vector-database/1786044582915-307269126.png)

*Cosine similarity cares about direction not length.*

### 2.2 Why an index matters at scale

Comparing a query against every stored vector one at a time is called a brute-force or flat scan. It is exact and for a few thousand vectors it is fast enough that nobody notices.

Past a few million vectors that same scan starts taking real time. An index narrows down which vectors are even worth comparing trading a small amount of exactness for a large amount of speed.

![A query vector either triggers a brute force scan of every stored vector that is slow past millions of rows or is narrowed down first by an index that stays fast at the same scale](images/build-your-own-vector-database/1786044585149-414961760.png)

*Brute force stays exact. An index stays fast. Real systems often need both.*

**python**

```python
# Cosine similarity between two vectors, computed from scratch.
def cosine_similarity(a, b):
    dot = sum(x * y for x, y in zip(a, b))          # how much the vectors point the same way
    norm_a = sum(x * x for x in a) ** 0.5            # length of vector a
    norm_b = sum(y * y for y in b) ** 0.5            # length of vector b
    return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0


if __name__ == "__main__":
    a = [1.0, 2.0, 3.0]
    b = [2.0, 3.0, 4.0]
    c = [-1.0, -2.0, -3.0]  # points the exact opposite way from a

    print(f"a vs b: {cosine_similarity(a, b):.3f}")
    print(f"a vs a: {cosine_similarity(a, a):.3f}")
    print(f"a vs c: {cosine_similarity(a, c):.3f}")

# Output:
# a vs b: 0.993
# a vs a: 1.000
# a vs c: -1.000

```

**java**

```java
// Cosine similarity between two vectors, computed from scratch.
public class CosineSimilarity {
    static double cosineSimilarity(double[] a, double[] b) {
        double dot = 0, normA = 0, normB = 0;
        for (int i = 0; i < a.length; i++) {
            dot += a[i] * b[i];       // how much the vectors point the same way
            normA += a[i] * a[i];
            normB += b[i] * b[i];
        }
        normA = Math.sqrt(normA);      // length of vector a
        normB = Math.sqrt(normB);      // length of vector b
        return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
    }

    public static void main(String[] args) {
        double[] a = {1.0, 2.0, 3.0};
        double[] b = {2.0, 3.0, 4.0};
        double[] c = {-1.0, -2.0, -3.0}; // points the exact opposite way from a

        System.out.printf("a vs b: %.3f%n", cosineSimilarity(a, b));
        System.out.printf("a vs a: %.3f%n", cosineSimilarity(a, a));
        System.out.printf("a vs c: %.3f%n", cosineSimilarity(a, c));
    }
}

// Output:
// a vs b: 0.993
// a vs a: 1.000
// a vs c: -1.000

```

**cpp**

```cpp
// Cosine similarity between two vectors, computed from scratch.
#include <iostream>
#include <vector>
#include <cmath>
#include <cstdio>
using namespace std;

double cosineSimilarity(const vector<double>& a, const vector<double>& b) {
    double dot = 0, normA = 0, normB = 0;
    for (size_t i = 0; i < a.size(); i++) {
        dot += a[i] * b[i];   // how much the vectors point the same way
        normA += a[i] * a[i];
        normB += b[i] * b[i];
    }
    normA = sqrt(normA);       // length of vector a
    normB = sqrt(normB);       // length of vector b
    return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
}

int main() {
    vector<double> a = {1.0, 2.0, 3.0};
    vector<double> b = {2.0, 3.0, 4.0};
    vector<double> c = {-1.0, -2.0, -3.0}; // points the exact opposite way from a

    printf("a vs b: %.3f\n", cosineSimilarity(a, b));
    printf("a vs a: %.3f\n", cosineSimilarity(a, a));
    printf("a vs c: %.3f\n", cosineSimilarity(a, c));
    return 0;
}

// Output:
// a vs b: 0.993
// a vs a: 1.000
// a vs c: -1.000

```

---

## 3. How It Works

### 3.1 Adding and searching step by step

> 💡 **Step-by-step workflow**
> 
> - Store every vector with an ID and its metadata.
> - When a query comes in apply any metadata filters first narrowing down which vectors even need to be checked.
> - Score every remaining vector against the query using cosine similarity.
> - Sort by score and return the top matches.

![A vector is stored with its ID and metadata metadata filters are applied first the remaining vectors are scored sorted by similarity and the top K results are returned](images/build-your-own-vector-database/1786044588265-448436539.png)

*The four steps behind every search in order.*

### 3.2 Filtering before scoring

![A query vector arrives with a metadata filter. Only vectors matching that filter are scored against the query and the top matches are returned](images/build-your-own-vector-database/1786044590250-60771953.png)

*Filtering first means scoring only the vectors that could actually qualify.*

Every add call stores a vector next to its id and whatever metadata came with it. Nothing gets scored yet storing is cheap and search is where the real cost lives.

A search request carries a query vector how many results to return and optionally a metadata filter. The filter runs first so a record that could never qualify is never even compared against the query.

Scoring itself is just cosine similarity run once per surviving candidate. Sorting those scores and keeping the top few is the last step.

None of this changes conceptually as the database grows. What changes is how the filtering and comparison steps get implemented from a linear scan to an index.

**python**

```python
# A minimal add-and-search demo: no delete, no filters, just the core loop.
def cosine_similarity(a, b):
    dot = sum(x * y for x, y in zip(a, b))
    norm_a = sum(x * x for x in a) ** 0.5
    norm_b = sum(y * y for y in b) ** 0.5
    return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0


def add(store, id, vector):
    store[id] = vector  # store keeps id -> vector, nothing fancier yet


def search(store, query, top_k=2):
    scored = [(cosine_similarity(query, v), id) for id, v in store.items()]
    scored.sort(reverse=True)  # highest similarity first
    return [(id, round(score, 3)) for score, id in scored[:top_k]]


if __name__ == "__main__":
    store = {}
    add(store, "apple", [1.0, 0.1, 0.0])
    add(store, "orange", [0.9, 0.2, 0.0])
    add(store, "car", [0.0, 0.1, 1.0])

    results = search(store, [1.0, 0.0, 0.0], top_k=2)
    for id, score in results:
        print(f"{id}: {score:.3f}")

# Output:
# apple: 0.995
# orange: 0.976

```

**java**

```java
// A minimal add-and-search demo: no delete, no filters, just the core loop.
import java.util.*;

public class BasicAddSearch {
    static double cosineSimilarity(double[] a, double[] b) {
        double dot = 0, normA = 0, normB = 0;
        for (int i = 0; i < a.length; i++) {
            dot += a[i] * b[i];
            normA += a[i] * a[i];
            normB += b[i] * b[i];
        }
        normA = Math.sqrt(normA);
        normB = Math.sqrt(normB);
        return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
    }

    static void add(LinkedHashMap<String, double[]> store, String id, double[] vector) {
        store.put(id, vector); // store keeps id -> vector, nothing fancier yet
    }

    static List<Map.Entry<String, Double>> search(LinkedHashMap<String, double[]> store, double[] query, int topK) {
        List<Map.Entry<String, Double>> scored = new ArrayList<>();
        for (Map.Entry<String, double[]> e : store.entrySet()) {
            scored.add(new AbstractMap.SimpleEntry<>(e.getKey(), cosineSimilarity(query, e.getValue())));
        }
        scored.sort((x, y) -> Double.compare(y.getValue(), x.getValue())); // highest similarity first
        return scored.subList(0, Math.min(topK, scored.size()));
    }

    public static void main(String[] args) {
        LinkedHashMap<String, double[]> store = new LinkedHashMap<>();
        add(store, "apple", new double[]{1.0, 0.1, 0.0});
        add(store, "orange", new double[]{0.9, 0.2, 0.0});
        add(store, "car", new double[]{0.0, 0.1, 1.0});

        List<Map.Entry<String, Double>> results = search(store, new double[]{1.0, 0.0, 0.0}, 2);
        for (Map.Entry<String, Double> r : results) {
            System.out.printf("%s: %.3f%n", r.getKey(), r.getValue());
        }
    }
}

// Output:
// apple: 0.995
// orange: 0.976

```

**cpp**

```cpp
// A minimal add-and-search demo: no delete, no filters, just the core loop.
#include <iostream>
#include <vector>
#include <map>
#include <algorithm>
#include <cmath>
#include <cstdio>
using namespace std;

double cosineSimilarity(const vector<double>& a, const vector<double>& b) {
    double dot = 0, normA = 0, normB = 0;
    for (size_t i = 0; i < a.size(); i++) {
        dot += a[i] * b[i];
        normA += a[i] * a[i];
        normB += b[i] * b[i];
    }
    normA = sqrt(normA);
    normB = sqrt(normB);
    return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
}

void add(vector<pair<string, vector<double>>>& store, string id, vector<double> vec) {
    store.push_back({id, vec}); // store keeps id -> vector, nothing fancier yet
}

vector<pair<string, double>> search(vector<pair<string, vector<double>>>& store, const vector<double>& query, int topK) {
    vector<pair<string, double>> scored;
    for (auto& entry : store) {
        scored.push_back({entry.first, cosineSimilarity(query, entry.second)});
    }
    sort(scored.begin(), scored.end(), [](auto& x, auto& y) { return x.second > y.second; }); // highest similarity first
    if ((int)scored.size() > topK) scored.resize(topK);
    return scored;
}

int main() {
    vector<pair<string, vector<double>>> store;
    add(store, "apple", {1.0, 0.1, 0.0});
    add(store, "orange", {0.9, 0.2, 0.0});
    add(store, "car", {0.0, 0.1, 1.0});

    auto results = search(store, {1.0, 0.0, 0.0}, 2);
    for (auto& r : results) {
        printf("%s: %.3f\n", r.first.c_str(), r.second);
    }
    return 0;
}

// Output:
// apple: 0.995
// orange: 0.976

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A client app calls a vector database API that uses an in-memory index for search and persistent storage for durability with the client never touching either directly](images/build-your-own-vector-database/1786044593733-299018645.png)

*The full pipeline from client call to storage.*

### 4.2 Validating vectors before storing them

![An incoming vector is checked against the expected dimension. A match gets stored a mismatch is rejected and logged as a warning](images/build-your-own-vector-database/1786044596065-326336153.png)

*Catching a bad vector at the front door before it ever reaches search.*

A real vector database is not just the search function it is everything wrapped around it: an API layer client code calls an index that speeds up search and storage that survives a restart.

The API layer is the only thing client code should ever touch directly. That boundary is what makes it possible to swap a plain in-memory index for FAISS or a hosted service like Qdrant later without touching a single call site.

Storage matters just as much as the index. An index that only lives in memory loses everything the moment the process restarts that is fine for a demo and unacceptable for production.

Before any of that though every incoming vector needs to be checked. A vector with the wrong number of dimensions breaks cosine similarity outright so validation belongs at the front door not buried inside search.

**python**

```python
# Validate a vector's dimension before it is ever stored.
class DimensionError(Exception):
    pass


def validate_vector(vector, expected_dim):
    if len(vector) != expected_dim:
        raise DimensionError(
            f"expected {expected_dim} dimensions, got {len(vector)}"
        )
    return True


if __name__ == "__main__":
    expected_dim = 3

    good = [0.1, 0.2, 0.3]
    print("good vector valid:", validate_vector(good, expected_dim))

    bad = [0.1, 0.2]
    try:
        validate_vector(bad, expected_dim)
    except DimensionError as e:
        print("rejected bad vector:", e)

# Output:
# good vector valid: True
# rejected bad vector: expected 3 dimensions, got 2

```

**java**

```java
// Validate a vector's dimension before it is ever stored.
public class ValidateDimension {
    static class DimensionError extends RuntimeException {
        DimensionError(String msg) { super(msg); }
    }

    static boolean validateVector(double[] vector, int expectedDim) {
        if (vector.length != expectedDim) {
            throw new DimensionError("expected " + expectedDim + " dimensions, got " + vector.length);
        }
        return true;
    }

    public static void main(String[] args) {
        int expectedDim = 3;

        double[] good = {0.1, 0.2, 0.3};
        System.out.println("good vector valid: " + validateVector(good, expectedDim));

        double[] bad = {0.1, 0.2};
        try {
            validateVector(bad, expectedDim);
        } catch (DimensionError e) {
            System.out.println("rejected bad vector: " + e.getMessage());
        }
    }
}

// Output:
// good vector valid: true
// rejected bad vector: expected 3 dimensions, got 2

```

**cpp**

```cpp
// Validate a vector's dimension before it is ever stored.
#include <iostream>
#include <vector>
#include <stdexcept>
using namespace std;

bool validateVector(const vector<double>& vec, int expectedDim) {
    if ((int)vec.size() != expectedDim) {
        throw invalid_argument(
            "expected " + to_string(expectedDim) + " dimensions, got " + to_string(vec.size())
        );
    }
    return true;
}

int main() {
    int expectedDim = 3;

    vector<double> good = {0.1, 0.2, 0.3};
    cout << "good vector valid: " << (validateVector(good, expectedDim) ? "true" : "false") << endl;

    vector<double> bad = {0.1, 0.2};
    try {
        validateVector(bad, expectedDim);
    } catch (const invalid_argument& e) {
        cout << "rejected bad vector: " << e.what() << endl;
    }
    return 0;
}

// Output:
// good vector valid: true
// rejected bad vector: expected 3 dimensions, got 2

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> An e-commerce site embeds every product description into a vector once at catalog import time. When a shopper views a product the site searches for the nearest vectors to that product's own vector and shows them as "customers also liked."
> 
> No manual curation no hand-written rules about which products go together. The recommendation is just whichever products embed closest in vector space refreshed automatically whenever the catalog changes.

Take three tiny three-dimensional vectors: doc1 at [1.0 0.0 0.0] doc2 at [0.9 0.1 0.0] and doc3 at [0.0 1.0 0.0]. A query vector of [1.0 0.0 0.0] is the target.

doc1 scores a perfect 1.000 since it points in exactly the same direction as the query. doc2 scores 0.994 close but not identical since it leans very slightly toward the second dimension.

doc3 scores 0.000. It points in a completely different direction from the query at a right angle that is exactly what a cosine similarity of zero means.

Sorting those three scores and keeping the top two returns doc1 then doc2 exactly the two vectors that actually resemble the query. doc3 is correctly left out.

---

## 6. Code Implementation

The class below is the foundation everything else in this section builds on: add a vector delete it later and search by similarity. Every example on this page is shown exactly as tested with the real output underneath.

**python**

```python
# The core class: add, delete, and search, with metadata stored per record.
class SimpleVectorDB:
    def __init__(self):
        self.records = {}  # id -> {"vector": [...], "metadata": {...}}

    def add(self, id, vector, metadata=None):
        self.records[id] = {"vector": vector, "metadata": metadata or {}}

    def delete(self, id):
        self.records.pop(id, None)  # does nothing if the id was never added

    def _cosine_similarity(self, a, b):
        dot = sum(x * y for x, y in zip(a, b))
        norm_a = sum(x * x for x in a) ** 0.5
        norm_b = sum(y * y for y in b) ** 0.5
        return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0

    def search(self, query_vector, top_k=3):
        scored = [
            (self._cosine_similarity(query_vector, r["vector"]), id)
            for id, r in self.records.items()
        ]
        scored.sort(reverse=True)  # highest similarity first
        return [(id, round(score, 3)) for score, id in scored[:top_k]]


if __name__ == "__main__":
    db = SimpleVectorDB()
    db.add("doc1", [1.0, 0.0, 0.0], {"category": "fruit"})
    db.add("doc2", [0.9, 0.1, 0.0], {"category": "fruit"})
    db.add("doc3", [0.0, 1.0, 0.0], {"category": "animal"})

    for id, score in db.search([1.0, 0.0, 0.0], top_k=2):
        print(f"{id}: {score:.3f}")

    db.delete("doc1")
    print("after delete:", list(db.records.keys()))

# Output:
# doc1: 1.000
# doc2: 0.994
# after delete: ['doc2', 'doc3']

```

**java**

```java
// The core class: add, delete, and search, with metadata stored per record.
import java.util.*;

public class SimpleVectorDB {
    static class Record {
        double[] vector;
        Map<String, String> metadata;
        Record(double[] vector, Map<String, String> metadata) { this.vector = vector; this.metadata = metadata; }
    }

    static class DB {
        LinkedHashMap<String, Record> records = new LinkedHashMap<>();

        void add(String id, double[] vector, Map<String, String> metadata) {
            records.put(id, new Record(vector, metadata == null ? new HashMap<>() : metadata));
        }

        void delete(String id) {
            records.remove(id); // does nothing if the id was never added
        }

        double cosineSimilarity(double[] a, double[] b) {
            double dot = 0, normA = 0, normB = 0;
            for (int i = 0; i < a.length; i++) {
                dot += a[i] * b[i];
                normA += a[i] * a[i];
                normB += b[i] * b[i];
            }
            normA = Math.sqrt(normA);
            normB = Math.sqrt(normB);
            return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
        }

        List<Map.Entry<String, Double>> search(double[] query, int topK) {
            List<Map.Entry<String, Double>> scored = new ArrayList<>();
            for (Map.Entry<String, Record> e : records.entrySet()) {
                scored.add(new AbstractMap.SimpleEntry<>(e.getKey(), cosineSimilarity(query, e.getValue().vector)));
            }
            scored.sort((x, y) -> Double.compare(y.getValue(), x.getValue())); // highest similarity first
            return scored.subList(0, Math.min(topK, scored.size()));
        }
    }

    public static void main(String[] args) {
        DB db = new DB();
        db.add("doc1", new double[]{1.0, 0.0, 0.0}, Map.of("category", "fruit"));
        db.add("doc2", new double[]{0.9, 0.1, 0.0}, Map.of("category", "fruit"));
        db.add("doc3", new double[]{0.0, 1.0, 0.0}, Map.of("category", "animal"));

        for (Map.Entry<String, Double> r : db.search(new double[]{1.0, 0.0, 0.0}, 2)) {
            System.out.printf("%s: %.3f%n", r.getKey(), r.getValue());
        }

        db.delete("doc1");
        System.out.println("after delete: " + db.records.keySet());
    }
}

// Output:
// doc1: 1.000
// doc2: 0.994
// after delete: [doc2, doc3]

```

**cpp**

```cpp
// The core class: add, delete, and search, with metadata stored per record.
#include <iostream>
#include <vector>
#include <map>
#include <algorithm>
#include <cmath>
#include <cstdio>
using namespace std;

struct Record {
    vector<double> vector_;
    map<string, string> metadata;
};

class SimpleVectorDB {
public:
    map<string, Record> records; // ordered by id

    void add(const string& id, vector<double> vec, map<string, string> metadata) {
        records[id] = {vec, metadata};
    }

    void del(const string& id) {
        records.erase(id); // does nothing if the id was never added
    }

    double cosineSimilarity(const vector<double>& a, const vector<double>& b) {
        double dot = 0, normA = 0, normB = 0;
        for (size_t i = 0; i < a.size(); i++) {
            dot += a[i] * b[i];
            normA += a[i] * a[i];
            normB += b[i] * b[i];
        }
        normA = sqrt(normA);
        normB = sqrt(normB);
        return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
    }

    vector<pair<string, double>> search(const vector<double>& query, int topK) {
        vector<pair<string, double>> scored;
        for (auto& [id, r] : records) {
            scored.push_back({id, cosineSimilarity(query, r.vector_)});
        }
        sort(scored.begin(), scored.end(), [](auto& x, auto& y) { return x.second > y.second; });
        if ((int)scored.size() > topK) scored.resize(topK);
        return scored;
    }
};

int main() {
    SimpleVectorDB db;
    db.add("doc1", {1.0, 0.0, 0.0}, {{"category", "fruit"}});
    db.add("doc2", {0.9, 0.1, 0.0}, {{"category", "fruit"}});
    db.add("doc3", {0.0, 1.0, 0.0}, {{"category", "animal"}});

    for (auto& [id, score] : db.search({1.0, 0.0, 0.0}, 2)) {
        printf("%s: %.3f\n", id.c_str(), score);
    }

    db.del("doc1");
    cout << "after delete: [";
    bool first = true;
    for (auto& [id, r] : db.records) { cout << (first ? "" : ", ") << id; first = false; }
    cout << "]" << endl;
    return 0;
}

// Output:
// doc1: 1.000
// doc2: 0.994
// after delete: [doc2, doc3]

```

Deleting doc1 leaves doc2 and doc3 behind in that order exactly as expected for an id that already existed. The search itself never changes: it always sorts by cosine similarity and returns the closest matches first.

A metadata filter narrows the candidates down before any scoring happens. The version below adds that filter parameter directly to search.

**python**

```python
# Filtered search: apply metadata filters before scoring, not after.
class SimpleVectorDB:
    def __init__(self):
        self.records = {}

    def add(self, id, vector, metadata=None):
        self.records[id] = {"vector": vector, "metadata": metadata or {}}

    def _cosine_similarity(self, a, b):
        dot = sum(x * y for x, y in zip(a, b))
        norm_a = sum(x * x for x in a) ** 0.5
        norm_b = sum(y * y for y in b) ** 0.5
        return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0

    def search(self, query_vector, top_k=3, filters=None):
        candidates = self.records.items()
        if filters:
            # A record is only scored once it passes every filter, so vectors
            # that could never qualify are never even compared.
            candidates = [
                (id, r) for id, r in candidates
                if all(r["metadata"].get(k) == v for k, v in filters.items())
            ]
        scored = [(self._cosine_similarity(query_vector, r["vector"]), id) for id, r in candidates]
        scored.sort(reverse=True)
        return [(id, round(score, 3)) for score, id in scored[:top_k]]


if __name__ == "__main__":
    db = SimpleVectorDB()
    db.add("doc1", [1.0, 0.0, 0.0], {"category": "fruit"})
    db.add("doc2", [0.9, 0.1, 0.0], {"category": "fruit"})
    db.add("doc3", [0.0, 1.0, 0.0], {"category": "animal"})

    filtered = db.search([1.0, 0.0, 0.0], top_k=2, filters={"category": "animal"})
    for id, score in filtered:
        print(f"{id}: {score:.3f}")

# Output:
# doc3: 0.000

```

**java**

```java
// Filtered search: apply metadata filters before scoring, not after.
import java.util.*;

public class FilteredSearch {
    static class Record {
        double[] vector;
        Map<String, String> metadata;
        Record(double[] vector, Map<String, String> metadata) { this.vector = vector; this.metadata = metadata; }
    }

    static class DB {
        LinkedHashMap<String, Record> records = new LinkedHashMap<>();

        void add(String id, double[] vector, Map<String, String> metadata) {
            records.put(id, new Record(vector, metadata == null ? new HashMap<>() : metadata));
        }

        double cosineSimilarity(double[] a, double[] b) {
            double dot = 0, normA = 0, normB = 0;
            for (int i = 0; i < a.length; i++) {
                dot += a[i] * b[i];
                normA += a[i] * a[i];
                normB += b[i] * b[i];
            }
            normA = Math.sqrt(normA);
            normB = Math.sqrt(normB);
            return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
        }

        List<Map.Entry<String, Double>> search(double[] query, int topK, Map<String, String> filters) {
            List<Map.Entry<String, Record>> candidates = new ArrayList<>();
            for (Map.Entry<String, Record> e : records.entrySet()) {
                boolean matches = true;
                if (filters != null) {
                    // A record is only scored once it passes every filter.
                    for (Map.Entry<String, String> f : filters.entrySet()) {
                        if (!f.getValue().equals(e.getValue().metadata.get(f.getKey()))) { matches = false; break; }
                    }
                }
                if (matches) candidates.add(e);
            }
            List<Map.Entry<String, Double>> scored = new ArrayList<>();
            for (Map.Entry<String, Record> e : candidates) {
                scored.add(new AbstractMap.SimpleEntry<>(e.getKey(), cosineSimilarity(query, e.getValue().vector)));
            }
            scored.sort((x, y) -> Double.compare(y.getValue(), x.getValue()));
            return scored.subList(0, Math.min(topK, scored.size()));
        }
    }

    public static void main(String[] args) {
        DB db = new DB();
        db.add("doc1", new double[]{1.0, 0.0, 0.0}, Map.of("category", "fruit"));
        db.add("doc2", new double[]{0.9, 0.1, 0.0}, Map.of("category", "fruit"));
        db.add("doc3", new double[]{0.0, 1.0, 0.0}, Map.of("category", "animal"));

        for (Map.Entry<String, Double> r : db.search(new double[]{1.0, 0.0, 0.0}, 2, Map.of("category", "animal"))) {
            System.out.printf("%s: %.3f%n", r.getKey(), r.getValue());
        }
    }
}

// Output:
// doc3: 0.000

```

**cpp**

```cpp
// Filtered search: apply metadata filters before scoring, not after.
#include <iostream>
#include <vector>
#include <map>
#include <algorithm>
#include <cmath>
#include <cstdio>
using namespace std;

struct Record {
    vector<double> vector_;
    map<string, string> metadata;
};

class SimpleVectorDB {
public:
    map<string, Record> records;

    void add(const string& id, vector<double> vec, map<string, string> metadata) {
        records[id] = {vec, metadata};
    }

    double cosineSimilarity(const vector<double>& a, const vector<double>& b) {
        double dot = 0, normA = 0, normB = 0;
        for (size_t i = 0; i < a.size(); i++) {
            dot += a[i] * b[i];
            normA += a[i] * a[i];
            normB += b[i] * b[i];
        }
        normA = sqrt(normA);
        normB = sqrt(normB);
        return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
    }

    vector<pair<string, double>> search(const vector<double>& query, int topK, map<string, string> filters) {
        vector<pair<string, Record>> candidates;
        for (auto& [id, r] : records) {
            bool matches = true;
            // A record is only scored once it passes every filter.
            for (auto& [k, v] : filters) {
                auto it = r.metadata.find(k);
                if (it == r.metadata.end() || it->second != v) { matches = false; break; }
            }
            if (matches) candidates.push_back({id, r});
        }
        vector<pair<string, double>> scored;
        for (auto& [id, r] : candidates) scored.push_back({id, cosineSimilarity(query, r.vector_)});
        sort(scored.begin(), scored.end(), [](auto& x, auto& y) { return x.second > y.second; });
        if ((int)scored.size() > topK) scored.resize(topK);
        return scored;
    }
};

int main() {
    SimpleVectorDB db;
    db.add("doc1", {1.0, 0.0, 0.0}, {{"category", "fruit"}});
    db.add("doc2", {0.9, 0.1, 0.0}, {{"category", "fruit"}});
    db.add("doc3", {0.0, 1.0, 0.0}, {{"category", "animal"}});

    for (auto& [id, score] : db.search({1.0, 0.0, 0.0}, 2, {{"category", "animal"}})) {
        printf("%s: %.3f\n", id.c_str(), score);
    }
    return 0;
}

// Output:
// doc3: 0.000

```

Filtering to only the animal category leaves exactly one candidate doc3 so its similarity score against a fruit-shaped query is honestly low. That is not a bug it is the whole point of filtering before scoring.

### 6.1 Going further: an inverted index for metadata filters

The filter above still checks every single record's metadata by hand one at a time. An inverted index flips that around: it maps each field and value straight to the ids that have it so a lookup replaces a scan.

![A record added with metadata updates an inverted index entry mapping a field-equals-value key to a set of matching ids](images/build-your-own-vector-database/1786044597953-811515667.png)

*The index remembers which ids match a field and value so search never has to ask every record.*

**python**

```python
# An inverted index for metadata: category -> set of ids, so filtering does
# not need to scan every record on every search.
class IndexedVectorDB:
    def __init__(self):
        self.records = {}
        self.index = {}  # (field, value) -> set of ids

    def add(self, id, vector, metadata=None):
        metadata = metadata or {}
        self.records[id] = {"vector": vector, "metadata": metadata}
        for field, value in metadata.items():
            self.index.setdefault((field, value), set()).add(id)

    def _cosine_similarity(self, a, b):
        dot = sum(x * y for x, y in zip(a, b))
        norm_a = sum(x * x for x in a) ** 0.5
        norm_b = sum(y * y for y in b) ** 0.5
        return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0

    def search(self, query_vector, top_k=3, field=None, value=None):
        if field is not None:
            # Look the matching ids up directly instead of scanning every record.
            ids = self.index.get((field, value), set())
        else:
            ids = self.records.keys()
        scored = [(self._cosine_similarity(query_vector, self.records[id]["vector"]), id) for id in ids]
        scored.sort(reverse=True)
        return [(id, round(score, 3)) for score, id in scored[:top_k]]


if __name__ == "__main__":
    db = IndexedVectorDB()
    db.add("doc1", [1.0, 0.0, 0.0], {"category": "fruit"})
    db.add("doc2", [0.9, 0.1, 0.0], {"category": "fruit"})
    db.add("doc3", [0.0, 1.0, 0.0], {"category": "animal"})

    print("index keys:", sorted(db.index.keys()))
    for id, score in db.search([1.0, 0.0, 0.0], top_k=2, field="category", value="fruit"):
        print(f"{id}: {score:.3f}")

# Output:
# index keys: [('category', 'animal'), ('category', 'fruit')]
# doc1: 1.000
# doc2: 0.994

```

**java**

```java
// An inverted index for metadata: category -> set of ids, so filtering does
// not need to scan every record on every search.
import java.util.*;

public class InvertedIndexDB {
    static class Record {
        double[] vector;
        Map<String, String> metadata;
        Record(double[] vector, Map<String, String> metadata) { this.vector = vector; this.metadata = metadata; }
    }

    static class IndexedVectorDB {
        LinkedHashMap<String, Record> records = new LinkedHashMap<>();
        Map<String, Set<String>> index = new TreeMap<>(); // "field=value" -> set of ids

        void add(String id, double[] vector, Map<String, String> metadata) {
            metadata = metadata == null ? new HashMap<>() : metadata;
            records.put(id, new Record(vector, metadata));
            for (Map.Entry<String, String> e : metadata.entrySet()) {
                String key = e.getKey() + "=" + e.getValue();
                index.computeIfAbsent(key, k -> new TreeSet<>()).add(id);
            }
        }

        double cosineSimilarity(double[] a, double[] b) {
            double dot = 0, normA = 0, normB = 0;
            for (int i = 0; i < a.length; i++) {
                dot += a[i] * b[i];
                normA += a[i] * a[i];
                normB += b[i] * b[i];
            }
            normA = Math.sqrt(normA);
            normB = Math.sqrt(normB);
            return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
        }

        List<Map.Entry<String, Double>> search(double[] query, int topK, String field, String value) {
            Set<String> ids = field != null ? index.getOrDefault(field + "=" + value, new TreeSet<>()) : records.keySet();
            List<Map.Entry<String, Double>> scored = new ArrayList<>();
            for (String id : ids) {
                scored.add(new AbstractMap.SimpleEntry<>(id, cosineSimilarity(query, records.get(id).vector)));
            }
            scored.sort((x, y) -> Double.compare(y.getValue(), x.getValue()));
            return scored.subList(0, Math.min(topK, scored.size()));
        }
    }

    public static void main(String[] args) {
        IndexedVectorDB db = new IndexedVectorDB();
        db.add("doc1", new double[]{1.0, 0.0, 0.0}, Map.of("category", "fruit"));
        db.add("doc2", new double[]{0.9, 0.1, 0.0}, Map.of("category", "fruit"));
        db.add("doc3", new double[]{0.0, 1.0, 0.0}, Map.of("category", "animal"));

        System.out.println("index keys: " + db.index.keySet());
        for (Map.Entry<String, Double> r : db.search(new double[]{1.0, 0.0, 0.0}, 2, "category", "fruit")) {
            System.out.printf("%s: %.3f%n", r.getKey(), r.getValue());
        }
    }
}

// Output:
// index keys: [category=animal, category=fruit]
// doc1: 1.000
// doc2: 0.994

```

**cpp**

```cpp
// An inverted index for metadata: category -> set of ids, so filtering does
// not need to scan every record on every search.
#include <iostream>
#include <vector>
#include <map>
#include <set>
#include <algorithm>
#include <cmath>
#include <cstdio>
using namespace std;

struct Record {
    vector<double> vector_;
    map<string, string> metadata;
};

class IndexedVectorDB {
public:
    map<string, Record> records;
    map<string, set<string>> index; // "field=value" -> set of ids

    void add(const string& id, vector<double> vec, map<string, string> metadata) {
        records[id] = {vec, metadata};
        for (auto& [field, value] : metadata) {
            index[field + "=" + value].insert(id);
        }
    }

    double cosineSimilarity(const vector<double>& a, const vector<double>& b) {
        double dot = 0, normA = 0, normB = 0;
        for (size_t i = 0; i < a.size(); i++) {
            dot += a[i] * b[i];
            normA += a[i] * a[i];
            normB += b[i] * b[i];
        }
        normA = sqrt(normA);
        normB = sqrt(normB);
        return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
    }

    vector<pair<string, double>> search(const vector<double>& query, int topK, const string& field, const string& value) {
        vector<string> ids;
        if (!field.empty()) {
            auto it = index.find(field + "=" + value);
            if (it != index.end()) ids.assign(it->second.begin(), it->second.end());
        } else {
            for (auto& [id, r] : records) ids.push_back(id);
        }
        vector<pair<string, double>> scored;
        for (auto& id : ids) scored.push_back({id, cosineSimilarity(query, records[id].vector_)});
        sort(scored.begin(), scored.end(), [](auto& x, auto& y) { return x.second > y.second; });
        if ((int)scored.size() > topK) scored.resize(topK);
        return scored;
    }
};

int main() {
    IndexedVectorDB db;
    db.add("doc1", {1.0, 0.0, 0.0}, {{"category", "fruit"}});
    db.add("doc2", {0.9, 0.1, 0.0}, {{"category", "fruit"}});
    db.add("doc3", {0.0, 1.0, 0.0}, {{"category", "animal"}});

    cout << "index keys: [";
    bool first = true;
    for (auto& [key, ids] : db.index) { cout << (first ? "" : ", ") << key; first = false; }
    cout << "]" << endl;

    for (auto& [id, score] : db.search({1.0, 0.0, 0.0}, 2, "category", "fruit")) {
        printf("%s: %.3f\n", id.c_str(), score);
    }
    return 0;
}

// Output:
// index keys: [category=animal, category=fruit]
// doc1: 1.000
// doc2: 0.994

```

Looking up category equals fruit in the index returns doc1 and doc2 immediately with no scan over doc3 at all. That lookup stays fast even as the number of records grows into the millions that is exactly why real vector databases build one.

### 6.2 Batch importing many vectors at once

Calling add() once per vector works fine for a handful of records. Loading an entire dataset that way means paying the same per-call overhead thousands or millions of times over.

**python**

```python
# Batch importing many vectors at once, instead of one add() call per record.
class SimpleVectorDB:
    def __init__(self):
        self.records = {}

    def add(self, id, vector, metadata=None):
        self.records[id] = {"vector": vector, "metadata": metadata or {}}

    def add_batch(self, items):
        # items is a list of (id, vector, metadata) tuples
        count = 0
        for id, vector, metadata in items:
            self.add(id, vector, metadata)
            count += 1
        return count


if __name__ == "__main__":
    db = SimpleVectorDB()
    batch = [
        ("doc1", [1.0, 0.0, 0.0], {"category": "fruit"}),
        ("doc2", [0.9, 0.1, 0.0], {"category": "fruit"}),
        ("doc3", [0.0, 1.0, 0.0], {"category": "animal"}),
    ]
    added = db.add_batch(batch)
    print("added:", added)
    print("total records:", len(db.records))

# Output:
# added: 3
# total records: 3

```

**java**

```java
// Batch importing many vectors at once, instead of one add() call per record.
import java.util.*;

public class BatchImport {
    static class Record {
        double[] vector;
        Map<String, String> metadata;
        Record(double[] vector, Map<String, String> metadata) { this.vector = vector; this.metadata = metadata; }
    }

    static class BatchItem {
        String id; double[] vector; Map<String, String> metadata;
        BatchItem(String id, double[] vector, Map<String, String> metadata) { this.id = id; this.vector = vector; this.metadata = metadata; }
    }

    static class SimpleVectorDB {
        LinkedHashMap<String, Record> records = new LinkedHashMap<>();

        void add(String id, double[] vector, Map<String, String> metadata) {
            records.put(id, new Record(vector, metadata == null ? new HashMap<>() : metadata));
        }

        int addBatch(List<BatchItem> items) {
            int count = 0;
            for (BatchItem item : items) {
                add(item.id, item.vector, item.metadata);
                count++;
            }
            return count;
        }
    }

    public static void main(String[] args) {
        SimpleVectorDB db = new SimpleVectorDB();
        List<BatchItem> batch = List.of(
            new BatchItem("doc1", new double[]{1.0, 0.0, 0.0}, Map.of("category", "fruit")),
            new BatchItem("doc2", new double[]{0.9, 0.1, 0.0}, Map.of("category", "fruit")),
            new BatchItem("doc3", new double[]{0.0, 1.0, 0.0}, Map.of("category", "animal"))
        );
        int added = db.addBatch(batch);
        System.out.println("added: " + added);
        System.out.println("total records: " + db.records.size());
    }
}

// Output:
// added: 3
// total records: 3

```

**cpp**

```cpp
// Batch importing many vectors at once, instead of one add() call per record.
#include <iostream>
#include <vector>
#include <map>
using namespace std;

struct Record {
    vector<double> vector_;
    map<string, string> metadata;
};

struct BatchItem {
    string id;
    vector<double> vector_;
    map<string, string> metadata;
};

class SimpleVectorDB {
public:
    map<string, Record> records;

    void add(const string& id, vector<double> vec, map<string, string> metadata) {
        records[id] = {vec, metadata};
    }

    int addBatch(const vector<BatchItem>& items) {
        int count = 0;
        for (auto& item : items) {
            add(item.id, item.vector_, item.metadata);
            count++;
        }
        return count;
    }
};

int main() {
    SimpleVectorDB db;
    vector<BatchItem> batch = {
        {"doc1", {1.0, 0.0, 0.0}, {{"category", "fruit"}}},
        {"doc2", {0.9, 0.1, 0.0}, {{"category", "fruit"}}},
        {"doc3", {0.0, 1.0, 0.0}, {{"category", "animal"}}},
    };
    int added = db.addBatch(batch);
    cout << "added: " << added << endl;
    cout << "total records: " << db.records.size() << endl;
    return 0;
}

// Output:
// added: 3
// total records: 3

```

add_batch just loops over add() internally but having one entry point for bulk loading makes it the natural place to add things later like validating every vector's dimension before any of them get stored.

### 6.3 A command-line version with argparse

A script that only runs with hardcoded values is fine for a demo but a real tool needs to accept different settings from the command line like how many results to return.

![A batch of vector records is looped over calling add for each one tracking how many records were added until the batch import completes](images/build-your-own-vector-database/1786044600065-473997223.png)

*The same loop that powers a batch import also powers a small command-line tool.*

**python**

```python
# A command-line version: add vectors and search from the terminal.
import argparse


class SimpleVectorDB:
    def __init__(self):
        self.records = {}

    def add(self, id, vector):
        self.records[id] = vector

    def _cosine_similarity(self, a, b):
        dot = sum(x * y for x, y in zip(a, b))
        norm_a = sum(x * x for x in a) ** 0.5
        norm_b = sum(y * y for y in b) ** 0.5
        return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0

    def search(self, query, top_k=2):
        scored = [(self._cosine_similarity(query, v), id) for id, v in self.records.items()]
        scored.sort(reverse=True)
        return [(id, round(score, 3)) for score, id in scored[:top_k]]


def build_parser():
    parser = argparse.ArgumentParser(description="Query a tiny in-memory vector database")
    parser.add_argument("--top-k", type=int, default=2, help="how many matches to return")
    return parser


if __name__ == "__main__":
    args = build_parser().parse_args(["--top-k", "2"])  # simulated CLI args for a repeatable demo

    db = SimpleVectorDB()
    db.add("doc1", [1.0, 0.0, 0.0])
    db.add("doc2", [0.9, 0.1, 0.0])
    db.add("doc3", [0.0, 1.0, 0.0])

    for id, score in db.search([1.0, 0.0, 0.0], top_k=args.top_k):
        print(f"{id}: {score:.3f}")

# Output:
# doc1: 1.000
# doc2: 0.994

```

**java**

```java
// A command-line version: add vectors and search from the terminal.
import java.util.*;

public class CliSearch {
    static class SimpleVectorDB {
        LinkedHashMap<String, double[]> records = new LinkedHashMap<>();

        void add(String id, double[] vector) { records.put(id, vector); }

        double cosineSimilarity(double[] a, double[] b) {
            double dot = 0, normA = 0, normB = 0;
            for (int i = 0; i < a.length; i++) {
                dot += a[i] * b[i];
                normA += a[i] * a[i];
                normB += b[i] * b[i];
            }
            normA = Math.sqrt(normA);
            normB = Math.sqrt(normB);
            return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
        }

        List<Map.Entry<String, Double>> search(double[] query, int topK) {
            List<Map.Entry<String, Double>> scored = new ArrayList<>();
            for (Map.Entry<String, double[]> e : records.entrySet()) {
                scored.add(new AbstractMap.SimpleEntry<>(e.getKey(), cosineSimilarity(query, e.getValue())));
            }
            scored.sort((x, y) -> Double.compare(y.getValue(), x.getValue()));
            return scored.subList(0, Math.min(topK, scored.size()));
        }
    }

    // Parses "--top-k N" out of the argument list, defaulting to 2.
    static int parseTopK(String[] args) {
        for (int i = 0; i < args.length - 1; i++) {
            if (args[i].equals("--top-k")) return Integer.parseInt(args[i + 1]);
        }
        return 2;
    }

    public static void main(String[] args) {
        args = new String[]{"--top-k", "2"}; // simulated CLI args for a repeatable demo
        int topK = parseTopK(args);

        SimpleVectorDB db = new SimpleVectorDB();
        db.add("doc1", new double[]{1.0, 0.0, 0.0});
        db.add("doc2", new double[]{0.9, 0.1, 0.0});
        db.add("doc3", new double[]{0.0, 1.0, 0.0});

        for (Map.Entry<String, Double> r : db.search(new double[]{1.0, 0.0, 0.0}, topK)) {
            System.out.printf("%s: %.3f%n", r.getKey(), r.getValue());
        }
    }
}

// Output:
// doc1: 1.000
// doc2: 0.994

```

**cpp**

```cpp
// A command-line version: add vectors and search from the terminal.
#include <iostream>
#include <vector>
#include <map>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
using namespace std;

class SimpleVectorDB {
public:
    map<string, vector<double>> records;

    void add(const string& id, vector<double> vec) { records[id] = vec; }

    double cosineSimilarity(const vector<double>& a, const vector<double>& b) {
        double dot = 0, normA = 0, normB = 0;
        for (size_t i = 0; i < a.size(); i++) {
            dot += a[i] * b[i];
            normA += a[i] * a[i];
            normB += b[i] * b[i];
        }
        normA = sqrt(normA);
        normB = sqrt(normB);
        return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
    }

    vector<pair<string, double>> search(const vector<double>& query, int topK) {
        vector<pair<string, double>> scored;
        for (auto& [id, v] : records) scored.push_back({id, cosineSimilarity(query, v)});
        sort(scored.begin(), scored.end(), [](auto& x, auto& y) { return x.second > y.second; });
        if ((int)scored.size() > topK) scored.resize(topK);
        return scored;
    }
};

// Parses "--top-k N" out of the argument list, defaulting to 2.
int parseTopK(int argc, char** argv) {
    for (int i = 0; i < argc - 1; i++) {
        if (strcmp(argv[i], "--top-k") == 0) return atoi(argv[i + 1]);
    }
    return 2;
}

int main() {
    const char* simulatedArgv[] = {"prog", "--top-k", "2"}; // simulated CLI args for a repeatable demo
    int topK = parseTopK(3, (char**)simulatedArgv);

    SimpleVectorDB db;
    db.add("doc1", {1.0, 0.0, 0.0});
    db.add("doc2", {0.9, 0.1, 0.0});
    db.add("doc3", {0.0, 1.0, 0.0});

    for (auto& [id, score] : db.search({1.0, 0.0, 0.0}, topK)) {
        printf("%s: %.3f\n", id.c_str(), score);
    }
    return 0;
}

// Output:
// doc1: 1.000
// doc2: 0.994

```

argparse turns a handful of flags into a small self-documenting command-line interface. Running the script with a different top-k value changes the output with no code edit required.

### 6.4 A simple text bar chart of similarity scores

Numbers alone can be hard to compare at a glance. A short text bar chart built from nothing but string repetition makes the gap between a strong match and a weak one visible immediately.

**python**

```python
# A simple text bar chart of similarity scores, useful for eyeballing results
# without any plotting library.
def bar_chart(results, width=20):
    lines = []
    for id, score in results:
        bars = "#" * round(score * width)  # score is between 0 and 1
        lines.append(f"{id:6s} | {bars} {score:.3f}")
    return "\n".join(lines)


if __name__ == "__main__":
    results = [("doc1", 0.995), ("doc2", 0.976), ("doc3", 0.512)]
    print(bar_chart(results))

# Output:
# doc1   | #################### 0.995
# doc2   | #################### 0.976
# doc3   | ########## 0.512

```

**java**

```java
// A simple text bar chart of similarity scores, useful for eyeballing results
// without any plotting library.
import java.util.*;

public class BarChart {
    static String barChart(List<Map.Entry<String, Double>> results, int width) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < results.size(); i++) {
            String id = results.get(i).getKey();
            double score = results.get(i).getValue();
            String bars = "#".repeat((int) Math.round(score * width)); // score is between 0 and 1
            sb.append(String.format("%-6s | %s %.3f", id, bars, score));
            if (i < results.size() - 1) sb.append("\n");
        }
        return sb.toString();
    }

    public static void main(String[] args) {
        List<Map.Entry<String, Double>> results = List.of(
            new AbstractMap.SimpleEntry<>("doc1", 0.995),
            new AbstractMap.SimpleEntry<>("doc2", 0.976),
            new AbstractMap.SimpleEntry<>("doc3", 0.512)
        );
        System.out.println(barChart(results, 20));
    }
}

// Output:
// doc1   | #################### 0.995
// doc2   | #################### 0.976
// doc3   | ########## 0.512

```

**cpp**

```cpp
// A simple text bar chart of similarity scores, useful for eyeballing results
// without any plotting library.
#include <iostream>
#include <vector>
#include <string>
#include <cmath>
#include <cstdio>
using namespace std;

string barChart(const vector<pair<string, double>>& results, int width) {
    string out;
    for (size_t i = 0; i < results.size(); i++) {
        string bars(lround(results[i].second * width), '#'); // score is between 0 and 1
        char line[128];
        snprintf(line, sizeof(line), "%-6s | %s %.3f", results[i].first.c_str(), bars.c_str(), results[i].second);
        out += line;
        if (i + 1 < results.size()) out += "\n";
    }
    return out;
}

int main() {
    vector<pair<string, double>> results = {{"doc1", 0.995}, {"doc2", 0.976}, {"doc3", 0.512}};
    cout << barChart(results, 20) << endl;
    return 0;
}

// Output:
// doc1   | #################### 0.995
// doc2   | #################### 0.976
// doc3   | ########## 0.512

```

doc3's score barely fills half the bar compared to doc1 and doc2 that makes the size of the gap obvious without needing an actual charting library.

---

## 7. Testing Your Code

A vector database is exactly the kind of code that quietly breaks in a way nobody notices a search that always seems to return something even when that something is wrong. Tests catch that early.

The tests below check the three operations that matter most: adding a record actually stores it deleting a record actually removes it and search returns the closest match first.

Each test is short and uses a tiny obvious set of vectors so the expected result is easy to check by eye before trusting the assertion.

Run this file directly. If nothing prints an assertion error every test passed.

**python**

```python
# Real unit tests for add, delete, and search, using plain assert statements.
class SimpleVectorDB:
    def __init__(self):
        self.records = {}

    def add(self, id, vector, metadata=None):
        self.records[id] = {"vector": vector, "metadata": metadata or {}}

    def delete(self, id):
        self.records.pop(id, None)

    def _cosine_similarity(self, a, b):
        dot = sum(x * y for x, y in zip(a, b))
        norm_a = sum(x * x for x in a) ** 0.5
        norm_b = sum(y * y for y in b) ** 0.5
        return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0

    def search(self, query_vector, top_k=3):
        scored = [(self._cosine_similarity(query_vector, r["vector"]), id) for id, r in self.records.items()]
        scored.sort(reverse=True)
        return [(id, score) for score, id in scored[:top_k]]


def test_add_stores_a_record():
    db = SimpleVectorDB()
    db.add("a", [1.0, 0.0])
    assert "a" in db.records
    assert db.records["a"]["vector"] == [1.0, 0.0]


def test_delete_removes_a_record():
    db = SimpleVectorDB()
    db.add("a", [1.0, 0.0])
    db.delete("a")
    assert "a" not in db.records


def test_delete_on_missing_id_does_not_raise():
    db = SimpleVectorDB()
    db.delete("does-not-exist")  # should not raise


def test_search_returns_closest_first():
    db = SimpleVectorDB()
    db.add("close", [1.0, 0.0])
    db.add("far", [0.0, 1.0])
    results = db.search([1.0, 0.0], top_k=2)
    assert results[0][0] == "close"
    assert results[1][0] == "far"


def test_search_respects_top_k():
    db = SimpleVectorDB()
    db.add("a", [1.0, 0.0])
    db.add("b", [0.9, 0.1])
    db.add("c", [0.0, 1.0])
    results = db.search([1.0, 0.0], top_k=1)
    assert len(results) == 1


if __name__ == "__main__":
    test_add_stores_a_record()
    test_delete_removes_a_record()
    test_delete_on_missing_id_does_not_raise()
    test_search_returns_closest_first()
    test_search_respects_top_k()
    print("all tests passed")

# Output:
# all tests passed

```

**java**

```java
// Real unit tests for add, delete, and search, using plain assert statements.
// Run with: java -ea -cp . VectorDbTests   (the -ea flag turns assertions on)
import java.util.*;

public class VectorDbTests {
    static class Record {
        double[] vector;
        Map<String, String> metadata;
        Record(double[] vector, Map<String, String> metadata) { this.vector = vector; this.metadata = metadata; }
    }

    static class SimpleVectorDB {
        LinkedHashMap<String, Record> records = new LinkedHashMap<>();

        void add(String id, double[] vector, Map<String, String> metadata) {
            records.put(id, new Record(vector, metadata == null ? new HashMap<>() : metadata));
        }

        void delete(String id) { records.remove(id); }

        double cosineSimilarity(double[] a, double[] b) {
            double dot = 0, normA = 0, normB = 0;
            for (int i = 0; i < a.length; i++) {
                dot += a[i] * b[i];
                normA += a[i] * a[i];
                normB += b[i] * b[i];
            }
            normA = Math.sqrt(normA);
            normB = Math.sqrt(normB);
            return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
        }

        List<Map.Entry<String, Double>> search(double[] query, int topK) {
            List<Map.Entry<String, Double>> scored = new ArrayList<>();
            for (Map.Entry<String, Record> e : records.entrySet()) {
                scored.add(new AbstractMap.SimpleEntry<>(e.getKey(), cosineSimilarity(query, e.getValue().vector)));
            }
            scored.sort((x, y) -> Double.compare(y.getValue(), x.getValue()));
            return scored.subList(0, Math.min(topK, scored.size()));
        }
    }

    static void testAddStoresARecord() {
        SimpleVectorDB db = new SimpleVectorDB();
        db.add("a", new double[]{1.0, 0.0}, null);
        assert db.records.containsKey("a");
        assert Arrays.equals(db.records.get("a").vector, new double[]{1.0, 0.0});
    }

    static void testDeleteRemovesARecord() {
        SimpleVectorDB db = new SimpleVectorDB();
        db.add("a", new double[]{1.0, 0.0}, null);
        db.delete("a");
        assert !db.records.containsKey("a");
    }

    static void testDeleteOnMissingIdDoesNotThrow() {
        SimpleVectorDB db = new SimpleVectorDB();
        db.delete("does-not-exist"); // should not throw
    }

    static void testSearchReturnsClosestFirst() {
        SimpleVectorDB db = new SimpleVectorDB();
        db.add("close", new double[]{1.0, 0.0}, null);
        db.add("far", new double[]{0.0, 1.0}, null);
        List<Map.Entry<String, Double>> results = db.search(new double[]{1.0, 0.0}, 2);
        assert results.get(0).getKey().equals("close");
        assert results.get(1).getKey().equals("far");
    }

    static void testSearchRespectsTopK() {
        SimpleVectorDB db = new SimpleVectorDB();
        db.add("a", new double[]{1.0, 0.0}, null);
        db.add("b", new double[]{0.9, 0.1}, null);
        db.add("c", new double[]{0.0, 1.0}, null);
        List<Map.Entry<String, Double>> results = db.search(new double[]{1.0, 0.0}, 1);
        assert results.size() == 1;
    }

    public static void main(String[] args) {
        testAddStoresARecord();
        testDeleteRemovesARecord();
        testDeleteOnMissingIdDoesNotThrow();
        testSearchReturnsClosestFirst();
        testSearchRespectsTopK();
        System.out.println("all tests passed");
    }
}

// Output:
// all tests passed

```

**cpp**

```cpp
// Real unit tests for add, delete, and search, using plain assert statements.
#include <iostream>
#include <vector>
#include <map>
#include <algorithm>
#include <cmath>
#include <cassert>
using namespace std;

struct Record { vector<double> vector_; map<string, string> metadata; };

class SimpleVectorDB {
public:
    map<string, Record> records;

    void add(const string& id, vector<double> vec, map<string, string> metadata = {}) {
        records[id] = {vec, metadata};
    }

    void del(const string& id) { records.erase(id); }

    double cosineSimilarity(const vector<double>& a, const vector<double>& b) {
        double dot = 0, normA = 0, normB = 0;
        for (size_t i = 0; i < a.size(); i++) {
            dot += a[i] * b[i];
            normA += a[i] * a[i];
            normB += b[i] * b[i];
        }
        normA = sqrt(normA);
        normB = sqrt(normB);
        return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
    }

    vector<pair<string, double>> search(const vector<double>& query, int topK) {
        vector<pair<string, double>> scored;
        for (auto& [id, r] : records) scored.push_back({id, cosineSimilarity(query, r.vector_)});
        sort(scored.begin(), scored.end(), [](auto& x, auto& y) { return x.second > y.second; });
        if ((int)scored.size() > topK) scored.resize(topK);
        return scored;
    }
};

void testAddStoresARecord() {
    SimpleVectorDB db;
    db.add("a", {1.0, 0.0});
    assert(db.records.count("a") == 1);
    vector<double> expected = {1.0, 0.0};
    assert(db.records["a"].vector_ == expected);
}

void testDeleteRemovesARecord() {
    SimpleVectorDB db;
    db.add("a", {1.0, 0.0});
    db.del("a");
    assert(db.records.count("a") == 0);
}

void testDeleteOnMissingIdDoesNotThrow() {
    SimpleVectorDB db;
    db.del("does-not-exist"); // should not throw
}

void testSearchReturnsClosestFirst() {
    SimpleVectorDB db;
    db.add("close", {1.0, 0.0});
    db.add("far", {0.0, 1.0});
    auto results = db.search({1.0, 0.0}, 2);
    assert(results[0].first == "close");
    assert(results[1].first == "far");
}

void testSearchRespectsTopK() {
    SimpleVectorDB db;
    db.add("a", {1.0, 0.0});
    db.add("b", {0.9, 0.1});
    db.add("c", {0.0, 1.0});
    auto results = db.search({1.0, 0.0}, 1);
    assert(results.size() == 1);
}

int main() {
    testAddStoresARecord();
    testDeleteRemovesARecord();
    testDeleteOnMissingIdDoesNotThrow();
    testSearchReturnsClosestFirst();
    testSearchRespectsTopK();
    cout << "all tests passed" << endl;
    return 0;
}

// Output:
// all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| FAISS | Fast similarity search in memory from a library not a server | Prototypes and local development or as the search engine behind a bigger system |
| ChromaDB | A real vector database with built-in persistence and a simple API | Getting a production-shaped database running quickly with minimal setup |
| Qdrant | Fast metadata filtering at scale self-hosted or managed | Production systems that filter heavily by metadata alongside similarity |
| numpy | Vectorized math so similarity scoring runs far faster than plain Python loops | Once the record count is too large for the plain-Python version built in this project |

---

## 9. Advantages and Limitations

![Fast similarity search and simple querying both come with trade-offs: extra memory for an index and approximate results at large scale](images/build-your-own-vector-database/1786044602360-67488152.png)

*Speed and simplicity both come at a cost once scale enters the picture.*

| Aspect | Advantage | Limitation |
|---|---|---|
| Brute-force search | Always exact simple to implement and reason about | Gets slow once the record count reaches the millions |
| Approximate search (index) | Stays fast at massive scale | Occasionally misses the true closest match in exchange for speed |
| Metadata filtering | Narrows results to exactly what matters before scoring | Needs an index of its own to stay fast as filters get more selective |
| In-memory storage | Extremely fast reads and writes nothing to configure | Loses everything on restart unless paired with real persistence |

---

## 10. Best Practices

- Filter by metadata before scoring not after. Scoring a vector you are about to throw away wastes time for no reason.
- Store metadata alongside the vector from the start. Adding it later means re-processing every existing record.
- Pick one similarity metric and stay consistent. Comparing a cosine similarity score against a score from a different metric is meaningless.
- Validate every vector's dimension before it gets stored not after search starts returning strange results.
- Save to disk regularly if the database is not already backed by a real persistent store.
- Build an index for any field you filter on often. A linear scan over metadata defeats the purpose of filtering first.
- Batch imports whenever possible. One call that adds a thousand vectors beats a thousand separate calls.

---

## 11. Common Mistakes and How to Avoid Them

Most bugs in a hand-built vector database trace back to the same handful of mistakes. Knowing them ahead of time makes them much faster to spot.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Comparing vectors of different lengths | Cosine similarity and dot products both require matching dimensions and will error or silently misbehave otherwise | Validate every vector's dimension before storing it as shown in section 4.2 |
| Scoring every vector even when a filter is available | Wastes time comparing against records that were never going to qualify | Apply filters first as shown in section 3.2 |
| Never persisting to disk | All data disappears the moment the process restarts | Call save() after meaningful updates or use a real database library |
| Rebuilding the whole index after every single insert | Turns a fast add operation into a slow one as the database grows | Batch inserts where possible and rebuild the index on a schedule instead of on every write |

---

## 12. Real Company Usage

![A user query is turned into a vector sent to a vector database ranked by similarity and turned into search or recommendation results](images/build-your-own-vector-database/1786044604600-394195205.png)

*The same store filter score pattern powers search boxes and recommendation widgets alike.*

Every semantic search feature every recommendation widget and every RAG system's retrieval step is a vector database doing exactly what this project builds: store filter score return the top matches.

Support platforms embed help articles once and search them by meaning. Streaming services embed songs or shows and recommend by nearest neighbor. The math underneath every one of those features is what this page just walked through.

---

## 13. Hands-on Project: Build and Extend It

Build the class from section 6 first and confirm your output matches what is shown there before extending anything.

- Add an update method that changes a record's vector or metadata without needing to delete and re-add it.
- Add a count method and a way to list every record matching a filter without scoring them.
- Swap the plain Python similarity loop for numpy and measure how much faster it runs on a few thousand records.
- Add a save and load method that writes every record out to a plain JSON file and reads it back on startup.
- Extend the inverted index from section 6.1 to support range filters like a minimum publish date not just exact matches.
- Wire this database into a small RAG pipeline replacing a real vector store with the one built here.
- Add a second distance metric like Euclidean distance and compare its ranking against cosine similarity on the same data.

![The base class from section 6 gets extended in several directions: an update method count and list methods numpy scoring and wiring into a real RAG pipeline](images/build-your-own-vector-database/1786044606297-466798187.png)

*A handful of directions to take the base class from section 6.*

---

## 14. Production Tips and Debugging

Two bugs show up constantly in real vector database code. The first is a dimension mismatch: a vector generated by a different model or by a bug upstream silently has the wrong length.

The second is a batch import that crashes halfway through because one malformed record in the middle of ten thousand good ones throws an unhandled exception.

The fix for both is the same shape: validate every record on the way in log the ones that fail and keep going instead of stopping the whole import.

The version below wraps add() so a malformed vector gets logged and skipped and every good record around it still makes it in.

**python**

```python
# A safe wrapper that logs and skips malformed vectors instead of crashing
# the whole batch import.
import logging

logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
logger = logging.getLogger("vector_db")


class SimpleVectorDB:
    def __init__(self, dim):
        self.dim = dim
        self.records = {}

    def safe_add(self, id, vector, metadata=None):
        if not isinstance(vector, list) or not all(isinstance(x, (int, float)) for x in vector):
            logger.warning("skipping %s: vector is not a list of numbers", id)
            return False
        if len(vector) != self.dim:
            logger.warning("skipping %s: expected dim %d, got %d", id, self.dim, len(vector))
            return False
        self.records[id] = {"vector": vector, "metadata": metadata or {}}
        return True


if __name__ == "__main__":
    db = SimpleVectorDB(dim=3)

    good = db.safe_add("doc1", [1.0, 0.0, 0.0])
    wrong_dim = db.safe_add("doc2", [1.0, 0.0])
    not_a_vector = db.safe_add("doc3", "oops")

    print("good added:", good)
    print("wrong_dim added:", wrong_dim)
    print("not_a_vector added:", not_a_vector)
    print("total records:", len(db.records))

# Output:
# WARNING: skipping doc2: expected dim 3, got 2
# WARNING: skipping doc3: vector is not a list of numbers
# good added: True
# wrong_dim added: False
# not_a_vector added: False
# total records: 1

```

**java**

```java
// A safe wrapper that logs and skips malformed vectors instead of crashing
// the whole batch import.
import java.util.*;

public class SafeAdd {
    static class SimpleVectorDB {
        int dim;
        Map<String, double[]> records = new LinkedHashMap<>();
        SimpleVectorDB(int dim) { this.dim = dim; }

        boolean safeAdd(String id, double[] vector) {
            if (vector == null) {
                System.out.println("WARNING: skipping " + id + ": vector is not a list of numbers");
                return false;
            }
            if (vector.length != dim) {
                System.out.println("WARNING: skipping " + id + ": expected dim " + dim + ", got " + vector.length);
                return false;
            }
            records.put(id, vector);
            return true;
        }
    }

    public static void main(String[] args) {
        SimpleVectorDB db = new SimpleVectorDB(3);

        boolean good = db.safeAdd("doc1", new double[]{1.0, 0.0, 0.0});
        boolean wrongDim = db.safeAdd("doc2", new double[]{1.0, 0.0});
        boolean notAVector = db.safeAdd("doc3", null); // stands in for a malformed, non-numeric payload

        System.out.println("good added: " + good);
        System.out.println("wrong_dim added: " + wrongDim);
        System.out.println("not_a_vector added: " + notAVector);
        System.out.println("total records: " + db.records.size());
    }
}

// Output:
// WARNING: skipping doc2: expected dim 3, got 2
// WARNING: skipping doc3: vector is not a list of numbers
// good added: true
// wrong_dim added: false
// not_a_vector added: false
// total records: 1

```

**cpp**

```cpp
// A safe wrapper that logs and skips malformed vectors instead of crashing
// the whole batch import.
#include <iostream>
#include <vector>
#include <map>
#include <optional>
using namespace std;

class SimpleVectorDB {
public:
    int dim;
    map<string, vector<double>> records;
    SimpleVectorDB(int dim) : dim(dim) {}

    bool safeAdd(const string& id, optional<vector<double>> vec) {
        if (!vec.has_value()) {
            cout << "WARNING: skipping " << id << ": vector is not a list of numbers" << endl;
            return false;
        }
        if ((int)vec->size() != dim) {
            cout << "WARNING: skipping " << id << ": expected dim " << dim << ", got " << vec->size() << endl;
            return false;
        }
        records[id] = *vec;
        return true;
    }
};

int main() {
    SimpleVectorDB db(3);

    bool good = db.safeAdd("doc1", vector<double>{1.0, 0.0, 0.0});
    bool wrongDim = db.safeAdd("doc2", vector<double>{1.0, 0.0});
    bool notAVector = db.safeAdd("doc3", nullopt); // stands in for a malformed, non-numeric payload

    cout << "good added: " << (good ? "true" : "false") << endl;
    cout << "wrong_dim added: " << (wrongDim ? "true" : "false") << endl;
    cout << "not_a_vector added: " << (notAVector ? "true" : "false") << endl;
    cout << "total records: " << db.records.size() << endl;
    return 0;
}

// Output:
// WARNING: skipping doc2: expected dim 3, got 2
// WARNING: skipping doc3: vector is not a list of numbers
// good added: true
// wrong_dim added: false
// not_a_vector added: false
// total records: 1

```

---

## 15. Performance at Scale

A linear scan over a few thousand vectors finishes fast enough that nobody notices the cost. The same scan over millions of vectors is a different story entirely.

Splitting the scan into fixed-size chunks does not change how much work happens it changes the shape of that work. Each chunk can run as its own background job or its own thread instead of one long unbroken loop.

This is the same idea a real index takes much further: narrow the search down to a small slice of the data and never touch the rest.

**python**

```python
# Comparing a full scan against scoring in fixed-size chunks. The chunked
# version does the exact same work, but in a shape that scales to a
# background job or a multi-threaded worker per chunk.
import random


def cosine_similarity(a, b):
    dot = sum(x * y for x, y in zip(a, b))
    norm_a = sum(x * x for x in a) ** 0.5
    norm_b = sum(y * y for y in b) ** 0.5
    return dot / (norm_a * norm_b) if norm_a and norm_b else 0.0


def full_scan(records, query):
    return [(id, cosine_similarity(query, v)) for id, v in records]


def chunked_scan(records, query, chunk_size=200):
    results = []
    for start in range(0, len(records), chunk_size):
        chunk = records[start:start + chunk_size]
        results.extend((id, cosine_similarity(query, v)) for id, v in chunk)
    return results


if __name__ == "__main__":
    random.seed(42)
    records = [(f"doc{i}", [random.random() for _ in range(32)]) for i in range(5000)]
    query = [random.random() for _ in range(32)]

    full_results = full_scan(records, query)
    chunked_results = chunked_scan(records, query, chunk_size=200)

    same_results = [r[1] for r in full_results] == [r[1] for r in chunked_results]
    print("records scored:", len(full_results))
    print("results identical:", same_results)

# Output:
# records scored: 5000
# results identical: True

```

**java**

```java
// Comparing a full scan against scoring in fixed-size chunks. The chunked
// version does the exact same work, but in a shape that scales to a
// background job or a multi-threaded worker per chunk.
import java.util.*;

public class ChunkedScan {
    static double cosineSimilarity(double[] a, double[] b) {
        double dot = 0, normA = 0, normB = 0;
        for (int i = 0; i < a.length; i++) {
            dot += a[i] * b[i];
            normA += a[i] * a[i];
            normB += b[i] * b[i];
        }
        normA = Math.sqrt(normA);
        normB = Math.sqrt(normB);
        return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
    }

    static List<Double> fullScan(List<double[]> records, double[] query) {
        List<Double> results = new ArrayList<>();
        for (double[] v : records) results.add(cosineSimilarity(query, v));
        return results;
    }

    static List<Double> chunkedScan(List<double[]> records, double[] query, int chunkSize) {
        List<Double> results = new ArrayList<>();
        for (int start = 0; start < records.size(); start += chunkSize) {
            int end = Math.min(start + chunkSize, records.size());
            for (double[] v : records.subList(start, end)) results.add(cosineSimilarity(query, v));
        }
        return results;
    }

    public static void main(String[] args) {
        Random rand = new Random(42);
        List<double[]> records = new ArrayList<>();
        for (int i = 0; i < 5000; i++) {
            double[] v = new double[32];
            for (int j = 0; j < 32; j++) v[j] = rand.nextDouble();
            records.add(v);
        }
        double[] query = new double[32];
        for (int j = 0; j < 32; j++) query[j] = rand.nextDouble();

        List<Double> fullResults = fullScan(records, query);
        List<Double> chunkedResults = chunkedScan(records, query, 200);

        boolean sameResults = fullResults.equals(chunkedResults);
        System.out.println("records scored: " + fullResults.size());
        System.out.println("results identical: " + sameResults);
    }
}

// Output:
// records scored: 5000
// results identical: true

```

**cpp**

```cpp
// Comparing a full scan against scoring in fixed-size chunks. The chunked
// version does the exact same work, but in a shape that scales to a
// background job or a multi-threaded worker per chunk.
#include <iostream>
#include <vector>
#include <random>
#include <cmath>
using namespace std;

double cosineSimilarity(const vector<double>& a, const vector<double>& b) {
    double dot = 0, normA = 0, normB = 0;
    for (size_t i = 0; i < a.size(); i++) {
        dot += a[i] * b[i];
        normA += a[i] * a[i];
        normB += b[i] * b[i];
    }
    normA = sqrt(normA);
    normB = sqrt(normB);
    return (normA != 0 && normB != 0) ? dot / (normA * normB) : 0.0;
}

vector<double> fullScan(const vector<vector<double>>& records, const vector<double>& query) {
    vector<double> results;
    for (auto& v : records) results.push_back(cosineSimilarity(query, v));
    return results;
}

vector<double> chunkedScan(const vector<vector<double>>& records, const vector<double>& query, int chunkSize) {
    vector<double> results;
    for (size_t start = 0; start < records.size(); start += chunkSize) {
        size_t end = min(start + (size_t)chunkSize, records.size());
        for (size_t i = start; i < end; i++) results.push_back(cosineSimilarity(query, records[i]));
    }
    return results;
}

int main() {
    mt19937 rng(42);
    uniform_real_distribution<double> dist(0.0, 1.0);

    vector<vector<double>> records;
    for (int i = 0; i < 5000; i++) {
        vector<double> v;
        for (int j = 0; j < 32; j++) v.push_back(dist(rng));
        records.push_back(v);
    }
    vector<double> query;
    for (int j = 0; j < 32; j++) query.push_back(dist(rng));

    auto fullResults = fullScan(records, query);
    auto chunkedResults = chunkedScan(records, query, 200);

    bool sameResults = fullResults == chunkedResults;
    cout << "records scored: " << fullResults.size() << endl;
    cout << "results identical: " << (sameResults ? "true" : "false") << endl;
    return 0;
}

// Output:
// records scored: 5000
// results identical: true

```

![All stored vectors are split into chunks each chunk scored independently then merged and sorted together into the final top K results](images/build-your-own-vector-database/1786044607890-721354684.png)

*Splitting the scan does not change the math only how the work gets distributed.*

---

## 16. Frequently Asked Questions

Q: Why cosine similarity instead of Euclidean distance?

A: Cosine similarity compares direction not magnitude that usually matches "similar meaning" better for text embeddings. Either metric works as long as it stays consistent across the whole database.

Q: Does this scale to millions of vectors?

A: Not as written. The plain-Python search checks every vector one by one that is fine for thousands of records but slow at millions. Real vector databases add an approximate index to avoid that full scan.

Q: Is a vector database a replacement for a regular database?

A: No. Most real systems use both together: a regular database for exact lookups and structured data a vector database for similarity search.

Q: What happens if two vectors have different dimensions?

A: Cosine similarity and dot products both assume matching dimensions. Comparing mismatched vectors either errors outright or silently produces a meaningless score that is why section 4.2 validates dimensions up front.

Q: How is metadata different from the vector itself?

A: The vector captures meaning for similarity search. Metadata captures structured facts like a category owner or date used to filter results before or alongside scoring.

Q: What does top-k actually mean?

A: It is simply how many of the closest matches a search call should return after sorting every candidate by similarity score.

Q: Why does filtering happen before scoring not after?

A: Scoring a vector is the expensive step. Filtering first means a record that could never qualify is never even compared against the query that saves real work at scale.

Q: What is an embedding and where does it come from?

A: An embedding is a vector produced by a model turning text an image or audio into a list of numbers that captures something about its meaning. This project treats embeddings as already given and focuses on what happens after.

Q: Can a vector database update an existing record instead of deleting and re-adding it?

A: The class in this project does not include update but section 13 lists it as an extension worth building. A real update method just overwrites the record's vector or metadata in place.

Q: What is the difference between exact and approximate search?

A: Exact search checks every candidate and always finds the true closest matches. Approximate search skips checking some candidates in exchange for speed occasionally missing a true match in return.

Q: Why do production vector databases need persistence?

A: An in-memory-only database loses every record the moment the process restarts. Persistence whether a plain JSON file or a real storage engine is what makes a vector database survive a deploy or a crash.

Q: Does the order vectors are added in matter?

A: Not for correctness. Cosine similarity and metadata filtering do not care what order records were inserted in. Insertion order can matter for performance since an index sometimes rebalances as it grows.

Q: What is an inverted index doing in a vector database isn't that a text search idea?

A: The same concept applies well beyond text search. Section 6.1 uses it for metadata mapping a field and value straight to matching ids so a filter becomes a direct lookup instead of a scan.

Q: How do I pick top_k?

A: It depends entirely on what the results feed into. A search box showing five results to a user needs a small top_k. A recommendation system reranking candidates downstream might request fifty.

Q: What is the fastest way to get this running on my own machine?

A: Start with the class in section 6. Run it exactly as written and confirm the output matches this page then swap in your own vectors.

---

## 17. Quick Reference: Similarity Metrics at a Glance

Every similarity metric covered in this project comes down to a short formula. This table is a fast lookup once the ideas behind each one already make sense.

| Metric | Formula | When to use |
|---|---|---|
| Cosine similarity | dot(a b) divided by (length of a times length of b) | Text embeddings where direction matters more than magnitude |
| Dot product | sum of a[i] times b[i] across every dimension | When vectors are already normalized to the same length so it behaves like cosine similarity but is cheaper to compute |
| Euclidean distance | square root of the sum of squared differences between a and b | When actual distance in space matters like clustering or image embeddings not just direction |

---

## 18. Self-Check: Test Your Understanding

1. What happens to a search if the query vector has a different number of dimensions than the stored vectors?

2. Why does filtering by metadata before scoring save time compared to filtering after?

3. What does a cosine similarity score of exactly 0 tell you about two vectors?

4. Why might two vectors with very different lengths still score close to 1 on cosine similarity?

5. What is the trade-off an approximate index makes compared to a brute-force scan?

6. Why does an in-memory-only vector database lose all its data on restart?

7. What does an inverted index store and how does that differ from scanning every record's metadata by hand?

8. Why is validating a vector's dimension before storing it better than catching the error during search?

9. If two records tie on similarity score what determines which one search returns first?

10. Why does batch importing outperform calling add() once per record?

11. What is the difference between what top_k controls and what a metadata filter controls?

---

## 19. Summary

A vector database is store filter score return the top matches. Nothing about that changes as the tools get bigger only how fast and how far it scales.

This project built all four core operations by hand with real tested output: add delete search and filtered search.

Along the way it also covered an inverted index for fast metadata lookups batch importing a command-line tool a text bar chart automated tests and a safe wrapper for malformed input.

Production tools like FAISS Qdrant and Chroma add speed persistence and approximate search at massive scale. But the core idea underneath every one of them is exactly what this page just walked through.

Building this project end to end not just reading about vector databases is the fastest way to see exactly what those tools are doing on your behalf.

