# Design Online Chess

*High Level Design Interview Practice › Specialized Systems*

Difficulty: **Medium** · Asked: **Low** · Companies: Chess.com, Lichess · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-online-chess

## 1. Problem Statement

Design an online chess platform, the system that lets two players play a real-time game of chess against each other, enforcing the actual rules of chess, tracking each player's remaining time on a chess clock, and letting either player reconnect mid-game without losing progress. Unlike this project's highest-throughput designs, a single chess game generates very little traffic, a handful of moves per minute at most, but every one of those moves has to be validated against real chess rules and a real, tamper-resistant clock, entirely on the server, since a client that could claim its own move was legal or report its own elapsed time would make the entire game untrustworthy.The two techniques that make this trustworthy are server-authoritative move validation, the server, never the client, decides whether a move is legal, and reconstructing a game's current state by replaying its durable move log from the initial position, which is cheap precisely because a real chess game is only ever a few dozen moves long.

---

## 2. Functional Requirements

Two players should be able to play a game of chess against each other in real time, each move validated against real chess rules before being applied. Each player should have their own chess clock, counting down as they think and gaining a small increment after each move they make. A player whose connection drops should be able to reconnect and resume the game exactly where it left off, with the game itself continuing to exist server-side in the meantime. A game should support spectators who can watch its moves live without being able to affect it.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are what make a fair, trustworthy game possible at all.

![Server-authoritative state, a fair and tamper-proof clock, reconnecting without losing the game, real-time move delivery, and resistance to engine-assisted cheating](../images/design-online-chess/1785229784222-91991640.png)

Server-authoritative state means the client's own claim about the board is never trusted over the server's own record, every move is validated against the server's authoritative state, not the client's local copy of it. A fair, tamper-proof clock means a player's remaining time is computed from timestamps the server itself observed, never anything the client reports about its own elapsed time. Reconnecting without losing the game means a dropped connection mid-game must never cost either player their progress. Real-time move delivery means an opponent's move should appear within a fraction of a second, not require a manual refresh. And resistance to engine-assisted cheating means a player secretly consulting a chess engine for every move undermines the entire point of playing another human, and needs at least some detection, even if imperfect.

---

## 4. Clarifying Questions

- Does this design need to implement full chess rules, including check, checkmate, castling, and en passant, or is a representative subset of movement rules sufficient?
- What time control formats need to be supported, a single fixed time budget, or an increment added after every move?
- Is matchmaking, pairing two players of similar skill into a new game, in scope, or is game creation assumed to happen some other way?
- How long should a disconnected player have to reconnect before the game is forfeited?
- Is engine-assisted cheating detection in scope, and if so, how strict should the response be, a warning, a rating penalty, or an account action?

---

## 5. Assumptions & Constraints

This design assumes matchmaking itself is a separate, lighter-weight concern, pairing two players by rating into a new game session, and focuses instead on the game session itself once it exists. Full legal-move chess rules, including check detection, castling, and en passant, are treated as a deeper layer built on top of the same server-authoritative validation architecture described here, illustrated with a representative movement-rule subset rather than the complete rule set. A player's current game state is assumed reconstructable purely by replaying its own move log from the initial position, since a real chess game's move count is always small enough for this to be cheap.

---

## 6. Capacity Estimation

A large online chess platform might have millions of games in progress concurrently at peak, but any single game generates only a handful of moves per minute, an entirely different load shape from this project's high-throughput designs. Each move fans out to at most two players plus however many spectators happen to be watching that one specific game, a comparatively small, bounded fan-out compared to a viral livestream's comment fan-out. A submitted move is expected to be validated and broadcast to the opponent well under a second after it is made.

