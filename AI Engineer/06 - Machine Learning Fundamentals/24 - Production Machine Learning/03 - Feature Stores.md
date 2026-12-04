# Feature Stores

*AI Engineer › Machine Learning Fundamentals › Production Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/feature-stores

The previous lesson covered data pipelines that move and clean raw data reliably. Feature Stores cover what happens next. The engineered features are stored centrally so that every model and every team uses the same values for training and for live predictions.

![One team computing a feature and storing it centrally with a second team reusing that same feature](../images/feature-stores/1785842634979-525497187.png)

*This is exactly what a feature store enables: computing a feature once and reusing it reliably across teams and models.*

---

## 1. Introduction

### 1.1 What is it?

A feature store is a central system for defining and storing and serving engineered features. A feature is a model input such as a customer's average order value in the last 30 days. The store keeps the feature's definition in one place and serves its values to training jobs (from an offline store with full history) and to live prediction services (from an online store with the latest value for each entity).

An entity is the thing a feature describes such as a customer or a driver or a product. Every feature value is stored with an entity key and a timestamp. The timestamp is what lets the store answer the question that matters most for training. What was this feature's value at the moment the label event happened and not today?

### 1.2 Why does it exist?

Feature stores solve three problems. Different teams rebuild the same feature in slightly different ways. Training code and serving code compute the same feature differently which is called training serving skew. Training sets are joined with feature values from the future which is data leakage. A feature store fixes all three with one definition and time-aware joins.

### 1.3 Why should you learn it?

Feature stores are a standard part of ML platforms at companies that run many models. Even if you never run one yourself the ideas behind them (point-in-time correctness and one shared definition) prevent some of the most common production bugs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A company style guide makes every team write documents in the same format. A feature store does the same for features. Avg order value means exactly one calculation everywhere. Nobody writes their own slightly different version.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery company has a fraud team and a recommendations team and a pricing team. All three use a customer's average order value. Each computes it in its own SQL with a different time window and a different way of handling cancelled orders. The fraud model was trained on one version and its serving code uses another. The company wants one definition that all three teams share for training and for live predictions.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a feature store teams waste effort rebuilding the same features. Worse the value a model sees in production can quietly differ from the value it was trained on. The model then looks great offline and underperforms in production.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Entity | The object a feature describes such as a customer or driver. Identified by a key like customer_id |
| Feature definition | The documented logic that computes a feature from raw data |
| Offline store | Historical feature values with timestamps. Used to build training sets. Usually a warehouse or data lake |
| Online store | The latest value per entity in a low latency database such as Redis or DynamoDB. Used for live predictions |
| Materialization | Computing feature values and writing them into the offline or online store |
| Point-in-time join | Joining each training label with the feature values that existed at the label's timestamp and never later |
| Training serving skew | A difference between how a feature is computed for training and for live serving |
| TTL | Time to live. How old an online value may be before it is treated as missing |

### 3.2 Fundamental principles

A feature store separates defining a feature from using it. A feature is defined once and the store computes it into both stores from the same logic. Training reads history through point-in-time joins and serving reads the latest value by entity key. Because both read from the same definition the model sees the same kind of values in production that it saw in training.

![A feature engineered once saved centrally in the feature store and reused by many different models and teams](../images/feature-stores/1785755173289-448916402.png)

*This one-time engineering effort followed by widespread reuse is the entire value proposition of a feature store.*

### 3.3 Important components

- Feature definitions that hold the computation logic and the entity and the freshness rules.
- The offline store with timestamped history for building training sets.
- The online store with the latest value per entity for millisecond lookups.
- A registry or catalogue so teams can discover and reuse existing features.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a feature once with its entity and computation logic and TTL.
> - Materialize historical values with timestamps into the offline store.
> - Materialize the latest values into the online store on a schedule or from a stream.
> - Build training sets with point-in-time joins and serve live predictions by looking up the online store.

### 4.2 Internal processing

Internally the feature store runs materialization jobs that compute features from the data pipeline's output. Batch features (such as a 30 day average) are usually recomputed every few hours. Streaming features (such as transactions in the last 5 minutes) are updated from an event stream. Every value is written with its entity key and an event timestamp so later reads can respect time.

The point-in-time join is the core trick. For a label at time t the store picks for each entity the most recent feature row whose timestamp is at or before t. A naive join that just takes today's value leaks the future into training. The model then learns from information it will never have at prediction time and its offline accuracy is too optimistic.

### 4.3 Data flow

Raw data flows from the data pipeline through feature definitions into both the offline and online stores. Training jobs request features for a table of entity keys and timestamps and get a point-in-time correct training set. Serving requests features for one entity key and get the latest fresh value in a few milliseconds.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Training pulls a feature from the feature store and live serving pulls the same feature at request time. Both use the same definition. That is what prevents subtle and dangerous inconsistencies.

