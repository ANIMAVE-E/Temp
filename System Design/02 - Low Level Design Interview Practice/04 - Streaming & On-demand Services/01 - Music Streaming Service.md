# Music Streaming Service

*Low Level Design Interview Practice › Streaming & On-demand Services*

Difficulty: **N/A** · Asked: **Medium** · Companies: Spotify, Apple, Amazon · Full Access

Source: https://algorithmxlr8.io/lld-problems/music-streaming-service

## Content

## 1. Problem Statement

Design the core playback engine behind a **music streaming service** (the kind that powers Spotify-style playlists). Two mechanics make this problem genuinely different from a simple "play the next item in a list" queue: a **smart shuffle algorithm** that plays every song in a playlist exactly once before any song repeats, rather than picking randomly with replacement and risking an immediate repeat, and a **free-tier skip limit** that caps how many songs a free user may skip within a single listening session.- **Actors:** User (plays and skips songs), MusicPlayerService (the core orchestrator).
- **Scope:** playlists, sequential and smart-shuffle playback, and a free-tier skip limit per session.

The distinguishing mechanic is smart shuffle: instead of naive random selection, which can replay the same song back to back, the shuffle strategy plays a full random permutation of the playlist before reshuffling for the next cycle, guaranteeing no repeats until every song has had its turn.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Create a playlist:** an ordered collection of songs.
- **Start a playback session:** a user begins listening to a playlist in either sequential or shuffle order.
- **Play the next song:** advance to the next song according to the session's active playback strategy.
- **Skip a song:** advance early, subject to a per-session skip limit for free-tier users.
- **Shuffle without immediate repeats:** a shuffled session must play every song in the playlist exactly once before any song plays again.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/music-streaming-service/1784924487008-119747020.png)

- **Scalability:** supporting millions of playlists and concurrent playback sessions must not require touching existing playback logic.
- **Extensibility:** a new playback mode (repeat-one, smart radio) should plug in without rewriting the service.
- **Maintainability:** playback ordering rules, notification, and id creation are isolated in their own classes.
- **Performance:** fetching the next song is O(1) amortized, including the occasional reshuffle, which is O(n) but happens only once per full cycle.
- **Thread safety:** two skip requests on the same session submitted concurrently must never both slip past the skip limit check.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Should the skip limit reset per session, per hour, or per day?
- Should shuffle guarantee zero repeats within a cycle only, or also avoid the same song being first in back-to-back cycles?
- Is offline downloading or adaptive audio quality in scope, or is this purely about playback ordering?
- Should a repeat-one or repeat-all mode be supported alongside sequential and shuffle?
- Can a user resume a session later, or is a session scoped to a single continuous listen?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- The skip limit resets at the start of every new playback session, not on a rolling time window.
- Shuffle avoids repeats within one cycle and additionally avoids the same song landing first in a new cycle right after it played last in the previous cycle.
- Audio quality, offline downloads, and adaptive bitrate streaming are out of scope, this design covers playback ordering only.
- Only sequential and shuffle modes are modeled; repeat-one and repeat-all are noted as follow-up extensions.
- A playlist must contain at least one song before a playback session can start against it.

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/music-streaming-service/1784924488668-827868505.png)

- **Song:** one track, with a title, artist, and duration.
- **Playlist:** an ordered collection of songs.
- **User:** a listener, with a subscription tier that governs the skip limit.
- **PlaybackSession:** one continuous listen, tracking the active strategy, skip count, and play history.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/music-streaming-service/1784924490155-944033413.png)

- **Playlist to Song** is one-to-many, ordered.
- **User to PlaybackSession** is one-to-many.
- **PlaybackSession to Playlist** is many-to-one, one playlist can back many sessions.
- **PlaybackSession to PlaybackStrategy** is a delegation relationship: the session does not implement ordering itself.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/music-streaming-service/1784924502346-189189303.png)

---

## 9. Design Patterns Used

Three patterns keep playback ordering, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Playback Ordering)

**Why needed:** sequential and shuffle playback fundamentally disagree on how to pick the next song, fixed order versus a reshuffled random permutation, and that decision genuinely varies per session.

![](../images/music-streaming-service/1784924491560-820795886.png)

**Why it is the best fit:** a new playback mode (repeat-one, smart radio) is a new strategy implementation, with zero changes to the core session-management logic in MusicPlayerService. **What it solves:** it isolates ordering rules from the shared, stable session-tracking algorithm.

### 9.2 Observer Pattern (Notifications)

**Why needed:** a song starting to play, or a skip being rejected, are events a real streaming app would want to react to (now-playing widgets, play-count analytics, upsell prompts).

![](../images/music-streaming-service/1784924493015-724630308.png)

**Why it is the best fit:** MusicPlayerService does not need to know who is listening. **What it solves:** it decouples the core playback workflow from side effects.

### 9.3 Factory Pattern (Id Creation)

**Why needed:** playlist and session id generation should not be scattered across calling code.

![](../images/music-streaming-service/1784924494381-29488495.png)

**Why it is the best fit:** every playlist and session is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Song:** attributes songId, title, artist, durationSeconds; responsibility: represent one track.
- **Playlist:** attributes playlistId, name, songs; responsibility: hold an ordered set of songs.
- **User:** attributes userId, name, tier; responsibility: identify a listener and their subscription tier.
- **PlaybackSession:** attributes sessionId, user, playlist, strategy, skipCount, playHistory; responsibility: track one continuous listen.
- **MusicPlayerService:** the orchestrator; responsibility: start sessions, enforce the skip limit, and delegate ordering to the active strategy.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/music-streaming-service/1784924495758-110452847.png)

- **PlaybackStrategy:** reset(playlist) and next(playlist): abstracts away exactly how the next song is chosen.
- **PlaybackObserver:** onSongPlayed / onSkipRejected: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **successful sequential skip**, a **rejected skip past the free-tier limit**, and a **full shuffle cycle**.

### 12.1 Successful Sequential Skip

![](../images/music-streaming-service/1784924504511-995860249.png)

### 12.2 Skip Limit Exceeded

![](../images/music-streaming-service/1784924506236-771951323.png)

### 12.3 Full Shuffle Cycle

![](../images/music-streaming-service/1784924507850-354500101.png)

---

## 13. Important Workflows

The **skip-then-advance workflow**, alongside its rejection branch, looks like this:

![](../images/music-streaming-service/1784924497340-905110358.png)

- **Happy path, play:** request the next song → strategy supplies it, reshuffling first if the shuffle cycle is exhausted → song returned, added to history.
- **Happy path, skip within limit:** request a skip → free tier user is below the limit, or user is premium → skip count incremented → strategy supplies the next song exactly as a play would.
- **Rejection path:** request a skip → free tier user is already at the limit → rejected, no song advance happens.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **startSession(user, playlist, strategy):** begins a new playback session against a playlist using the chosen ordering strategy.
- **play(sessionId):** advances to the next song without counting against the skip limit.
- **skip(sessionId):** advances early, subject to the free-tier skip limit.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/music-streaming-service/1784924499226-152963980.png)

- **SkipLimitExceededException:** a free-tier user skips beyond the per-session limit.
- **EmptyPlaylistException:** a session is started against a playlist with no songs.
- **SongNotFoundException:** removeSong is called with an id the playlist does not contain.

---

## 16. Concurrency Considerations

The **critical race** is two skip requests on the same session at nearly the same moment.

![](../images/music-streaming-service/1784924500712-941616320.png)

Synchronizing the check-then-increment step per session ensures two concurrent skips can never both read a skip count just below the limit and both proceed, which would otherwise let a free-tier user exceed their allotted skips.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new playback mode (repeat-one, smart radio blending in similar songs) is a new PlaybackStrategy implementation.
- A new notification channel (now-playing widget, play-count analytics) is a new PlaybackObserver implementation.
- A rolling time-window skip limit, instead of a per-session limit, can be layered on by tracking skip timestamps instead of a raw count.
- Collaborative playlists can be added by allowing a playlist to reference multiple contributing users, without touching playback logic at all.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Playlist tracks songs, PlaybackStrategy decides ordering, PlaybackObserver reacts to events, each for one reason to change.
- **Open/Closed:** new playback modes or notification behavior extends via new classes, not edits to MusicPlayerService.
- **Liskov Substitution:** any PlaybackStrategy or PlaybackObserver implementation can replace another without breaking the service.
- **Interface Segregation:** PlaybackObserver exposes only the two lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** MusicPlayerService depends on the PlaybackStrategy and PlaybackObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A playlist with exactly one song under shuffle mode simply replays that one song every cycle, which is correct since there is nothing else to permute.
- A premium user is never subject to the skip limit check at all, regardless of how many times they skip in a session.
- Reshuffling must avoid placing the same song first in the new cycle that was played last in the previous cycle, an edge case at the cycle boundary that a naive reshuffle could otherwise miss.
- play and skip both advance the same underlying strategy state; only skip additionally counts against the limit.

---

## 20. Complexity Analysis

- **play / skip:** O(1) amortized per call; a reshuffle is O(n) for a playlist of n songs but happens only once every n calls.
- **startSession:** O(n) to build the initial shuffle order for a playlist of n songs.
- **Space:** O(users + playlists + sessions) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/music-streaming-service/1784924509487-4212453.png)

- PlaylistSong is a separate join table with an explicit position column, preserving playlist order.
- PlaybackSession stores which strategy type is active and the current skip count, enough to resume enforcement without recomputation.

---

## 22. Improvements & Follow-Up Questions

- Add repeat-one and repeat-all as additional PlaybackStrategy implementations.
- Move the skip limit to a rolling time window instead of resetting per session.
- Support collaborative playlists with multiple contributing users.
- In a distributed deployment, persist session state in a fast key-value store so a user can resume a session from a different device.

---

## Complete Code Implementation

SubscriptionTier, Song, Playlist, User, PlaybackSession and MusicIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        MusicIdFactory factory = new MusicIdFactory();
        Playlist playlist = new Playlist(factory.nextPlaylistId(), "Road Trip");
        playlist.addSong(new Song("S1", "Song One", "Artist A", 200));
        playlist.addSong(new Song("S2", "Song Two", "Artist B", 210));
        playlist.addSong(new Song("S3", "Song Three", "Artist C", 190));
        System.out.println("Playlist " + playlist.getPlaylistId() + " has " + playlist.size() + " songs");

        playlist.removeSong("S2");
        System.out.println("After removing S2: " + playlist.size() + " songs");
        try {
            playlist.removeSong("S9");
        } catch (SongNotFoundException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        User alice = new User("U1", "Alice", SubscriptionTier.FREE);
        PlaybackSession session = new PlaybackSession(factory.nextSessionId(), alice, playlist, null);
        for (Song song : playlist.getSongs()) session.recordPlay(song.getSongId());
        session.incrementSkipCount();
        System.out.println(session.getSessionId() + " for " + session.getUser().getUserId() + " on " + session.getUser().getTier());
        System.out.println("Skips used: " + session.getSkipCount());
        System.out.println("Play history: " + String.join(", ", session.getPlayHistory()));
    }
}

// A user's subscription level, which governs the skip limit.
enum SubscriptionTier { FREE, PREMIUM }

// One track, with a title, artist, and duration.
class Song {
    private final String songId;    // unique id
    private final String title;       // track title
    private final String artist;         // performing artist
    private final int durationSeconds;      // track length in seconds

    public Song(String songId, String title, String artist, int durationSeconds) {
        this.songId = songId;                 // store id
        this.title = title;                     // store title
        this.artist = artist;                     // store artist
        this.durationSeconds = durationSeconds;     // store duration
    }

    public String getSongId() { return songId; } // id getter
    public String getTitle() { return title; }      // title getter
}

// An ordered collection of songs.
class Playlist {
    private final String playlistId;                                  // unique id
    private final String name;                                          // display name
    private final java.util.List<Song> songs = new java.util.ArrayList<>(); // ordered tracks

    public Playlist(String playlistId, String name) {
        this.playlistId = playlistId; // store id
        this.name = name;               // store name
    }

    public String getPlaylistId() { return playlistId; }  // id getter
    public void addSong(Song song) { songs.add(song); }       // append a track
    public void removeSong(String songId) {                     // remove a track by id
        boolean removed = songs.removeIf(s -> s.getSongId().equals(songId)); // find and remove
        if (!removed) throw new SongNotFoundException("No song with id " + songId); // must exist
    }
    public java.util.List<Song> getSongs() { return songs; } // full ordered track list
    public int size() { return songs.size(); }                   // track count
}

// A listener, with a subscription tier that governs the skip limit.
class User {
    private final String userId;             // unique id
    private final String name;                  // display name
    private final SubscriptionTier tier;           // free or premium

    public User(String userId, String name, SubscriptionTier tier) {
        this.userId = userId; // store id
        this.name = name;       // store name
        this.tier = tier;         // store tier
    }

    public String getUserId() { return userId; }         // id getter
    public SubscriptionTier getTier() { return tier; }       // tier getter
}

// One continuous listen, tracking the active strategy, skip count, and play history.
class PlaybackSession {
    private final String sessionId;                                      // unique id, e.g. SESS1
    private final User user;                                                // who is listening
    private final Playlist playlist;                                          // what they are listening to
    private final PlaybackStrategy strategy;                                     // how the next song is chosen
    private int skipCount;                                                          // skips used so far this session
    private final java.util.List<String> playHistory = new java.util.ArrayList<>();  // every song id played, in order

    public PlaybackSession(String sessionId, User user, Playlist playlist, PlaybackStrategy strategy) {
        this.sessionId = sessionId; // store id
        this.user = user;             // store listener
        this.playlist = playlist;       // store playlist
        this.strategy = strategy;         // store strategy
        this.skipCount = 0;                 // no skips used yet
    }

    public String getSessionId() { return sessionId; }         // id getter
    public User getUser() { return user; }                     // user getter
    public Playlist getPlaylist() { return playlist; }            // playlist getter
    public PlaybackStrategy getStrategy() { return strategy; }       // strategy getter
    public int getSkipCount() { return skipCount; }                     // skip count getter
    public void incrementSkipCount() { skipCount++; }                      // bump skip count
    public void recordPlay(String songId) { playHistory.add(songId); }       // append to history
    public java.util.List<String> getPlayHistory() { return playHistory; }      // full history getter
}

// Creates sequential, correctly-prefixed ids for playlists and sessions.
class MusicIdFactory {
    private int playlistCounter = 0; // running id counter for playlists
    private int sessionCounter = 0;    // running id counter for sessions

    public String nextPlaylistId() {
        playlistCounter++;                  // bump id counter
        return "PL" + playlistCounter;        // e.g. PL1
    }

    public String nextSessionId() {
        sessionCounter++;                  // bump id counter
        return "SESS" + sessionCounter;      // e.g. SESS1
    }
}

interface PlaybackStrategy {
}

class SongNotFoundException extends RuntimeException {
    public SongNotFoundException(String msg) { super(msg); }
}

```

**python**

```python
from enum import Enum

# A user's subscription level, which governs the skip limit.
class SubscriptionTier(Enum):
    FREE = "FREE"
    PREMIUM = "PREMIUM"

# One track, with a title, artist, and duration.
class Song:
    def __init__(self, song_id, title, artist, duration_seconds):
        self.song_id = song_id            # unique id
        self.title = title                  # track title
        self.artist = artist                  # performing artist
        self.duration_seconds = duration_seconds # track length in seconds

# An ordered collection of songs.
class Playlist:
    def __init__(self, playlist_id, name):
        self.playlist_id = playlist_id  # unique id
        self.name = name                  # display name
        self.songs = []                      # ordered tracks

    def add_song(self, song):
        self.songs.append(song)  # append a track

    def remove_song(self, song_id):
        for i, s in enumerate(self.songs):        # scan for the matching song
            if s.song_id == song_id:
                del self.songs[i]  # remove it
                return
        raise SongNotFoundException(f"No song with id {song_id}")  # must exist

    def size(self):
        return len(self.songs)  # track count

# A listener, with a subscription tier that governs the skip limit.
class User:
    def __init__(self, user_id, name, tier):
        self.user_id = user_id  # unique id
        self.name = name          # display name
        self.tier = tier            # free or premium

# One continuous listen, tracking the active strategy, skip count, and play history.
class PlaybackSession:
    def __init__(self, session_id, user, playlist, strategy):
        self.session_id = session_id  # unique id, e.g. SESS1
        self.user = user                # who is listening
        self.playlist = playlist          # what they are listening to
        self.strategy = strategy            # how the next song is chosen
        self.skip_count = 0                   # no skips used yet
        self.play_history = []                  # every song id played, in order

    def increment_skip_count(self):
        self.skip_count += 1  # bump skip count

    def record_play(self, song_id):
        self.play_history.append(song_id)  # append to history

# Creates sequential, correctly-prefixed ids for playlists and sessions.
class MusicIdFactory:
    def __init__(self):
        self.playlist_counter = 0  # running id counter for playlists
        self.session_counter = 0     # running id counter for sessions

    def next_playlist_id(self):
        self.playlist_counter += 1  # bump id counter
        return f"PL{self.playlist_counter}"  # e.g. PL1

    def next_session_id(self):
        self.session_counter += 1  # bump id counter
        return f"SESS{self.session_counter}"  # e.g. SESS1

class SongNotFoundException(Exception):
    pass


