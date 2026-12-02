# Mocking with unittest.mock

*Python › Testing*

Source: https://algorithmxlr8.io/languages/python/module-24-testing/python-mocking-with-unittest-mock

Every test written across this module so far genuinely tested simple, self-contained functions, but Module 17's requests library genuinely reached out over the real internet, testing that directly would be genuinely slow, unreliable, and would even genuinely cost real money on some real APIs. A Coimbatore courier company genuinely trains a new dispatcher using a real, physical training simulator, a genuine, real vehicle for actual deliveries, rather than a real, actual customer's live parcel for every single practice run. unittest.mock genuinely does the same thing for code, standing in for a real, slow, or external dependency during a test.

This topic covers unittest.mock, Python's own built-in tool for genuinely testing code that depends on something slow, unreliable, or external, without actually needing the real thing during a test.

![Mock object, genuinely stands in for a real slow dependency, a test stays fast and does not need the real thing](images/python-mocking-with-unittest-mock/1786107568809-934509489.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore courier company genuinely trains a new dispatcher using a real, physical training simulator standing in for an actual delivery vehicle, rather than risking a real, live customer parcel on every single practice run, the simulator genuinely behaves predictably and lets the trainee practice safely and quickly. unittest.mock.patch("requests.get") genuinely does the same thing, standing in for Module 17's real requests.get() during a test, so the test runs fast and predictably without an actual real network call.

### 1.2 The business problem

> **The business problem**
>
> A test genuinely calling Module 17's real requests.get() directly would be genuinely slow, unreliable if the real network is down, and could even cost genuine, real money on some paid APIs.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> unittest.mock genuinely stands in for a real, slow, or external dependency during a test, exactly the courier company's training simulator, keeping tests fast, predictable, and safe to run repeatedly.

---

## 2. Core Concepts

### 2.1 Mock(), genuinely a fake, controllable real object

Mock() genuinely creates a fake object that can genuinely stand in for anything, its return_value can be set directly to control exactly what it genuinely produces when called.

### 2.2 patch(), genuinely swapping in a Mock temporarily

@patch("requests.get") genuinely replaces the real requests.get with a Mock for the genuine duration of one test, automatically restoring the real one afterward.

### 2.3 mock.return_value, genuinely controlling the fake result

mock_get.return_value = fake_response genuinely tells the Mock exactly what to return when called, letting a test control the real, exact scenario being verified.

### 2.4 assert_called_with(), genuinely verifying how it was used

mock_get.assert_called_with(url) genuinely verifies the real, mocked function was actually called with the exact expected arguments.

| Tool | Genuine Real Role |
|---|---|
| Mock() | A fake, genuinely controllable stand-in object |
| patch() | Genuinely swaps in a Mock temporarily, for one test |
| return_value | Genuinely controls what the Mock produces when called |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, testing code that genuinely calls requests.get()**
>
> Add @patch("requests.get") directly above a genuine test function.Inside it, mock_get.return_value.json.return_value = {"price": 4500} genuinely sets the fake result.Call the real function being tested, exactly get_price(), it genuinely receives the fake response instead.Assert the real result matches what the fake, controlled response would produce.

![patch replaces the real network call, test genuinely controls exactly what it returns, no genuine real network request ever actually happens](images/python-mocking-with-unittest-mock/1786107571448-66509173.png)

---

## 4. Architecture & System Design

### 4.1 Isolating genuinely what is actually being tested

Mocking genuinely isolates the exact code being tested from its real, external dependencies, exactly the courier company's training simulator, letting a test verify real logic correctness without also depending on a genuinely slow, unreliable external system.

---

## 5. Examples

### 5.1 A simple example

A basic Mock() object genuinely created directly, with its return_value set and called manually to see the fake result.

### 5.2 A slightly bigger example

@patch() genuinely used to mock Module 17's requests.get(), testing a function that fetches real, external data.

### 5.3 A real-world production example

> **Real-world production example**
>
> The Coimbatore courier company's dispatch system genuinely mocks its own real vehicle-tracking API during testing, exactly this topic's real-life example, verifying the dispatch logic itself works correctly without depending on the actual, live vehicles or their real network connectivity.

---

## 6. Code Implementation

Here is the courier company's mocked vehicle-tracking test from this topic's production example, worked out fully in code.

```python
from unittest.mock import patch
import requests

def get_vehicle_status(vehicle_id):
    response = requests.get(f"https://api.example.com/vehicles/{vehicle_id}")
    data = response.json()
    return data["status"]

@patch("requests.get")
def test_get_vehicle_status(mock_get):
    mock_get.return_value.json.return_value = {"status": "On Route"}

    result = get_vehicle_status("TN37AB1234")

    assert result == "On Route"
    mock_get.assert_called_with("https://api.example.com/vehicles/TN37AB1234")

test_get_vehicle_status()
print("Mocked test passed, no real network call was made")
```

---

## 7. Libraries & Ecosystem

- unittest.mock, genuinely part of Python's own standard library, works correctly alongside the previous topic's pytest too.
- Module 17's requests library, the exact real dependency most commonly mocked in tests across this entire course.
- Module 24's final topic, test organization and fixtures, covers genuinely organizing tests like this one cleanly at real scale.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps a test genuinely fast, no real, slow network or file operation actually happens.
- Lets a test genuinely control the exact scenario, exactly this topic's "On Route" fake status.
- assert_called_with() genuinely verifies the real code under test used its dependency correctly.

### 8.2 Limitations

- A genuinely mocked test verifies logic correctness, but not that the real, actual external API genuinely still behaves the same way.
- Overusing mocks everywhere can genuinely hide a real integration problem that only appears with the actual, real dependency.

### 8.3 Alternatives to consider

For genuinely verifying an actual, real integration works correctly, a separate, deliberately real integration test, run less frequently, complements this topic's mocked unit tests.

---

## 9. Best Practices

- Mock genuinely external, slow, or unreliable dependencies, exactly Module 17's requests calls, never the real logic actually being tested.
- Use assert_called_with() to genuinely verify the dependency was used correctly, not just that a result was returned.
- Keep a genuinely separate, smaller set of real integration tests alongside a larger set of fast, mocked unit tests.

---

## 10. Real Company Usage

Every genuinely real production codebase making external API calls, exactly this topic's vehicle tracking example, relies on mocking to keep its real test suite fast and reliable.

Code review at professional companies commonly flags a genuinely new test making a real network call directly, requesting it be mocked instead.

---

## 11. Hands-on Project

Let us build a small genuine test mocking a weather API call, verifying a temperature-alert function works correctly.

```python
from unittest.mock import patch
import requests

def check_temperature_alert(city):
    response = requests.get(f"https://api.example.com/weather/{city}")
    data = response.json()
    temp = data["temperature"]
    if temp > 40:
        return f"Heat alert for {city}: {temp}C"
    return f"{city}: {temp}C, normal"

@patch("requests.get")
def test_heat_alert_triggers(mock_get):
    mock_get.return_value.json.return_value = {"temperature": 44}
    result = check_temperature_alert("Coimbatore")
    assert result == "Heat alert for Coimbatore: 44C"

@patch("requests.get")
def test_normal_temperature_no_alert(mock_get):
    mock_get.return_value.json.return_value = {"temperature": 32}
    result = check_temperature_alert("Coimbatore")
    assert result == "Coimbatore: 32C, normal"

test_heat_alert_triggers()
test_normal_temperature_no_alert()
print("Both mocked weather tests passed")
```

Run this program and see two genuinely distinct temperature scenarios tested correctly, both without ever making a real, actual network call, exactly this topic's core mocking idea proven live on a fresh, real problem.

---

## 12. Production Tips & Debugging

- A genuinely slow, flaky test almost always means a real, external dependency was never actually mocked.
- Double-check the genuine, exact string passed to @patch(), it must match exactly where the real function is actually imported and used.
- Use mock_get.assert_called_with() to genuinely confirm the code under test called its dependency the correct real way.

> **Common mistake**
>
> Genuinely patching the wrong, exact location, exactly @patch("mymodule.requests.get") when the function actually calls requests.get directly, rather than through mymodule, patch() must genuinely target exactly where the real dependency is looked up, not merely where it was originally defined.

---

## 13. Summary

unittest.mock genuinely stands in for a real, slow, or external dependency during a test, exactly the Coimbatore courier company's training simulator standing in for an actual, real delivery vehicle, keeping tests fast, predictable, and safe to run repeatedly.

- Mock() and @patch() genuinely create and swap in a fake, controllable stand-in object for the real duration of one test.
- return_value genuinely controls the fake result, assert_called_with() genuinely verifies correct real usage.
- The final topic in this module, test organization and fixtures, covers genuinely structuring many tests like these ones cleanly.