![Training pulling a feature from the feature store live serving pulling the same feature at request time and both getting the exact same definition](../images/feature-stores/1785755174773-546412740.png)

*This training-serving consistency is one of the most valuable guarantees a feature store provides.*

### 5.2 Component interaction

- Feature stores build on the data pipelines from the previous lesson and store their engineered output.
- They apply the feature engineering of Module 4 and the aggregation features in particular at organisation scale.
- Point-in-time joins directly prevent the data leakage problem from Module 2.
- Experiment tracking covered next records which features and versions each training run used.

### 5.3 Scalability considerations

The online store must answer lookups in a few milliseconds at high request rates so it uses a key value database. The offline store must scan large histories cheaply so it uses columnar warehouse or lake storage. Materialization jobs must keep the two in sync without overloading the sources.

### 5.4 Where it fits in production

Feature stores are usually adopted when many models or teams share features or when real-time models need fresh features at low latency. A single batch model owned by one team rarely needs one.

---

## 6. Examples

### 6.1 Beginner example

The most important idea in a feature store is the point-in-time join. Here two customers have labels from February. A naive join takes each customer's latest feature value which comes from March and is in the future. pd.merge_asof with direction backward picks the value that existed at label time.

```python
import pandas as pd

feature_history = pd.DataFrame({
    "customer_id": [1, 1, 1, 2, 2],
    "event_time": pd.to_datetime(["2026-01-01", "2026-02-01", "2026-03-01", "2026-01-15", "2026-03-10"]),
    "orders_last_30d": [2, 5, 9, 1, 0],
})
labels = pd.DataFrame({
    "customer_id": [1, 2],
    "label_time": pd.to_datetime(["2026-02-10", "2026-02-20"]),
    "churned": [0, 1],
})

latest = feature_history.sort_values("event_time").groupby("customer_id").tail(1)
naive = labels.merge(latest[["customer_id", "orders_last_30d"]], on="customer_id")

point_in_time = pd.merge_asof(
    labels.sort_values("label_time"),
    feature_history.sort_values("event_time"),
    left_on="label_time",
    right_on="event_time",
    by="customer_id",
    direction="backward",
)

print("naive join (leaks the future):")
print(naive[["customer_id", "label_time", "orders_last_30d"]].to_string(index=False))
print("point-in-time join:")
print(point_in_time[["customer_id", "label_time", "event_time", "orders_last_30d"]].to_string(index=False))
```

```text
naive join (leaks the future):
 customer_id label_time  orders_last_30d
           1 2026-02-10                9
           2 2026-02-20                0
point-in-time join:
 customer_id label_time event_time  orders_last_30d
           1 2026-02-10 2026-02-01                5
           2 2026-02-20 2026-01-15                1
```

The naive join tells the model that customer 2 had 0 recent orders when it churned. That value was only true after the churn. A model trained on it would look brilliant offline and fail in production.

### 6.2 Intermediate example

Training serving skew in action. One shared function computes average order value for both stores. A second hand-written version used only at serving time computes the median instead and gives a different number for customer 1.

```python
import pandas as pd

orders = pd.DataFrame({
    "customer_id": [1, 1, 2, 1, 2],
    "order_time": pd.to_datetime(["2026-03-01", "2026-03-05", "2026-03-06", "2026-03-20", "2026-03-25"]),
    "amount_inr": [400.0, 600.0, 1500.0, 2000.0, 500.0],
})


def avg_order_value(df):
    return df.groupby("customer_id")["amount_inr"].mean().round(1)


offline = avg_order_value(orders[orders["order_time"] <= "2026-03-10"])
online = avg_order_value(orders).to_dict()

print("offline value used for training (as of 10 March):")
print(offline.to_dict())
print("online value served today:", online)


def skewed_serving_logic(df):
    return df.groupby("customer_id")["amount_inr"].median()


print("a second hand-written version at serving time:", skewed_serving_logic(orders).to_dict())
```

```text
offline value used for training (as of 10 March):
{1: 500.0, 2: 1500.0}
online value served today: {1: 1000.0, 2: 1000.0}
a second hand-written version at serving time: {1: 600.0, 2: 1000.0}
```

Offline and online values differ because time has passed and that is expected. The hand-written version differs because the logic is different and that is a bug. A feature store prevents it by making both stores use the same registered definition.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A ride hailing app predicts arrival time. Features such as a driver's average speed this week come from the offline store for training. At request time the app looks up the same features for the assigned driver in the online store in a few milliseconds. Streaming features such as the number of ride requests in an area in the last five minutes are updated from an event stream. Every model that needs these features reads them from the same store.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete mini feature store. It registers feature definitions with an entity and TTL. It materializes timestamped snapshots offline and the latest values online. It builds point-in-time training sets and serves online values while treating stale values as missing.

