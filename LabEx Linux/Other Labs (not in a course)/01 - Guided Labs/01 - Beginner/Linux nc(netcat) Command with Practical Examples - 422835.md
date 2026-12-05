# Linux nc(netcat) Command with Practical Examples

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, Network Connection Inspection, Package Lifecycle, Command Lookup, Remote File Transfer, File Comparison |
| Lab page | [https://labex.io/labs/linux-linux-nc-netcat-command-with-practical-examples-422835](https://labex.io/labs/linux-linux-nc-netcat-command-with-practical-examples-422835) |

> Explore the powerful nc (netcat) command in Linux, learn how to use it for TCP and UDP server-client communication, and discover practical examples to enhance your networking skills.

## Steps

1. Introduction
2. Understanding the nc (netcat) Command *(checked)*
3. Setting Up TCP Communication with Netcat *(checked)*
4. UDP Communication with Netcat *(checked)*
5. File Transfer Using Netcat *(checked)*
6. Summary

---

## 1. Introduction

In this lab, you will learn about the nc (netcat) command, a versatile networking utility often referred to as the "Swiss Army knife" for TCP/IP connections in Linux. Netcat allows you to establish connections, listen on ports, and transfer data across network connections, making it an essential tool for network administrators and security professionals.

Throughout this lab, you will explore how to use netcat for both TCP and UDP communication protocols. You will set up simple server-client communications, and learn how netcat can be used for practical networking tasks like port scanning and file transfers.

By the end of this lab, you will have a solid understanding of how to use the nc command for various networking scenarios, strengthening your Linux networking skills and providing you with a powerful tool for debugging network issues.

> [Linux Commands Cheat Sheet](https://linux-commands.labex.io/)

## 2. Understanding the nc (netcat) Command

In this step, you will learn what netcat is, how to check if it is installed, and explore its basic usage options.

### What is Netcat?

Netcat (nc) is a command-line utility that reads and writes data across network connections using TCP or UDP protocols. It is designed to be a reliable back-end tool that can be used for network debugging, port scanning, file transfers, and more.

### Checking the Installation

First, let's verify that netcat is installed on your system by checking its version:

```bash
which nc
```

You should see output similar to:

```
/usr/bin/nc
```

If netcat is not installed, you can install it with:

```bash
sudo apt-get update
sudo apt-get install -y netcat
```

### Understanding Basic Netcat Options

Let's examine the basic options of the nc command by viewing its help information:

```bash
nc -h
```

This will display a list of available options. Some of the most common options include:

- `-l`: Listen mode (for inbound connections)
- `-p`: Specify the local port to listen on
- `-u`: Use UDP instead of TCP
- `-v`: Verbose output
- `-w`: Timeout for connections

Let's create a simple test to see if a specific port is open on a remote server. For example, to check if port 80 (HTTP) is open on `google.com`:

```bash
nc -zv google.com 80
```

The `-z` flag tells netcat to scan for listening daemons without sending any data, and `-v` enables verbose output. You should see output indicating whether the connection was successful:

```
Connection to google.com 80 port [tcp/http] succeeded!
```

This confirms that port 80 is open on `google.com` and accepting connections.

In the next steps, we will use netcat to establish actual communication between servers and clients using both TCP and UDP protocols.

*This step is checked by the lab.*

## 3. Setting Up TCP Communication with Netcat

In this step, you will learn how to use netcat to establish a TCP server and client communication. TCP (Transmission Control Protocol) is a connection-oriented protocol that provides reliable, ordered delivery of data.

### Understanding TCP Communication

TCP communication involves a server that listens for connections and a client that initiates the connection. Once the connection is established, both sides can send and receive data. TCP ensures that all data is delivered correctly and in the right order.

### Setting Up a TCP Server

To create a TCP server that listens on port 8080, open a terminal and run:

```bash
nc -l -p 8080
```

Here's what each option does:

- `-l`: Tells netcat to listen for incoming connections (server mode)
- `-p 8080`: Specifies port 8080 for the server to listen on

The server is now waiting for a client to connect. The terminal will appear to hang with no output - this is normal.

### Connecting with a TCP Client

To connect to the server you just created, open a new terminal and run:

```bash
nc localhost 8080
```

This command attempts to connect to a server running on the local machine (`localhost`) at port `8080`.

### Testing the TCP Connection

Now that you have both a server and client running, you can send messages between them:

1. In the client terminal, type a message and press Enter. For example:

   ```
   Hello from the client!
   ```

2. You should see this message appear in the server terminal.

3. In the server terminal, type a response and press Enter. For example:

   ```
   Hello from the server!
   ```

4. You should see this message appear in the client terminal.

This demonstrates bi-directional communication over TCP - both sides can send and receive data.

### Terminating the Connection

To close the connection:

- Press `Ctrl+C` in either terminal
- Or type `Ctrl+D` to send an EOF (End of File) signal

The connection will be terminated, and both the server and client processes will exit.

This simple example demonstrates the basic use of netcat for TCP communication. In real-world scenarios, this capability can be used for tasks like remote administration, transferring data between systems, or testing network applications.

*This step is checked by the lab.*

## 4. UDP Communication with Netcat

In this step, you will learn how to use netcat for UDP (User Datagram Protocol) communication, which differs significantly from TCP in how it handles data transmission.

### Understanding UDP vs TCP

Unlike TCP, UDP:

- Is connectionless - there's no formal connection established before data transfer
- Doesn't guarantee delivery or correct ordering of packets
- Has lower overhead and latency, making it useful for time-sensitive applications like gaming or video streaming

### Setting Up a UDP Server

To create a UDP server that listens on port 9090, open a terminal and run:

```bash
nc -u -l -p 9090
```

Here's what each option does:

- `-u`: Specifies to use UDP instead of the default TCP
- `-l`: Tells netcat to listen for incoming datagrams (server mode)
- `-p 9090`: Specifies port 9090 for the server to listen on

The server is now waiting for UDP datagrams to arrive. Like the TCP server, the terminal will appear to hang with no output until data arrives.

### Sending Data as a UDP Client

To send data to the UDP server, open a new terminal and run:

```bash
nc -u localhost 9090
```

This command allows you to send UDP datagrams to a server running on the local machine (`localhost`) at port `9090`.

### Testing the UDP Communication

Now that you have both a UDP server and client running, you can send messages:

1. In the client terminal, type a message and press Enter. For example:

   ```
   This is a UDP message
   ```

2. You should see this message appear in the server terminal.

3. In the server terminal, type a response and press Enter. For example:

   ```
   UDP response received
   ```

4. You should see this message appear in the client terminal.

### Understanding UDP Behavior

Unlike TCP, in UDP:

- The server doesn't track connections
- Each message is independent
- There's no acknowledgment of receipt by default
- Messages can be lost or arrive out of order in real network conditions

This makes UDP useful for applications where speed is more important than reliability, or where occasional packet loss is acceptable.

### Terminating the UDP Session

To close the UDP session:

- Press `Ctrl+C` in either terminal to terminate the process

Since UDP is connectionless, there's no formal "closing" of a connection - you're simply stopping the process from sending or receiving more datagrams.

UDP is commonly used in applications like DNS lookups, video streaming, online gaming, and other scenarios where low latency is more important than perfect reliability.

*This step is checked by the lab.*

## 5. File Transfer Using Netcat

In this step, you will learn how to use netcat to transfer files between systems, a practical application that demonstrates netcat's versatility beyond simple text communication.

### Understanding Netcat for File Transfer

Netcat can be used to transfer files between computers by:

1. Redirecting input from a file on the sender side
2. Redirecting output to a file on the receiver side

This approach requires no additional protocols like FTP or SCP, making it useful in scenarios where those tools might not be available.

### Setting Up the Receiver

First, let's set up the receiving end that will accept the file. Open a terminal and run:

```bash
nc -l -p 7000 > received_file.txt
```

This command:

- Sets up a listening server on port 7000
- Redirects any data received to a file named `received_file.txt`

### Creating a Test File to Send

Before sending, let's create a sample file to transfer. In a new terminal, run:

```bash
echo "This is a test file that will be transferred using netcat." > original_file.txt
echo "Netcat can be used for simple file transfers between systems." >> original_file.txt
echo "This demonstrates a practical use case of the nc command." >> original_file.txt

## View the file contents to confirm
cat original_file.txt
```

You should see the content of the file displayed in the terminal.

### Sending the File

Now, let's send the file to the receiver. In the same terminal where you created the file, run:

```bash
cat original_file.txt | nc localhost 7000
```

This command:

- Reads the content of `original_file.txt` using `cat`
- Pipes (`|`) this content to netcat
- Netcat sends the data to localhost on port 7000

The transfer happens immediately. After the transfer completes, the netcat process on the sending side will exit automatically, but the receiving side will continue to wait for more data.

### Verifying the Transfer

Once the file has been sent, press `Ctrl+C` in the receiver terminal to close the connection. Now, let's verify that the file was transferred correctly:

```bash
cat received_file.txt
```

You should see the same content that was in the original file, confirming a successful transfer.

### Comparing the Files

To ensure the transfer was perfect, you can compare the two files:

```bash
diff original_file.txt received_file.txt
```

If there's no output, it means the files are identical and the transfer was successful.

This file transfer method works not just on a local machine but also between different computers on a network. You would simply replace `localhost` with the IP address or hostname of the remote machine.

This technique can be especially useful in environments where traditional file transfer tools are unavailable or restricted, making netcat a valuable tool in a system administrator's toolkit.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have explored the versatile nc (netcat) command, a fundamental networking tool in Linux that provides powerful capabilities for network communication and troubleshooting.

You have learned:

- The basic concept of netcat and how to verify its installation on your system
- How to use netcat to establish TCP server-client communications, allowing for reliable, connection-oriented data transfer
- How to set up UDP communications with netcat, demonstrating the differences between connectionless UDP and connection-oriented TCP protocols
- How to leverage netcat for practical file transfers between systems without requiring additional file transfer protocols

These skills provide a foundation for more advanced networking tasks such as:

- Debugging network connectivity issues
- Testing firewall configurations
- Creating simple network services
- Performing basic security testing

Netcat's simplicity and versatility make it an essential tool for system administrators, network engineers, and security professionals. By mastering this "Swiss Army knife" of networking, you now have a powerful utility to add to your Linux toolkit.

For further exploration, consider investigating netcat's advanced features such as proxying connections, creating persistent listeners, or integrating netcat with scripts for automated network testing.

> [Linux Commands Cheat Sheet](https://linux-commands.labex.io/)

