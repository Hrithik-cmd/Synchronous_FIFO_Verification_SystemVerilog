# Synchronous FIFO Verification Using SystemVerilog (Non-UVM)

A class-based, self-checking verification environment for a synchronous FIFO, developed using native SystemVerilog without UVM.

The project focuses on object-oriented verification, transaction-based stimulus generation, queue-based reference modeling, scoreboard-driven data integrity checking, and reusable verification components.

**Author:** Hrithik Sarkar  
**HDL:** SystemVerilog  
**Simulator:** Siemens QuestaSim 10.7c  
**Verification Methodology:** Class-based, Non-UVM  

---

## 1. Project Overview

This project implements and verifies a synchronous First-In, First-Out (FIFO) memory buffer.

The primary objective is to develop a reusable, class-based SystemVerilog verification environment from scratch, strengthening the understanding of sequential design verification before transitioning to UVM.

The verification environment follows a modular architecture in which stimulus generation, DUT driving, signal monitoring, reference modeling, and result checking are handled by independent components.

### Key Features

- Synchronous FIFO RTL design.
- Class-based verification environment without UVM.
- Transaction-based stimulus generation.
- Constrained-random input generation.
- Mailbox-based communication between verification components.
- Virtual interface-based DUT interaction.
- Clocking-block-based signal monitoring.
- Queue-based reference model.
- Self-checking scoreboard.
- Automated pass/fail reporting.
- QuestaSim simulation script.

---

## 2. FIFO Design Specification

The current RTL implementation uses the following configuration:

| Parameter | Specification |
|---|---|
| FIFO Type | Synchronous FIFO |
| Data Width | 8 bits |
| FIFO Depth | 16 entries |
| Total Storage | 128 bits |
| Clock | Single clock |
| Reset | Active-high, synchronous |
| Write Interface | `wr_en`, `din` |
| Read Interface | `rd_en`, `dout` |
| Status Flags | `full`, `empty` |

### Interface Signals

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | System clock |
| `rst` | Input | Active-high synchronous reset |
| `wr_en` | Input | Write enable |
| `rd_en` | Input | Read enable |
| `din[7:0]` | Input | Write data |
| `dout[7:0]` | Output | Registered read data |
| `full` | Output | Indicates FIFO is full |
| `empty` | Output | Indicates FIFO is empty |

### FIFO Architecture

The RTL uses:

- A 16 × 8 memory array.
- A 4-bit write pointer.
- A 4-bit read pointer.
- A 5-bit occupancy counter.

The occupancy counter tracks the number of valid entries, ranging from 0 to 16.

The status flags are generated using the occupancy counter:

- `empty` is asserted when occupancy is zero.
- `full` is asserted when occupancy reaches 16.

The read and write pointers wrap around automatically due to their 4-bit width.

### Boundary and Concurrent Operation Policy

The intended FIFO behavior is:

| FIFO State | Write Request | Read Request | Expected Behaviour |
|---|---|---|---|
| Empty | 1 | 0 | Write accepted |
| Empty | 0 | 1 | Read rejected |
| Empty | 1 | 1 | Write accepted, read rejected |
| Middle | 1 | 0 | Write accepted |
| Middle | 0 | 1 | Read accepted |
| Middle | 1 | 1 | Both accepted |
| Full | 1 | 0 | Write rejected |
| Full | 0 | 1 | Read accepted |
| Full | 1 | 1 | Both accepted |

A rejected read or write request must not corrupt the FIFO contents.

The registered output `dout` holds its previous value when no read operation is accepted.

---

## 3. Verification Architecture

The testbench follows a modular, transaction-based architecture.

```text
                  +----------------+
                  |    Generator   |
                  +----------------+
                          |
                          | gen_drv
                          v
                  +----------------+
                  |     Driver     |
                  +----------------+
                          |
                          v
                  +----------------+
                  |      DUT       |
                  |  Synchronous   |
                  |      FIFO      |
                  +----------------+
                          |
                          v
                  +----------------+
                  |     Monitor    |
                  +----------------+
                     /          \
                    /            \
             mon_reff            mon_scb
                |                   |
                v                   |
        +----------------+          |
        | Reference Model|          |
        +----------------+          |
                |                   |
                | reff_scb          |
                v                   v
                  +----------------+
                  |   Scoreboard   |
                  +----------------+
                          |
                          v
                   Pass / Fail
```

The components communicate using SystemVerilog mailboxes.

### Verification Components

| Component | Responsibility |
|---|---|
| Transaction | Defines randomized input stimulus and observed DUT outputs |
| Generator | Creates directed reset transactions and constrained-random transactions |
| Driver | Converts transactions into DUT input signals |
| Monitor | Samples input and output signals through a virtual interface |
| Reference Model | Maintains expected FIFO contents using a SystemVerilog queue |
| Scoreboard | Compares actual DUT outputs against expected outputs |

### Transaction

The transaction class defines the FIFO operation fields:

- Reset
- Write enable
- Read enable
- Input data
- Output data
- Full flag
- Empty flag

Input stimulus is randomized, while output fields are populated by the monitor.

### Generator

The generator creates transactions and sends them to the driver through a mailbox.

