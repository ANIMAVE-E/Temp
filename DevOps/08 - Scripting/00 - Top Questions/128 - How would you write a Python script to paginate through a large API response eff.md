# How would you write a Python script to paginate through a large API response efficiently

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-paginate-through-a-large-api-response-efficiently

#### **Interviewer:**

How would you write a Python script to paginate through a large API response efficiently?

#### **Himanshu:**

Using a loop that follows the API's pagination token processing each page as it arrives rather than accumulating everything.

That streaming style processing keeps memory usage constant regardless of how many total pages the response has.

#### **Interviewer:**

Why would you process each page immediately rather than collecting every page before doing any real processing?

#### **Himanshu:**

- Collecting everything first wastes memory holding data that could be processed incrementally
- Immediate processing lets the script start producing useful output before pagination even finishes
- That incremental approach scales far better against a response with an unpredictable actual total size

#### **Interviewer:**

What would you do if the API's pagination stopped returning a next token unexpectedly early?

#### **Himanshu:**

Logging that unexpected end clearly and comparing the actual total retrieved count against any expected total if available.

That comparison helps catch a case where pagination stopped prematurely due to an API issue rather than completion.

#### **Interviewer:**

Would you add rate limiting awareness to this pagination loop given how many actual requests it might make?

#### **Himanshu:**

Yes a large paginated response could trigger many sequential requests risking actual rate limiting from the API.

Adding backoff handling for rate limit responses keeps the pagination loop resilient rather than failing partway through.

#### **Interviewer:**

Have you written this kind of efficient pagination script and did it handle a real large response well?

#### **Himanshu:**

Yes a script paginated through tens of thousands of records from an internal API processing each page as it arrived.

That streaming approach kept memory usage low and let us start acting on early results before pagination had finished.

Without that incremental design the script would have needed far more memory to hold the entire actual response at once.
