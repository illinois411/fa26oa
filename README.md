# ECE411 Fall 2026 OA

## Part 1. Multiple choice

[Open Part 1 and submit your RTL](https://forms.gle/pWag1UosaivmmHWs9)

## Part 2. Four-requester tree-PLRU arbiter

**30 minutes.** Four clients share one port. On each rising clock edge, choose at most one client using tree pseudo-least-recently-used (tree-PLRU) arbitration. Complete the supplied module using synthesizable SystemVerilog and keep its ports unchanged. [rtl/arbiter.sv](rtl/arbiter.sv)

| Port | Meaning |
|---|---|
| `clk`, `rst` | Clock and active-high synchronous reset |
| `req[3:0]` | Input. Bit `i` is high when client `i` requests service. |
| `enable[3:0]` | Input. Bit `i` is high when client `i` is allowed to compete. |
| `grant[3:0]` | Registered output. Set only the winner’s bit, or clear all bits when nobody wins. |

### What happens on each rising edge?

A client is **eligible** when both its request and enable bits are high. The root of the tree chooses between the left pair (clients 0 and 1) and the right pair (clients 2 and 3). Each pair chooses between its two clients.

1. **Reset takes priority.** Clear the grant. Set the root to prefer the left pair, the left pair to prefer client 0, and the right pair to prefer client 2.
2. **If nobody is eligible,** clear the grant and keep all three preferences.
3. **Otherwise, choose a winner.** Start at the root. At each fork, take the preferred branch if it has an eligible client. If it is empty, take the other branch.
4. **Register the grant and update the tree.** At each fork on the winner’s path, point the preference toward the sibling of the branch taken. The other pair keeps its preference.

The grant stays stable between rising edges. A client can win on consecutive edges.

### How the preference tree works

With all four clients eligible after reset, client 0 wins first. The highlighted path shows which two preferences change. Client 2 wins next because the root now prefers the right pair, and that pair still prefers client 2.

![Tree with the path to client 0 highlighted and each preference shown before and after its grant](docs/tree-plru.svg)

### Mask example

All four clients keep requesting (`req = 1111`). Starting just after reset, read each grant after the indicated edge. Bit 0 is the rightmost bit.

| Rising edge | `enable` | `grant` | Why |
|---|---|---|---|
| 1 | `1110` | `0010` | Client 0 is disabled, so client 1 wins the left pair. |
| 2 | `0000` | `0000` | Everyone is disabled. The root still prefers the right pair. |
| 3 | `1111` | `0100` | Everyone is eligible again. Client 2 wins. |

### Example waveforms

All four clients are enabled in these diagrams. Read the grant just after each rising edge.

**Continuous contention.** With all four clients requesting, the winners repeat in the order 0, 2, 1, 3.

![Grants rotating among four requesters](docs/contention.svg)

**Fallback and idle.** When the preferred right pair has no requests, client 1 wins. An idle edge preserves the right pair’s turn, so client 2 wins when all requests return.

![Fallback to client 1 followed by an idle edge and a grant to client 2](docs/fallback.svg)

**Synchronous reset.** Client 3 wins twice as the sole requester. Its grant clears on the rising edge that samples reset.

![Repeated grants to client 3 followed by synchronous reset](docs/reset.svg)

### Usage

Run from the repository root on EWS.

```sh
make sim     # Run the self-checking testbench
make synth   # Write the netlist and timing and area reports to build/synth/
make waves   # Open the simulation waveform in Verdi
make help    # List all targets
```

**EWS troubleshooting.** If `make sim` reports a missing `/sim/vcs/messages.config`, run `/usr/bin/make sim`. The ECE411 environment can put an older Synopsys copy of GNU Make first on your path. Use the same prefix for other targets, for example `/usr/bin/make synth` or `/usr/bin/make waves`.

Submit `rtl/arbiter.sv` through the Part 1 link.
