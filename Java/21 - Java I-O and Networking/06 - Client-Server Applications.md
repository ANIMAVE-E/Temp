# Client-Server Applications

*Java › Java I/O and Networking*

Source: https://algorithmxlr8.io/languages/java/module-21-java-i-o-and-networking/client-server-applications

Socket Programming built a single client talking to a single server. TCP and UDP explained the two protocols underneath that connection and when each one is the right call. This closing topic of Module 21 pulls everything together into something closer to a real application, a small chat style server that many clients can connect to at once.  
Handling more than one client at a time is exactly where multithreading, covered fully in Module 17, meets networking, each accepted connection gets handed off to its own thread so the server can keep listening for new clients while it is still talking to existing ones.

---

## 1. The Problem with a Single Threaded Server

Every server built in Socket Programming and TCP called accept() once, handled that one client fully, and then either exited or looped back for the next client only after the first one was completely done. That approach has a real limitation, while the server is busy reading and writing to client A, it cannot call accept() again, so client B sits waiting even if it tried to connect immediately.  
A single thread simply cannot do two blocking things at once, it is either waiting on accept() for a new connection, or waiting on read() for data from a client already connected, never both at the same moment.

![ServerSocket accept runs in a loop, one client connects, the server handles that client fully while blocking, and a second client waits the whole time](images/client-server-applications/1784368039555-675220181.png)

*This is precisely the gap a real chat server, where many people are connected simultaneously, cannot tolerate.*

---

## 2. One Thread per Client Connection

The fix follows directly from Creating Threads and Runnable Interface in Module 17, the moment accept() returns a new Socket, the main thread hands that socket off to a brand new thread and immediately loops back to call accept() again. The main thread's only job becomes accepting connections, never handling one directly itself.  
Each client's own thread then handles that one client's reading and writing independently, blocked on that client's socket without blocking any other client, or the main thread, in the process.

![The main thread runs accept in a loop, and as client one, two, and three each connect, a new thread is created for each one](images/client-server-applications/1784368042114-365504366.png)

*One accepting thread, and one worker thread per connected client, running independently of each other.*

```java
import java.io.*;
import java.net.ServerSocket;
import java.net.Socket;
import java.util.*;

public class ChatServer {
    private static final List<PrintWriter> clientWriters =
            Collections.synchronizedList(new ArrayList<>());

    public static void main(String[] args) throws IOException {
        int port = 7000;
        try (ServerSocket serverSocket = new ServerSocket(port)) {
            System.out.println("Chat server listening on port " + port);

            while (true) {
                Socket clientSocket = serverSocket.accept();
                System.out.println("New client connected: " + clientSocket.getInetAddress());
                Thread worker = new Thread(new ClientHandler(clientSocket, clientWriters));
                worker.start();
            }
        }
    }
}
```

![accept returns a Socket, which is wrapped in a ClientHandler, a new thread is started for it, and the main thread loops back to accept again](images/client-server-applications/1784368044161-531238254.png)

*This loop never blocks on any one client, it only ever blocks briefly on accept waiting for the next connection.*

> **Runnable, Not Extending Thread**
>
> ChatServer wraps each connection in a class implementing Runnable and passes it to new Thread(...), exactly the pattern recommended in Runnable Interface, rather than subclassing Thread directly. This keeps ClientHandler free to extend some other class later if needed, since Java does not allow extending two classes at once.

---

## 3. The ClientHandler, Each Client Gets Its Own Thread Body

ClientHandler holds one client's Socket and a reference to the shared list of every connected client's PrintWriter. Its run() method, executed on its own dedicated thread, adds its own writer to that shared list, then loops reading lines from its client and broadcasting each one out to every writer currently in the list, turning a simple echo into an actual group chat.

```java
import java.io.*;
import java.net.Socket;
import java.util.List;

public class ClientHandler implements Runnable {
    private final Socket socket;
    private final List<PrintWriter> clientWriters;

    public ClientHandler(Socket socket, List<PrintWriter> clientWriters) {
        this.socket = socket;
        this.clientWriters = clientWriters;
    }

    @Override
    public void run() {
        PrintWriter out = null;
        try {
            BufferedReader in = new BufferedReader(new InputStreamReader(socket.getInputStream()));
            out = new PrintWriter(socket.getOutputStream(), true);
            clientWriters.add(out);

            String line;
            while ((line = in.readLine()) != null) {
                broadcast(line);
            }
        } catch (IOException e) {
            System.out.println("Client disconnected unexpectedly");
        } finally {
            if (out != null) {
                clientWriters.remove(out);
            }
            try {
                socket.close();
            } catch (IOException ignored) {
            }
        }
    }

    private void broadcast(String message) {
        synchronized (clientWriters) {
            for (PrintWriter writer : clientWriters) {
                writer.println(message);
            }
        }
    }
}
```

