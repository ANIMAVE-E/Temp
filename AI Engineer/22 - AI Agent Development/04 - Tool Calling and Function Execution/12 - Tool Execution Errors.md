# Tool Execution Errors

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-execution-errors

Outside systems fail in many ways. A token expires. Dates clash. A server is busy or broken. Each failure arrives as a status code and a body of text written for programmers. If that raw error reaches the model it may misread it or retry something hopeless or even show private details to a user. Tool execution errors must be mapped into a form the model can understand and act on.

![A raw API error with a status and a body goes into an error mapper. Out comes a tool error with a code and a safe message plus a retryable flag and a hint. The model then picks the next move](../images/aad-tool-execution-errors/overview.png)

*The mapper turns programmer errors into clear facts and a suggested next move.*

In this lesson you will build an error mapper and let the runtime fix the errors it can handle on its own.

---

## 1. Understanding Tool Execution Errors

A tool execution error is any failure that happens while a tool talks to an outside system.

### 1.1 Why Raw Errors Confuse the Model

Raw errors are short and technical. A 401 means the request was not authenticated. Most often a token has expired. The model may read it as not allowed or not available. A 409 means a clash but the text may only say conflict. Stack traces are long and full of internal names and sometimes secrets.

### 1.2 What the Model Needs

The model needs four things for every error. A short code. A plain message that is safe to show. Whether trying again could help. A hint about the next move. With these it can choose well without knowing how the outside system works. Send the mapped error back as a normal tool result and never let the exception crash the agent loop. Anthropic tool results have an is_error flag and MCP tool results have an isError flag. Set it to true for these results.

> 💡 **Think of It Like This**
> 
> Think of the post office in Police Bazar in Shillong handling letters that could not be delivered. A careless office sends a letter back with nothing written on it. The sender has no idea what went wrong.
> 
> A good post office stamps a clear reason on every returned letter. Addressee moved. Address incomplete. Postage not enough. The sender knows at once whether to fix the address or add a stamp or simply try again later.
> 
> **The returned letter is a failed tool call. The stamped reason is the error code and message. Knowing whether to fix or wait is the retryable flag and the hint.**

---

## 2. A Real Story: The Calendar Sync

Homestays list rooms on several booking sites. When one site takes a booking the others must block those dates.

### 2.1 The Setup

Daphisha runs a homestay in Shillong listed on five booking sites. Her nephew Kyrshan built an agent that blocks dates on every site when a guest books directly with her. The tool for each site returned whatever error the site sent.

### 2.2 What Went Wrong

When one site's login token expired the agent read the 401 error as dates not available and told Daphisha the room was taken. A clash on another site was retried ten times. Once a server error included a stack trace with a database password and the agent pasted it into the chat. Most days Daphisha simply heard sync failed with no idea how to fix it.

### 2.3 Errors Mapped for the Model

Kyrshan added an error mapper. Each status code becomes a short code with a safe message and a retryable flag and a hint. The runtime refreshes an expired token by itself. Server errors never show their internal text. At the end the agent reports which sites were blocked and which will be retried and which need Daphisha.

![Comparison of raw errors passed on which misread a token problem and retried a clash and leaked a password against errors mapped with a code and safe message and retryable flag and hint](../images/aad-tool-execution-errors/errors-compare.png)

*The sites failed in the same ways. Mapping turned confusion into clear next steps.*

> 💡 **Step by Step**
> 
> - A guest books 24 to 26 December directly with Daphisha.
> - StayHub replies 401 because the token expired. The runtime refreshes it and the second try succeeds.
> - TripNest replies 409 because another guest booked those dates there. It is not retryable and the hint says to offer other dates.
> - HillRooms replies 429 and asks to wait 30 seconds. It is marked retryable.
> - OldListing replies 404 because that listing was removed. It is not retryable and the hint asks Daphisha to check the listing ID.
> - MistyStays replies 500 with a stack trace. The model only sees The booking site had an internal error.
> - The agent tells Daphisha one site is blocked and two will be retried and two need her attention.