```python
from datetime import datetime, timedelta

import pandas as pd


class MiniFeatureStore:
    def __init__(self):
        self.definitions = {}
        self.offline = {}
        self.online = {}

    def register(self, name, entity, compute, ttl):
        self.definitions[name] = {"entity": entity, "compute": compute, "ttl": ttl}

    def materialize_offline(self, name, raw, snapshot_times):
        spec = self.definitions[name]
        rows = []
        for ts in snapshot_times:
            values = spec["compute"](raw[raw["event_time"] <= ts])
            rows.append(values.rename(name).reset_index().assign(event_time=ts))
        self.offline[name] = pd.concat(rows).sort_values("event_time")

    def materialize_online(self, name, raw, now):
        spec = self.definitions[name]
        values = spec["compute"](raw[raw["event_time"] <= now])
        self.online[name] = {k: (v, now) for k, v in values.items()}

    def get_historical_features(self, entity_df, names):
        out = entity_df.sort_values("event_time")
        for name in names:
            entity = self.definitions[name]["entity"]
            out = pd.merge_asof(out, self.offline[name], on="event_time", by=entity, direction="backward")
        return out

    def get_online_features(self, entity_id, names, now):
        result = {}
        for name in names:
            value, updated = self.online[name].get(entity_id, (None, None))
            if updated is None or now - updated > self.definitions[name]["ttl"]:
                value = None
            result[name] = value
        return result


raw = pd.DataFrame({
    "customer_id": [1, 1, 2, 1, 2, 2],
    "event_time": pd.to_datetime(["2026-03-01", "2026-03-05", "2026-03-06", "2026-03-20", "2026-03-25", "2026-03-28"]),
    "amount_inr": [400.0, 600.0, 1500.0, 800.0, 500.0, 700.0],
})

store = MiniFeatureStore()
store.register("avg_order_value", "customer_id", lambda df: df.groupby("customer_id")["amount_inr"].mean().round(1), ttl=timedelta(days=2))
store.register("order_count", "customer_id", lambda df: df.groupby("customer_id").size(), ttl=timedelta(days=2))

snapshots = pd.to_datetime(["2026-03-07", "2026-03-14", "2026-03-21", "2026-03-28"])
for name in ["avg_order_value", "order_count"]:
    store.materialize_offline(name, raw, snapshots)
    store.materialize_online(name, raw, datetime(2026, 3, 28))

training_rows = pd.DataFrame({
    "customer_id": [1, 2],
    "event_time": pd.to_datetime(["2026-03-15", "2026-03-27"]),
    "churned": [0, 1],
})
print(store.get_historical_features(training_rows, ["avg_order_value", "order_count"]).to_string(index=False))
print(store.get_online_features(2, ["avg_order_value", "order_count"], now=datetime(2026, 3, 29)))
print(store.get_online_features(2, ["avg_order_value", "order_count"], now=datetime(2026, 4, 5)))
```

```text
 customer_id event_time  churned  avg_order_value  order_count
           1 2026-03-15        0            500.0            2
           2 2026-03-27        1           1500.0            1
{'avg_order_value': 900.0, 'order_count': 3}
{'avg_order_value': None, 'order_count': None}
```

### 7.2 Code explanation

- register stores one definition per feature. Both materialize_offline and materialize_online call the same compute function so the logic cannot drift apart.
- get_historical_features uses merge_asof so the label for customer 2 on 27 March gets the snapshot from 21 March (one order) and not the later value.
- get_online_features returns the latest values on 29 March. On 5 April the values are older than the 2 day TTL so they come back as None and the service can fall back to a default instead of using stale data.
- Real feature stores add persistent storage and a catalogue and streaming updates. The shapes of the calls are similar. Feast for example has get_historical_features for training and get_online_features for serving.

### 7.3 Best coding practices

- Write each feature's logic once and use it for both offline and online values.
- Always build training sets with point-in-time joins.
- Set a TTL for online features and decide what the model should do when a value is missing or stale.
- Log the feature values served at prediction time so you can compare them with training values later.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Feast an open source feature store with entities and feature views and offline and online stores.
- Hopsworks an open source and managed feature store platform.
- Managed services such as Amazon SageMaker Feature Store and Vertex AI Feature Store and Databricks feature engineering in Unity Catalog and the Tecton platform.

### 8.2 Frameworks

Feature stores sit on top of existing storage. The offline store is usually a warehouse or lake such as BigQuery or Snowflake or Parquet files. The online store is usually Redis or DynamoDB or Bigtable or Cassandra.