---

## 4. Broadcasting, and Why the Shared List Needs Synchronization

Every ClientHandler thread shares the exact same clientWriters list, that is precisely how one client's message reaches every other connected client. When client B sends a message, its thread reads that one line and writes it out to every PrintWriter currently in the shared list, including writers being read and written by completely different threads at that same instant.  
This is exactly the shared mutable state problem Synchronization in Module 17 covers, multiple threads reading and modifying one shared list at once can corrupt it without protection. ChatServer guards this two separate ways, Collections.synchronizedList wraps the list itself, and the synchronized block around the broadcast loop prevents one thread from iterating the list while another thread is adding or removing an entry from it.

![Client B sends a chat message, its thread reads the line, the shared writer list is iterated, and the message is written to every connected client](images/client-server-applications/1784368045755-322181646.png)

*Broadcasting is just looping over a shared list, the interesting part is making that loop safe when many threads touch the same list.*

![The shared list of client writers is read and written by the thread for client one and the thread for client two, and synchronized access prevents the list from being corrupted](images/client-server-applications/1784368047496-916816383.png)

*Two different mechanisms working together, a synchronized collection and a synchronized block, exactly as Synchronization describes for protecting shared state.*

> **A Simple Chat Client to Talk to ChatServer**
>
> A client for ChatServer looks almost identical to TcpConversationClient from the TCP topic, connect with a Socket, then run two things at once, a loop reading lines typed at the keyboard and sending them, and a separate thread continuously reading whatever the server sends back and printing it, since messages from other clients can arrive at any moment, not just as a direct reply.

---

## 5. Blocking I/O and Its Real Limitation

The thread per client model in this topic is genuinely correct and is exactly how a great many real Java network applications are built. It does have a real ceiling though, every connected client ties up one full operating system thread for as long as that client stays connected, and each thread carries its own memory for its call stack plus real scheduling overhead for the OS to manage.  
For a chat server with dozens or even a few thousand simultaneous clients, this is not a practical problem. Ten thousand or a hundred thousand simultaneous connections, the kind a large scale production service might need to handle, is where the cost of one OS thread per connection genuinely starts to add up.

![One OS thread per connected client works fine at moderate scale, but thousands of clients means thousands of threads, and the memory and scheduling overhead grows accordingly](images/client-server-applications/1784368049796-975770385.png)

*This is the specific scaling wall the thread per client model eventually hits, not a bug, a real resource tradeoff.*

---

## 6. A Brief Mention of NIO and Asynchronous Approaches

Java's **java.nio** package, the same package family covered for files back in Module 16's NIO Package topic, also offers a networking counterpart built around a **Selector**. Instead of one blocking thread per connection, a Selector lets a single thread, or a small handful of them, monitor many sockets at once and react only when one of them actually has data ready, without ever blocking on any single connection.  
This topic does not go deep into that model, it is a genuinely different way of thinking about I/O and deserves its own dedicated study. The point worth taking away here is simply that the thread per client approach built in this topic is not the only option, and when connection counts grow large enough, an NIO Selector based or fully asynchronous approach becomes the better engineering choice.

![The thread per client model from this topic is fine for small to moderate client counts, while an NIO Selector based async model lets one or a few threads serve many connections](images/client-server-applications/1784368051551-448393033.png)

*Two valid strategies for the same problem, chosen based on how many simultaneous connections a server actually needs to support.*

> **Do Not Reach for NIO by Default**
>
> The thread per client model in this topic is simpler to write, easier to reason about, and perfectly adequate for the vast majority of applications, including most real chat servers, internal tools, and small to medium services. Reach for NIO's more complex Selector based model only once a measured, genuine need for tens of thousands of simultaneous connections actually exists.

---

## 7. Key Takeaways

- A server that fully handles one client before calling accept() again cannot serve a second client until the first one finishes, which is exactly the gap a multi client application needs to close.
- The fix is **one thread per client connection**, the main thread only ever calls accept() and hands each returned Socket off to a new thread, directly applying Creating Threads and Runnable Interface from Module 17.
- A shared chat style server needs a shared structure, like the clientWriters list in ChatServer, so any one client's message can be broadcast out to every other connected client.
- Shared state touched by multiple client threads at once needs real synchronization, exactly as Synchronization describes, otherwise concurrent reads and writes to that shared structure can corrupt it.
- The thread per client model is genuinely correct at small to moderate scale, but ties up one OS thread per connection, which becomes a real cost once client counts reach into the tens of thousands.
- NIO's Selector based approach and other asynchronous models exist specifically for that very high concurrency case, letting a small number of threads serve many connections at once, without needing to go deep into that model here.
- This closes out **Module 21, Java I/O and Networking**, from the raw byte and character stream hierarchies, through sockets, TCP, and UDP, to a working multi client server built on top of all of it.
