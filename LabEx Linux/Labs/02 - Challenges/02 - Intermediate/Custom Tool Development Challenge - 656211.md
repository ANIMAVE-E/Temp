# Custom Tool Development Challenge

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Modules and Imports, File Reading and Writing, Attack Surface, Functions, Concurrent Futures, Web Application Risks, Exceptions, Security Reporting, Command-Line Arguments, Loops, Remediation Validation, Module Execution, File Viewing |
| Lab page | [https://labex.io/labs/linux-custom-tool-development-challenge-656211](https://labex.io/labs/linux-custom-tool-development-challenge-656211) |

> In this challenge, you will build a unified Python security tool that performs multithreaded port scanning, automated directory fuzzing, and structured logging against a target IP address.

## Steps

1. Introduction
2. Implement the Port Scanning Engine *(checked)*
3. Integrate the Fuzzing Module *(checked)*
4. Chain the Logic Together *(checked)*
5. Execute and Verify Output *(checked)*
6. Summary

---

## 1. Introduction

You are a newly hired security automation engineer joining a fast-paced infrastructure team. During your first week, you notice that the team relies on multiple disjointed, manual tools for initial network reconnaissance. Every time a new server is deployed, engineers have to manually run a port scanner, wait for the results, and then manually launch a directory fuzzer against any discovered web services to ensure no sensitive endpoints are exposed.

Your manager has tasked you with a critical mission: build a custom, all-in-one Python script that automates this entire workflow. Your tool needs to accept a target IP address, rapidly scan for open web ports using multithreading, automatically fuzz those ports for hidden directories, and save everything into a cleanly formatted log file.

Successfully completing this challenge will not only save your team hours of manual work but also prove your ability to integrate networking, multithreading, and file I/O operations into a cohesive Python application.

## 2. Implement the Port Scanning Engine

Your first objective is to lay the foundation of your security tool by building a fast port scanner. Network scanning can be slow if done sequentially, so you will need to implement multithreading to check multiple ports simultaneously.

You will create the main Python file for your tool and write the logic to attempt socket connections to a range of ports. To keep the execution time reasonable for this challenge, your scanner should focus on a specific range of common alternative web ports.

### Tasks

- Create a Python script named `security_tool.py` in your project directory.
- Implement a function that attempts a socket connection to a specific IP and port to check if it is open.
- Implement a multithreaded scanner function that takes an IP and a range of ports, returning a list of the open ones.

### Requirements

- All work must be done in the `~/project` directory.
- The script must be named `security_tool.py`.
- Use the built-in `socket` module for network connections.
- Set a short timeout (e.g., `0.5` seconds) on your socket connections to prevent hanging.
- Use `concurrent.futures.ThreadPoolExecutor` or the `threading` module to scan ports concurrently.
- For this challenge, configure your scanner to check ports in the range `8000` to `8100`.

### Examples

If you test your Step 1 code with:

```bash
python3 -c "from security_tool import port_scanner; print(port_scanner('127.0.0.1', range(8000, 8101)))"
```

you should see output similar to:

```plaintext
[8080, 8081]
```

### Hints

<details>
<summary>Hint: Socket Connections</summary>

Think about how the `socket.connect_ex()` method works. It returns `0` if the connection is successful (meaning the port is open) and an error indicator otherwise. Don't forget to set a timeout on the socket object before attempting the connection.
</details>

<details>
<summary>Hint: Multithreading</summary>

Consider using `ThreadPoolExecutor` from the `concurrent.futures` module. It allows you to easily map a function over an iterable (like a list of ports) and manage a pool of worker threads cleanly.
</details>

*This step is checked by the lab.*

## 3. Integrate the Fuzzing Module

Now that your tool can identify open ports, the next step is to discover hidden content hosted on those ports. You will build a directory fuzzing module that takes an open port and attempts to access various common directory names.

The environment has been pre-configured with a wordlist file containing potential directory names. Your fuzzer will read this file, construct URLs, and make HTTP GET requests. If the server responds with a successful status code, you have found a valid directory!

### Tasks

- Add a directory fuzzing function to your `security_tool.py` script.
- Read the directory names from the provided wordlist file.
- Construct URLs and make HTTP requests to discover valid directories on a given open port.

### Requirements

- Update the existing `~/project/security_tool.py` file.
- The wordlist is located at `/home/labex/project/resources/wordlist.txt`.
- Use the built-in `urllib.request` module to make HTTP GET requests.
- Construct URLs in the format `http://<IP>:<PORT>/<DIRECTORY>/`.
- A directory is considered valid if the HTTP response status code is `200`.
- Handle HTTP errors gracefully (e.g., `404 Not Found` will raise an exception in `urllib` that you must catch).

### Examples

If you test your Step 2 code with:

```bash
python3 -c "from security_tool import dir_fuzzer; print(dir_fuzzer('127.0.0.1', 8080, '/home/labex/project/resources/wordlist.txt'))"
```

you should see output similar to:

```plaintext
['admin', 'uploads']
```

### Hints

<details>
<summary>Hint: HTTP Requests</summary>

Think about using `urllib.request.urlopen()`. When you request a URL that doesn't exist, the server returns a 404 error, which causes `urllib` to raise a `urllib.error.HTTPError` or `urllib.error.URLError`. You will need a `try...except` block to handle these gracefully and only record the directories that succeed.
</details>

<details>
<summary>Hint: Reading the Wordlist</summary>

Remember to strip newline characters (`\n`) when reading lines from the wordlist file, otherwise your constructed URLs will be malformed. The `.read().splitlines()` method is very useful for this.
</details>

*This step is checked by the lab.*

## 4. Chain the Logic Together

With both the scanning and fuzzing engines built, it is time to wire them together into a unified, automated workflow. A good security tool should be easy to run from the command line and should save its findings for later review.

You will implement the main execution block of your script. It needs to accept the target IP address as a command-line argument, run the port scanner, pass any discovered open ports directly into the fuzzer, and finally write a structured report to a log file.

### Tasks

- Parse the target IP address from the command-line arguments.
- Execute the port scanner, and iterate through the results to execute the fuzzer on every open port found.
- Save the discovered open ports and valid directories into a structured log file.

### Requirements

- Update the existing `~/project/security_tool.py` file.
- Use the `sys` module to read command-line arguments.
- The script should exit gracefully with a usage message if the IP argument is missing.
- The output file must be named `scan_results.log` and saved in the `~/project` directory.
- The log file should clearly associate each open port with the hidden directories found on it.

### Examples

After you complete Step 3 and run the finished script in Step 4, the beginning of `scan_results.log` should look similar to:

```plaintext
Automated Scan Results for 127.0.0.1
========================================
```

### Hints

<details>
<summary>Hint: Command Line Arguments</summary>

Consider how Python scripts read arguments passed from the terminal. The `sys.argv` list contains the script name at index 0 and the passed arguments starting at index 1. Check the length of this list to ensure the user provided an IP.
</details>

<details>
<summary>Hint: File Operations</summary>

Think about the mode you need to open the log file in to write your findings. Using a `with open(..., "w") as f:` block ensures the file is properly created and closed after you finish writing your formatted strings.
</details>

*This step is checked by the lab.*

## 5. Execute and Verify Output

Your automated security tool is now complete! The final step is to test it in a live scenario. The environment initialization script has already started two hidden web servers on your local machine, hosting secret directories.

You will execute your script against the local loopback address. If everything is wired correctly, your tool will scan the port range, identify the running web servers, fuzz them using the provided wordlist, and generate the final report.

### Tasks

- Run your `security_tool.py` script against the localhost IP address.
- Ensure the script completes successfully and generates the log file.
- View the contents of the log file to verify it captured the open ports and the hidden directories.

### Requirements

- Run the script from the `~/project` directory.
- Execute the script targeting `127.0.0.1`.
- The final output must be located at `/home/labex/project/scan_results.log`.

### Examples

When you run the completed script with:

```bash
python3 security_tool.py 127.0.0.1
```

you should see progress output similar to:

```plaintext
[*] Starting scan against 127.0.0.1...
[*] Found 2 open ports.
[*] Fuzzing directories on port 8080...
[*] Fuzzing directories on port 8081...
[*] Saving results to /home/labex/project/scan_results.log...
[*] Process finished successfully.
```

### Hints

<details>
<summary>Hint: Execution</summary>

Think about how to run a Python script from the terminal while passing an argument. You will need to use the `python3` command followed by your script name and the target IP address.
</details>

<details>
<summary>Hint: Viewing Files</summary>

Once the script finishes, use a command-line utility like `cat` or `less` to print the contents of `scan_results.log` to your terminal screen to verify the formatting.
</details>

*This step is checked by the lab.*

## 6. Summary

By combining multithreaded port scanning and concurrent directory fuzzing into a single script, you have dramatically streamlined the initial reconnaissance phase of security assessments. You learned how to handle network sockets, manage concurrent tasks, perform HTTP requests, and format the output into structured log files.

These are the same core principles used by industry-standard tools like Nmap, Gobuster, and custom Red Team scripts. You now have the foundational skills to continue expanding this tool with new features like vulnerability checks, banner grabbing, or API integrations.