def main():
    factory = MusicIdFactory()
    playlist = Playlist(factory.next_playlist_id(), "Road Trip")
    playlist.add_song(Song("S1", "Song One", "Artist A", 200))
    playlist.add_song(Song("S2", "Song Two", "Artist B", 210))
    playlist.add_song(Song("S3", "Song Three", "Artist C", 190))
    print(f"Playlist {playlist.playlist_id} has {playlist.size()} songs")

    playlist.remove_song("S2")
    print(f"After removing S2: {playlist.size()} songs")
    try:
        playlist.remove_song("S9")
    except SongNotFoundException as e:
        print(f"Caught expected: {e}")

    alice = User("U1", "Alice", SubscriptionTier.FREE)
    session = PlaybackSession(factory.next_session_id(), alice, playlist, None)
    for song in playlist.songs:
        session.record_play(song.song_id)
    session.increment_skip_count()
    print(f"{session.session_id} for {session.user.user_id} on {session.user.tier.name}")
    print(f"Skips used: {session.skip_count}")
    print(f"Play history: {', '.join(session.play_history)}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <stdexcept>
#include <algorithm>
using namespace std;

// A user's subscription level, which governs the skip limit.
enum class SubscriptionTier { FREE, PREMIUM };

// Thrown when removing a song id a playlist does not contain, defined early since Playlist throws it directly.
class SongNotFoundException : public runtime_error {
public: SongNotFoundException(const string& msg) : runtime_error(msg) {}
};

// Forward declaration: PlaybackSession only stores a pointer to this, the full interface is defined later.
class PlaybackStrategy;

// One track, with a title, artist, and duration.
class Song {
public:
    string songId;         // unique id
    string title;             // track title
    string artist;               // performing artist
    int durationSeconds;            // track length in seconds

    Song() : durationSeconds(0) {}
    Song(string id, string t, string a, int dur) : songId(id), title(t), artist(a), durationSeconds(dur) {}
    // constructor stores id, title, artist, and duration
};

// An ordered collection of songs.
class Playlist {
public:
    string playlistId;         // unique id
    string name;                  // display name
    vector<Song> songs;              // ordered tracks

    Playlist() {}
    Playlist(string id, string n) : playlistId(id), name(n) {}
    // constructor stores id and name

    void addSong(Song song) { songs.push_back(song); } // append a track

    void removeSong(string songId) {                                     // remove a track by id
        for (size_t i = 0; i < songs.size(); i++) {                          // scan for the matching song
            if (songs[i].songId == songId) {
                songs.erase(songs.begin() + i); // remove it
                return;
            }
        }
        throw SongNotFoundException("No song with id " + songId); // must exist
    }

    int size() { return (int)songs.size(); } // track count
};

// A listener, with a subscription tier that governs the skip limit.
class User {
public:
    string userId;             // unique id
    string name;                  // display name
    SubscriptionTier tier;           // free or premium

    User() : tier(SubscriptionTier::FREE) {}
    User(string id, string n, SubscriptionTier t) : userId(id), name(n), tier(t) {}
    // constructor stores id, name, and tier
};

// One continuous listen, tracking the active strategy, skip count, and play history.
class PlaybackSession {
public:
    string sessionId;                     // unique id, e.g. SESS1
    User user;                               // who is listening
    Playlist playlist;                          // what they are listening to
    shared_ptr<PlaybackStrategy> strategy;         // how the next song is chosen, stored behind a pointer since PlaybackStrategy is only forward declared here
    int skipCount;                                    // skips used so far this session
    vector<string> playHistory;                          // every song id played, in order

    PlaybackSession() : skipCount(0) {}
    PlaybackSession(string id, User u, Playlist p, shared_ptr<PlaybackStrategy> s)
        : sessionId(id), user(u), playlist(p), strategy(s), skipCount(0) {}
    // constructor stores id, user, playlist, and strategy, starting with zero skips

    void incrementSkipCount() { skipCount++; }                          // bump skip count
    void recordPlay(string songId) { playHistory.push_back(songId); }      // append to history
};

// Creates sequential, correctly-prefixed ids for playlists and sessions.
class MusicIdFactory {
    int playlistCounter = 0; // running id counter for playlists
    int sessionCounter = 0;    // running id counter for sessions

public:
    string nextPlaylistId() {
        playlistCounter++;                        // bump id counter
        return "PL" + to_string(playlistCounter);    // e.g. PL1
    }

    string nextSessionId() {
        sessionCounter++;                        // bump id counter
        return "SESS" + to_string(sessionCounter);  // e.g. SESS1
    }
};

int main() {
    MusicIdFactory factory;
    Playlist playlist(factory.nextPlaylistId(), "Road Trip");
    playlist.addSong(Song("S1", "Song One", "Artist A", 200));
    playlist.addSong(Song("S2", "Song Two", "Artist B", 210));
    playlist.addSong(Song("S3", "Song Three", "Artist C", 190));
    cout << "Playlist " << playlist.playlistId << " has " << playlist.size() << " songs" << endl;

    playlist.removeSong("S2");
    cout << "After removing S2: " << playlist.size() << " songs" << endl;
    try {
        playlist.removeSong("S9");
    } catch (SongNotFoundException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    User alice("U1", "Alice", SubscriptionTier::FREE);
    PlaybackSession session(factory.nextSessionId(), alice, playlist, nullptr);
    for (const Song& song : playlist.songs) session.recordPlay(song.songId);
    session.incrementSkipCount();
    string tier = session.user.tier == SubscriptionTier::FREE ? "FREE" : "PREMIUM";
    cout << session.sessionId << " for " << session.user.userId << " on " << tier << endl;
    cout << "Skips used: " << session.skipCount << endl;
    string history;
    for (size_t i = 0; i < session.playHistory.size(); i++) {
        if (i > 0) history += ", ";
        history += session.playHistory[i];
    }
    cout << "Play history: " << history << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        MusicIdFactory factory = new MusicIdFactory();
        Playlist playlist = new Playlist(factory.NextPlaylistId(), "Road Trip");
        playlist.AddSong(new Song("S1", "Song One", "Artist A", 200));
        playlist.AddSong(new Song("S2", "Song Two", "Artist B", 210));
        playlist.AddSong(new Song("S3", "Song Three", "Artist C", 190));
        Console.WriteLine("Playlist " + playlist.PlaylistId + " has " + playlist.Size() + " songs");

        playlist.RemoveSong("S2");
        Console.WriteLine("After removing S2: " + playlist.Size() + " songs");
        try
        {
            playlist.RemoveSong("S9");
        }
        catch (SongNotFoundException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        User alice = new User("U1", "Alice", SubscriptionTier.FREE);
        PlaybackSession session = new PlaybackSession(factory.NextSessionId(), alice, playlist, null);
        foreach (Song song in playlist.Songs) session.RecordPlay(song.SongId);
        session.IncrementSkipCount();
        Console.WriteLine(session.SessionId + " for " + session.User.UserId + " on " + session.User.Tier);
        Console.WriteLine("Skips used: " + session.SkipCount);
        Console.WriteLine("Play history: " + string.Join(", ", session.PlayHistory));
    }
}

enum SubscriptionTier { FREE, PREMIUM }

class Song
{
    private readonly string artist;
    private readonly int durationSeconds;

    public Song(string songId, string title, string artist, int durationSeconds)
    {
        SongId = songId;
        Title = title;
        this.artist = artist;
        this.durationSeconds = durationSeconds;
    }

    public string SongId { get; private set; }
    public string Title { get; private set; }
}

class Playlist
{
    private readonly string name;
    private readonly List<Song> songs = new List<Song>();

    public Playlist(string playlistId, string name)
    {
        PlaylistId = playlistId;
        this.name = name;
    }

    public string PlaylistId { get; private set; }

    public void AddSong(Song song)
    {
        songs.Add(song);
    }

    public void RemoveSong(string songId)
    {
        int removed = songs.RemoveAll(s => s.SongId == songId);
        if (removed == 0) throw new SongNotFoundException("No song with id " + songId);
    }

    public List<Song> Songs { get { return songs; } }

    public int Size()
    {
        return songs.Count;
    }
}

class User
{
    private readonly string name;

    public User(string userId, string name, SubscriptionTier tier)
    {
        UserId = userId;
        this.name = name;
        Tier = tier;
    }

    public string UserId { get; private set; }
    public SubscriptionTier Tier { get; private set; }
}

class PlaybackSession
{
    private readonly List<string> playHistory = new List<string>();

    public PlaybackSession(string sessionId, User user, Playlist playlist, PlaybackStrategy strategy)
    {
        SessionId = sessionId;
        User = user;
        Playlist = playlist;
        Strategy = strategy;
        SkipCount = 0;
    }

    public string SessionId { get; private set; }
    public User User { get; private set; }
    public Playlist Playlist { get; private set; }
    public PlaybackStrategy Strategy { get; private set; }
    public int SkipCount { get; private set; }
    public List<string> PlayHistory { get { return playHistory; } }

    public void IncrementSkipCount()
    {
        SkipCount++;
    }

    public void RecordPlay(string songId)
    {
        playHistory.Add(songId);
    }
}

class MusicIdFactory
{
    private int playlistCounter = 0;
    private int sessionCounter = 0;

    public string NextPlaylistId()
    {
        playlistCounter++;
        return "PL" + playlistCounter;
    }

    public string NextSessionId()
    {
        sessionCounter++;
        return "SESS" + sessionCounter;
    }
}

interface PlaybackStrategy
{
}

class SongNotFoundException : Exception
{
    public SongNotFoundException(string msg) : base(msg) { }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func main() {
	factory := &MusicIdFactory{}
	playlist := NewPlaylist(factory.NextPlaylistId(), "Road Trip")
	playlist.AddSong(NewSong("S1", "Song One", "Artist A", 200))
	playlist.AddSong(NewSong("S2", "Song Two", "Artist B", 210))
	playlist.AddSong(NewSong("S3", "Song Three", "Artist C", 190))
	fmt.Printf("Playlist %s has %d songs\n", playlist.PlaylistId(), playlist.Size())

	playlist.RemoveSong("S2")
	fmt.Printf("After removing S2: %d songs\n", playlist.Size())
	if err := playlist.RemoveSong("S9"); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	alice := NewUser("U1", "Alice", Free)
	session := NewPlaybackSession(factory.NextSessionId(), alice, playlist, nil)
	for _, song := range playlist.Songs() {
		session.RecordPlay(song.SongId())
	}
	session.IncrementSkipCount()
	fmt.Printf("%s for %s on %s\n", session.SessionId(), session.User().UserId(), session.User().Tier())
	fmt.Printf("Skips used: %d\n", session.SkipCount())
	fmt.Println("Play history: " + strings.Join(session.PlayHistory(), ", "))
}

type SubscriptionTier int

const (
	Free SubscriptionTier = iota
	Premium
)

func (t SubscriptionTier) String() string {
	if t == Free {
		return "FREE"
	}
	return "PREMIUM"
}

type Song struct {
	songId          string
	title           string
	artist          string
	durationSeconds int
}

func NewSong(songId, title, artist string, durationSeconds int) *Song {
	return &Song{songId: songId, title: title, artist: artist, durationSeconds: durationSeconds}
}

func (s *Song) SongId() string { return s.songId }
func (s *Song) Title() string  { return s.title }

type Playlist struct {
	playlistId string
	name       string
	songs      []*Song
}

func NewPlaylist(playlistId, name string) *Playlist {
	return &Playlist{playlistId: playlistId, name: name}
}

func (p *Playlist) PlaylistId() string { return p.playlistId }
func (p *Playlist) AddSong(song *Song) { p.songs = append(p.songs, song) }

func (p *Playlist) RemoveSong(songId string) error {
	for i, s := range p.songs {
		if s.SongId() == songId {
			p.songs = append(p.songs[:i], p.songs[i+1:]...)
			return nil
		}
	}
	return &SongNotFoundError{"No song with id " + songId}
}

func (p *Playlist) Songs() []*Song { return p.songs }
func (p *Playlist) Size() int      { return len(p.songs) }

type User struct {
	userId string
	name   string
	tier   SubscriptionTier
}

func NewUser(userId, name string, tier SubscriptionTier) *User {
	return &User{userId: userId, name: name, tier: tier}
}

func (u *User) UserId() string         { return u.userId }
func (u *User) Tier() SubscriptionTier { return u.tier }

type PlaybackSession struct {
	sessionId   string
	user        *User
	playlist    *Playlist
	strategy    PlaybackStrategy
	skipCount   int
	playHistory []string
}

func NewPlaybackSession(sessionId string, user *User, playlist *Playlist, strategy PlaybackStrategy) *PlaybackSession {
	return &PlaybackSession{sessionId: sessionId, user: user, playlist: playlist, strategy: strategy}
}

func (s *PlaybackSession) SessionId() string          { return s.sessionId }
func (s *PlaybackSession) User() *User                { return s.user }
func (s *PlaybackSession) Playlist() *Playlist        { return s.playlist }
func (s *PlaybackSession) Strategy() PlaybackStrategy { return s.strategy }
func (s *PlaybackSession) SkipCount() int             { return s.skipCount }
func (s *PlaybackSession) IncrementSkipCount()        { s.skipCount++ }
func (s *PlaybackSession) RecordPlay(songId string)   { s.playHistory = append(s.playHistory, songId) }
func (s *PlaybackSession) PlayHistory() []string      { return s.playHistory }

type MusicIdFactory struct {
	playlistCounter int
	sessionCounter  int
}

func (f *MusicIdFactory) NextPlaylistId() string {
	f.playlistCounter++
	return fmt.Sprintf("PL%d", f.playlistCounter)
}

func (f *MusicIdFactory) NextSessionId() string {
	f.sessionCounter++
	return fmt.Sprintf("SESS%d", f.sessionCounter)
}

type PlaybackStrategy interface{}

type SongNotFoundError struct{ msg string }

func (e *SongNotFoundError) Error() string { return e.msg }

```

PlaybackStrategy, SequentialPlaybackStrategy, ShufflePlaybackStrategy, PlaybackObserver and ConsolePlaybackObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Playlist playlist = new Playlist("PL1", "Road Trip");
        playlist.addSong(new Song("S1", "Song One", "Artist A", 200));
        playlist.addSong(new Song("S2", "Song Two", "Artist B", 210));
        playlist.addSong(new Song("S3", "Song Three", "Artist C", 190));
        playlist.addSong(new Song("S4", "Song Four", "Artist D", 220));
        PlaybackObserver observer = new ConsolePlaybackObserver();

        PlaybackStrategy sequential = new SequentialPlaybackStrategy();
        sequential.reset(playlist);
        System.out.println("Sequential:");
        for (int i = 0; i < 5; i++) observer.onSongPlayed(sequential.next(playlist));

        PlaybackStrategy shuffle = new ShufflePlaybackStrategy(new java.util.Random(42));
        shuffle.reset(playlist);
        System.out.println("Shuffle:");
        for (int i = 0; i < 8; i++) observer.onSongPlayed(shuffle.next(playlist));

        observer.onSkipRejected("U1", "Skip limit reached");
    }
}

// Strategy interface: how the next song in a playlist is chosen.
interface PlaybackStrategy {
    void reset(Playlist playlist);     // initializes ordering state for a fresh playlist
    Song next(Playlist playlist);        // returns the next song to play
}

// Plays songs in playlist order, wrapping back to the start at the end.
class SequentialPlaybackStrategy implements PlaybackStrategy {
    private int index = 0; // position of the next song to play

    @Override
    public void reset(Playlist playlist) { index = 0; } // start over from the first song

    @Override
    public Song next(Playlist playlist) {
        Song song = playlist.getSongs().get(index);     // the song at the current position
        index = (index + 1) % playlist.size();             // advance, wrapping around at the end
        return song; // hand back the chosen song
    }
}

// Plays a random permutation of the whole playlist, reshuffling only once every song has played.
class ShufflePlaybackStrategy implements PlaybackStrategy {
    private java.util.List<Integer> order = new java.util.ArrayList<>(); // the current cycle's shuffled index order
    private int pointer = 0;                                                // position within the current cycle
    private final java.util.Random random;                                     // source of randomness

    public ShufflePlaybackStrategy(java.util.Random random) {
        this.random = random; // injected so behavior can be made deterministic in tests
    }

    @Override
    public void reset(Playlist playlist) {
        order = shuffledIndices(playlist.size(), -1); // build a fresh shuffled order, no previous last song yet
        pointer = 0;                                     // start at the beginning of the new cycle
    }

    @Override
    public Song next(Playlist playlist) {
        if (pointer >= order.size()) {                                       // current cycle is exhausted
            int lastPlayedIndex = order.get(order.size()-1);                   // last song of the previous cycle
            order = shuffledIndices(playlist.size(), lastPlayedIndex);             // reshuffle, avoiding a same-song repeat at the boundary
            pointer = 0;                                                             // restart the pointer for the new cycle
        }
        int songIndex = order.get(pointer);                                     // index of the next song in this cycle
        pointer++;                                                                 // advance within the cycle
        return playlist.getSongs().get(songIndex); // hand back the chosen song
    }

    // Fisher-Yates shuffle of [0, size), reshuffled if needed so the first entry never equals avoidFirst.
    private java.util.List<Integer> shuffledIndices(int size, int avoidFirst) {
        java.util.List<Integer> indices = new java.util.ArrayList<>();                 // 0..size-1
        for (int i = 0; i < size; i++) indices.add(i);                                    // fill with every index once
        for (int i = indices.size()-1; i > 0; i--) {                                       // Fisher-Yates shuffle
            int j = random.nextInt(i + 1);                                                     // pick a random earlier or equal position
            int temp = indices.get(i); indices.set(i, indices.get(j)); indices.set(j, temp);      // swap
        }
        if (size > 1 && indices.get(0) == avoidFirst) {                                       // avoid an immediate repeat at the cycle boundary
            int temp = indices.get(0); indices.set(0, indices.get(1)); indices.set(1, temp);        // swap the first two entries
        }
        return indices; // the new cycle's play order
    }
}

// Observer interface: reacts to playback lifecycle events.
interface PlaybackObserver {
    void onSongPlayed(Song song);                        // a song started playing
    void onSkipRejected(String userId, String reason);      // a skip request was rejected
}

// Simple observer that prints events to the console.
class ConsolePlaybackObserver implements PlaybackObserver {
    @Override
    public void onSongPlayed(Song song) {
        System.out.println("Now playing: " + song.getTitle());
    }

    @Override
    public void onSkipRejected(String userId, String reason) {
        System.out.println("Skip rejected for " + userId + ": " + reason);
    }
}

class Song {
    private final String songId;
    private final String title;
    private final String artist;
    private final int durationSeconds;

    public Song(String songId, String title, String artist, int durationSeconds) {
        this.songId = songId;
        this.title = title;
        this.artist = artist;
        this.durationSeconds = durationSeconds;
    }

    public String getSongId() { return songId; }
    public String getTitle() { return title; }
}

class Playlist {
    private final String playlistId;
    private final String name;
    private final java.util.List<Song> songs = new java.util.ArrayList<>();

    public Playlist(String playlistId, String name) {
        this.playlistId = playlistId;
        this.name = name;
    }

    public void addSong(Song song) { songs.add(song); }
    public java.util.List<Song> getSongs() { return songs; }
    public int size() { return songs.size(); }
}

```

**python**

```python
# Strategy interface: how the next song in a playlist is chosen.
class PlaybackStrategy:
    def reset(self, playlist): raise NotImplementedError
    def next(self, playlist): raise NotImplementedError

# Plays songs in playlist order, wrapping back to the start at the end.
class SequentialPlaybackStrategy(PlaybackStrategy):
    def __init__(self):
        self.index = 0  # position of the next song to play

    def reset(self, playlist):
        self.index = 0  # start over from the first song

    def next(self, playlist):
        song = playlist.songs[self.index]  # the song at the current position
        self.index = (self.index + 1) % playlist.size()  # advance, wrapping around at the end
        return song  # hand back the chosen song

# Plays a random permutation of the whole playlist, reshuffling only once every song has played.
class ShufflePlaybackStrategy(PlaybackStrategy):
    def __init__(self, rng):
        self.order = []    # the current cycle's shuffled index order
        self.pointer = 0     # position within the current cycle
        self.rng = rng          # injected source of randomness, so behavior can be made deterministic in tests

    def reset(self, playlist):
        self.order = self._shuffled_indices(playlist.size(), -1)  # build a fresh shuffled order, no previous last song yet
        self.pointer = 0  # start at the beginning of the new cycle

    def next(self, playlist):
        if self.pointer >= len(self.order):  # current cycle is exhausted
            last_played_index = self.order[-1]  # last song of the previous cycle
            self.order = self._shuffled_indices(playlist.size(), last_played_index)  # reshuffle, avoiding a same-song repeat at the boundary
            self.pointer = 0  # restart the pointer for the new cycle
        song_index = self.order[self.pointer]  # index of the next song in this cycle
        self.pointer += 1  # advance within the cycle
        return playlist.songs[song_index]  # hand back the chosen song

    def _shuffled_indices(self, size, avoid_first):
        indices = list(range(size))  # 0..size-1
        for i in range(len(indices)-1, 0, -1):  # Fisher-Yates shuffle
            j = self.rng.next_int(i + 1)  # pick a random earlier or equal position
            indices[i], indices[j] = indices[j], indices[i]  # swap
        if size > 1 and indices[0] == avoid_first:  # avoid an immediate repeat at the cycle boundary
            indices[0], indices[1] = indices[1], indices[0]  # swap the first two entries
        return indices  # the new cycle's play order

# Observer interface: reacts to playback lifecycle events.
class PlaybackObserver:
    def on_song_played(self, song): raise NotImplementedError
    def on_skip_rejected(self, user_id, reason): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsolePlaybackObserver(PlaybackObserver):
    def on_song_played(self, song):
        print(f"Now playing: {song.title}")

    def on_skip_rejected(self, user_id, reason):
        print(f"Skip rejected for {user_id}: {reason}")


class Song:
    def __init__(self, song_id, title, artist, duration_seconds):
        self.song_id = song_id
        self.title = title
        self.artist = artist
        self.duration_seconds = duration_seconds


class Playlist:
    def __init__(self, playlist_id, name):
        self.playlist_id = playlist_id
        self.name = name
        self.songs = []

    def add_song(self, song):
        self.songs.append(song)

    def size(self):
        return len(self.songs)


class JavaRandom:
    MULTIPLIER = 0x5DEECE66D
    MASK = (1 << 48) - 1

    def __init__(self, seed):
        self.seed = (seed ^ JavaRandom.MULTIPLIER) & JavaRandom.MASK

    def _next(self, bits):
        self.seed = (self.seed * JavaRandom.MULTIPLIER + 0xB) & JavaRandom.MASK
        return self.seed >> (48 - bits)

    def next_int(self, bound):
        r = self._next(31)
        if bound & (bound - 1) == 0:
            return (bound * r) >> 31
        u = r
        r = u % bound
        while u - r + bound - 1 >= (1 << 31):
            u = self._next(31)
            r = u % bound
        return r


def main():
    playlist = Playlist("PL1", "Road Trip")
    playlist.add_song(Song("S1", "Song One", "Artist A", 200))
    playlist.add_song(Song("S2", "Song Two", "Artist B", 210))
    playlist.add_song(Song("S3", "Song Three", "Artist C", 190))
    playlist.add_song(Song("S4", "Song Four", "Artist D", 220))
    observer = ConsolePlaybackObserver()

    sequential = SequentialPlaybackStrategy()
    sequential.reset(playlist)
    print("Sequential:")
    for _ in range(5):
        observer.on_song_played(sequential.next(playlist))

    shuffle = ShufflePlaybackStrategy(JavaRandom(42))
    shuffle.reset(playlist)
    print("Shuffle:")
    for _ in range(8):
        observer.on_song_played(shuffle.next(playlist))

    observer.on_skip_rejected("U1", "Skip limit reached")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <cstdint>
#include <iostream>
using namespace std;

class Song {
public:
    string songId;
    string title;
    string artist;
    int durationSeconds;

    Song() : durationSeconds(0) {}
    Song(string id, string t, string a, int dur) : songId(id), title(t), artist(a), durationSeconds(dur) {}
};

class Playlist {
public:
    string playlistId;
    string name;
    vector<Song> songs;

    Playlist() {}
    Playlist(string id, string n) : playlistId(id), name(n) {}

    void addSong(Song song) { songs.push_back(song); }

    int size() { return (int)songs.size(); }
};

class JavaRandom {
    uint64_t seed;

    int next(int bits) {
        seed = (seed * 0x5DEECE66DULL + 0xBULL) & ((1ULL << 48) - 1);
        return (int)(seed >> (48 - bits));
    }

public:
    JavaRandom(int64_t s) : seed(((uint64_t)s ^ 0x5DEECE66DULL) & ((1ULL << 48) - 1)) {}

    int nextInt(int bound) {
        int r = next(31);
        if ((bound & (bound - 1)) == 0) return (int)(((int64_t)bound * r) >> 31);
        int64_t u = r;
        r = (int)(u % bound);
        while (u - r + bound - 1 >= (1LL << 31)) {
            u = next(31);
            r = (int)(u % bound);
        }
        return r;
    }
};

// Strategy interface: how the next song in a playlist is chosen.
class PlaybackStrategy {
public:
    virtual void reset(Playlist& playlist) = 0;
    virtual Song next(Playlist& playlist) = 0;
    virtual ~PlaybackStrategy() {}
};

// Plays songs in playlist order, wrapping back to the start at the end.
class SequentialPlaybackStrategy : public PlaybackStrategy {
    int index = 0; // position of the next song to play

public:
    void reset(Playlist& playlist) override { index = 0; } // start over from the first song

    Song next(Playlist& playlist) override {
        Song song = playlist.songs[index];             // the song at the current position
        index = (index + 1) % playlist.size();            // advance, wrapping around at the end
        return song; // hand back the chosen song
    }
};

// Plays a random permutation of the whole playlist, reshuffling only once every song has played.
class ShufflePlaybackStrategy : public PlaybackStrategy {
    vector<int> order;    // the current cycle's shuffled index order
    int pointer = 0;         // position within the current cycle
    JavaRandom& rng;              // injected source of randomness, so behavior can be made deterministic in tests

    vector<int> shuffledIndices(int size, int avoidFirst) {
        vector<int> indices;                                                  // 0..size-1
        for (int i = 0; i < size; i++) indices.push_back(i);                     // fill with every index once
        for (int i = (int)indices.size()-1; i > 0; i--) {                        // Fisher-Yates shuffle
            int j = rng.nextInt(i + 1);                                              // pick a random earlier or equal position
            swap(indices[i], indices[j]);                                                // swap
        }
        if (size > 1 && indices[0] == avoidFirst) {                                    // avoid an immediate repeat at the cycle boundary
            swap(indices[0], indices[1]);                                                 // swap the first two entries
        }
        return indices; // the new cycle's play order
    }

public:
    ShufflePlaybackStrategy(JavaRandom& randomGen) : rng(randomGen) {} // store the injected rng reference

    void reset(Playlist& playlist) override {
        order = shuffledIndices(playlist.size(), -1); // build a fresh shuffled order, no previous last song yet
        pointer = 0;                                     // start at the beginning of the new cycle
    }

    Song next(Playlist& playlist) override {
        if (pointer >= (int)order.size()) {                                       // current cycle is exhausted
            int lastPlayedIndex = order[order.size()-1];                            // last song of the previous cycle
            order = shuffledIndices(playlist.size(), lastPlayedIndex);                  // reshuffle, avoiding a same-song repeat at the boundary
            pointer = 0;                                                                  // restart the pointer for the new cycle
        }
        int songIndex = order[pointer];                                              // index of the next song in this cycle
        pointer++;                                                                      // advance within the cycle
        return playlist.songs[songIndex]; // hand back the chosen song
    }
};

// Observer interface: reacts to playback lifecycle events.
class PlaybackObserver {
public:
    virtual void onSongPlayed(const Song& song) = 0;
    virtual void onSkipRejected(const string& userId, const string& reason) = 0;
    virtual ~PlaybackObserver() {}
};

// Simple observer that prints events to the console.
class ConsolePlaybackObserver : public PlaybackObserver {
public:
    void onSongPlayed(const Song& song) override {
        cout << "Now playing: " << song.title << endl;
    }
    void onSkipRejected(const string& userId, const string& reason) override {
        cout << "Skip rejected for " << userId << ": " << reason << endl;
    }
};

int main() {
    Playlist playlist("PL1", "Road Trip");
    playlist.addSong(Song("S1", "Song One", "Artist A", 200));
    playlist.addSong(Song("S2", "Song Two", "Artist B", 210));
    playlist.addSong(Song("S3", "Song Three", "Artist C", 190));
    playlist.addSong(Song("S4", "Song Four", "Artist D", 220));
    ConsolePlaybackObserver observer;

    SequentialPlaybackStrategy sequential;
    sequential.reset(playlist);
    cout << "Sequential:" << endl;
    for (int i = 0; i < 5; i++) observer.onSongPlayed(sequential.next(playlist));

    JavaRandom random(42);
    ShufflePlaybackStrategy shuffle(random);
    shuffle.reset(playlist);
    cout << "Shuffle:" << endl;
    for (int i = 0; i < 8; i++) observer.onSongPlayed(shuffle.next(playlist));

    observer.onSkipRejected("U1", "Skip limit reached");
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        Playlist playlist = new Playlist("PL1", "Road Trip");
        playlist.AddSong(new Song("S1", "Song One", "Artist A", 200));
        playlist.AddSong(new Song("S2", "Song Two", "Artist B", 210));
        playlist.AddSong(new Song("S3", "Song Three", "Artist C", 190));
        playlist.AddSong(new Song("S4", "Song Four", "Artist D", 220));
        PlaybackObserver observer = new ConsolePlaybackObserver();

        PlaybackStrategy sequential = new SequentialPlaybackStrategy();
        sequential.Reset(playlist);
        Console.WriteLine("Sequential:");
        for (int i = 0; i < 5; i++) observer.OnSongPlayed(sequential.Next(playlist));

        PlaybackStrategy shuffle = new ShufflePlaybackStrategy(new JavaRandom(42));
        shuffle.Reset(playlist);
        Console.WriteLine("Shuffle:");
        for (int i = 0; i < 8; i++) observer.OnSongPlayed(shuffle.Next(playlist));

        observer.OnSkipRejected("U1", "Skip limit reached");
    }
}

interface PlaybackStrategy
{
    void Reset(Playlist playlist);
    Song Next(Playlist playlist);
}

class SequentialPlaybackStrategy : PlaybackStrategy
{
    private int index = 0;

    public void Reset(Playlist playlist)
    {
        index = 0;
    }

    public Song Next(Playlist playlist)
    {
        Song song = playlist.Songs[index];
        index = (index + 1) % playlist.Size();
        return song;
    }
}

class ShufflePlaybackStrategy : PlaybackStrategy
{
    private List<int> order = new List<int>();
    private int pointer = 0;
    private readonly JavaRandom random;

    public ShufflePlaybackStrategy(JavaRandom random)
    {
        this.random = random;
    }

    public void Reset(Playlist playlist)
    {
        order = ShuffledIndices(playlist.Size(), -1);
        pointer = 0;
    }

    public Song Next(Playlist playlist)
    {
        if (pointer >= order.Count)
        {
            int lastPlayedIndex = order[order.Count - 1];
            order = ShuffledIndices(playlist.Size(), lastPlayedIndex);
            pointer = 0;
        }
        int songIndex = order[pointer];
        pointer++;
        return playlist.Songs[songIndex];
    }

    private List<int> ShuffledIndices(int size, int avoidFirst)
    {
        List<int> indices = new List<int>();
        for (int i = 0; i < size; i++) indices.Add(i);
        for (int i = indices.Count - 1; i > 0; i--)
        {
            int j = random.NextInt(i + 1);
            int temp = indices[i];
            indices[i] = indices[j];
            indices[j] = temp;
        }
        if (size > 1 && indices[0] == avoidFirst)
        {
            int temp = indices[0];
            indices[0] = indices[1];
            indices[1] = temp;
        }
        return indices;
    }
}

interface PlaybackObserver
{
    void OnSongPlayed(Song song);
    void OnSkipRejected(string userId, string reason);
}

class ConsolePlaybackObserver : PlaybackObserver
{
    public void OnSongPlayed(Song song)
    {
        Console.WriteLine("Now playing: " + song.Title);
    }

    public void OnSkipRejected(string userId, string reason)
    {
        Console.WriteLine("Skip rejected for " + userId + ": " + reason);
    }
}

class Song
{
    private readonly string artist;
    private readonly int durationSeconds;

    public Song(string songId, string title, string artist, int durationSeconds)
    {
        SongId = songId;
        Title = title;
        this.artist = artist;
        this.durationSeconds = durationSeconds;
    }

    public string SongId { get; private set; }
    public string Title { get; private set; }
}

class Playlist
{
    private readonly string name;
    private readonly List<Song> songs = new List<Song>();

    public Playlist(string playlistId, string name)
    {
        PlaylistId = playlistId;
        this.name = name;
    }

    public string PlaylistId { get; private set; }

    public void AddSong(Song song)
    {
        songs.Add(song);
    }

    public List<Song> Songs { get { return songs; } }

    public int Size()
    {
        return songs.Count;
    }
}

class JavaRandom
{
    private const ulong Multiplier = 0x5DEECE66DUL;
    private const ulong Mask = (1UL << 48) - 1;
    private ulong seed;

    public JavaRandom(long seed)
    {
        this.seed = (unchecked((ulong)seed) ^ Multiplier) & Mask;
    }

    private long NextBits(int bits)
    {
        seed = unchecked(seed * Multiplier + 0xBUL) & Mask;
        return (long)(seed >> (48 - bits));
    }

    public int NextInt(int bound)
    {
        long b = bound;
        long r = NextBits(31);
        if ((b & (b - 1)) == 0) return (int)((b * r) >> 31);
        long u = r;
        r = u % b;
        while (u - r + b - 1 >= (1L << 31))
        {
            u = NextBits(31);
            r = u % b;
        }
        return (int)r;
    }
}

```

**go**

```go
package main

import (
	"fmt"
)

func main() {
	playlist := NewPlaylist("PL1", "Road Trip")
	playlist.AddSong(NewSong("S1", "Song One", "Artist A", 200))
	playlist.AddSong(NewSong("S2", "Song Two", "Artist B", 210))
	playlist.AddSong(NewSong("S3", "Song Three", "Artist C", 190))
	playlist.AddSong(NewSong("S4", "Song Four", "Artist D", 220))
	var observer PlaybackObserver = &ConsolePlaybackObserver{}

	var sequential PlaybackStrategy = &SequentialPlaybackStrategy{}
	sequential.Reset(playlist)
	fmt.Println("Sequential:")
	for i := 0; i < 5; i++ {
		observer.OnSongPlayed(sequential.Next(playlist))
	}

	var shuffle PlaybackStrategy = NewShufflePlaybackStrategy(NewJavaRandom(42))
	shuffle.Reset(playlist)
	fmt.Println("Shuffle:")
	for i := 0; i < 8; i++ {
		observer.OnSongPlayed(shuffle.Next(playlist))
	}

	observer.OnSkipRejected("U1", "Skip limit reached")
}

type PlaybackStrategy interface {
	Reset(playlist *Playlist)
	Next(playlist *Playlist) *Song
}

type SequentialPlaybackStrategy struct {
	index int
}

func (s *SequentialPlaybackStrategy) Reset(playlist *Playlist) { s.index = 0 }

func (s *SequentialPlaybackStrategy) Next(playlist *Playlist) *Song {
	song := playlist.Songs()[s.index]
	s.index = (s.index + 1) % playlist.Size()
	return song
}

type ShufflePlaybackStrategy struct {
	order   []int
	pointer int
	random  *JavaRandom
}

func NewShufflePlaybackStrategy(random *JavaRandom) *ShufflePlaybackStrategy {
	return &ShufflePlaybackStrategy{random: random}
}

func (s *ShufflePlaybackStrategy) Reset(playlist *Playlist) {
	s.order = s.shuffledIndices(playlist.Size(), -1)
	s.pointer = 0
}

func (s *ShufflePlaybackStrategy) Next(playlist *Playlist) *Song {
	if s.pointer >= len(s.order) {
		lastPlayedIndex := s.order[len(s.order)-1]
		s.order = s.shuffledIndices(playlist.Size(), lastPlayedIndex)
		s.pointer = 0
	}
	songIndex := s.order[s.pointer]
	s.pointer++
	return playlist.Songs()[songIndex]
}

func (s *ShufflePlaybackStrategy) shuffledIndices(size, avoidFirst int) []int {
	indices := make([]int, 0, size)
	for i := 0; i < size; i++ {
		indices = append(indices, i)
	}
	for i := len(indices) - 1; i > 0; i-- {
		j := s.random.NextInt(i + 1)
		indices[i], indices[j] = indices[j], indices[i]
	}
	if size > 1 && indices[0] == avoidFirst {
		indices[0], indices[1] = indices[1], indices[0]
	}
	return indices
}

type PlaybackObserver interface {
	OnSongPlayed(song *Song)
	OnSkipRejected(userId, reason string)
}

type ConsolePlaybackObserver struct{}

func (c *ConsolePlaybackObserver) OnSongPlayed(song *Song) {
	fmt.Println("Now playing: " + song.Title())
}

func (c *ConsolePlaybackObserver) OnSkipRejected(userId, reason string) {
	fmt.Println("Skip rejected for " + userId + ": " + reason)
}

type Song struct {
	songId          string
	title           string
	artist          string
	durationSeconds int
}

func NewSong(songId, title, artist string, durationSeconds int) *Song {
	return &Song{songId: songId, title: title, artist: artist, durationSeconds: durationSeconds}
}

func (s *Song) SongId() string { return s.songId }
func (s *Song) Title() string  { return s.title }

type Playlist struct {
	playlistId string
	name       string
	songs      []*Song
}

func NewPlaylist(playlistId, name string) *Playlist {
	return &Playlist{playlistId: playlistId, name: name}
}

func (p *Playlist) PlaylistId() string { return p.playlistId }
func (p *Playlist) AddSong(song *Song) { p.songs = append(p.songs, song) }

func (p *Playlist) Songs() []*Song { return p.songs }
func (p *Playlist) Size() int      { return len(p.songs) }

type JavaRandom struct {
	seed uint64
}

func NewJavaRandom(seed int64) *JavaRandom {
	return &JavaRandom{seed: (uint64(seed) ^ 0x5DEECE66D) & (1<<48 - 1)}
}

func (r *JavaRandom) next(bits uint) int64 {
	r.seed = (r.seed*0x5DEECE66D + 0xB) & (1<<48 - 1)
	return int64(r.seed >> (48 - bits))
}

func (r *JavaRandom) NextInt(bound int) int {
	b := int64(bound)
	v := r.next(31)
	if b&(b-1) == 0 {
		return int((b * v) >> 31)
	}
	u := v
	v = u % b
	for u-v+b-1 >= 1<<31 {
		u = r.next(31)
		v = u % b
	}
	return int(v)
}

```

MusicPlayerService, including the skip limit enforcement and the reshuffle-triggering logic:

**java**

```java
public class Main {
    public static void main(String[] args) {
        MusicPlayerService service = new MusicPlayerService();
        service.addObserver(new ConsolePlaybackObserver());
        MusicIdFactory factory = new MusicIdFactory();

        Playlist playlist = new Playlist(factory.nextPlaylistId(), "Road Trip");
        playlist.addSong(new Song("S1", "Song One", "Artist A", 200));
        playlist.addSong(new Song("S2", "Song Two", "Artist B", 210));
        playlist.addSong(new Song("S3", "Song Three", "Artist C", 190));

        User alice = new User("Alice", "Alice", SubscriptionTier.FREE);
        PlaybackSession aliceSession = service.startSession(alice, playlist, new SequentialPlaybackStrategy(), factory);
        service.play(aliceSession.getSessionId());
        for (int i = 0; i < 4; i++) {
            try {
                service.skip(aliceSession.getSessionId());
            } catch (SkipLimitExceededException e) {
                System.out.println("Caught expected: " + e.getMessage());
            }
        }

        User bob = new User("Bob", "Bob", SubscriptionTier.PREMIUM);
        PlaybackSession bobSession = service.startSession(bob, playlist, new SequentialPlaybackStrategy(), factory);
        for (int i = 0; i < 4; i++) service.skip(bobSession.getSessionId());
        System.out.println("Bob skips used: " + bobSession.getSkipCount());

        try {
            service.startSession(alice, new Playlist(factory.nextPlaylistId(), "Empty"), new SequentialPlaybackStrategy(), factory);
        } catch (EmptyPlaylistException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

// Custom exceptions for the realistic failure modes.
class SkipLimitExceededException extends RuntimeException {
    public SkipLimitExceededException(String msg) { super(msg); }
}
class EmptyPlaylistException extends RuntimeException {
    public EmptyPlaylistException(String msg) { super(msg); }
}
class SongNotFoundException extends RuntimeException {
    public SongNotFoundException(String msg) { super(msg); }
}

// The core playback engine tying every piece together.
class MusicPlayerService {
    private static final int FREE_SKIP_LIMIT = 3;                                              // free tier skips allowed per session
    private final java.util.Map<String, PlaybackSession> sessions = new java.util.HashMap<>();     // sessionId -> PlaybackSession
    private final java.util.List<PlaybackObserver> observers = new java.util.ArrayList<>();           // listeners

    public void addObserver(PlaybackObserver observer) { observers.add(observer); } // register a listener

    // Starts a new playback session against a playlist, using the chosen ordering strategy.
    public PlaybackSession startSession(User user, Playlist playlist, PlaybackStrategy strategy, MusicIdFactory factory) {
        if (playlist.size() == 0) throw new EmptyPlaylistException("Playlist " + playlist.getPlaylistId() + " has no songs"); // must have songs
        strategy.reset(playlist);                                                                  // initialize ordering state for this playlist
        String sessionId = factory.nextSessionId();                                                   // build id
        PlaybackSession session = new PlaybackSession(sessionId, user, playlist, strategy);             // build the session
        sessions.put(sessionId, session);                                                                 // register it
        return session; // hand back the new session
    }

    // Advances to the next song, not counting against the skip limit.
    public synchronized Song play(String sessionId) {
        PlaybackSession session = sessions.get(sessionId);                    // the session to advance
        Song song = session.getStrategy().next(session.getPlaylist());          // ask the strategy for the next song
        session.recordPlay(song.getSongId());                                     // remember it was played
        for (PlaybackObserver obs : observers) obs.onSongPlayed(song);               // notify
        return song; // hand back the chosen song
    }

    // Advances early, subject to the free tier skip limit.
    public synchronized Song skip(String sessionId) {
        PlaybackSession session = sessions.get(sessionId);                                     // the session to advance
        if (session.getUser().getTier() == SubscriptionTier.FREE && session.getSkipCount() >= FREE_SKIP_LIMIT) { // free tier at its limit
            for (PlaybackObserver obs : observers) obs.onSkipRejected(session.getUser().getUserId(), "Skip limit reached");
            throw new SkipLimitExceededException("Free tier skip limit reached for " + session.getUser().getUserId());
        }
        session.incrementSkipCount();                                                              // count this skip
        Song song = session.getStrategy().next(session.getPlaylist());                                // ask the strategy for the next song
        session.recordPlay(song.getSongId());                                                           // remember it was played
        for (PlaybackObserver obs : observers) obs.onSongPlayed(song);                                    // notify
        return song; // hand back the chosen song
    }
}

enum SubscriptionTier { FREE, PREMIUM }

class Song {
    private final String songId;
    private final String title;
    private final String artist;
    private final int durationSeconds;

    public Song(String songId, String title, String artist, int durationSeconds) {
        this.songId = songId;
        this.title = title;
        this.artist = artist;
        this.durationSeconds = durationSeconds;
    }

    public String getSongId() { return songId; }
    public String getTitle() { return title; }
}

class Playlist {
    private final String playlistId;
    private final String name;
    private final java.util.List<Song> songs = new java.util.ArrayList<>();

    public Playlist(String playlistId, String name) {
        this.playlistId = playlistId;
        this.name = name;
    }

    public String getPlaylistId() { return playlistId; }
    public void addSong(Song song) { songs.add(song); }
    public java.util.List<Song> getSongs() { return songs; }
    public int size() { return songs.size(); }
}

class User {
    private final String userId;
    private final String name;
    private final SubscriptionTier tier;

    public User(String userId, String name, SubscriptionTier tier) {
        this.userId = userId;
        this.name = name;
        this.tier = tier;
    }

    public String getUserId() { return userId; }
    public SubscriptionTier getTier() { return tier; }
}

class PlaybackSession {
    private final String sessionId;
    private final User user;
    private final Playlist playlist;
    private final PlaybackStrategy strategy;
    private int skipCount;
    private final java.util.List<String> playHistory = new java.util.ArrayList<>();

    public PlaybackSession(String sessionId, User user, Playlist playlist, PlaybackStrategy strategy) {
        this.sessionId = sessionId;
        this.user = user;
        this.playlist = playlist;
        this.strategy = strategy;
        this.skipCount = 0;
    }

    public String getSessionId() { return sessionId; }
    public User getUser() { return user; }
    public Playlist getPlaylist() { return playlist; }
    public PlaybackStrategy getStrategy() { return strategy; }
    public int getSkipCount() { return skipCount; }
    public void incrementSkipCount() { skipCount++; }
    public void recordPlay(String songId) { playHistory.add(songId); }
}

class MusicIdFactory {
    private int playlistCounter = 0;
    private int sessionCounter = 0;

    public String nextPlaylistId() {
        playlistCounter++;
        return "PL" + playlistCounter;
    }

    public String nextSessionId() {
        sessionCounter++;
        return "SESS" + sessionCounter;
    }
}

interface PlaybackStrategy {
    void reset(Playlist playlist);
    Song next(Playlist playlist);
}

class SequentialPlaybackStrategy implements PlaybackStrategy {
    private int index = 0;

    @Override
    public void reset(Playlist playlist) { index = 0; }

    @Override
    public Song next(Playlist playlist) {
        Song song = playlist.getSongs().get(index);
        index = (index + 1) % playlist.size();
        return song;
    }
}

interface PlaybackObserver {
    void onSongPlayed(Song song);
    void onSkipRejected(String userId, String reason);
}

class ConsolePlaybackObserver implements PlaybackObserver {
    @Override
    public void onSongPlayed(Song song) {
        System.out.println("Now playing: " + song.getTitle());
    }

    @Override
    public void onSkipRejected(String userId, String reason) {
        System.out.println("Skip rejected for " + userId + ": " + reason);
    }
}

```

**python**

```python
import threading

# Custom exceptions for the realistic failure modes.
class SkipLimitExceededException(Exception): pass
class EmptyPlaylistException(Exception): pass
class SongNotFoundException(Exception): pass

# The core playback engine tying every piece together.
class MusicPlayerService:
    FREE_SKIP_LIMIT = 3  # free tier skips allowed per session

    def __init__(self):
        self.sessions = {}    # sessionId -> PlaybackSession
        self.observers = []     # listeners
        self._lock = threading.Lock()

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def start_session(self, user, playlist, strategy, factory):
        if playlist.size() == 0:
            raise EmptyPlaylistException(f"Playlist {playlist.playlist_id} has no songs")  # must have songs
        strategy.reset(playlist)  # initialize ordering state for this playlist
        session_id = factory.next_session_id()  # build id
        session = PlaybackSession(session_id, user, playlist, strategy)  # build the session
        self.sessions[session_id] = session  # register it
        return session  # hand back the new session

    def play(self, session_id):
        with self._lock:
            session = self.sessions[session_id]  # the session to advance
            song = session.strategy.next(session.playlist)  # ask the strategy for the next song
            session.record_play(song.song_id)  # remember it was played
            for obs in self.observers:
                obs.on_song_played(song)  # notify
            return song  # hand back the chosen song

    def skip(self, session_id):
        with self._lock:
            session = self.sessions[session_id]  # the session to advance
            if session.user.tier == SubscriptionTier.FREE and session.skip_count >= MusicPlayerService.FREE_SKIP_LIMIT:  # free tier at its limit
                for obs in self.observers:
                    obs.on_skip_rejected(session.user.user_id, "Skip limit reached")
                raise SkipLimitExceededException(f"Free tier skip limit reached for {session.user.user_id}")
            session.increment_skip_count()  # count this skip
            song = session.strategy.next(session.playlist)  # ask the strategy for the next song
            session.record_play(song.song_id)  # remember it was played
            for obs in self.observers:
                obs.on_song_played(song)  # notify
            return song  # hand back the chosen song


class SubscriptionTier:
    FREE = "FREE"
    PREMIUM = "PREMIUM"


class Song:
    def __init__(self, song_id, title, artist, duration_seconds):
        self.song_id = song_id
        self.title = title
        self.artist = artist
        self.duration_seconds = duration_seconds


class Playlist:
    def __init__(self, playlist_id, name):
        self.playlist_id = playlist_id
        self.name = name
        self.songs = []

    def add_song(self, song):
        self.songs.append(song)

    def size(self):
        return len(self.songs)


class User:
    def __init__(self, user_id, name, tier):
        self.user_id = user_id
        self.name = name
        self.tier = tier


class PlaybackSession:
    def __init__(self, session_id, user, playlist, strategy):
        self.session_id = session_id
        self.user = user
        self.playlist = playlist
        self.strategy = strategy
        self.skip_count = 0
        self.play_history = []

    def increment_skip_count(self):
        self.skip_count += 1

    def record_play(self, song_id):
        self.play_history.append(song_id)


class MusicIdFactory:
    def __init__(self):
        self.playlist_counter = 0
        self.session_counter = 0

    def next_playlist_id(self):
        self.playlist_counter += 1
        return f"PL{self.playlist_counter}"

    def next_session_id(self):
        self.session_counter += 1
        return f"SESS{self.session_counter}"


class PlaybackStrategy:
    def reset(self, playlist): raise NotImplementedError
    def next(self, playlist): raise NotImplementedError


class SequentialPlaybackStrategy(PlaybackStrategy):
    def __init__(self):
        self.index = 0

    def reset(self, playlist):
        self.index = 0

    def next(self, playlist):
        song = playlist.songs[self.index]
        self.index = (self.index + 1) % playlist.size()
        return song


class PlaybackObserver:
    def on_song_played(self, song): raise NotImplementedError
    def on_skip_rejected(self, user_id, reason): raise NotImplementedError


class ConsolePlaybackObserver(PlaybackObserver):
    def on_song_played(self, song):
        print(f"Now playing: {song.title}")

    def on_skip_rejected(self, user_id, reason):
        print(f"Skip rejected for {user_id}: {reason}")


def main():
    service = MusicPlayerService()
    service.add_observer(ConsolePlaybackObserver())
    factory = MusicIdFactory()

    playlist = Playlist(factory.next_playlist_id(), "Road Trip")
    playlist.add_song(Song("S1", "Song One", "Artist A", 200))
    playlist.add_song(Song("S2", "Song Two", "Artist B", 210))
    playlist.add_song(Song("S3", "Song Three", "Artist C", 190))

    alice = User("Alice", "Alice", SubscriptionTier.FREE)
    alice_session = service.start_session(alice, playlist, SequentialPlaybackStrategy(), factory)
    service.play(alice_session.session_id)
    for _ in range(4):
        try:
            service.skip(alice_session.session_id)
        except SkipLimitExceededException as e:
            print(f"Caught expected: {e}")

    bob = User("Bob", "Bob", SubscriptionTier.PREMIUM)
    bob_session = service.start_session(bob, playlist, SequentialPlaybackStrategy(), factory)
    for _ in range(4):
        service.skip(bob_session.session_id)
    print(f"Bob skips used: {bob_session.skip_count}")

    try:
        service.start_session(alice, Playlist(factory.next_playlist_id(), "Empty"), SequentialPlaybackStrategy(), factory)
    except EmptyPlaylistException as e:
        print(f"Caught expected: {e}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <map>
#include <mutex>
#include <memory>
#include <stdexcept>
#include <iostream>
using namespace std;

enum class SubscriptionTier { FREE, PREMIUM };

class SongNotFoundException : public runtime_error {
public: SongNotFoundException(const string& msg) : runtime_error(msg) {}
};

class PlaybackStrategy;

class Song {
public:
    string songId;
    string title;
    string artist;
    int durationSeconds;

    Song() : durationSeconds(0) {}
    Song(string id, string t, string a, int dur) : songId(id), title(t), artist(a), durationSeconds(dur) {}
};

class Playlist {
public:
    string playlistId;
    string name;
    vector<Song> songs;

    Playlist() {}
    Playlist(string id, string n) : playlistId(id), name(n) {}

    void addSong(Song song) { songs.push_back(song); }

    int size() { return (int)songs.size(); }
};

class User {
public:
    string userId;
    string name;
    SubscriptionTier tier;

    User() : tier(SubscriptionTier::FREE) {}
    User(string id, string n, SubscriptionTier t) : userId(id), name(n), tier(t) {}
};

class PlaybackSession {
public:
    string sessionId;
    User user;
    Playlist playlist;
    shared_ptr<PlaybackStrategy> strategy;
    int skipCount;
    vector<string> playHistory;

    PlaybackSession() : skipCount(0) {}
    PlaybackSession(string id, User u, Playlist p, shared_ptr<PlaybackStrategy> s)
        : sessionId(id), user(u), playlist(p), strategy(s), skipCount(0) {}

    void incrementSkipCount() { skipCount++; }
    void recordPlay(string songId) { playHistory.push_back(songId); }
};

class MusicIdFactory {
    int playlistCounter = 0;
    int sessionCounter = 0;

public:
    string nextPlaylistId() {
        playlistCounter++;
        return "PL" + to_string(playlistCounter);
    }

    string nextSessionId() {
        sessionCounter++;
        return "SESS" + to_string(sessionCounter);
    }
};

class PlaybackStrategy {
public:
    virtual void reset(Playlist& playlist) = 0;
    virtual Song next(Playlist& playlist) = 0;
    virtual ~PlaybackStrategy() {}
};

class SequentialPlaybackStrategy : public PlaybackStrategy {
    int index = 0;

public:
    void reset(Playlist& playlist) override { index = 0; }

    Song next(Playlist& playlist) override {
        Song song = playlist.songs[index];
        index = (index + 1) % playlist.size();
        return song;
    }
};

class PlaybackObserver {
public:
    virtual void onSongPlayed(const Song& song) = 0;
    virtual void onSkipRejected(const string& userId, const string& reason) = 0;
    virtual ~PlaybackObserver() {}
};

class ConsolePlaybackObserver : public PlaybackObserver {
public:
    void onSongPlayed(const Song& song) override {
        cout << "Now playing: " << song.title << endl;
    }
    void onSkipRejected(const string& userId, const string& reason) override {
        cout << "Skip rejected for " << userId << ": " << reason << endl;
    }
};

// Custom exceptions for the realistic failure modes. SongNotFoundException is defined earlier, alongside Playlist, which throws it directly.
class SkipLimitExceededException : public runtime_error {
public: SkipLimitExceededException(const string& msg) : runtime_error(msg) {}
};
class EmptyPlaylistException : public runtime_error {
public: EmptyPlaylistException(const string& msg) : runtime_error(msg) {}
};

// The core playback engine tying every piece together.
class MusicPlayerService {
    static const int FREE_SKIP_LIMIT = 3;                     // free tier skips allowed per session
    map<string, shared_ptr<PlaybackSession>> sessions;                    // sessionId -> PlaybackSession
    vector<shared_ptr<PlaybackObserver>> observers;                 // listeners
    mutex mtx;

public:
    void addObserver(shared_ptr<PlaybackObserver> observer) { observers.push_back(observer); } // register a listener

    shared_ptr<PlaybackSession> startSession(User user, Playlist playlist, shared_ptr<PlaybackStrategy> strategy, MusicIdFactory& factory) {
        if (playlist.size() == 0) throw EmptyPlaylistException("Playlist " + playlist.playlistId + " has no songs"); // must have songs
        strategy->reset(playlist);                                                     // initialize ordering state for this playlist
        string sessionId = factory.nextSessionId();                                       // build id
        auto session = make_shared<PlaybackSession>(sessionId, user, playlist, strategy);                     // build the session
        sessions[sessionId] = session;                                                          // register it
        return session; // hand back the new session
    }

    Song play(string sessionId) {
        lock_guard<mutex> guard(mtx);
        PlaybackSession& session = *sessions.at(sessionId);                     // the session to advance
        Song song = session.strategy->next(session.playlist);                     // ask the strategy for the next song
        session.recordPlay(song.songId);                                             // remember it was played
        for (auto& obs : observers) obs->onSongPlayed(song);                            // notify
        return song; // hand back the chosen song
    }

    Song skip(string sessionId) {
        lock_guard<mutex> guard(mtx);
        PlaybackSession& session = *sessions.at(sessionId);                                       // the session to advance
        if (session.user.tier == SubscriptionTier::FREE && session.skipCount >= FREE_SKIP_LIMIT) {  // free tier at its limit
            for (auto& obs : observers) obs->onSkipRejected(session.user.userId, "Skip limit reached");
            throw SkipLimitExceededException("Free tier skip limit reached for " + session.user.userId);
        }
        session.incrementSkipCount();                                                                // count this skip
        Song song = session.strategy->next(session.playlist);                                           // ask the strategy for the next song
        session.recordPlay(song.songId);                                                                   // remember it was played
        for (auto& obs : observers) obs->onSongPlayed(song);                                                 // notify
        return song; // hand back the chosen song
    }
};

const int MusicPlayerService::FREE_SKIP_LIMIT;

int main() {
    MusicPlayerService service;
    service.addObserver(make_shared<ConsolePlaybackObserver>());
    MusicIdFactory factory;

    Playlist playlist(factory.nextPlaylistId(), "Road Trip");
    playlist.addSong(Song("S1", "Song One", "Artist A", 200));
    playlist.addSong(Song("S2", "Song Two", "Artist B", 210));
    playlist.addSong(Song("S3", "Song Three", "Artist C", 190));

    User alice("Alice", "Alice", SubscriptionTier::FREE);
    shared_ptr<PlaybackSession> aliceSession = service.startSession(alice, playlist, make_shared<SequentialPlaybackStrategy>(), factory);
    service.play(aliceSession->sessionId);
    for (int i = 0; i < 4; i++) {
        try {
            service.skip(aliceSession->sessionId);
        } catch (SkipLimitExceededException& e) {
            cout << "Caught expected: " << e.what() << endl;
        }
    }

    User bob("Bob", "Bob", SubscriptionTier::PREMIUM);
    shared_ptr<PlaybackSession> bobSession = service.startSession(bob, playlist, make_shared<SequentialPlaybackStrategy>(), factory);
    for (int i = 0; i < 4; i++) service.skip(bobSession->sessionId);
    cout << "Bob skips used: " << bobSession->skipCount << endl;

    try {
        service.startSession(alice, Playlist(factory.nextPlaylistId(), "Empty"), make_shared<SequentialPlaybackStrategy>(), factory);
    } catch (EmptyPlaylistException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        MusicPlayerService service = new MusicPlayerService();
        service.AddObserver(new ConsolePlaybackObserver());
        MusicIdFactory factory = new MusicIdFactory();

        Playlist playlist = new Playlist(factory.NextPlaylistId(), "Road Trip");
        playlist.AddSong(new Song("S1", "Song One", "Artist A", 200));
        playlist.AddSong(new Song("S2", "Song Two", "Artist B", 210));
        playlist.AddSong(new Song("S3", "Song Three", "Artist C", 190));

        User alice = new User("Alice", "Alice", SubscriptionTier.FREE);
        PlaybackSession aliceSession = service.StartSession(alice, playlist, new SequentialPlaybackStrategy(), factory);
        service.Play(aliceSession.SessionId);
        for (int i = 0; i < 4; i++)
        {
            try
            {
                service.Skip(aliceSession.SessionId);
            }
            catch (SkipLimitExceededException e)
            {
                Console.WriteLine("Caught expected: " + e.Message);
            }
        }

        User bob = new User("Bob", "Bob", SubscriptionTier.PREMIUM);
        PlaybackSession bobSession = service.StartSession(bob, playlist, new SequentialPlaybackStrategy(), factory);
        for (int i = 0; i < 4; i++) service.Skip(bobSession.SessionId);
        Console.WriteLine("Bob skips used: " + bobSession.SkipCount);

        try
        {
            service.StartSession(alice, new Playlist(factory.NextPlaylistId(), "Empty"), new SequentialPlaybackStrategy(), factory);
        }
        catch (EmptyPlaylistException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

class SkipLimitExceededException : Exception
{
    public SkipLimitExceededException(string msg) : base(msg) { }
}

class EmptyPlaylistException : Exception
{
    public EmptyPlaylistException(string msg) : base(msg) { }
}

class SongNotFoundException : Exception
{
    public SongNotFoundException(string msg) : base(msg) { }
}

class MusicPlayerService
{
    private const int FreeSkipLimit = 3;
    private readonly Dictionary<string, PlaybackSession> sessions = new Dictionary<string, PlaybackSession>();
    private readonly List<PlaybackObserver> observers = new List<PlaybackObserver>();
    private readonly object sync = new object();

    public void AddObserver(PlaybackObserver observer)
    {
        observers.Add(observer);
    }

    public PlaybackSession StartSession(User user, Playlist playlist, PlaybackStrategy strategy, MusicIdFactory factory)
    {
        if (playlist.Size() == 0) throw new EmptyPlaylistException("Playlist " + playlist.PlaylistId + " has no songs");
        strategy.Reset(playlist);
        string sessionId = factory.NextSessionId();
        PlaybackSession session = new PlaybackSession(sessionId, user, playlist, strategy);
        sessions[sessionId] = session;
        return session;
    }

    public Song Play(string sessionId)
    {
        lock (sync)
        {
            PlaybackSession session = sessions[sessionId];
            Song song = session.Strategy.Next(session.Playlist);
            session.RecordPlay(song.SongId);
            foreach (PlaybackObserver obs in observers) obs.OnSongPlayed(song);
            return song;
        }
    }

    public Song Skip(string sessionId)
    {
        lock (sync)
        {
            PlaybackSession session = sessions[sessionId];
            if (session.User.Tier == SubscriptionTier.FREE && session.SkipCount >= FreeSkipLimit)
            {
                foreach (PlaybackObserver obs in observers) obs.OnSkipRejected(session.User.UserId, "Skip limit reached");
                throw new SkipLimitExceededException("Free tier skip limit reached for " + session.User.UserId);
            }
            session.IncrementSkipCount();
            Song song = session.Strategy.Next(session.Playlist);
            session.RecordPlay(song.SongId);
            foreach (PlaybackObserver obs in observers) obs.OnSongPlayed(song);
            return song;
        }
    }
}

enum SubscriptionTier { FREE, PREMIUM }

class Song
{
    private readonly string artist;
    private readonly int durationSeconds;

    public Song(string songId, string title, string artist, int durationSeconds)
    {
        SongId = songId;
        Title = title;
        this.artist = artist;
        this.durationSeconds = durationSeconds;
    }

    public string SongId { get; private set; }
    public string Title { get; private set; }
}

class Playlist
{
    private readonly string name;
    private readonly List<Song> songs = new List<Song>();

    public Playlist(string playlistId, string name)
    {
        PlaylistId = playlistId;
        this.name = name;
    }

    public string PlaylistId { get; private set; }

    public void AddSong(Song song)
    {
        songs.Add(song);
    }

    public List<Song> Songs { get { return songs; } }

    public int Size()
    {
        return songs.Count;
    }
}

class User
{
    private readonly string name;

    public User(string userId, string name, SubscriptionTier tier)
    {
        UserId = userId;
        this.name = name;
        Tier = tier;
    }

    public string UserId { get; private set; }
    public SubscriptionTier Tier { get; private set; }
}

class PlaybackSession
{
    private readonly List<string> playHistory = new List<string>();

    public PlaybackSession(string sessionId, User user, Playlist playlist, PlaybackStrategy strategy)
    {
        SessionId = sessionId;
        User = user;
        Playlist = playlist;
        Strategy = strategy;
        SkipCount = 0;
    }

    public string SessionId { get; private set; }
    public User User { get; private set; }
    public Playlist Playlist { get; private set; }
    public PlaybackStrategy Strategy { get; private set; }
    public int SkipCount { get; private set; }
    public List<string> PlayHistory { get { return playHistory; } }

    public void IncrementSkipCount()
    {
        SkipCount++;
    }

    public void RecordPlay(string songId)
    {
        playHistory.Add(songId);
    }
}

class MusicIdFactory
{
    private int playlistCounter = 0;
    private int sessionCounter = 0;

    public string NextPlaylistId()
    {
        playlistCounter++;
        return "PL" + playlistCounter;
    }

    public string NextSessionId()
    {
        sessionCounter++;
        return "SESS" + sessionCounter;
    }
}

interface PlaybackStrategy
{
    void Reset(Playlist playlist);
    Song Next(Playlist playlist);
}

class SequentialPlaybackStrategy : PlaybackStrategy
{
    private int index = 0;

    public void Reset(Playlist playlist)
    {
        index = 0;
    }

    public Song Next(Playlist playlist)
    {
        Song song = playlist.Songs[index];
        index = (index + 1) % playlist.Size();
        return song;
    }
}

interface PlaybackObserver
{
    void OnSongPlayed(Song song);
    void OnSkipRejected(string userId, string reason);
}

class ConsolePlaybackObserver : PlaybackObserver
{
    public void OnSongPlayed(Song song)
    {
        Console.WriteLine("Now playing: " + song.Title);
    }

    public void OnSkipRejected(string userId, string reason)
    {
        Console.WriteLine("Skip rejected for " + userId + ": " + reason);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

func main() {
	service := NewMusicPlayerService()
	service.AddObserver(&ConsolePlaybackObserver{})
	factory := &MusicIdFactory{}

	playlist := NewPlaylist(factory.NextPlaylistId(), "Road Trip")
	playlist.AddSong(NewSong("S1", "Song One", "Artist A", 200))
	playlist.AddSong(NewSong("S2", "Song Two", "Artist B", 210))
	playlist.AddSong(NewSong("S3", "Song Three", "Artist C", 190))

	alice := NewUser("Alice", "Alice", Free)
	aliceSession, _ := service.StartSession(alice, playlist, &SequentialPlaybackStrategy{}, factory)
	service.Play(aliceSession.SessionId())
	for i := 0; i < 4; i++ {
		if _, err := service.Skip(aliceSession.SessionId()); err != nil {
			fmt.Println("Caught expected: " + err.Error())
		}
	}

	bob := NewUser("Bob", "Bob", Premium)
	bobSession, _ := service.StartSession(bob, playlist, &SequentialPlaybackStrategy{}, factory)
	for i := 0; i < 4; i++ {
		service.Skip(bobSession.SessionId())
	}
	fmt.Printf("Bob skips used: %d\n", bobSession.SkipCount())

	if _, err := service.StartSession(alice, NewPlaylist(factory.NextPlaylistId(), "Empty"), &SequentialPlaybackStrategy{}, factory); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}
}

type SkipLimitExceededError struct{ msg string }

func (e *SkipLimitExceededError) Error() string { return e.msg }

type EmptyPlaylistError struct{ msg string }

func (e *EmptyPlaylistError) Error() string { return e.msg }

type SongNotFoundError struct{ msg string }

func (e *SongNotFoundError) Error() string { return e.msg }

const freeSkipLimit = 3

type MusicPlayerService struct {
	mu        sync.Mutex
	sessions  map[string]*PlaybackSession
	observers []PlaybackObserver
}

func NewMusicPlayerService() *MusicPlayerService {
	return &MusicPlayerService{sessions: make(map[string]*PlaybackSession)}
}

func (m *MusicPlayerService) AddObserver(observer PlaybackObserver) {
	m.observers = append(m.observers, observer)
}

func (m *MusicPlayerService) StartSession(user *User, playlist *Playlist, strategy PlaybackStrategy, factory *MusicIdFactory) (*PlaybackSession, error) {
	if playlist.Size() == 0 {
		return nil, &EmptyPlaylistError{"Playlist " + playlist.PlaylistId() + " has no songs"}
	}
	strategy.Reset(playlist)
	sessionId := factory.NextSessionId()
	session := NewPlaybackSession(sessionId, user, playlist, strategy)
	m.sessions[sessionId] = session
	return session, nil
}

func (m *MusicPlayerService) Play(sessionId string) *Song {
	m.mu.Lock()
	defer m.mu.Unlock()
	session := m.sessions[sessionId]
	song := session.Strategy().Next(session.Playlist())
	session.RecordPlay(song.SongId())
	for _, obs := range m.observers {
		obs.OnSongPlayed(song)
	}
	return song
}

func (m *MusicPlayerService) Skip(sessionId string) (*Song, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	session := m.sessions[sessionId]
	if session.User().Tier() == Free && session.SkipCount() >= freeSkipLimit {
		for _, obs := range m.observers {
			obs.OnSkipRejected(session.User().UserId(), "Skip limit reached")
		}
		return nil, &SkipLimitExceededError{"Free tier skip limit reached for " + session.User().UserId()}
	}
	session.IncrementSkipCount()
	song := session.Strategy().Next(session.Playlist())
	session.RecordPlay(song.SongId())
	for _, obs := range m.observers {
		obs.OnSongPlayed(song)
	}
	return song, nil
}

type SubscriptionTier int

const (
	Free SubscriptionTier = iota
	Premium
)

func (t SubscriptionTier) String() string {
	if t == Free {
		return "FREE"
	}
	return "PREMIUM"
}

type Song struct {
	songId          string
	title           string
	artist          string
	durationSeconds int
}

func NewSong(songId, title, artist string, durationSeconds int) *Song {
	return &Song{songId: songId, title: title, artist: artist, durationSeconds: durationSeconds}
}

func (s *Song) SongId() string { return s.songId }
func (s *Song) Title() string  { return s.title }

type Playlist struct {
	playlistId string
	name       string
	songs      []*Song
}

func NewPlaylist(playlistId, name string) *Playlist {
	return &Playlist{playlistId: playlistId, name: name}
}

func (p *Playlist) PlaylistId() string { return p.playlistId }
func (p *Playlist) AddSong(song *Song) { p.songs = append(p.songs, song) }

func (p *Playlist) Songs() []*Song { return p.songs }
func (p *Playlist) Size() int      { return len(p.songs) }

type User struct {
	userId string
	name   string
	tier   SubscriptionTier
}

func NewUser(userId, name string, tier SubscriptionTier) *User {
	return &User{userId: userId, name: name, tier: tier}
}

func (u *User) UserId() string         { return u.userId }
func (u *User) Tier() SubscriptionTier { return u.tier }

type PlaybackSession struct {
	sessionId   string
	user        *User
	playlist    *Playlist
	strategy    PlaybackStrategy
	skipCount   int
	playHistory []string
}

func NewPlaybackSession(sessionId string, user *User, playlist *Playlist, strategy PlaybackStrategy) *PlaybackSession {
	return &PlaybackSession{sessionId: sessionId, user: user, playlist: playlist, strategy: strategy}
}

func (s *PlaybackSession) SessionId() string          { return s.sessionId }
func (s *PlaybackSession) User() *User                { return s.user }
func (s *PlaybackSession) Playlist() *Playlist        { return s.playlist }
func (s *PlaybackSession) Strategy() PlaybackStrategy { return s.strategy }
func (s *PlaybackSession) SkipCount() int             { return s.skipCount }
func (s *PlaybackSession) IncrementSkipCount()        { s.skipCount++ }
func (s *PlaybackSession) RecordPlay(songId string)   { s.playHistory = append(s.playHistory, songId) }
func (s *PlaybackSession) PlayHistory() []string      { return s.playHistory }

type MusicIdFactory struct {
	playlistCounter int
	sessionCounter  int
}

func (f *MusicIdFactory) NextPlaylistId() string {
	f.playlistCounter++
	return fmt.Sprintf("PL%d", f.playlistCounter)
}

func (f *MusicIdFactory) NextSessionId() string {
	f.sessionCounter++
	return fmt.Sprintf("SESS%d", f.sessionCounter)
}

type PlaybackStrategy interface {
	Reset(playlist *Playlist)
	Next(playlist *Playlist) *Song
}

type SequentialPlaybackStrategy struct {
	index int
}

func (s *SequentialPlaybackStrategy) Reset(playlist *Playlist) { s.index = 0 }

func (s *SequentialPlaybackStrategy) Next(playlist *Playlist) *Song {
	song := playlist.Songs()[s.index]
	s.index = (s.index + 1) % playlist.Size()
	return song
}

type PlaybackObserver interface {
	OnSongPlayed(song *Song)
	OnSkipRejected(userId, reason string)
}

type ConsolePlaybackObserver struct{}

func (c *ConsolePlaybackObserver) OnSongPlayed(song *Song) {
	fmt.Println("Now playing: " + song.Title())
}

func (c *ConsolePlaybackObserver) OnSkipRejected(userId, reason string) {
	fmt.Println("Skip rejected for " + userId + ": " + reason)
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a sequential session with a skip limit rejection, and a shuffle session whose randomized output is verified programmatically for the two properties that actually matter: no consecutive repeats, and every non overlapping window of 5 plays contains all 5 songs exactly once:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MusicPlayerService service = new MusicPlayerService();
        service.addObserver(new ConsolePlaybackObserver());
        MusicIdFactory factory = new MusicIdFactory();

        Playlist playlist = new Playlist("PL1", "Road Trip");
        playlist.addSong(new Song("S1", "Song One", "Artist A", 200));
        playlist.addSong(new Song("S2", "Song Two", "Artist B", 210));
        playlist.addSong(new Song("S3", "Song Three", "Artist C", 190));
        playlist.addSong(new Song("S4", "Song Four", "Artist D", 220));
        playlist.addSong(new Song("S5", "Song Five", "Artist E", 205));

        User alice = new User("Alice", "Alice", SubscriptionTier.FREE);
        PlaybackSession aliceSession = service.startSession(alice, playlist, new SequentialPlaybackStrategy(), factory);
        service.play(aliceSession.getSessionId());
        service.skip(aliceSession.getSessionId());
        service.skip(aliceSession.getSessionId());
        service.skip(aliceSession.getSessionId());
        try {
            service.skip(aliceSession.getSessionId());
        } catch (SkipLimitExceededException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        User bob = new User("Bob", "Bob", SubscriptionTier.PREMIUM);
        Random rng = new Random(42);
        PlaybackSession bobSession = service.startSession(bob, playlist, new ShufflePlaybackStrategy(rng), factory);
        List<String> played = new ArrayList<>();
        for (int i = 0; i < 15; i++) {
            played.add(service.play(bobSession.getSessionId()).getSongId());
        }

        boolean noConsecutiveRepeats = true;
        for (int i = 1; i < played.size(); i++) {
            if (played.get(i).equals(played.get(i-1))) noConsecutiveRepeats = false;
        }
        System.out.println("No consecutive repeats: " + noConsecutiveRepeats);

        boolean everyCycleComplete = true;
        for (int start = 0; start < played.size(); start += 5) {
            Set<String> window = new HashSet<>(played.subList(start, start + 5));
            if (window.size() != 5) everyCycleComplete = false;
        }
        System.out.println("Each cycle contains all songs exactly once: " + everyCycleComplete);
    }
}

enum SubscriptionTier { FREE, PREMIUM }

class Song {
    private final String songId;
    private final String title;
    private final String artist;
    private final int durationSeconds;

    public Song(String songId, String title, String artist, int durationSeconds) {
        this.songId = songId;
        this.title = title;
        this.artist = artist;
        this.durationSeconds = durationSeconds;
    }

    public String getSongId() { return songId; }
    public String getTitle() { return title; }
}

class Playlist {
    private final String playlistId;
    private final String name;
    private final List<Song> songs = new ArrayList<>();

    public Playlist(String playlistId, String name) {
        this.playlistId = playlistId;
        this.name = name;
    }

    public String getPlaylistId() { return playlistId; }
    public void addSong(Song song) { songs.add(song); }
    public void removeSong(String songId) {
        boolean removed = songs.removeIf(s -> s.getSongId().equals(songId));
        if (!removed) throw new SongNotFoundException("No song with id " + songId);
    }
    public List<Song> getSongs() { return songs; }
    public int size() { return songs.size(); }
}

class User {
    private final String userId;
    private final String name;
    private final SubscriptionTier tier;

    public User(String userId, String name, SubscriptionTier tier) {
        this.userId = userId;
        this.name = name;
        this.tier = tier;
    }

    public String getUserId() { return userId; }
    public SubscriptionTier getTier() { return tier; }
}

class PlaybackSession {
    private final String sessionId;
    private final User user;
    private final Playlist playlist;
    private final PlaybackStrategy strategy;
    private int skipCount;
    private final List<String> playHistory = new ArrayList<>();

    public PlaybackSession(String sessionId, User user, Playlist playlist, PlaybackStrategy strategy) {
        this.sessionId = sessionId;
        this.user = user;
        this.playlist = playlist;
        this.strategy = strategy;
        this.skipCount = 0;
    }

    public String getSessionId() { return sessionId; }
    public User getUser() { return user; }
    public Playlist getPlaylist() { return playlist; }
    public PlaybackStrategy getStrategy() { return strategy; }
    public int getSkipCount() { return skipCount; }
    public void incrementSkipCount() { skipCount++; }
    public void recordPlay(String songId) { playHistory.add(songId); }
    public List<String> getPlayHistory() { return playHistory; }
}

class MusicIdFactory {
    private int playlistCounter = 0;
    private int sessionCounter = 0;

    public String nextPlaylistId() {
        playlistCounter++;
        return "PL" + playlistCounter;
    }

    public String nextSessionId() {
        sessionCounter++;
        return "SESS" + sessionCounter;
    }
}

interface PlaybackStrategy {
    void reset(Playlist playlist);
    Song next(Playlist playlist);
}

class SequentialPlaybackStrategy implements PlaybackStrategy {
    private int index = 0;

    @Override
    public void reset(Playlist playlist) { index = 0; }

    @Override
    public Song next(Playlist playlist) {
        Song song = playlist.getSongs().get(index);
        index = (index + 1) % playlist.size();
        return song;
    }
}

class ShufflePlaybackStrategy implements PlaybackStrategy {
    private List<Integer> order = new ArrayList<>();
    private int pointer = 0;
    private final Random random;

    public ShufflePlaybackStrategy(Random random) {
        this.random = random;
    }

    @Override
    public void reset(Playlist playlist) {
        order = shuffledIndices(playlist.size(), -1);
        pointer = 0;
    }

    @Override
    public Song next(Playlist playlist) {
        if (pointer >= order.size()) {
            int lastPlayedIndex = order.get(order.size()-1);
            order = shuffledIndices(playlist.size(), lastPlayedIndex);
            pointer = 0;
        }
        int songIndex = order.get(pointer);
        pointer++;
        return playlist.getSongs().get(songIndex);
    }

    private List<Integer> shuffledIndices(int size, int avoidFirst) {
        List<Integer> indices = new ArrayList<>();
        for (int i = 0; i < size; i++) indices.add(i);
        for (int i = indices.size()-1; i > 0; i--) {
            int j = random.nextInt(i + 1);
            int temp = indices.get(i); indices.set(i, indices.get(j)); indices.set(j, temp);
        }
        if (size > 1 && indices.get(0) == avoidFirst) {
            int temp = indices.get(0); indices.set(0, indices.get(1)); indices.set(1, temp);
        }
        return indices;
    }
}

interface PlaybackObserver {
    void onSongPlayed(Song song);
    void onSkipRejected(String userId, String reason);
}

class ConsolePlaybackObserver implements PlaybackObserver {
    @Override
    public void onSongPlayed(Song song) {
        System.out.println("Now playing: " + song.getTitle());
    }

    @Override
    public void onSkipRejected(String userId, String reason) {
        System.out.println("Skip rejected for " + userId + ": " + reason);
    }
}

class SkipLimitExceededException extends RuntimeException {
    public SkipLimitExceededException(String msg) { super(msg); }
}
class EmptyPlaylistException extends RuntimeException {
    public EmptyPlaylistException(String msg) { super(msg); }
}
class SongNotFoundException extends RuntimeException {
    public SongNotFoundException(String msg) { super(msg); }
}

class MusicPlayerService {
    private static final int FREE_SKIP_LIMIT = 3;
    private final Map<String, PlaybackSession> sessions = new HashMap<>();
    private final List<PlaybackObserver> observers = new ArrayList<>();

    public void addObserver(PlaybackObserver observer) { observers.add(observer); }

    public PlaybackSession startSession(User user, Playlist playlist, PlaybackStrategy strategy, MusicIdFactory factory) {
        if (playlist.size() == 0) throw new EmptyPlaylistException("Playlist " + playlist.getPlaylistId() + " has no songs");
        strategy.reset(playlist);
        String sessionId = factory.nextSessionId();
        PlaybackSession session = new PlaybackSession(sessionId, user, playlist, strategy);
        sessions.put(sessionId, session);
        return session;
    }

    public synchronized Song play(String sessionId) {
        PlaybackSession session = sessions.get(sessionId);
        Song song = session.getStrategy().next(session.getPlaylist());
        session.recordPlay(song.getSongId());
        for (PlaybackObserver obs : observers) obs.onSongPlayed(song);
        return song;
    }

    public synchronized Song skip(String sessionId) {
        PlaybackSession session = sessions.get(sessionId);
        if (session.getUser().getTier() == SubscriptionTier.FREE && session.getSkipCount() >= FREE_SKIP_LIMIT) {
            for (PlaybackObserver obs : observers) obs.onSkipRejected(session.getUser().getUserId(), "Skip limit reached");
            throw new SkipLimitExceededException("Free tier skip limit reached for " + session.getUser().getUserId());
        }
        session.incrementSkipCount();
        Song song = session.getStrategy().next(session.getPlaylist());
        session.recordPlay(song.getSongId());
        for (PlaybackObserver obs : observers) obs.onSongPlayed(song);
        return song;
    }
}
```

**python**

```python
import threading

class SubscriptionTier:
    FREE = "FREE"
    PREMIUM = "PREMIUM"

class Song:
    def __init__(self, song_id, title, artist, duration_seconds):
        self.song_id = song_id
        self.title = title
        self.artist = artist
        self.duration_seconds = duration_seconds

class Playlist:
    def __init__(self, playlist_id, name):
        self.playlist_id = playlist_id
        self.name = name
        self.songs = []

    def add_song(self, song):
        self.songs.append(song)

    def remove_song(self, song_id):
        for i, s in enumerate(self.songs):
            if s.song_id == song_id:
                del self.songs[i]
                return
        raise SongNotFoundException(f"No song with id {song_id}")

    def size(self):
        return len(self.songs)

class User:
    def __init__(self, user_id, name, tier):
        self.user_id = user_id
        self.name = name
        self.tier = tier

class PlaybackSession:
    def __init__(self, session_id, user, playlist, strategy):
        self.session_id = session_id
        self.user = user
        self.playlist = playlist
        self.strategy = strategy
        self.skip_count = 0
        self.play_history = []

    def increment_skip_count(self):
        self.skip_count += 1

    def record_play(self, song_id):
        self.play_history.append(song_id)

class MusicIdFactory:
    def __init__(self):
        self.playlist_counter = 0
        self.session_counter = 0

    def next_playlist_id(self):
        self.playlist_counter += 1
        return f"PL{self.playlist_counter}"

    def next_session_id(self):
        self.session_counter += 1
        return f"SESS{self.session_counter}"

class JavaRandom:
    MULTIPLIER = 0x5DEECE66D
    MASK = (1 << 48) - 1

    def __init__(self, seed):
        self.seed = (seed ^ JavaRandom.MULTIPLIER) & JavaRandom.MASK

    def _next(self, bits):
        self.seed = (self.seed * JavaRandom.MULTIPLIER + 0xB) & JavaRandom.MASK
        return self.seed >> (48 - bits)

    def next_int(self, bound):
        r = self._next(31)
        if bound & (bound - 1) == 0:
            return (bound * r) >> 31
        u = r
        r = u % bound
        while u - r + bound - 1 >= (1 << 31):
            u = self._next(31)
            r = u % bound
        return r

class PlaybackStrategy:
    def reset(self, playlist): raise NotImplementedError
    def next(self, playlist): raise NotImplementedError

class SequentialPlaybackStrategy(PlaybackStrategy):
    def __init__(self):
        self.index = 0

    def reset(self, playlist):
        self.index = 0

    def next(self, playlist):
        song = playlist.songs[self.index]
        self.index = (self.index + 1) % playlist.size()
        return song

class ShufflePlaybackStrategy(PlaybackStrategy):
    def __init__(self, rng):
        self.order = []
        self.pointer = 0
        self.rng = rng

    def reset(self, playlist):
        self.order = self._shuffled_indices(playlist.size(), -1)
        self.pointer = 0

    def next(self, playlist):
        if self.pointer >= len(self.order):
            last_played_index = self.order[-1]
            self.order = self._shuffled_indices(playlist.size(), last_played_index)
            self.pointer = 0
        song_index = self.order[self.pointer]
        self.pointer += 1
        return playlist.songs[song_index]

    def _shuffled_indices(self, size, avoid_first):
        indices = list(range(size))
        for i in range(len(indices)-1, 0, -1):
            j = self.rng.next_int(i + 1)
            indices[i], indices[j] = indices[j], indices[i]
        if size > 1 and indices[0] == avoid_first:
            indices[0], indices[1] = indices[1], indices[0]
        return indices

class PlaybackObserver:
    def on_song_played(self, song): raise NotImplementedError
    def on_skip_rejected(self, user_id, reason): raise NotImplementedError

class ConsolePlaybackObserver(PlaybackObserver):
    def on_song_played(self, song):
        print(f"Now playing: {song.title}")

    def on_skip_rejected(self, user_id, reason):
        print(f"Skip rejected for {user_id}: {reason}")

class SkipLimitExceededException(Exception): pass
class EmptyPlaylistException(Exception): pass
class SongNotFoundException(Exception): pass

class MusicPlayerService:
    FREE_SKIP_LIMIT = 3

    def __init__(self):
        self.sessions = {}
        self.observers = []
        self._lock = threading.Lock()

    def add_observer(self, observer):
        self.observers.append(observer)

    def start_session(self, user, playlist, strategy, factory):
        if playlist.size() == 0:
            raise EmptyPlaylistException(f"Playlist {playlist.playlist_id} has no songs")
        strategy.reset(playlist)
        session_id = factory.next_session_id()
        session = PlaybackSession(session_id, user, playlist, strategy)
        self.sessions[session_id] = session
        return session

    def play(self, session_id):
        with self._lock:
            session = self.sessions[session_id]
            song = session.strategy.next(session.playlist)
            session.record_play(song.song_id)
            for obs in self.observers:
                obs.on_song_played(song)
            return song

    def skip(self, session_id):
        with self._lock:
            session = self.sessions[session_id]
            if session.user.tier == SubscriptionTier.FREE and session.skip_count >= MusicPlayerService.FREE_SKIP_LIMIT:
                for obs in self.observers:
                    obs.on_skip_rejected(session.user.user_id, "Skip limit reached")
                raise SkipLimitExceededException(f"Free tier skip limit reached for {session.user.user_id}")
            session.increment_skip_count()
            song = session.strategy.next(session.playlist)
            session.record_play(song.song_id)
            for obs in self.observers:
                obs.on_song_played(song)
            return song

def main():
    service = MusicPlayerService()
    service.add_observer(ConsolePlaybackObserver())
    factory = MusicIdFactory()

    playlist = Playlist("PL1", "Road Trip")
    playlist.add_song(Song("S1", "Song One", "Artist A", 200))
    playlist.add_song(Song("S2", "Song Two", "Artist B", 210))
    playlist.add_song(Song("S3", "Song Three", "Artist C", 190))
    playlist.add_song(Song("S4", "Song Four", "Artist D", 220))
    playlist.add_song(Song("S5", "Song Five", "Artist E", 205))

    alice = User("Alice", "Alice", SubscriptionTier.FREE)
    alice_session = service.start_session(alice, playlist, SequentialPlaybackStrategy(), factory)
    service.play(alice_session.session_id)
    service.skip(alice_session.session_id)
    service.skip(alice_session.session_id)
    service.skip(alice_session.session_id)
    try:
        service.skip(alice_session.session_id)
    except SkipLimitExceededException as e:
        print(f"Caught expected: {e}")

    bob = User("Bob", "Bob", SubscriptionTier.PREMIUM)
    rng = JavaRandom(42)
    bob_session = service.start_session(bob, playlist, ShufflePlaybackStrategy(rng), factory)
    played = []
    for _ in range(15):
        played.append(service.play(bob_session.session_id).song_id)

    no_consecutive_repeats = True
    for i in range(1, len(played)):
        if played[i] == played[i-1]:
            no_consecutive_repeats = False
    print(f"No consecutive repeats: {str(no_consecutive_repeats).lower()}")

    every_cycle_complete = True
    for start in range(0, len(played), 5):
        window = set(played[start:start + 5])
        if len(window) != 5:
            every_cycle_complete = False
    print(f"Each cycle contains all songs exactly once: {str(every_cycle_complete).lower()}")

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <mutex>
#include <set>
#include <memory>
#include <cstdint>
#include <stdexcept>
using namespace std;

enum class SubscriptionTier { FREE, PREMIUM };

class SongNotFoundException : public runtime_error {
public: SongNotFoundException(const string& msg) : runtime_error(msg) {}
};

class PlaybackStrategy;

class Song {
public:
    string songId;
    string title;
    string artist;
    int durationSeconds;

    Song() : durationSeconds(0) {}
    Song(string id, string t, string a, int dur) : songId(id), title(t), artist(a), durationSeconds(dur) {}
};

class Playlist {
public:
    string playlistId;
    string name;
    vector<Song> songs;

    Playlist() {}
    Playlist(string id, string n) : playlistId(id), name(n) {}

    void addSong(Song song) { songs.push_back(song); }

    void removeSong(string songId) {
        for (size_t i = 0; i < songs.size(); i++) {
            if (songs[i].songId == songId) {
                songs.erase(songs.begin() + i);
                return;
            }
        }
        throw SongNotFoundException("No song with id " + songId);
    }

    int size() { return (int)songs.size(); }
};

class User {
public:
    string userId;
    string name;
    SubscriptionTier tier;

    User() : tier(SubscriptionTier::FREE) {}
    User(string id, string n, SubscriptionTier t) : userId(id), name(n), tier(t) {}
};

class PlaybackSession {
public:
    string sessionId;
    User user;
    Playlist playlist;
    shared_ptr<PlaybackStrategy> strategy;
    int skipCount;
    vector<string> playHistory;

    PlaybackSession() : skipCount(0) {}
    PlaybackSession(string id, User u, Playlist p, shared_ptr<PlaybackStrategy> s)
        : sessionId(id), user(u), playlist(p), strategy(s), skipCount(0) {}

    void incrementSkipCount() { skipCount++; }
    void recordPlay(string songId) { playHistory.push_back(songId); }
};

class MusicIdFactory {
    int playlistCounter = 0;
    int sessionCounter = 0;

public:
    string nextPlaylistId() {
        playlistCounter++;
        return "PL" + to_string(playlistCounter);
    }

    string nextSessionId() {
        sessionCounter++;
        return "SESS" + to_string(sessionCounter);
    }
};

class JavaRandom {
    uint64_t seed;

    int next(int bits) {
        seed = (seed * 0x5DEECE66DULL + 0xBULL) & ((1ULL << 48) - 1);
        return (int)(seed >> (48 - bits));
    }

public:
    JavaRandom(int64_t s) : seed(((uint64_t)s ^ 0x5DEECE66DULL) & ((1ULL << 48) - 1)) {}

    int nextInt(int bound) {
        int r = next(31);
        if ((bound & (bound - 1)) == 0) return (int)(((int64_t)bound * r) >> 31);
        int64_t u = r;
        r = (int)(u % bound);
        while (u - r + bound - 1 >= (1LL << 31)) {
            u = next(31);
            r = (int)(u % bound);
        }
        return r;
    }
};

class PlaybackStrategy {
public:
    virtual void reset(Playlist& playlist) = 0;
    virtual Song next(Playlist& playlist) = 0;
    virtual ~PlaybackStrategy() {}
};

class SequentialPlaybackStrategy : public PlaybackStrategy {
    int index = 0;

public:
    void reset(Playlist& playlist) override { index = 0; }

    Song next(Playlist& playlist) override {
        Song song = playlist.songs[index];
        index = (index + 1) % playlist.size();
        return song;
    }
};

class ShufflePlaybackStrategy : public PlaybackStrategy {
    vector<int> order;
    int pointer = 0;
    JavaRandom& rng;

    vector<int> shuffledIndices(int size, int avoidFirst) {
        vector<int> indices;
        for (int i = 0; i < size; i++) indices.push_back(i);
        for (int i = (int)indices.size()-1; i > 0; i--) {
            int j = rng.nextInt(i + 1);
            swap(indices[i], indices[j]);
        }
        if (size > 1 && indices[0] == avoidFirst) {
            swap(indices[0], indices[1]);
        }
        return indices;
    }

public:
    ShufflePlaybackStrategy(JavaRandom& randomGen) : rng(randomGen) {}

    void reset(Playlist& playlist) override {
        order = shuffledIndices(playlist.size(), -1);
        pointer = 0;
    }

    Song next(Playlist& playlist) override {
        if (pointer >= (int)order.size()) {
            int lastPlayedIndex = order[order.size()-1];
            order = shuffledIndices(playlist.size(), lastPlayedIndex);
            pointer = 0;
        }
        int songIndex = order[pointer];
        pointer++;
        return playlist.songs[songIndex];
    }
};

class PlaybackObserver {
public:
    virtual void onSongPlayed(const Song& song) = 0;
    virtual void onSkipRejected(const string& userId, const string& reason) = 0;
    virtual ~PlaybackObserver() {}
};

class ConsolePlaybackObserver : public PlaybackObserver {
public:
    void onSongPlayed(const Song& song) override {
        cout << "Now playing: " << song.title << endl;
    }
    void onSkipRejected(const string& userId, const string& reason) override {
        cout << "Skip rejected for " << userId << ": " << reason << endl;
    }
};

class SkipLimitExceededException : public runtime_error {
public: SkipLimitExceededException(const string& msg) : runtime_error(msg) {}
};
class EmptyPlaylistException : public runtime_error {
public: EmptyPlaylistException(const string& msg) : runtime_error(msg) {}
};

class MusicPlayerService {
    static const int FREE_SKIP_LIMIT = 3;
    map<string, shared_ptr<PlaybackSession>> sessions;
    vector<shared_ptr<PlaybackObserver>> observers;
    mutex mtx;

public:
    void addObserver(shared_ptr<PlaybackObserver> observer) { observers.push_back(observer); }

    shared_ptr<PlaybackSession> startSession(User user, Playlist playlist, shared_ptr<PlaybackStrategy> strategy, MusicIdFactory& factory) {
        if (playlist.size() == 0) throw EmptyPlaylistException("Playlist " + playlist.playlistId + " has no songs");
        strategy->reset(playlist);
        string sessionId = factory.nextSessionId();
        auto session = make_shared<PlaybackSession>(sessionId, user, playlist, strategy);
        sessions[sessionId] = session;
        return session;
    }

    Song play(string sessionId) {
        lock_guard<mutex> guard(mtx);
        PlaybackSession& session = *sessions.at(sessionId);
        Song song = session.strategy->next(session.playlist);
        session.recordPlay(song.songId);
        for (auto& obs : observers) obs->onSongPlayed(song);
        return song;
    }

    Song skip(string sessionId) {
        lock_guard<mutex> guard(mtx);
        PlaybackSession& session = *sessions.at(sessionId);
        if (session.user.tier == SubscriptionTier::FREE && session.skipCount >= FREE_SKIP_LIMIT) {
            for (auto& obs : observers) obs->onSkipRejected(session.user.userId, "Skip limit reached");
            throw SkipLimitExceededException("Free tier skip limit reached for " + session.user.userId);
        }
        session.incrementSkipCount();
        Song song = session.strategy->next(session.playlist);
        session.recordPlay(song.songId);
        for (auto& obs : observers) obs->onSongPlayed(song);
        return song;
    }
};

const int MusicPlayerService::FREE_SKIP_LIMIT;

int main() {
    MusicPlayerService service;
    service.addObserver(make_shared<ConsolePlaybackObserver>());
    MusicIdFactory factory;

    Playlist playlist("PL1", "Road Trip");
    playlist.addSong(Song("S1", "Song One", "Artist A", 200));
    playlist.addSong(Song("S2", "Song Two", "Artist B", 210));
    playlist.addSong(Song("S3", "Song Three", "Artist C", 190));
    playlist.addSong(Song("S4", "Song Four", "Artist D", 220));
    playlist.addSong(Song("S5", "Song Five", "Artist E", 205));

    User alice("Alice", "Alice", SubscriptionTier::FREE);
    shared_ptr<PlaybackSession> aliceSession = service.startSession(alice, playlist, make_shared<SequentialPlaybackStrategy>(), factory);
    service.play(aliceSession->sessionId);
    service.skip(aliceSession->sessionId);
    service.skip(aliceSession->sessionId);
    service.skip(aliceSession->sessionId);
    try {
        service.skip(aliceSession->sessionId);
    } catch (SkipLimitExceededException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    User bob("Bob", "Bob", SubscriptionTier::PREMIUM);
    JavaRandom rng(42);
    shared_ptr<PlaybackSession> bobSession = service.startSession(bob, playlist, make_shared<ShufflePlaybackStrategy>(rng), factory);
    vector<string> played;
    for (int i = 0; i < 15; i++) {
        played.push_back(service.play(bobSession->sessionId).songId);
    }

    bool noConsecutiveRepeats = true;
    for (size_t i = 1; i < played.size(); i++) {
        if (played[i] == played[i-1]) noConsecutiveRepeats = false;
    }
    cout << "No consecutive repeats: " << (noConsecutiveRepeats ? "true" : "false") << endl;

    bool everyCycleComplete = true;
    for (size_t start = 0; start < played.size(); start += 5) {
        set<string> window(played.begin() + start, played.begin() + start + 5);
        if (window.size() != 5) everyCycleComplete = false;
    }
    cout << "Each cycle contains all songs exactly once: " << (everyCycleComplete ? "true" : "false") << endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        MusicPlayerService service = new MusicPlayerService();
        service.AddObserver(new ConsolePlaybackObserver());
        MusicIdFactory factory = new MusicIdFactory();

        Playlist playlist = new Playlist("PL1", "Road Trip");
        playlist.AddSong(new Song("S1", "Song One", "Artist A", 200));
        playlist.AddSong(new Song("S2", "Song Two", "Artist B", 210));
        playlist.AddSong(new Song("S3", "Song Three", "Artist C", 190));
        playlist.AddSong(new Song("S4", "Song Four", "Artist D", 220));
        playlist.AddSong(new Song("S5", "Song Five", "Artist E", 205));

        User alice = new User("Alice", "Alice", SubscriptionTier.FREE);
        PlaybackSession aliceSession = service.StartSession(alice, playlist, new SequentialPlaybackStrategy(), factory);
        service.Play(aliceSession.SessionId);
        service.Skip(aliceSession.SessionId);
        service.Skip(aliceSession.SessionId);
        service.Skip(aliceSession.SessionId);
        try
        {
            service.Skip(aliceSession.SessionId);
        }
        catch (SkipLimitExceededException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        User bob = new User("Bob", "Bob", SubscriptionTier.PREMIUM);
        JavaRandom rng = new JavaRandom(42);
        PlaybackSession bobSession = service.StartSession(bob, playlist, new ShufflePlaybackStrategy(rng), factory);
        List<string> played = new List<string>();
        for (int i = 0; i < 15; i++)
        {
            played.Add(service.Play(bobSession.SessionId).SongId);
        }

        bool noConsecutiveRepeats = true;
        for (int i = 1; i < played.Count; i++)
        {
            if (played[i] == played[i - 1]) noConsecutiveRepeats = false;
        }
        Console.WriteLine("No consecutive repeats: " + (noConsecutiveRepeats ? "true" : "false"));

        bool everyCycleComplete = true;
        for (int start = 0; start < played.Count; start += 5)
        {
            HashSet<string> window = new HashSet<string>(played.GetRange(start, 5));
            if (window.Count != 5) everyCycleComplete = false;
        }
        Console.WriteLine("Each cycle contains all songs exactly once: " + (everyCycleComplete ? "true" : "false"));
    }
}

enum SubscriptionTier { FREE, PREMIUM }

class Song
{
    private readonly string artist;
    private readonly int durationSeconds;

    public Song(string songId, string title, string artist, int durationSeconds)
    {
        SongId = songId;
        Title = title;
        this.artist = artist;
        this.durationSeconds = durationSeconds;
    }

    public string SongId { get; private set; }
    public string Title { get; private set; }
}

class Playlist
{
    private readonly string name;
    private readonly List<Song> songs = new List<Song>();

    public Playlist(string playlistId, string name)
    {
        PlaylistId = playlistId;
        this.name = name;
    }

    public string PlaylistId { get; private set; }

    public void AddSong(Song song)
    {
        songs.Add(song);
    }

    public void RemoveSong(string songId)
    {
        int removed = songs.RemoveAll(s => s.SongId == songId);
        if (removed == 0) throw new SongNotFoundException("No song with id " + songId);
    }

    public List<Song> Songs { get { return songs; } }

    public int Size()
    {
        return songs.Count;
    }
}

class User
{
    private readonly string name;

    public User(string userId, string name, SubscriptionTier tier)
    {
        UserId = userId;
        this.name = name;
        Tier = tier;
    }

    public string UserId { get; private set; }
    public SubscriptionTier Tier { get; private set; }
}

class PlaybackSession
{
    private readonly List<string> playHistory = new List<string>();

    public PlaybackSession(string sessionId, User user, Playlist playlist, PlaybackStrategy strategy)
    {
        SessionId = sessionId;
        User = user;
        Playlist = playlist;
        Strategy = strategy;
        SkipCount = 0;
    }

    public string SessionId { get; private set; }
    public User User { get; private set; }
    public Playlist Playlist { get; private set; }
    public PlaybackStrategy Strategy { get; private set; }
    public int SkipCount { get; private set; }
    public List<string> PlayHistory { get { return playHistory; } }

    public void IncrementSkipCount()
    {
        SkipCount++;
    }

    public void RecordPlay(string songId)
    {
        playHistory.Add(songId);
    }
}

class MusicIdFactory
{
    private int playlistCounter = 0;
    private int sessionCounter = 0;

    public string NextPlaylistId()
    {
        playlistCounter++;
        return "PL" + playlistCounter;
    }

    public string NextSessionId()
    {
        sessionCounter++;
        return "SESS" + sessionCounter;
    }
}

interface PlaybackStrategy
{
    void Reset(Playlist playlist);
    Song Next(Playlist playlist);
}

class SequentialPlaybackStrategy : PlaybackStrategy
{
    private int index = 0;

    public void Reset(Playlist playlist)
    {
        index = 0;
    }

    public Song Next(Playlist playlist)
    {
        Song song = playlist.Songs[index];
        index = (index + 1) % playlist.Size();
        return song;
    }
}

class JavaRandom
{
    private const ulong Multiplier = 0x5DEECE66DUL;
    private const ulong Mask = (1UL << 48) - 1;
    private ulong seed;

    public JavaRandom(long seed)
    {
        this.seed = (unchecked((ulong)seed) ^ Multiplier) & Mask;
    }

    private long NextBits(int bits)
    {
        seed = unchecked(seed * Multiplier + 0xBUL) & Mask;
        return (long)(seed >> (48 - bits));
    }

    public int NextInt(int bound)
    {
        long b = bound;
        long r = NextBits(31);
        if ((b & (b - 1)) == 0) return (int)((b * r) >> 31);
        long u = r;
        r = u % b;
        while (u - r + b - 1 >= (1L << 31))
        {
            u = NextBits(31);
            r = u % b;
        }
        return (int)r;
    }
}

class ShufflePlaybackStrategy : PlaybackStrategy
{
    private List<int> order = new List<int>();
    private int pointer = 0;
    private readonly JavaRandom random;

    public ShufflePlaybackStrategy(JavaRandom random)
    {
        this.random = random;
    }

    public void Reset(Playlist playlist)
    {
        order = ShuffledIndices(playlist.Size(), -1);
        pointer = 0;
    }

    public Song Next(Playlist playlist)
    {
        if (pointer >= order.Count)
        {
            int lastPlayedIndex = order[order.Count - 1];
            order = ShuffledIndices(playlist.Size(), lastPlayedIndex);
            pointer = 0;
        }
        int songIndex = order[pointer];
        pointer++;
        return playlist.Songs[songIndex];
    }

    private List<int> ShuffledIndices(int size, int avoidFirst)
    {
        List<int> indices = new List<int>();
        for (int i = 0; i < size; i++) indices.Add(i);
        for (int i = indices.Count - 1; i > 0; i--)
        {
            int j = random.NextInt(i + 1);
            int temp = indices[i];
            indices[i] = indices[j];
            indices[j] = temp;
        }
        if (size > 1 && indices[0] == avoidFirst)
        {
            int temp = indices[0];
            indices[0] = indices[1];
            indices[1] = temp;
        }
        return indices;
    }
}

interface PlaybackObserver
{
    void OnSongPlayed(Song song);
    void OnSkipRejected(string userId, string reason);
}

class ConsolePlaybackObserver : PlaybackObserver
{
    public void OnSongPlayed(Song song)
    {
        Console.WriteLine("Now playing: " + song.Title);
    }

    public void OnSkipRejected(string userId, string reason)
    {
        Console.WriteLine("Skip rejected for " + userId + ": " + reason);
    }
}

class SkipLimitExceededException : Exception
{
    public SkipLimitExceededException(string msg) : base(msg) { }
}

class EmptyPlaylistException : Exception
{
    public EmptyPlaylistException(string msg) : base(msg) { }
}

class SongNotFoundException : Exception
{
    public SongNotFoundException(string msg) : base(msg) { }
}

class MusicPlayerService
{
    private const int FreeSkipLimit = 3;
    private readonly Dictionary<string, PlaybackSession> sessions = new Dictionary<string, PlaybackSession>();
    private readonly List<PlaybackObserver> observers = new List<PlaybackObserver>();
    private readonly object sync = new object();

    public void AddObserver(PlaybackObserver observer)
    {
        observers.Add(observer);
    }

    public PlaybackSession StartSession(User user, Playlist playlist, PlaybackStrategy strategy, MusicIdFactory factory)
    {
        if (playlist.Size() == 0) throw new EmptyPlaylistException("Playlist " + playlist.PlaylistId + " has no songs");
        strategy.Reset(playlist);
        string sessionId = factory.NextSessionId();
        PlaybackSession session = new PlaybackSession(sessionId, user, playlist, strategy);
        sessions[sessionId] = session;
        return session;
    }

    public Song Play(string sessionId)
    {
        lock (sync)
        {
            PlaybackSession session = sessions[sessionId];
            Song song = session.Strategy.Next(session.Playlist);
            session.RecordPlay(song.SongId);
            foreach (PlaybackObserver obs in observers) obs.OnSongPlayed(song);
            return song;
        }
    }

    public Song Skip(string sessionId)
    {
        lock (sync)
        {
            PlaybackSession session = sessions[sessionId];
            if (session.User.Tier == SubscriptionTier.FREE && session.SkipCount >= FreeSkipLimit)
            {
                foreach (PlaybackObserver obs in observers) obs.OnSkipRejected(session.User.UserId, "Skip limit reached");
                throw new SkipLimitExceededException("Free tier skip limit reached for " + session.User.UserId);
            }
            session.IncrementSkipCount();
            Song song = session.Strategy.Next(session.Playlist);
            session.RecordPlay(song.SongId);
            foreach (PlaybackObserver obs in observers) obs.OnSongPlayed(song);
            return song;
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

func main() {
	service := NewMusicPlayerService()
	service.AddObserver(&ConsolePlaybackObserver{})
	factory := &MusicIdFactory{}

	playlist := NewPlaylist("PL1", "Road Trip")
	playlist.AddSong(NewSong("S1", "Song One", "Artist A", 200))
	playlist.AddSong(NewSong("S2", "Song Two", "Artist B", 210))
	playlist.AddSong(NewSong("S3", "Song Three", "Artist C", 190))
	playlist.AddSong(NewSong("S4", "Song Four", "Artist D", 220))
	playlist.AddSong(NewSong("S5", "Song Five", "Artist E", 205))

	alice := NewUser("Alice", "Alice", Free)
	aliceSession, _ := service.StartSession(alice, playlist, &SequentialPlaybackStrategy{}, factory)
	service.Play(aliceSession.SessionId())
	service.Skip(aliceSession.SessionId())
	service.Skip(aliceSession.SessionId())
	service.Skip(aliceSession.SessionId())
	if _, err := service.Skip(aliceSession.SessionId()); err != nil {
		fmt.Println("Caught expected: " + err.Error())
	}

	bob := NewUser("Bob", "Bob", Premium)
	rng := NewJavaRandom(42)
	bobSession, _ := service.StartSession(bob, playlist, NewShufflePlaybackStrategy(rng), factory)
	played := []string{}
	for i := 0; i < 15; i++ {
		played = append(played, service.Play(bobSession.SessionId()).SongId())
	}

	noConsecutiveRepeats := true
	for i := 1; i < len(played); i++ {
		if played[i] == played[i-1] {
			noConsecutiveRepeats = false
		}
	}
	fmt.Printf("No consecutive repeats: %t\n", noConsecutiveRepeats)

	everyCycleComplete := true
	for start := 0; start < len(played); start += 5 {
		window := make(map[string]bool)
		for _, id := range played[start : start+5] {
			window[id] = true
		}
		if len(window) != 5 {
			everyCycleComplete = false
		}
	}
	fmt.Printf("Each cycle contains all songs exactly once: %t\n", everyCycleComplete)
}

type SubscriptionTier int

const (
	Free SubscriptionTier = iota
	Premium
)

func (t SubscriptionTier) String() string {
	if t == Free {
		return "FREE"
	}
	return "PREMIUM"
}

type Song struct {
	songId          string
	title           string
	artist          string
	durationSeconds int
}

func NewSong(songId, title, artist string, durationSeconds int) *Song {
	return &Song{songId: songId, title: title, artist: artist, durationSeconds: durationSeconds}
}

func (s *Song) SongId() string { return s.songId }
func (s *Song) Title() string  { return s.title }

type Playlist struct {
	playlistId string
	name       string
	songs      []*Song
}

func NewPlaylist(playlistId, name string) *Playlist {
	return &Playlist{playlistId: playlistId, name: name}
}

func (p *Playlist) PlaylistId() string { return p.playlistId }
func (p *Playlist) AddSong(song *Song) { p.songs = append(p.songs, song) }

func (p *Playlist) RemoveSong(songId string) error {
	for i, s := range p.songs {
		if s.SongId() == songId {
			p.songs = append(p.songs[:i], p.songs[i+1:]...)
			return nil
		}
	}
	return &SongNotFoundError{"No song with id " + songId}
}

func (p *Playlist) Songs() []*Song { return p.songs }
func (p *Playlist) Size() int      { return len(p.songs) }

type User struct {
	userId string
	name   string
	tier   SubscriptionTier
}

func NewUser(userId, name string, tier SubscriptionTier) *User {
	return &User{userId: userId, name: name, tier: tier}
}

func (u *User) UserId() string         { return u.userId }
func (u *User) Tier() SubscriptionTier { return u.tier }

type PlaybackSession struct {
	sessionId   string
	user        *User
	playlist    *Playlist
	strategy    PlaybackStrategy
	skipCount   int
	playHistory []string
}

func NewPlaybackSession(sessionId string, user *User, playlist *Playlist, strategy PlaybackStrategy) *PlaybackSession {
	return &PlaybackSession{sessionId: sessionId, user: user, playlist: playlist, strategy: strategy}
}

func (s *PlaybackSession) SessionId() string          { return s.sessionId }
func (s *PlaybackSession) User() *User                { return s.user }
func (s *PlaybackSession) Playlist() *Playlist        { return s.playlist }
func (s *PlaybackSession) Strategy() PlaybackStrategy { return s.strategy }
func (s *PlaybackSession) SkipCount() int             { return s.skipCount }
func (s *PlaybackSession) IncrementSkipCount()        { s.skipCount++ }
func (s *PlaybackSession) RecordPlay(songId string)   { s.playHistory = append(s.playHistory, songId) }
func (s *PlaybackSession) PlayHistory() []string      { return s.playHistory }

type MusicIdFactory struct {
	playlistCounter int
	sessionCounter  int
}

func (f *MusicIdFactory) NextPlaylistId() string {
	f.playlistCounter++
	return fmt.Sprintf("PL%d", f.playlistCounter)
}

func (f *MusicIdFactory) NextSessionId() string {
	f.sessionCounter++
	return fmt.Sprintf("SESS%d", f.sessionCounter)
}

type PlaybackStrategy interface {
	Reset(playlist *Playlist)
	Next(playlist *Playlist) *Song
}

type SequentialPlaybackStrategy struct {
	index int
}

func (s *SequentialPlaybackStrategy) Reset(playlist *Playlist) { s.index = 0 }

func (s *SequentialPlaybackStrategy) Next(playlist *Playlist) *Song {
	song := playlist.Songs()[s.index]
	s.index = (s.index + 1) % playlist.Size()
	return song
}

type JavaRandom struct {
	seed uint64
}

func NewJavaRandom(seed int64) *JavaRandom {
	return &JavaRandom{seed: (uint64(seed) ^ 0x5DEECE66D) & (1<<48 - 1)}
}

func (r *JavaRandom) next(bits uint) int64 {
	r.seed = (r.seed*0x5DEECE66D + 0xB) & (1<<48 - 1)
	return int64(r.seed >> (48 - bits))
}

func (r *JavaRandom) NextInt(bound int) int {
	b := int64(bound)
	v := r.next(31)
	if b&(b-1) == 0 {
		return int((b * v) >> 31)
	}
	u := v
	v = u % b
	for u-v+b-1 >= 1<<31 {
		u = r.next(31)
		v = u % b
	}
	return int(v)
}

type ShufflePlaybackStrategy struct {
	order   []int
	pointer int
	random  *JavaRandom
}

func NewShufflePlaybackStrategy(random *JavaRandom) *ShufflePlaybackStrategy {
	return &ShufflePlaybackStrategy{random: random}
}

func (s *ShufflePlaybackStrategy) Reset(playlist *Playlist) {
	s.order = s.shuffledIndices(playlist.Size(), -1)
	s.pointer = 0
}

func (s *ShufflePlaybackStrategy) Next(playlist *Playlist) *Song {
	if s.pointer >= len(s.order) {
		lastPlayedIndex := s.order[len(s.order)-1]
		s.order = s.shuffledIndices(playlist.Size(), lastPlayedIndex)
		s.pointer = 0
	}
	songIndex := s.order[s.pointer]
	s.pointer++
	return playlist.Songs()[songIndex]
}

func (s *ShufflePlaybackStrategy) shuffledIndices(size, avoidFirst int) []int {
	indices := make([]int, 0, size)
	for i := 0; i < size; i++ {
		indices = append(indices, i)
	}
	for i := len(indices) - 1; i > 0; i-- {
		j := s.random.NextInt(i + 1)
		indices[i], indices[j] = indices[j], indices[i]
	}
	if size > 1 && indices[0] == avoidFirst {
		indices[0], indices[1] = indices[1], indices[0]
	}
	return indices
}

type PlaybackObserver interface {
	OnSongPlayed(song *Song)
	OnSkipRejected(userId, reason string)
}

type ConsolePlaybackObserver struct{}

func (c *ConsolePlaybackObserver) OnSongPlayed(song *Song) {
	fmt.Println("Now playing: " + song.Title())
}

func (c *ConsolePlaybackObserver) OnSkipRejected(userId, reason string) {
	fmt.Println("Skip rejected for " + userId + ": " + reason)
}

type SkipLimitExceededError struct{ msg string }

func (e *SkipLimitExceededError) Error() string { return e.msg }

type EmptyPlaylistError struct{ msg string }

func (e *EmptyPlaylistError) Error() string { return e.msg }

type SongNotFoundError struct{ msg string }

func (e *SongNotFoundError) Error() string { return e.msg }

const freeSkipLimit = 3

type MusicPlayerService struct {
	mu        sync.Mutex
	sessions  map[string]*PlaybackSession
	observers []PlaybackObserver
}

func NewMusicPlayerService() *MusicPlayerService {
	return &MusicPlayerService{sessions: make(map[string]*PlaybackSession)}
}

func (m *MusicPlayerService) AddObserver(observer PlaybackObserver) {
	m.observers = append(m.observers, observer)
}

func (m *MusicPlayerService) StartSession(user *User, playlist *Playlist, strategy PlaybackStrategy, factory *MusicIdFactory) (*PlaybackSession, error) {
	if playlist.Size() == 0 {
		return nil, &EmptyPlaylistError{"Playlist " + playlist.PlaylistId() + " has no songs"}
	}
	strategy.Reset(playlist)
	sessionId := factory.NextSessionId()
	session := NewPlaybackSession(sessionId, user, playlist, strategy)
	m.sessions[sessionId] = session
	return session, nil
}

func (m *MusicPlayerService) Play(sessionId string) *Song {
	m.mu.Lock()
	defer m.mu.Unlock()
	session := m.sessions[sessionId]
	song := session.Strategy().Next(session.Playlist())
	session.RecordPlay(song.SongId())
	for _, obs := range m.observers {
		obs.OnSongPlayed(song)
	}
	return song
}

func (m *MusicPlayerService) Skip(sessionId string) (*Song, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	session := m.sessions[sessionId]
	if session.User().Tier() == Free && session.SkipCount() >= freeSkipLimit {
		for _, obs := range m.observers {
			obs.OnSkipRejected(session.User().UserId(), "Skip limit reached")
		}
		return nil, &SkipLimitExceededError{"Free tier skip limit reached for " + session.User().UserId()}
	}
	session.IncrementSkipCount()
	song := session.Strategy().Next(session.Playlist())
	session.RecordPlay(song.SongId())
	for _, obs := range m.observers {
		obs.OnSongPlayed(song)
	}
	return song, nil
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/musicstreaming/
  SubscriptionTier.java
  Song.java
  Playlist.java
  User.java
  PlaybackSession.java
  MusicIdFactory.java
  PlaybackStrategy.java
  SequentialPlaybackStrategy.java
  ShufflePlaybackStrategy.java
  PlaybackObserver.java
  ConsolePlaybackObserver.java
  MusicPlayerService.java
  exceptions/
    SkipLimitExceededException.java
    EmptyPlaylistException.java
    SongNotFoundException.java
  Main.java
```

**python**

```python
musicstreaming/
  __init__.py
  song.py
  playlist.py
  user.py
  playback_session.py
  music_id_factory.py
  playback_strategy.py
  playback_observer.py
  exceptions.py
  music_player_service.py
  main.py
```

**cpp**

```cpp
musicstreaming/
  include/
    Song.h
    Playlist.h
    User.h
    PlaybackSession.h
    MusicIdFactory.h
    PlaybackStrategy.h
    PlaybackObserver.h
    Exceptions.h
    MusicPlayerService.h
  src/
    MusicIdFactory.cpp
    ShufflePlaybackStrategy.cpp
    MusicPlayerService.cpp
    main.cpp
```

**csharp**

```csharp
musicstreaming/
  Song.cs
  Playlist.cs
  User.cs
  PlaybackSession.cs
  MusicIdFactory.cs
  PlaybackStrategy.cs
  PlaybackObserver.cs
  Exceptions.cs
  MusicPlayerService.cs
  Program.cs
```

**go**

```go
musicstreaming/
  song.go
  playlist.go
  user.go
  playback_session.go
  music_id_factory.go
  playback_strategy.go
  playback_observer.go
  exceptions.go
  music_player_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/main/java/musicstreaming/
              SubscriptionTier.java
              Song.java
              Playlist.java
              User.java
              PlaybackSession.java
              MusicIdFactory.java
              PlaybackStrategy.java
              SequentialPlaybackStrategy.java
              ShufflePlaybackStrategy.java
              PlaybackObserver.java
              ConsolePlaybackObserver.java
              MusicPlayerService.java
              exceptions/
                SkipLimitExceededException.java
                EmptyPlaylistException.java
                SongNotFoundException.java
              Main.java
            """;
        System.out.print(tree);
    }
}

```

---

## Interview Discussion Points

- Why not just pick a random song every time instead of maintaining a shuffled cycle? Because pure random selection with replacement can play the same song twice in a row, or leave some songs unplayed for a very long time by chance, exactly the complaint real users had about early shuffle implementations before Spotify and others switched to cycle-based shuffling.
- Why verify the shuffle demo's output as a property (no consecutive repeats, every window is a complete set) instead of asserting an exact sequence? Because the algorithm is intentionally randomized, exact output legitimately differs run to run and language to language depending on the random number generator, but the CORRECTNESS GUARANTEES the algorithm makes are exactly what should hold regardless of the specific random draw.
- How would you extend this to a rolling time-window skip limit instead of a per-session limit? Store a timestamp with every skip instead of a raw counter, and count only skips within the trailing window when checking the limit.

---

## Trade-offs & Alternative Designs

- **Cycle-based shuffle vs pure random selection:** cycle-based shuffle guarantees every song plays before any repeats, at the cost of slightly more bookkeeping (maintaining and periodically rebuilding the order list); pure random selection is simpler to implement but can feel repetitive or uneven to real listeners.
- **Per-session skip limit vs a rolling time window:** a per-session limit is simple to reason about and reset, at the cost of being gameable by starting a new session; a rolling window is fairer but requires tracking timestamps instead of a single counter.
- **In-memory session state vs persisted session state:** in-memory is fast and simple for a single server, at the cost of losing a session if that server restarts; persisting session state allows resuming across devices and server restarts at the cost of added latency per playback call.

---

## Production Considerations & Best Practices

- Persist playlists, songs, and session state in a database using the schema in the Database Design section, with session state also cached in a fast key-value store for low-latency playback calls.
- Emit song-played events to a message queue so downstream systems (play-count analytics, royalty calculation, recommendation models) can consume them asynchronously instead of via in-process observers.
- Seed the shuffle strategy's random number generator from a secure source in production, the deterministic seed used in this demo exists purely to make the verification reproducible.
- Rate-limit session creation per user to prevent a skip-limit workaround of simply starting a fresh session repeatedly.