---

## 3. Mapping Common Errors

Most outside APIs use the same family of status codes. Map each one once in the runtime.

| Status | Code | Retryable | Hint for the Model |
|---|---|---|---|
| 400 | BAD_REQUEST | No | Fix the inputs named in the message |
| 401 | AUTH_EXPIRED | Yes | The runtime refreshes the token |
| 404 | NOT_FOUND | No | Ask a person to check the ID |
| 409 | CONFLICT | No | Offer another option |
| 429 | RATE_LIMITED | Yes | Wait for the time the site gives |
| 500 | SERVER_ERROR | Yes | Try once more later |

> **Golden Rule**
> 
> Never show raw error text from an outside system to a user. Stack traces can contain passwords and internal details.

---

## 4. Errors the Runtime Fixes Alone

Some errors have nothing to do with the user's request. The runtime should fix them quietly.

![A tool error is checked to see whether the runtime can fix it alone. If yes the runtime refreshes the token and tries once more. If no it sends a clear error to the model](../images/aad-tool-execution-errors/who-fixes.png)

*Fix plumbing problems in the runtime. Send real decisions to the model.*

These are good candidates for the runtime to handle by itself.

- **Expired tokens:** Refresh and try once more. The model never needs to know.
- **Short rate limits:** Wait the few seconds the site asks for and try again.
- **Partial success:** Record which parts already worked so a retry repeats only the parts that failed.

Errors that change what the user should be told such as a booking clash must always go to the model.

---

## 5. Build an Error Mapper in Python

Here is Kyrshan's mapper with five fake booking sites that fail in different ways. The runtime refreshes the expired token by itself and maps every other failure.

### 5.1 The Full Code

```python
class ApiError(Exception):
    def __init__(self, status, body, retry_after=None):
        super().__init__(body)
        self.status = status
        self.body = body
        self.retry_after = retry_after


ERROR_MAP = {
    400: ("BAD_REQUEST", False, "Fix the inputs named in the message"),
    401: ("AUTH_EXPIRED", True, "The runtime refreshes the token and tries again"),
    404: ("NOT_FOUND", False, "Ask the owner to check the listing ID in settings"),
    409: ("CONFLICT", False, "These dates are already taken on this site. Offer other dates"),
    429: ("RATE_LIMITED", True, "Wait and try again"),
    500: ("SERVER_ERROR", True, "Try once more in a few minutes"),
}
SAFE_MESSAGES = {500: "The booking site had an internal error"}

state = {"token_fresh": False}


def block_dates(site, dates):
    if site == "StayHub" and not state["token_fresh"]:
        raise ApiError(401, "token expired")
    if site == "TripNest":
        raise ApiError(409, "dates 24 to 26 Dec already booked by another guest")
    if site == "HillRooms":
        raise ApiError(429, "too many requests", retry_after=30)
    if site == "OldListing":
        raise ApiError(404, "listing 88213 not found")
    if site == "MistyStays":
        raise ApiError(500, "Traceback (most recent call last): app.py line 88 KeyError room_id DB_PASSWORD=s3cr3t")
    return {"site": site, "blocked": dates}


def refresh_token():
    state["token_fresh"] = True


def to_tool_error(error):
    code, retryable, hint = ERROR_MAP.get(error.status, ("UNKNOWN", False, "Ask a person to look at this"))
    message = SAFE_MESSAGES.get(error.status, error.body)
    if error.status == 429:
        hint = f"Wait {error.retry_after} seconds and try again"
    return {"ok": False, "error": {"code": code, "message": message, "retryable": retryable, "hint": hint}}


def call_tool(site, dates):
    try:
        return {"ok": True, "data": block_dates(site, dates)}
    except ApiError as error:
        if error.status == 401:
            refresh_token()
            try:
                return {"ok": True, "data": block_dates(site, dates), "note": "token refreshed"}
            except ApiError as again:
                return to_tool_error(again)
        return to_tool_error(error)


if __name__ == "__main__":
    dates = "24 to 26 Dec"
    results = {}
    for site in ["StayHub", "TripNest", "HillRooms", "OldListing", "MistyStays"]:
        results[site] = outcome = call_tool(site, dates)
        if outcome["ok"]:
            print(f"{site:11} blocked {dates}{' after a token refresh' if outcome.get('note') else ''}")
        else:
            e = outcome["error"]
            print(f"{site:11} {e['code']:13} retryable {str(e['retryable']).lower():5} {e['message']}")
            print(f"{'':11} hint: {e['hint']}")
    done = [s for s, o in results.items() if o["ok"]]
    later = [s for s, o in results.items() if not o["ok"] and o["error"]["retryable"]]
    stuck = [s for s, o in results.items() if not o["ok"] and not o["error"]["retryable"]]
    print()
    print(f"Blocked on {done}. Will retry {later}. Needs the owner {stuck}.")
```

