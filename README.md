# ECE411 Fall 2026 OA

## Part 1. MCQ

[Take Part 1 and submit your completed RTL](https://www.youtube.com/watch?v=dQw4w9WgXcQ)

## Part 2. RTL Four-Requester Tree-PLRU Arbiter

### Problem Overview

**Time budget: 20 minutes.** Implement the body of the supplied SystemVerilog module in [rtl/arbiter.sv](rtl/arbiter.sv). Keep the supplied ports and use synthesizable RTL. Four clients share a port that can serve one client per clock. Use tree pseudo-least-recently-used (tree-PLRU) arbitration to decide who gets the port.

| Signal | Direction | Meaning |
|---|---|---|
| `clk` | Input | Sample on the rising edge |
| `rst` | Input | Active-high synchronous reset |
| `req[3:0]` | Input | Bit `i` means client `i` wants service on this edge |
| `enable[3:0]` | Input | Bit `i` allows client `i` to compete on this edge |
| `grant[3:0]` | Output | Registered result. Only the winning client's bit is set |

### Arbitration rules

A client is eligible when its request and enable bits are both high on the sampling edge. Apply the tree rules to eligible clients.

Group clients into a left pair {0, 1} and a right pair {2, 3}. Keep one preference bit at each fork of the tree.

1. On a reset edge, clear the grant and set all three forks to prefer their lower-numbered child (left pair, client 0, client 2). Reset wins even when requests are pending.
2. On an idle edge (no eligible clients), clear the grant and preserve every preference.
3. Otherwise, choose a pair, then a client within it. At each fork, follow the preferred child if it contains an eligible client. Otherwise follow its sibling.
4. Register the winner on that edge. At each fork on the winner's path, set the preference to the sibling of the child actually served. Preserve the preference inside the other pair.

Each edge is a fresh arbitration. A client that keeps requesting can win consecutive grants. The grant stays stable between rising edges.

### How the preference tree works

Suppose all four clients request service immediately after reset and all four are enabled. Read the diagram from the root down. Each fork shows its preference **before → after** the first grant.

```mermaid
flowchart TD
    Root["Preferred pair: left → right"]
    Left["Preferred client: 0 → 1"]
    Right["Preferred client: 2 → 2"]
    Root ==>|selected| Left
    Root --> Right
    Left ==> C0["Client 0 · granted"]
    Left --> C1["Client 1"]
    Right --> C2["Client 2"]
    Right --> C3["Client 3"]
```

Client 0 wins the first grant. The root now prefers the right pair, and the left pair now prefers client 1. The right pair keeps its preference for client 2, so client 2 wins the next grant if all four remain eligible.

### Worked trace

All four clients are enabled throughout the table and diagrams. Read each row just after a rising edge. Masks are written in bit order 3 through 0.

| Edge | rst | req | grant | Why |
|---|---|---|---|---|
| 1 | 1 | 1111 | 0000 | Reset initializes all forks |
| 2 | 0 | 1111 | 0001 | Left pair and client 0 are preferred |
| 3 | 0 | 0010 | 0010 | Right pair is preferred but empty. Serve client 1 |
| 4 | 0 | 0000 | 0000 | Idle preserves the preferences |
| 5 | 0 | 1111 | 0100 | Right pair is still preferred. Client 2 wins |
| 6 | 0 | 1111 | 0001 | Left pair remembers that client 1 was served last |

**Mask example.** On the first edge after reset, `req=1111` and `enable=1110` grant client 1. Changing `enable` to `0000` clears the grant on the next edge. Restoring `enable=1111` with all requests still high then grants client 2.

### Example waveforms

Inputs are set during the low half of the clock. Read the registered grant immediately after each rising edge.

#### All four clients request continuously

![All four clients request continuously](docs/contention.svg)

The grants visit clients 0, 2, 1, and 3 before returning to 0.

#### Fallback and idle

![Fallback and idle](docs/fallback.svg)

This follows the worked trace above. Client 1 wins when the preferred right pair is empty. After the idle edge, client 2 wins when all four requests return.

#### Repeated requests and synchronous reset

![Repeated requests and synchronous reset](docs/reset.svg)

Client 3 wins twice as the sole requester. Asserting reset leaves its grant visible until the next rising edge. After reset, client 0 wins full contention.

### Running the public checks

On the course VCS environment, run `make sim` from the repository root. The self-checking testbench reports the first failing case. Use `make waves` to inspect the waveform in Verdi. Submit your completed `rtl/arbiter.sv`.