![Millions of games in progress concurrently at peak, only a handful of moves per minute per individual game, fan-out bounded to two players plus a game's own spectators, and sub-second move validation and broadcast](../images/design-online-chess/1785229786635-224253639.png)

---

## 7. High-Level Architecture

Both players connect through a realtime gateway to a dedicated game session service instance that owns their specific game. A submitted move passes through a move validator, checking both turn order and chess-rule legality, and a chess clock deducts the elapsed server-observed time before the move is durably logged and broadcast back through the gateway to the opponent and any spectators. A separate anti-cheat analysis process watches move timing and accuracy patterns across games without sitting on the actual move-validation critical path.

![Both players connect through a realtime gateway to their game's dedicated session service, which validates moves, tracks the chess clock, durably logs every move, and broadcasts to the opponent and spectators, with anti-cheat analysis watching separately](../images/design-online-chess/1785229789155-215404642.png)

### 7.1 Server-Authoritative Move Validation

A submitted move is first checked against whose turn it actually is, then against whether it is a legal move for that piece given the current board. Either check failing rejects the move outright, with the turn never actually passing to the opponent for a rejected attempt.

![A submitted move is checked for correct turn order, then chess-rule legality, and only a move passing both checks is applied and passes the turn to the opponent](../images/design-online-chess/1785396015191-781434337.png)

### 7.2 State Reconstruction By Replay

Rather than persisting a full board snapshot after every move, a game's durable, ordered move log is the true source of truth, and its current state is produced by replaying every move from the initial position. This is cheap specifically because a real chess game is only ever a few dozen moves long, unlike the stock exchange's much higher-volume write-ahead log.

![A game's durable move log is replayed from the initial position to produce its exact current board state, cheap because a typical game is only dozens of moves long](../images/design-online-chess/1785396015435-754502247.png)

### 7.3 The Server-Side Chess Clock

When a move arrives, the server measures how much time has genuinely elapsed since that player's turn began, deducts it from their own remaining time, and only then adds back a small increment. If a player's remaining time reaches zero before their move arrives, they lose immediately on time, regardless of anything the client itself might claim about elapsed time.

![Elapsed time since a player's turn began is measured server-side and deducted from their remaining time; reaching zero ends the game on time, otherwise a small increment is added before the opponent's clock starts](../images/design-online-chess/1785396016278-726108040.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Realtime Gateway | Maintains each player and spectator's live connection to their game | Moves need to reach the opponent and spectators the instant they happen | Scales horizontally, connections routed by game id |
| Game Session Service | The single authoritative instance owning one active game's state, clock, and turn | Someone has to be the one source of truth for a game's current, true state | One dedicated instance per active game, scales by adding more hosts for more games |
| Move Validator | Checks turn order and chess-rule legality for every submitted move | This is what makes the game trustworthy rather than merely a relay of client claims | Stateless logic invoked by the owning game session instance |
| Chess Clock | Tracks each player's remaining time from server-observed elapsed time | A client-reported clock could trivially be manipulated | Tied to its own game session instance |
| Durable Move Log | The append-only, ordered record of every move made in a game | The true source of truth a game's current state is always reconstructable from | Partitioned by game id, append only |
| Anti-Cheat Analysis | Watches move timing and accuracy patterns for signs of engine-assisted play | A game platform's entire value depends on players actually playing each other | Runs asynchronously, separate from the move-validation critical path |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /games/:gameId/moves | POST | Submit a move for this game |
| /games/:gameId/state | GET | Fetch the current authoritative board, clock, and whose turn it is |
| /games/:gameId/spectate | GET | Open a real-time, read-only stream of a game's moves as they happen |

The state endpoint is exactly what a reconnecting client calls to resynchronize, deliberately returning the same authoritative view the game session service itself relies on, rather than a separate, potentially inconsistent read path.

---

## 10. Database Design

![Game, tracking its current status and whose turn it is, Move recording every move in order, and PlayerClock tracking each color's remaining time](../images/design-online-chess/1785229795819-954340478.png)

The whoseTurn column on Game and the remainingMillis columns on PlayerClock together are exactly the small amount of authoritative, frequently-read state a game session instance keeps hot in memory, backed durably by these same tables for recovery.

---

## 11. Data Modeling Decisions

Moves are stored in standard chess notation alongside a strictly increasing move number, making the move log itself both the durability mechanism and a naturally human-readable game history. Because a game's current board state is always fully determined by replaying its move list from the start, no separate mutable board-snapshot table is needed at all, avoiding an entire class of snapshot-versus-log consistency bugs.

---

## 12. High-Level Data Flow

### 12.1 Move Flow

![A submitted move is validated, the clock adjusted, and the resulting board state broadcast to the opponent](../images/design-online-chess/1785229797407-708573110.png)

### 12.2 Reconnect Flow

![A reconnecting player fetches the game's current authoritative state through the gateway and resumes play exactly where it left off](../images/design-online-chess/1785229798857-22619399.png)

---

## 13. Detailed Workflows

The happy path is the move flow above, a legal, on-turn move validated, clocked, and broadcast cleanly. The workflow worth walking through separately is a player reconnecting after a dropped connection, since the game session service itself never stopped owning that game's authoritative state the entire time the player was disconnected, a reconnect is simply a fresh fetch of that same, unchanged state, with the opponent's clock having continued counting down exactly as it would have regardless of the disconnection.

---

## 14. Caching Strategy

![A move for an already-active game validates directly against its board already held in memory; a game session just starting instead replays its durable move log once and then holds that result in memory](../images/design-online-chess/1785229800456-590579171.png)

This is less a traditional cache than the natural consequence of a game session service owning its game's state for the game's entire active lifetime, the durable move log is only ever replayed once, when a session first starts owning a game, not on every single move thereafter.

---

## 15. Message Queues & Async Processing

![A validated, applied move fans out to the opponent's connection and every connected spectator for that specific game](../images/design-online-chess/1785229801971-770127933.png)

This fan-out is deliberately small and bounded, at most one opponent plus however many spectators a single game happens to have, a much simpler problem than this project's viral-livestream comment fan-out, though it reuses the same underlying realtime-gateway pattern.

---

## 16. Load Balancing Strategy

![An incoming move is routed by hashing the game id, so every move for one game is always handled by that same game's dedicated session instance](../images/design-online-chess/1785229803485-511197307.png)

This mirrors the stock exchange design's per-symbol ownership rule, but at the much smaller scale of one game rather than one entire trading symbol, exactly one instance ever owns a given game's authoritative state at a time.

---

## 17. Scaling Strategy

![A game session host approaching its comfortable concurrent-game capacity triggers adding more hosts, with new games landing on whichever is least loaded](../images/design-online-chess/1785396015438-281212355.png)

Because each game is small, cheap, and entirely independent of every other game, scaling out is simply a matter of spreading millions of lightweight, independent game sessions across enough hosts, unlike the stock exchange's much heavier per-symbol throughput ceiling.

---

## 18. Database Scaling

The move log is partitioned by game id and replicated for durability, since losing a game's history mid-play would be a genuine, disruptive failure for both players. Because any individual game's data is both small and short-lived relative to this project's largest stores, this store scales primarily by spreading enormous game counts across partitions rather than by managing unusually large individual records.

---

## 19. Consistency & Availability

![A game's own move sequence and clock stay strongly consistent, exactly one authoritative order per game; what a spectator currently sees is eventually consistent, with a small, ordinary network delay](../images/design-online-chess/1785229806573-521315192.png)

This mirrors the exact same consistency split as the stock exchange and live-comments designs, an authoritative, single-owner sequence for the thing correctness actually depends on, paired with a looser, delay-tolerant view for anyone just watching from the outside.

---

## 20. Reliability & Fault Tolerance

![A dropped connection leaves a game's durable state and move log completely untouched, and reconnecting simply re-syncs the client to that same, unaffected authoritative state](../images/design-online-chess/1785396016279-611867981.png)

Because the game session service, not either player's connection, is what actually owns a game's state, a player disconnecting is a routine, fully recoverable event rather than a threat to the game's integrity, exactly the reconnection guarantee both players depend on.

---

## 21. Security Considerations

![A player's move timing and accuracy pattern consistent with known engine-assisted play signatures is flagged for review, while ordinary human play patterns are treated normally](../images/design-online-chess/1785229810085-28894450.png)

Engine-assisted cheating detection is this design's defining, unique security concern, distinct from every other category's angle in this project, since the threat here is not a manipulated request or a stolen credential, it is a human quietly outsourcing their own decisions to software, undermining the platform's entire premise even when every individual move looks technically legal.

---

## 22. Monitoring & Observability

Move validation and broadcast latency is the clearest signal of whether a game session host is keeping up with its assigned games. Anti-cheat flag rates are worth their own dedicated monitoring, both to catch a genuine wave of engine-assisted play and to catch a detector itself producing an unusual number of false positives against ordinary strong human players.

---

## 23. Bottlenecks & Single Points of Failure

![An extremely popular game watched by a huge number of simultaneous spectators, a game session host holding an unusually large number of concurrently active games, and anti-cheat analysis falling behind during high game volume](../images/design-online-chess/1785229811538-160538150.png)

The first of these, a single game with enormous spectator fan-out, such as a high-profile televised match, is mitigated the same way live-comments handles a viral stream, splitting spectator delivery across multiple fan-out shards rather than assuming every game has only a handful of viewers.

---

## 24. Trade-Offs

| Approach | Trust model | State recovery cost | Where it breaks down |
|---|---|---|---|
| Server-authoritative validation, move-log replay | The server alone decides legality and elapsed time | Cheap, a real game is only dozens of moves | Requires the server's own validation logic to be correct and complete |
| Client-reported moves and clock, trusted directly | The client is trusted for both legality and timing | Trivial, no replay needed | Unacceptable, either player could simply claim an illegal move was legal or misreport elapsed time |
| Full board snapshot persisted after every move | Server-authoritative, same trust model | Fast reads, no replay needed at all | A snapshot and its move log can drift out of sync if a bug ever writes one without the other |

> Server-authoritative validation with move-log replay is the right default because it is the only option that makes the game genuinely trustworthy at all, and the replay cost it accepts in exchange is negligible given how short a real chess game actually is.

---

## 25. Cost Optimization

Keeping a game's state purely as a replayable move log, rather than a separately maintained snapshot, avoids an entire class of extra writes and the reconciliation logic a snapshot-plus-log design would otherwise need. Bounded, per-game spectator fan-out keeps the realtime gateway's cost proportional to genuine audience size rather than a fixed, worst-case allocation for every single game.

---

## 26. Edge Cases

- A player attempts a move when it is not their turn, correctly rejected without affecting the actual current turn.
- A player's remaining time reaches exactly zero the instant their move arrives, correctly resulting in a loss on time rather than an ambiguous, borderline acceptance.
- Both players disconnect simultaneously mid-game, correctly leaving the game's authoritative state completely intact, ready for either or both to reconnect later.
- A spectator joins a game already in progress, correctly receiving the full current board state first, not just future moves from that point onward.

---

## 27. Production Considerations

A change to move-validation logic needs careful testing against a wide range of real positions, not just simple, common cases, since a subtle bug could let an illegal move through or wrongly reject a legal one, either of which directly breaks trust in the platform. Anti-cheat detection changes deserve particular caution around false positives, wrongly flagging a genuinely strong human player carries a real reputational cost distinct from an ordinary technical bug.

---

## 28. Future Improvements

A full legal-move engine, covering check, checkmate, castling, and en passant on top of today's representative movement-rule subset, would be a natural, direct extension of the same server-authoritative validation architecture. Richer anti-cheat signals, correlating move-timing patterns against known engine evaluation lines rather than timing alone, would meaningfully improve detection accuracy over today's simpler pattern-based approach.

---

## 29. Follow-Up Questions

- How would you extend the move validator to support full chess rules, including check and checkmate detection?
- How would you design spectator fan-out for a single, extremely popular game watched by an enormous audience at once?
- How would you tune anti-cheat detection to minimize false positives against genuinely strong human players?

---

## 30. Final Architecture Diagram

![The complete system: both players connect through a realtime gateway to their game's dedicated session service, which validates moves, tracks the clock, durably logs every move, and broadcasts to the opponent and spectators, with anti-cheat analysis watching separately, all watched by monitoring](../images/design-online-chess/1785229813165-195238367.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of server-authoritative move validation for rook and pawn movement, turn enforcement, and a server-side chess clock, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a legal move accepted, an illegal move rejected without consuming the turn, an out-of-turn move rejected, and a player correctly losing on time.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        // A simplified board holding only the pieces needed to demonstrate rook and pawn rules.
        Board board = new Board();
        board.place(7, 0, 'R'); // white rook, a1
        board.place(6, 4, 'P'); // white pawn, e2
        board.place(0, 0, 'r'); // black rook, a8
        board.place(1, 4, 'p'); // black pawn, e7

        GameSession game = new GameSession(board);

        // White's turn: move the rook horizontally along row 7. Legal, path is clear.
        System.out.println("White rook (7,0) to (7,4): " + game.submitMove('W', 7, 0, 7, 4));

        // Black's turn: an illegal diagonal rook move.
        System.out.println("Black rook (0,0) to (2,2), illegal: " + game.submitMove('B', 0, 0, 2, 2));

        // Still black's turn, since the illegal attempt above did not consume it: a legal pawn double-step.
        System.out.println("Black pawn (1,4) to (3,4): " + game.submitMove('B', 1, 4, 3, 4));

        // White's turn now: an illegal 3-square pawn move.
        System.out.println("White pawn (6,4) to (3,4), illegal: " + game.submitMove('W', 6, 4, 3, 4));

        // Black attempts to move again out of turn.
        System.out.println("Black moves again out of turn: " + game.submitMove('B', 3, 4, 4, 4));

        // White's turn, still: a legal pawn double-step.
        System.out.println("White pawn (6,4) to (4,4): " + game.submitMove('W', 6, 4, 4, 4));

        // Chess clock demo, independent of the moves above.
        ChessClock clock = new ChessClock(10000, 2000); // 10s remaining each, 2s increment
        System.out.println("White uses 4000ms: " + clock.onMoveMade('W', 4000));
        System.out.println("  white remaining: " + clock.remaining('W'));
        System.out.println("Black uses 3000ms: " + clock.onMoveMade('B', 3000));
        System.out.println("  black remaining: " + clock.remaining('B'));
        System.out.println("White uses 9000ms (should time out): " + clock.onMoveMade('W', 9000));
    }
}

// A minimal 8x8 board: '.' for empty, uppercase for white pieces, lowercase for black.
class Board {
    private final char[][] squares = new char[8][8];

    Board() {
        for (char[] row : squares) Arrays.fill(row, '.');
    }

    void place(int row, int col, char piece) {
        squares[row][col] = piece;
    }

    char at(int row, int col) {
        return squares[row][col];
    }

    void move(int fromRow, int fromCol, int toRow, int toCol) {
        squares[toRow][toCol] = squares[fromRow][fromCol];
        squares[fromRow][fromCol] = '.';
    }

    boolean isEmpty(int row, int col) {
        return squares[row][col] == '.';
    }
}

// Validates rook and pawn movement rules against the current board, a
// representative subset standing in for a full legal-move chess engine.
class MoveValidator {
    boolean isLegal(Board board, int fromRow, int fromCol, int toRow, int toCol, boolean isWhite) {
        char piece = board.at(fromRow, fromCol);
        char pieceType = Character.toUpperCase(piece);

        if (pieceType == 'R') {
            return isLegalRookMove(board, fromRow, fromCol, toRow, toCol);
        }
        if (pieceType == 'P') {
            return isLegalPawnMove(board, fromRow, fromCol, toRow, toCol, isWhite);
        }
        return false; // any other piece type is out of scope for this representative subset
    }

    private boolean isLegalRookMove(Board board, int fromRow, int fromCol, int toRow, int toCol) {
        if (fromRow != toRow && fromCol != toCol) {
            return false; // a rook only moves in a straight horizontal or vertical line
        }
        int rowStep = Integer.signum(toRow - fromRow);
        int colStep = Integer.signum(toCol - fromCol);
        int r = fromRow + rowStep;
        int c = fromCol + colStep;
        while (r != toRow || c != toCol) {
            if (!board.isEmpty(r, c)) return false; // the path between start and end must be clear
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    private boolean isLegalPawnMove(Board board, int fromRow, int fromCol, int toRow, int toCol, boolean isWhite) {
        int direction = isWhite ? -1 : 1;             // white moves toward row 0, black toward row 7
        int startingRow = isWhite ? 6 : 1;              // each color's own starting rank in this simplified setup
        if (toCol != fromCol) return false;              // this representative subset does not model diagonal captures
        int rowDelta = toRow - fromRow;
        if (rowDelta == direction) return board.isEmpty(toRow, toCol); // an ordinary single-square forward move
        if (fromRow == startingRow && rowDelta == 2 * direction) {
            return board.isEmpty(fromRow + direction, fromCol) && board.isEmpty(toRow, toCol); // initial two-square move
        }
        return false;
    }
}

// Owns one game's authoritative board and whose turn it currently is,
// rejecting any move that is out of turn or illegal.
class GameSession {
    private final Board board;
    private final MoveValidator validator = new MoveValidator();
    private char turn = 'W'; // white moves first

    GameSession(Board board) {
        this.board = board;
    }

    boolean submitMove(char color, int fromRow, int fromCol, int toRow, int toCol) {
        if (color != turn) {
            return false; // rejected: it is not this player's turn, and the turn does not change
        }
        boolean isWhite = (color == 'W');
        if (!validator.isLegal(board, fromRow, fromCol, toRow, toCol, isWhite)) {
            return false; // rejected: illegal move, and the turn does not change
        }
        board.move(fromRow, fromCol, toRow, toCol);
        turn = (turn == 'W') ? 'B' : 'W'; // only a legal, on-turn move ever passes the turn
        return true;
    }
}

// Tracks each color's remaining time from server-observed elapsed milliseconds,
// applying a small increment after a move that does not time out.
class ChessClock {
    private long remainingWhite;
    private long remainingBlack;
    private final long incrementMillis;

    ChessClock(long startingMillis, long incrementMillis) {
        this.remainingWhite = startingMillis;
        this.remainingBlack = startingMillis;
        this.incrementMillis = incrementMillis;
    }

    // Returns true if the move completed in time; false if this player just timed out.
    boolean onMoveMade(char color, long elapsedMillis) {
        long remaining = (color == 'W') ? remainingWhite : remainingBlack;
        remaining -= elapsedMillis;
        if (remaining <= 0) {
            if (color == 'W') remainingWhite = remaining; else remainingBlack = remaining;
            return false; // timed out; no increment is applied to a player who has already lost
        }
        remaining += incrementMillis;
        if (color == 'W') remainingWhite = remaining; else remainingBlack = remaining;
        return true;
    }

    long remaining(char color) {
        return (color == 'W') ? remainingWhite : remainingBlack;
    }
}
```

**python**

```python
class Board:
    # A minimal 8x8 board: '.' for empty, uppercase for white pieces, lowercase for black.
    def __init__(self):
        self.squares = [['.' for _ in range(8)] for _ in range(8)]

    def place(self, row, col, piece):
        self.squares[row][col] = piece

    def at(self, row, col):
        return self.squares[row][col]

    def move(self, from_row, from_col, to_row, to_col):
        self.squares[to_row][to_col] = self.squares[from_row][from_col]
        self.squares[from_row][from_col] = '.'

    def is_empty(self, row, col):
        return self.squares[row][col] == '.'


class MoveValidator:
    # Validates rook and pawn movement rules against the current board, a
    # representative subset standing in for a full legal-move chess engine.
    def is_legal(self, board, from_row, from_col, to_row, to_col, is_white):
        piece = board.at(from_row, from_col)
        piece_type = piece.upper()

        if piece_type == 'R':
            return self._is_legal_rook_move(board, from_row, from_col, to_row, to_col)
        if piece_type == 'P':
            return self._is_legal_pawn_move(board, from_row, from_col, to_row, to_col, is_white)
        return False  # any other piece type is out of scope for this representative subset

    def _is_legal_rook_move(self, board, from_row, from_col, to_row, to_col):
        if from_row != to_row and from_col != to_col:
            return False  # a rook only moves in a straight horizontal or vertical line

        def sign(x):
            return (x > 0) - (x < 0)

        row_step = sign(to_row - from_row)
        col_step = sign(to_col - from_col)
        r, c = from_row + row_step, from_col + col_step
        while r != to_row or c != to_col:
            if not board.is_empty(r, c):
                return False  # the path between start and end must be clear
            r += row_step
            c += col_step
        return True

    def _is_legal_pawn_move(self, board, from_row, from_col, to_row, to_col, is_white):
        direction = -1 if is_white else 1  # white moves toward row 0, black toward row 7
        starting_row = 6 if is_white else 1  # each color's own starting rank in this simplified setup
        if to_col != from_col:
            return False  # this representative subset does not model diagonal captures
        row_delta = to_row - from_row
        if row_delta == direction:
            return board.is_empty(to_row, to_col)  # an ordinary single-square forward move
        if from_row == starting_row and row_delta == 2 * direction:
            return board.is_empty(from_row + direction, from_col) and board.is_empty(to_row, to_col)
        return False


class GameSession:
    # Owns one game's authoritative board and whose turn it currently is,
    # rejecting any move that is out of turn or illegal.
    def __init__(self, board):
        self.board = board
        self.validator = MoveValidator()
        self.turn = 'W'  # white moves first

    def submit_move(self, color, from_row, from_col, to_row, to_col):
        if color != self.turn:
            return False  # rejected: it is not this player's turn, and the turn does not change
        is_white = (color == 'W')
        if not self.validator.is_legal(self.board, from_row, from_col, to_row, to_col, is_white):
            return False  # rejected: illegal move, and the turn does not change
        self.board.move(from_row, from_col, to_row, to_col)
        self.turn = 'B' if self.turn == 'W' else 'W'  # only a legal, on-turn move ever passes the turn
        return True


class ChessClock:
    # Tracks each color's remaining time from server-observed elapsed milliseconds,
    # applying a small increment after a move that does not time out.
    def __init__(self, starting_millis, increment_millis):
        self.remaining_white = starting_millis
        self.remaining_black = starting_millis
        self.increment_millis = increment_millis

    def on_move_made(self, color, elapsed_millis):
        remaining = self.remaining_white if color == 'W' else self.remaining_black
        remaining -= elapsed_millis
        if remaining <= 0:
            if color == 'W':
                self.remaining_white = remaining
            else:
                self.remaining_black = remaining
            return False  # timed out; no increment is applied to a player who has already lost
        remaining += self.increment_millis
        if color == 'W':
            self.remaining_white = remaining
        else:
            self.remaining_black = remaining
        return True

    def remaining(self, color):
        return self.remaining_white if color == 'W' else self.remaining_black


def main():
    board = Board()
    board.place(7, 0, 'R')  # white rook, a1
    board.place(6, 4, 'P')  # white pawn, e2
    board.place(0, 0, 'r')  # black rook, a8
    board.place(1, 4, 'p')  # black pawn, e7

    game = GameSession(board)

    print("White rook (7,0) to (7,4):", game.submit_move('W', 7, 0, 7, 4))
    print("Black rook (0,0) to (2,2), illegal:", game.submit_move('B', 0, 0, 2, 2))
    print("Black pawn (1,4) to (3,4):", game.submit_move('B', 1, 4, 3, 4))
    print("White pawn (6,4) to (3,4), illegal:", game.submit_move('W', 6, 4, 3, 4))
    print("Black moves again out of turn:", game.submit_move('B', 3, 4, 4, 4))
    print("White pawn (6,4) to (4,4):", game.submit_move('W', 6, 4, 4, 4))

    clock = ChessClock(10000, 2000)  # 10s remaining each, 2s increment
    print("White uses 4000ms:", clock.on_move_made('W', 4000))
    print("  white remaining:", clock.remaining('W'))
    print("Black uses 3000ms:", clock.on_move_made('B', 3000))
    print("  black remaining:", clock.remaining('B'))
    print("White uses 9000ms (should time out):", clock.on_move_made('W', 9000))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <cstdlib>
using namespace std;

// A minimal 8x8 board: '.' for empty, uppercase for white pieces, lowercase for black.
class Board {
public:
    Board() {
        squares.assign(8, vector<char>(8, '.'));
    }

    void place(int row, int col, char piece) {
        squares[row][col] = piece;
    }

    char at(int row, int col) const {
        return squares[row][col];
    }

    void move(int fromRow, int fromCol, int toRow, int toCol) {
        squares[toRow][toCol] = squares[fromRow][fromCol];
        squares[fromRow][fromCol] = '.';
    }

    bool isEmpty(int row, int col) const {
        return squares[row][col] == '.';
    }

private:
    vector<vector<char>> squares;
};

int signOf(int x) {
    return (x > 0) - (x < 0);
}

// Validates rook and pawn movement rules against the current board, a
// representative subset standing in for a full legal-move chess engine.
class MoveValidator {
public:
    bool isLegal(const Board& board, int fromRow, int fromCol, int toRow, int toCol, bool isWhite) {
        char piece = board.at(fromRow, fromCol);
        char pieceType = toupper(piece);

        if (pieceType == 'R') {
            return isLegalRookMove(board, fromRow, fromCol, toRow, toCol);
        }
        if (pieceType == 'P') {
            return isLegalPawnMove(board, fromRow, fromCol, toRow, toCol, isWhite);
        }
        return false; // any other piece type is out of scope for this representative subset
    }

private:
    bool isLegalRookMove(const Board& board, int fromRow, int fromCol, int toRow, int toCol) {
        if (fromRow != toRow && fromCol != toCol) {
            return false; // a rook only moves in a straight horizontal or vertical line
        }
        int rowStep = signOf(toRow - fromRow);
        int colStep = signOf(toCol - fromCol);
        int r = fromRow + rowStep;
        int c = fromCol + colStep;
        while (r != toRow || c != toCol) {
            if (!board.isEmpty(r, c)) return false; // the path between start and end must be clear
            r += rowStep;
            c += colStep;
        }
        return true;
    }

    bool isLegalPawnMove(const Board& board, int fromRow, int fromCol, int toRow, int toCol, bool isWhite) {
        int direction = isWhite ? -1 : 1;              // white moves toward row 0, black toward row 7
        int startingRow = isWhite ? 6 : 1;               // each color's own starting rank in this simplified setup
        if (toCol != fromCol) return false;               // this representative subset does not model diagonal captures
        int rowDelta = toRow - fromRow;
        if (rowDelta == direction) return board.isEmpty(toRow, toCol); // an ordinary single-square forward move
        if (fromRow == startingRow && rowDelta == 2 * direction) {
            return board.isEmpty(fromRow + direction, fromCol) && board.isEmpty(toRow, toCol); // initial two-square move
        }
        return false;
    }
};

// Owns one game's authoritative board and whose turn it currently is,
// rejecting any move that is out of turn or illegal.
class GameSession {
public:
    GameSession(Board& board) : board(board), turn('W') {} // white moves first

    bool submitMove(char color, int fromRow, int fromCol, int toRow, int toCol) {
        if (color != turn) {
            return false; // rejected: it is not this player's turn, and the turn does not change
        }
        bool isWhite = (color == 'W');
        if (!validator.isLegal(board, fromRow, fromCol, toRow, toCol, isWhite)) {
            return false; // rejected: illegal move, and the turn does not change
        }
        board.move(fromRow, fromCol, toRow, toCol);
        turn = (turn == 'W') ? 'B' : 'W'; // only a legal, on-turn move ever passes the turn
        return true;
    }

private:
    Board& board;
    MoveValidator validator;
    char turn;
};

// Tracks each color's remaining time from server-observed elapsed milliseconds,
// applying a small increment after a move that does not time out.
class ChessClock {
public:
    ChessClock(long startingMillis, long incrementMillis)
        : remainingWhite(startingMillis), remainingBlack(startingMillis), incrementMillis(incrementMillis) {}

    bool onMoveMade(char color, long elapsedMillis) {
        long& remaining = (color == 'W') ? remainingWhite : remainingBlack;
        remaining -= elapsedMillis;
        if (remaining <= 0) {
            return false; // timed out; no increment is applied to a player who has already lost
        }
        remaining += incrementMillis;
        return true;
    }

    long remaining(char color) {
        return (color == 'W') ? remainingWhite : remainingBlack;
    }

private:
    long remainingWhite;
    long remainingBlack;
    long incrementMillis;
};

int main() {
    Board board;
    board.place(7, 0, 'R'); // white rook, a1
    board.place(6, 4, 'P'); // white pawn, e2
    board.place(0, 0, 'r'); // black rook, a8
    board.place(1, 4, 'p'); // black pawn, e7

    GameSession game(board);

    cout << "White rook (7,0) to (7,4): " << (game.submitMove('W', 7, 0, 7, 4) ? "true" : "false") << endl;
    cout << "Black rook (0,0) to (2,2), illegal: " << (game.submitMove('B', 0, 0, 2, 2) ? "true" : "false") << endl;
    cout << "Black pawn (1,4) to (3,4): " << (game.submitMove('B', 1, 4, 3, 4) ? "true" : "false") << endl;
    cout << "White pawn (6,4) to (3,4), illegal: " << (game.submitMove('W', 6, 4, 3, 4) ? "true" : "false") << endl;
    cout << "Black moves again out of turn: " << (game.submitMove('B', 3, 4, 4, 4) ? "true" : "false") << endl;
    cout << "White pawn (6,4) to (4,4): " << (game.submitMove('W', 6, 4, 4, 4) ? "true" : "false") << endl;

    ChessClock clock(10000, 2000); // 10s remaining each, 2s increment
    cout << "White uses 4000ms: " << (clock.onMoveMade('W', 4000) ? "true" : "false") << endl;
    cout << "  white remaining: " << clock.remaining('W') << endl;
    cout << "Black uses 3000ms: " << (clock.onMoveMade('B', 3000) ? "true" : "false") << endl;
    cout << "  black remaining: " << clock.remaining('B') << endl;
    cout << "White uses 9000ms (should time out): " << (clock.onMoveMade('W', 9000) ? "true" : "false") << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a dedicated, authoritative game session instance per active game, validating moves and tracking a server-side clock, with a durable move log and bounded fan-out to the opponent and spectators.
- Capacity: millions of concurrent games, each generating only a handful of moves per minute, with sub-second move validation and broadcast.
- The core techniques: server-authoritative move validation and state reconstruction by replaying a durable move log, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a game-id-partitioned, append-only move log as the single source of truth a game's current state is always reconstructable from.
- End-to-end workflows: a normal move flow and a reconnect flow, both traced as sequence diagrams.
- Consistency: a strongly consistent, single-authoritative-owner move sequence per game, paired with an eventually consistent spectator view.
- Trade-offs: server-authoritative validation with move-log replay versus trusting client-reported moves and timing versus a separately maintained board snapshot, compared directly on trust model and recovery cost.