### 5.2 What You Will See

Save the file as `calendar_errors.py` and run `python calendar_errors.py`.

```text
StayHub     blocked 24 to 26 Dec after a token refresh
TripNest    CONFLICT      retryable false dates 24 to 26 Dec already booked by another guest
            hint: These dates are already taken on this site. Offer other dates
HillRooms   RATE_LIMITED  retryable true  too many requests
            hint: Wait 30 seconds and try again
OldListing  NOT_FOUND     retryable false listing 88213 not found
            hint: Ask the owner to check the listing ID in settings
MistyStays  SERVER_ERROR  retryable true  The booking site had an internal error
            hint: Try once more in a few minutes

Blocked on ['StayHub']. Will retry ['HillRooms', 'MistyStays']. Needs the owner ['TripNest', 'OldListing'].
```

### 5.3 How the Code Works

1. **ApiError.** Holds the status and the raw body and any wait time the site requests.
2. **ERROR_MAP.** Turns each status into a code and a retryable flag and a hint.
3. **SAFE_MESSAGES.** Replaces the raw body of server errors so internal details never leak. Here only 500 is covered. In production check other bodies too because some APIs echo internal details in 4xx errors as well.
4. **call_tool.** On a 401 it refreshes the token and tries once more. Every other error goes through the mapper.
5. **The summary.** Splits sites into blocked and will retry and needs the owner.

### 5.4 Try These Changes Yourself

1. Make StayHub fail again after the refresh and see the error reach the model.
2. Add a 503 status for a site under maintenance and choose its code and hint.
3. Make HillRooms succeed after waiting and move it into the blocked list.

---

## 6. Common Mistakes

Error handling mistakes often hurt users more than the original failure.

### 6.1 Mistakes Teams Make

- Passing raw status codes and error bodies straight to the model.
- Showing stack traces or internal messages to users.
- Retrying clashes and other errors that can never succeed.
- Making the model deal with expired tokens.
- Reporting a multi step failure without saying which parts worked.

> **Golden Rule**
> 
> Every error the model sees should carry a hint. A model with a clear next move rarely makes things worse.

---

## 7. Interview Questions

These questions check whether you can make agents behave well when integrations fail.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why map raw API errors before the model sees them? | Raw errors are technical and can be misread or leak private details. |
| What should a mapped tool error contain? | A code and a safe message and a retryable flag and a hint. |
| Which errors should the runtime fix alone? | Plumbing problems such as expired tokens and short rate limits. |
| Is a 409 conflict worth retrying? | No. The clash will not go away on its own. |
| How should partial success be reported? | List exactly which parts worked and which failed and why. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Raw errors are written for programmers and not for models.
- Map each status to a code and safe message and retryable flag and hint.
- Never show internal error text to users.
- Let the runtime fix plumbing errors such as expired tokens.
- Never retry clashes or missing records.
- Report partial success clearly.

### 8.2 What Comes Next

Some errors are worth retrying. In the next lesson **Retries and Timeouts** you will retry safely within a deadline and stop calling a service that keeps failing.

