# What is the difference between Event Grid's push model and Event Hubs' stream model

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-event-grids-push-model-and-event-hubs-stream-model

#### **Interviewer:**

What is the difference between Event Grid's push model and Event Hubs' stream model?

#### **Himanshu:**

Event Grid pushes individual events directly to subscribers as they occur rather than requiring consumers to pull from a stream.

Event Hubs requires consumers to actively pull and process events from a continuously flowing stream at their own pace.

#### **Interviewer:**

Why does this push versus pull distinction matter for how each service handles very different event volume patterns?

#### **Himanshu:**

- Pushing works well for discrete lower volume events where immediate reactive delivery matters
- Pulling from a stream lets consumers process high volume continuous data at a pace they can truly sustain
- That difference in consumption model directly reflects each service's intended volume and processing pattern

#### **Interviewer:**

What would happen if a high volume streaming workload tried to use Event Grid's push model instead of Event Hubs?

#### **Himanshu:**

Pushing millions of events per second directly to subscribers would overwhelm most consumers unable to keep pace with that volume.

That mismatch is exactly why Event Hubs's pull based stream model exists specifically for high volume continuous data.

#### **Interviewer:**

Would a consumer processing a low volume of discrete events benefit from Event Hubs's pull model over Event Grid's push?

#### **Himanshu:**

Not particularly the added complexity of stream processing provides little benefit for infrequent low volume discrete events.

Event Grid's simpler push model is usually the better fit for that kind of lower volume reactive event pattern.

#### **Interviewer:**

Have you chosen between these two consumption models for a real event driven workload based on its actual volume characteristics?

#### **Himanshu:**

Yes a low volume infrastructure notification workflow used Event Grid's push model given how infrequent those specific events truly were.

A separate high volume telemetry pipeline needed Event Hubs's pull based stream model to handle its continuous high throughput data.

Both choices reflected matching the consumption model to the real event volume rather than defaulting to whichever service was more familiar.
