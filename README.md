# 🐍 Snakes & Apples: A Fully Parallel Hardware Snake Game on FPGA

**SystemVerilog · Intel Cyclone V (DE1-SoC) · 16×16 RGB LED matrix · ModelSim · Quartus Prime**

A complete Snake game built entirely in **digital hardware**, with no CPU, no software and no soft-core processor. Every part of the game, from input handling and movement to collision detection, apple spawning, scoring and display, is implemented as synchronous logic on an FPGA.

The core design idea: **the snake's body is not stored as a list.** Instead, every one of the 256 board cells is a small, independent processing element with its own countdown timer. All 256 cells update **in parallel on the same clock edge**, so moving the snake and detecting a collision take **constant time, O(1)**, whether the snake is 3 cells long or fills the entire board.

> Built as the final project for EE 271 (Introduction to Digital Circuits and Systems) at the University of Washington.

---

## Table of contents
- [Highlights](#highlights)
- [Demo](#demo)
- [Gameplay and controls](#gameplay-and-controls)
- [System architecture](#system-architecture)
- [Parallel body engine (the key idea)](#parallel-body-engine-the-key-idea)
- [Latency analysis](#latency-analysis)
- [Robustness on real hardware](#robustness-on-real-hardware)
- [Module reference](#module-reference)
- [Verification](#verification)
- [Building and running](#building-and-running)
- [Repository structure](#repository-structure)
- [Limitations and future work](#limitations-and-future-work)
- [Skills demonstrated](#skills-demonstrated)

---

## Highlights

| | |
|---|---|
| ⚡ **Massively parallel body** | 256 independent cell processors update simultaneously; movement and self-collision are **O(1)** regardless of snake length |
| 🎯 **Single-cycle collision detection** | Self-collision is a single 256:1 lookup into a live occupancy map (`litGrid[row][col]`), resolved one clock (~10 µs) after the move |
| ⌨️ **Low-latency, lossless input** | 2-stage synchronizers, one-shot edge detection and a **2-slot turn queue**: a press is registered within **3 clock cycles (~31 µs)** and fast double-turns are never lost or misapplied |
| 🛡️ **Self-correcting state** | Body cells detect and discard invalid timer values, so the game recovers from corrupted state without a reset |
| 🕐 **Strict single-clock design** | One system clock for every flip-flop; all slower events use one-cycle **enable pulses**, with no derived clocks driving logic |
| 🎲 **Hardware pseudo-random apple placement** | 10-bit maximal-length LFSR (1,023-state sequence) with occupancy-aware spawning, so apples never appear on the snake |
| 🎮 **Full feature set** | 4 speed levels, pause, wrap-around or solid-wall mode, BCD score and high score on 7-segment displays, flashing game-over screen |

---

## Demo

<!-- Add a GIF or short video of the game running on the board here -->
<!-- ![Gameplay](docs/gameplay.gif) -->

| Color | Meaning |
|---|---|
| 🟨 Yellow (red + green) | Snake head |
| 🟩 Green | Snake body |
| 🟥 Red | Apple |
| 🟥 Flashing red | Game over: the snake's final position flashes at ~3 Hz |

---

## Gameplay and controls

Steer the snake around the 16×16 board, eat apples to grow and score points, and don't run into yourself.

| Control | Function |
|---|---|
| `KEY3` / `KEY2` / `KEY1` / `KEY0` | Turn left / up / down / right |
| `SW9` | Reset and start a new game |
| `SW8` | Clear the high score |
| `SW3` | Wall mode: **down** = wrap around the edges, **up** = edges are solid walls |
| `SW2` | Pause |
| `SW[1:0]` | Speed: `00` easy, `01` normal, `10` hard, `11` insane |

| Display | Shows |
|---|---|
| `HEX2`–`HEX0` | Current score (0–253) |
| `HEX5`–`HEX3` | High score (kept across games, cleared with SW8) |

**Speed levels** (system clock ≈ 97.7 kHz):

| `SW[1:0]` | Clocks per move | Moves per second | Time per move |
|---|---|---|---|
| `00` | 2¹⁶ = 65,536 | ~1.5 | ~671 ms |
| `01` | 2¹⁵ = 32,768 | ~3.0 | ~336 ms |
| `10` | 2¹⁴ = 16,384 | ~6.0 | ~168 ms |
| `11` | 2¹³ = 8,192 | ~11.9 | ~84 ms |

---

## System architecture

![Block diagram](docs/block_diagram.png)

```mermaid
flowchart TB
    subgraph IN[Inputs]
        KEY[KEY 3:0<br/>direction buttons]
        SW[Switches<br/>speed, pause, wall, reset, clear]
        CLK[CLOCK_50]
    end

    subgraph P[Processing - single clock domain]
        INP[Input handling<br/>synchronizers + one-shot + turn queue]
        TIME[Game timer<br/>clock divider + tick + playTick gate]
        HEAD[Snake head<br/>row, col]
        BODY[Snake body<br/>256 parallel lightCells]
        GAME[Game control<br/>collision + PLAY / OVER FSM]
        APPLE[Apple<br/>LFSR + occupancy check + FSM]
        SCORE[Score<br/>BCD score + length + high score]
        DISP[Display logic<br/>pixel color mapping]
    end

    subgraph OUT[Outputs]
        LED[16x16 RGB LED matrix]
        HEX[HEX0-HEX5 displays]
    end

    KEY --> INP
    SW --> TIME
    CLK --> TIME
    INP -- dir --> HEAD
    TIME -- playTick --> HEAD
    TIME -- playTick --> BODY
    HEAD -- head position --> BODY
    HEAD --> APPLE
    BODY -- litGrid --> GAME
    BODY -- litGrid --> APPLE
    GAME -- gameOver --> TIME
    APPLE -- ate --> SCORE
    SCORE -- length --> BODY
    HEAD --> DISP
    BODY --> DISP
    APPLE --> DISP
    GAME --> DISP
    DISP --> LED
    SCORE --> HEX
```

### Clocking strategy

Everything runs on **one system clock**: `SYSTEM_CLOCK = clk[8]` from the clock divider (50 MHz ÷ 512 ≈ 97.7 kHz). That rate suits both the LED matrix driver's row-scan timing and the game logic.

Slower events are made with **one-cycle enable pulses**, not slower clocks:

```systemverilog
// raw timer pulse from gameTick, a few times per second
tick

// tick gated by game state: only fires when the snake may actually move
assign playTick = tick & ~gameOver & ~SW[2] & ~(SW[3] & wallHit);
```

- `tick` is the raw "time to move" pulse. It never stops.
- `playTick` is the "allowed to move" pulse. The head, body cells and turn queue advance only on `playTick`, so pause, game over and wall stops freeze the whole game with a single AND gate.
- The crash logic uses the raw `tick`. In wall mode `playTick` is blocked exactly when the snake faces a wall, so the raw tick is what detects "tried to move into a wall".

This avoids clock-domain crossings, gated clocks and the timing hazards that come with them.

---

## Parallel body engine (the key idea)

### The problem with the "obvious" approach

A software Snake stores the body as a list of coordinates. Every move it shifts the list, and every collision check compares the head against every segment:

| Operation | Software (list) | This design (parallel cells) |
|---|---|---|
| Move the snake | O(n): shift every segment | **O(1)**: all cells update on one clock edge |
| Self-collision check | O(n): compare head with every segment | **O(1)**: one lookup, `litGrid[row][col]` |
| Is this cell free? (apple spawn) | O(n) search | **O(1)**: one lookup |
| Grow by one | Append to the list | Increment one register (`length`) |

### How it works

Each of the 256 board squares is a `lightCell` with a **9-bit countdown timer**. The timer answers one question: *"how many more moves will the tail take to leave this square?"*

1. When the head **enters** a cell, the cell loads `timer = length − 1`.
2. On every move (`playTick`), every cell **counts down by 1**.
3. A cell is part of the body while `timer ≠ 0`.

The body therefore **emerges automatically** as "the last `length` squares the head visited". There is no list to shift and no pointer to chase. Growing the snake is just `length + 1`: from then on, newly visited cells hold their timers one move longer, so the tail lingers one extra move.

```systemverilog
always_ff @(posedge clk) begin
    if (reset) timer <= 9'b000000000;
    else if (tick) begin
        if (headHere)                   timer <= length - 9'b000000001;  // head arrives
        else if (timer >= length)       timer <= 9'b000000000;           // invalid: self-correct
        else if (timer != 9'b000000000) timer <= timer - 9'b000000001;   // tail approaching
    end
end

assign lit = (timer != 9'b000000000) & (timer < length);
```

The 256 cells are created with a nested `generate` loop. Each cell knows its own (row, col) address and writes its `lit` output into a shared 16×16 occupancy map:

```systemverilog
genvar r, c;
generate
    for (r = 0; r < 16; r++) begin : rows
        for (c = 0; c < 16; c++) begin : cols
            lightCell square (
                .clk(SYSTEM_CLOCK), .reset(reset), .tick(playTick),
                .headHere((row == r) & (col == c)),
                .length(length),
                .lit(litGrid[r][c])
            );
        end
    end
endgenerate

assign hit = litGrid[row][col];   // self-collision: single lookup
```

`litGrid` is used by three consumers at once: collision detection, apple placement (`cellFree`) and the display (`GrnPixels = litGrid`).

**The trade-off.** Speed is bought with area: the body array uses 256 × 9 = **2,304 flip-flops** plus 256 small comparators and decrementers. On a Cyclone V that is a small fraction of the device, and it buys performance that does not degrade as the snake grows. This is the classic hardware trade of area for time.

---

## Latency analysis

All figures are at `SYSTEM_CLOCK` ≈ 97.7 kHz (1 cycle ≈ 10.24 µs).

| Path | Latency | Notes |
|---|---|---|
| Button press → registered in the turn queue | **3 cycles ≈ 31 µs** | 2-flip-flop synchronizer + 1-cycle edge detector |
| Queued turn → applied to movement | next `playTick` | The game only moves on ticks; the queue makes sure the turn is never lost |
| Move → entire body updated | **1 cycle** | All 256 cells update in parallel on the same edge |
| Move → self-collision detected | **1 cycle ≈ 10 µs** | Combinational 256:1 lookup, registered by the gameplay FSM |
| Apple eaten → score, length and new apple search | **1 cycle** | `ate` is a one-cycle pulse; the apple FSM starts searching immediately |
| New apple placement | a few cycles (typical) | A new LFSR candidate is checked every cycle until a free cell is found |
| Speed change (`SW[1:0]`) | immediate | Takes effect on the next tick boundary; no reset needed |

**None of these latencies depends on the length of the snake.**

### Lossless input: the 2-slot turn queue

A naive design overwrites the direction the moment a key is pressed. Two quick presses between moves (for example UP then LEFT while moving right) then make the snake reverse straight into its own neck, or silently drop the first turn.

The `direction` module separates **"the direction the snake actually moved"** (`curDir`) from **"the turns the player asked for"** (a 2-entry FIFO):

```
curDir   → direction of the last real move
next1/v1 → turn to apply on the next tick
next2/v2 → turn to apply on the tick after that
```

- A press is checked against the **most recent queued direction**, not the last key pressed, so a reversal is impossible.
- A real turn must change axis. With the encoding `UP=00, DOWN=01, LEFT=10, RIGHT=11`, that is a single-bit test: `p[1] != curDir[1]`.
- Each tick pops one entry, so rapid U-turns are executed exactly as the player intended.

---

## Robustness on real hardware

Several problems only show up on a physical board, not in simulation. Each one was found during testing and designed out:

| Problem | Fix |
|---|---|
| **Metastability** from asynchronous push buttons and switches | Every external input, including reset and high-score clear, passes through a 2-flip-flop synchronizer |
| **Held buttons** triggering repeated turns | `userInput` FSM produces exactly one pulse per press |
| **Partial resets** from a bouncing reset switch | Synchronized reset fans out cleanly to every module |
| **Corrupted cell timers** showing up as phantom obstacles | Self-correcting cells: any `timer ≥ length` is impossible in valid play, so it is ignored for display and collision and cleared on the next tick |
| **Invalid BCD values** drawing fake digits | `seg7` blanks any value above 9 instead of leaving the output undefined |
| **Register power-up state** in the high-score registers | High score has an explicit synchronous clear (SW8), independent of game reset (SW9) |

---

## Module reference

| Module | Type | Purpose |
|---|---|---|
| `DE1_SoC_RGB` | Top level | Wires everything together, generates the 256-cell array, maps colors to the LED matrix and HEX displays |
| `clock_divider_RGB` | Counter | 32-bit divider; `clk[8]` = system clock, `clk[23]` = ~3 Hz game-over blink |
| `synchronizer` | 2 flip-flops | Metastability protection for asynchronous inputs |
| `userInput` | FSM | One-cycle pulse per button press |
| `direction` | FSM + 2-entry FIFO | Buffered, reversal-proof turn queue |
| `gameTick` | Counter | Move pulse every 2¹³–2¹⁶ cycles, selected by `SW[1:0]` |
| `snake` | Register | Head position (row, col); 4-bit overflow gives free wrap-around |
| `lightCell` ×256 | Counter | Per-cell body timer with self-correction |
| `gameplay` | FSM | `PLAY → OVER` on crash, held until reset |
| `LSFR` | 10-bit LFSR | XNOR feedback on bits 9 and 6; maximal-length 1,023-state pseudo-random sequence |
| `apple` | FSM | `SEARCH` (find a free cell) ↔ `DEPLOYED` (wait to be eaten); emits a one-cycle `ate` pulse |
| `score` | BCD counter | Ones/tens/hundreds with carry; also tracks snake `length` (3–256) |
| `highScore` | Register + comparator | Keeps the best score; BCD digits compared directly as a 12-bit value |
| `seg7` | Combinational | BCD → 7-segment decoder |
| `LEDDriver` | Provided | Row-scan driver for the 16×16 RGB LED matrix |

### Design notes
- **BCD scoring:** digits feed the 7-segment decoders directly with no binary-to-decimal conversion, and concatenated BCD (`{hundreds, tens, ones}`) still compares correctly with `>`.
- **Free wrap-around:** row and column are 4-bit registers, so `15 + 1` overflows to `0` and `0 − 1` underflows to `15`. Edge wrapping needs no extra logic.
- **Occupancy-aware apple spawning:** `cellFree = ~litGrid[randRow][randCol] & ~(candidate == head)`. The apple FSM accepts a candidate only if it is empty, so apples never spawn inside the snake.

---

## Verification

Every module has its own **self-contained ModelSim testbench** and waveform setup file (`*_wave.do`), plus a full-system testbench for the top level.

| Testbench | What it checks |
|---|---|
| `gameTick` | Tick spacing at all 4 speeds (8,192 / 16,384 / 32,768 / 65,536 cycles) and a speed change mid-run |
| `direction` | All turn combinations, reversal rejection, queue fill/drain, full-queue rejection, the double-turn U-turn case, and reset with a full queue |
| `snake` | Movement in all 4 directions and wrap-around on all 4 edges |
| `lightCell` | Timer load on head arrival, countdown, release after `length` moves, reset |
| `apple` | SEARCH/DEPLOYED transitions, `ate` pulse, rejection of occupied candidates |
| `score` | BCD carries: 8→9, 9→10, 19→20, 99→100, 109→110, plus length growth |
| `highScore` | Updates only on a new best (ones, tens and hundreds digits), holds through a new game, clears on command |
| `gameplay` | PLAY → OVER on a hit, holds OVER, returns to PLAY on reset |
| `seg7` | All 10 digit patterns |
| `DE1_SoC_RGB` (system) | Full game: reset state, reversal rejection, turns, eating an apple (score 1, length 4, new apple placed), wrap-around, and the high score surviving reset |

---

## Building and running

### Requirements
- Intel Quartus Prime Lite (developed on 17.0)
- ModelSim - Intel FPGA Edition
- Terasic DE1-SoC board with a 16×16 RGB LED matrix on `GPIO_1`

### Synthesize and program
1. Open `DE1_SoC.qpf` in Quartus.
2. Set `DE1_SoC_RGB` as the top-level entity.
3. Compile, then program the board with the Programmer (`output_files/DE1_SoC.sof`).
4. Flip **SW9 up then down** to start a game.

### Simulate
```tcl
# in the ModelSim transcript, from the project folder
do runlab.do
```
To run a different testbench, change the module name on the `vsim` line of `runlab.do` and the matching `do <module>_wave.do` line.

> The design uses `` `ifdef ALTERA_RESERVED_QIS `` to run on `CLOCK_50` in simulation (fast) and on `clk[8]` in synthesis (correct timing for the LED driver).

---

## Repository structure

```
├── DE1_SoC_RGB.sv          # top level + 256-cell generate array + system testbench
├── clock_divider_RGB.sv    # clock divider
├── synchronizer.sv         # 2-FF synchronizer
├── userInput.sv            # one-shot edge detector
├── direction.sv            # buffered turn queue
├── gameTick.sv             # speed-selectable move timer
├── snake.sv                # head position
├── lightCell.sv            # per-cell body timer (self-correcting)
├── gameplay.sv             # PLAY / OVER FSM
├── LSFR.sv                 # 10-bit LFSR
├── apple.sv                # apple placement FSM
├── score.sv                # BCD score + length
├── highScore.sv            # high-score register
├── seg7.sv                 # 7-segment decoder
├── LEDDriver.sv            # LED matrix driver (provided)
├── *_wave.do               # ModelSim waveform setups
├── runlab.do               # ModelSim compile + run script
├── DE1_SoC.qpf / .qsf      # Quartus project and pin assignments
├── DE1_SoC_golden_top.sdc  # timing constraints
└── docs/                   # system block diagram
```

---

## Limitations and future work

**Current limitations**
- The high score is stored in flip-flops, so it is lost at power-off.
- The LFSR resets to a fixed seed, so the first apple of each game always appears in the same place.
- The board is held sideways while playing, so the button labels don't match their on-screen directions.

**Possible extensions**
- Store the high score in on-board flash or EEPROM so it survives power cycles.
- Seed the LFSR from a free-running counter sampled at the first key press, for a different game every time.
- Increase speed automatically as the snake grows, and add sound effects through the audio codec.
- Two-player mode: two heads sharing the same parallel cell array and occupancy map, with collision checks still O(1).
- Port to a smaller, low-cost FPGA or ASIC as a standalone handheld game.

---

## Skills demonstrated

- **RTL design in SystemVerilog:** FSMs, counters, shift registers, parameterized `generate` arrays, combinational and sequential separation
- **Parallel hardware architecture:** trading area for constant-time performance across 256 concurrent processing elements
- **Synchronous design discipline:** single clock domain, enable-based timing, input synchronization, metastability awareness
- **Latency-focused design:** cycle-accurate input pipeline, single-cycle collision detection, a lossless input FIFO
- **Hardware robustness:** debugging real-board issues (reset glitches, invalid state, undefined outputs) and designing self-correcting logic
- **Verification:** module-level and system-level testbenches, waveform-driven debugging in ModelSim
- **FPGA toolchain:** Intel Quartus Prime synthesis, pin assignment, programming and timing reports

---

*Author: Sai Srivaths Murari Damera · B.S. Electrical and Computer Engineering, University of Washington*