It currently generates reset transactions at selected intervals and uses constrained-random stimulus for the remaining transactions.

### Driver

The driver receives transactions and drives the DUT through a virtual interface.

Input signals are driven on the negative edge of the clock, allowing them to remain stable before the next positive edge.

### Monitor

The monitor observes DUT activity using a clocking block.

It captures the transaction inputs and the post-clock-update DUT outputs, then distributes the observed transaction to the reference model and scoreboard.

### Reference Model

The reference model maintains an independent SystemVerilog queue representing the expected FIFO contents.

It models accepted read and write operations and calculates the expected:

- Read data
- Full status
- Empty status

The reference model does not reproduce the DUT's pointer or occupancy-counter implementation. Instead, it models the expected FIFO behavior using queue operations.

### Scoreboard

The scoreboard receives monitored transactions and corresponding expected results.

It compares:

- Actual `dout` against expected `dout`.
- Actual `full` against expected `full`.
- Actual `empty` against expected `empty`.

Case inequality (`!==`) is used to detect mismatches, including unknown values.

At the end of the test, the scoreboard reports the number of passed and failed transactions.

---

## 4. Repository Structure

```text
Synchronous_FIFO_Verification_SystemVerilog/
│
├── outputs/
│   └── simulation.log
│
├── rtl/
│   └── sync_fifo.sv
│
├── sim/
│   └── run.do
│
├── testbench/
│   ├── components/
│   │   ├── transaction.sv
│   │   ├── generator.sv
│   │   ├── driver.sv
│   │   ├── monitor.sv
│   │   ├── fifo_reff.sv
│   │   └── scoreboard.sv
│   │
│   ├── fifo_interface.sv
│   ├── fifo_pkg.sv
│   └── testbench.sv
│
└── LICENSE
```

---

## 5. Simulation Environment

The project is developed and simulated using:

- Siemens QuestaSim 10.7c
- Visual Studio Code
- SystemVerilog
- Git and GitHub

### Running the Simulation

Clone the repository:

```bash
git clone https://github.com/Hrithik-cmd/Synchronous_FIFO_Verification_SystemVerilog.git
```

Navigate to the project directory:

```bash
cd Synchronous_FIFO_Verification_SystemVerilog
```

Launch QuestaSim from the project root and execute:

```tcl
do sim/run.do
```

Alternatively, run in command-line mode:

```bash
vsim -c -do sim/run.do
```

The simulation script performs the following operations:

1. Deletes the existing QuestaSim working library, if present.
2. Creates and maps the working library.
3. Compiles the FIFO RTL.
4. Compiles the interface.
5. Compiles the verification package.
6. Compiles the testbench.
7. Starts simulation.
8. Adds DUT/testbench signals to the waveform.
9. Executes the simulation.
10. Saves the simulation transcript to `outputs/simulation.log`.

---

## 6. Current Verification Results

The initial integrated testbench has been simulated using QuestaSim 10.7c.

| Metric | Result |
|---|---:|
| Total Transactions | 100 |
| Passed Transactions | 100 |
| Failed Transactions | 0 |
| Compilation Errors | 0 |
| Compilation Warnings | 0 |

The scoreboard successfully matched the expected and observed outputs for all 100 transactions.

The simulation transcript is available in:

`outputs/simulation.log`

**Note:** These results represent the initial randomized simulation run. They do not establish complete coverage of all FIFO boundary conditions.

---

## 7. Development Roadmap

The project is being developed incrementally, with emphasis on understanding and validating each verification component.

| Stage | Description | Status |
|---|---|---|
| 1 | FIFO architecture and behavioural specification | Completed |
| 2 | FIFO RTL implementation | Implemented |
| 3 | Transaction and generator | Implemented |
| 4 | Driver and monitor | Implemented |
| 5 | Queue-based reference model | Implemented |
| 6 | Scoreboard | Initial implementation validated |
| 7 | Testbench integration | Initial integration completed |
| 8 | Directed and constrained-random testing | In progress |
| 9 | Functional coverage | Planned |
| 10 | SystemVerilog Assertions (SVA) | Planned |
| 11 | Corner-case testing and regression | Planned |
| 12 | Documentation and final validation | In progress |

### Planned Verification Scenarios

- Reset and initialization.
- Normal FIFO write and read operations.
- FIFO ordering and data integrity.
- Empty and full boundary conditions.
- Overflow and underflow requests.
- Simultaneous read/write operations.
- Pointer wraparound.
- Repeated fill and drain operations.
- Reset during different occupancy states.
- Randomized operation sequences.

---

## 8. Future Scope

The project will be extended with:

- Comprehensive directed testing.
- Improved constrained-random stimulus generation.
- Functional coverage using covergroups.
- SystemVerilog Assertions for protocol and FIFO behaviour.
- Corner-case and regression testing.
- Improved simulation reporting and documentation.

The long-term objective is to develop a complete native SystemVerilog class-based verification environment before implementing the same verification methodology using UVM.

---

## 9. License

This project is distributed under the MIT License. See [LICENSE](LICENSE) for details.

---

**Project Focus:** Understanding and implementing a reusable SystemVerilog verification methodology, not merely achieving a passing simulation.