### 8.3 Tools

Feature catalogues inside feature stores let teams search existing features with their owners and descriptions and freshness so they reuse instead of rebuilding.

### 8.4 When to use each

Start with point-in-time joins in pandas or SQL and shared feature functions in a Python package. Move to Feast or a managed store when several models share features or when you need low latency online features at serving time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One definition per feature removes duplicate work across teams.
- Point-in-time joins prevent leakage in training sets.
- Shared logic for offline and online values prevents training serving skew.

### 9.2 Drawbacks

- Adds infrastructure that a small single-model project may not need.
- Keeping streaming and batch features consistent is hard engineering work.
- Feature definitions need owners and documentation or the catalogue fills with unused features.

### 9.3 Trade-offs

Feature stores give consistency and reuse at organisation scale. They trade away simplicity for small projects that do not need this infrastructure yet.

### 9.4 Common mistakes

- Joining training labels with today's feature values instead of values at label time.
- Writing separate feature code for training and serving.
- Ignoring freshness so the online store serves values that stopped updating days ago.
- Adopting a full feature store before there is any feature reuse to benefit from.

---

## 10. Best Practices

### 10.1 Industry standards

Adopt a feature store once feature reuse across models or teams or the need for low latency online features becomes a real recurring need.

### 10.2 Optimization techniques

Document every feature's owner and logic and freshness so other teams can trust and reuse it.

### 10.3 Performance recommendations

Regularly compare a sample of online values with offline values computed for the same entities and times. Any gap that is not explained by freshness is a skew bug.

---

## 11. Real Company Usage

### 11.1 Uber

Uber's 2017 Michelangelo blog described a shared feature store where teams publish and reuse features for both training and online serving. It is often cited as the origin of the modern feature store idea.

### 11.2 Gojek and Feast

Feast was created in 2019 by Gojek together with Google Cloud and released as open source. It is now the most widely used open source feature store.

### 11.3 LinkedIn

LinkedIn open sourced Feathr in 2022. It is the feature store it used internally to define features once and build point-in-time correct training data.

### 11.4 Airbnb

Airbnb has spoken publicly about Zipline. It is its framework for defining features and generating point-in-time correct training sets.

### 11.5 Amazon SageMaker

Amazon SageMaker Feature Store offers an online store for low latency reads and an offline store in S3 for training with time travel queries.

### 11.6 Google Cloud

Vertex AI Feature Store on Google Cloud serves features online and uses BigQuery as the offline source for training data.

### 11.7 Production architecture

A typical setup reads the data pipeline's output and materializes features into a warehouse for training and a key value store for serving. Training pipelines request point-in-time correct datasets and prediction services fetch the latest features by entity key at request time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small feature store that serves one shared feature definition to a training script and to a live prediction function.

### 12.2 Step-by-step implementation

1. Create a raw orders table with customer ids and timestamps and amounts.
2. Register average order value and order count with one compute function each.
3. Materialize weekly offline snapshots and build a training set with a point-in-time join.
4. Materialize online values and serve them with a TTL check and compare them with the naive join to see the leakage.

### 12.3 Production-ready approach

A production-ready approach uses a real feature store such as Feast or a managed service. It schedules materialization and monitors online freshness and logs served feature values.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common and serious bug is training serving skew. The training code and the serving code compute the same named feature differently and the model quietly underperforms in production.

### 13.2 Debugging techniques

If a model performs worse in production than in offline evaluation log the feature values used for live predictions. Compare them with values the offline store gives for the same entities and times. Then check for future leakage in the training join.

### 13.3 Monitoring

Monitor feature freshness in the online store and the share of lookups that return missing or stale values.

### 13.4 Logging

Record which features and feature versions each training run used so the training set can be rebuilt exactly.

### 13.5 Security

Feature stores often hold customer level data such as spending and location. Apply access control per feature group and keep personal fields out unless a model truly needs them.

### 13.6 Cost optimization

Materialize online only the features that live models actually use. Keeping every feature fresh in a low latency database is expensive.

---

## 14. Summary

### 14.1 Key takeaways

- A feature store defines features once and serves them for training and live prediction.
- Point-in-time joins prevent future leakage in training sets.
- Shared logic for offline and online values prevents training serving skew.

### 14.2 Important points to remember

- Always build training data with point-in-time joins.
- Use one feature definition for both stores.
- Watch online freshness and set a TTL.

### 14.3 Quick revision

A feature store centrally defines and stores and serves features. It guarantees point-in-time correct training data and consistency between training and live serving while enabling reuse across models and teams. The next lesson covers experiment tracking which records the settings and data and features behind every training run.

