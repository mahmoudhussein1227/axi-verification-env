# AXI Verification Environment

This repository contains a SystemVerilog/UVM environment for exercising the
`axi_mem_slave` AXI memory-slave DUT in Questa. The DUT is a practice target
whose source comments identify deliberate bugs; the environment is intended to
detect protocol, boundary, response, and data mismatches rather than assume the
DUT is already correct.

## Verification challenge

The DUT contains intentionally injected bugs. The accompanying
[bug answer key](documents/BUG_ANSWER_KEY.md) describes the defects and ways to
expose them (spoilers). As a self-imposed challenge, I set out to identify the
bugs independently and found all of the bugs included in that exercise. This
records the result of that challenge; it does not mean the DUT has been fixed
or that the environment proves the absence of other defects.

## Architecture

At the top level, `testbench.sv` creates the shared clock and reset, instantiates
the AXI channel interfaces and DUT, and publishes virtual interfaces and memory
dimensions through the UVM resource database. UVM tests build a parameterized
environment containing five independent channel agents, a virtual sequencer,
a reference model, and a scoreboard.

```text
                         +--------------------+
                         |     UVM test       |
                         | directed/random    |
                         | sequences          |
                         +---------+----------+
                                   |
                         virtual sequencer
                                   |
           +-----------------------+-----------------------+
           |                       |                       |
     AW / W / B agents       AR / R agents         (concurrent traffic)
           |                       |
           +-----------+-----------+
                       |
             channel virtual interfaces
                       |
                +------+------+
                | axi_mem_slave|
                +------+------+
                       |
         accepted transactions observed by monitors
                       |
             +---------+----------+
             |                    |
        Reference model       Functional coverage
             |
    expected responses/data
             |
          Scoreboard  <---- observed B and R responses/data
```

### Top level and interfaces

The default simulation parameters are `ADDR_WIDTH=32`, `DATA_WIDTH=32`,
`ID_WIDTH=4`, and `MEM_DEPTH=1024` words. The default DUT memory therefore
covers 4 KiB of byte addresses beginning at zero. These values can be overridden
in `sim/run_questa.do` before invoking the script.

The top instantiates separate interfaces for the write-address (AW), write-data
(W), write-response (B), read-address (AR), and read-data (R) channels. A
generator interface supplies the shared reset/clock context to UVM components.
All interfaces share one clock (10 time-unit period); reset starts asserted,
stays low for two rising edges, and is deasserted on a falling edge. The DUT is
connected directly to these interfaces.

Each virtual interface is registered under the resource name `vif`. The memory
depth and data width are registered as `mem_depth` and `mem_width` and consumed
by the agents, sequences, and UVM memory model. Channel agents retrieve their
typed virtual interface and pass it to their driver and monitor through a
channel-specific configuration object.

### Channel agents and sequencing

`mh_axi_env` contains an active agent for each of the five AXI channels. Each
agent uses a channel-specific sequencer, driver, monitor, and (where enabled)
coverage collector:

| Channel | Testbench role | Main responsibilities |
| --- | --- | --- |
| AW | Request source | Drives write ID, address, length, size, and burst type. Its monitor publishes accepted address transactions and forwards length/size metadata to W-side components. |
| W | Request source | Drives data, byte strobes, and `WLAST`; its sequence creates `AWLEN + 1` beats using the AW metadata. The monitor publishes accepted beats to the reference model and coverage. |
| B | Response receiver | Drives `BREADY`; its monitor captures accepted `BID`/`BRESP` responses for the scoreboard. B-channel functional coverage is disabled in its configuration. |
| AR | Request source | Drives read ID, address, length, size, and burst type. Its monitor feeds the reference model and forwards ID/length to the R sequencer. |
| R | Response receiver | Drives `RREADY`, including optional back-pressure. Its monitor publishes response/data beats and marks stalled `RVALID` cycles as busy. |

The virtual sequencer holds handles to all five channel sequencers so virtual
sequences can coordinate the independent streams. In the base virtual sequence,
AW, W, B, AR, and R sequences run concurrently for each burst iteration. The W
sequence waits for AW length and beat-size metadata; the R sequence waits for
the accepted AR ID and length. This preserves AXI's independent channel
handshakes while sharing the transaction context needed to produce the
corresponding data and response activity.

The common base test runs 100 iterations unless a derived test changes the
count. Base AW/AR traffic randomizes address, ID, length, size, and supported
burst type within the configured address range. Base W traffic generates the
requested number of beats, random data and legal strobes, and asserts `WLAST`
on the final beat. B and R sequences control response readiness; R stimulus can
insert back-pressure.

### Reference model and checking

The reference model is passive: it receives transactions from monitors and
does not drive DUT pins. It includes a UVM register block with one read/write
memory mapped at address zero, plus an associative memory used to track observed
write data.

On AW/W observations, the model pairs address and data beats (buffering W beats
if they arrive before AW), checks burst extent against the mapped memory, and
updates only strobed byte lanes for valid writes. It predicts one expected B
response per write burst. On AR, it predicts whether the burst is in range; as R
beats arrive, it derives the expected word from modeled memory (unwritten words
read as zero), and predicts the expected response, ID, and final-beat position.
The address calculations account for FIXED, INCR, and WRAP burst types.

The scoreboard compares expected B responses with observed B responses, and
compares read response status and read data beat by beat. Read comparisons
include ID and `RLAST`; a back-pressured R cycle is not treated as a completed
response transfer. In UVM `check_phase`, the model and scoreboard report
unfinished transactions or unmatched predictions/observations so that missing
traffic is not silently ignored.

### Functional coverage

Coverage collectors subscribe to monitor analysis ports:

* AW and AR coverage samples burst type, transfer size, length, and aligned
  addresses in or outside the configured memory range.
* W coverage samples strobe masks, inter-beat gaps, and active-byte data
  patterns (all ones, all zeros, or other).
* R coverage samples response status and whether an observed cycle is
  back-pressured.
* The W and R collectors also sample reset-related activity.

The B agent has no coverage collector enabled; B responses are checked by the
scoreboard.

## Current tests

Select a test with the Questa Tcl variable `TEST_NAME` or the
`+UVM_TESTNAME` mechanism:

| UVM test | Current stimulus and focus |
| --- | --- |
| `mh_axi_test_base` | Runs the coordinated randomized AW/W/B and AR/R traffic for 100 iterations. |
| `mh_axi_test_aw_err` | One directed two-beat, full-word INCR write starting at the final memory word; checks out-of-range write response behavior. This is the default selected by the run script. |
| `mh_axi_test_ar_err` | The corresponding directed out-of-range INCR read. |
| `mh_axi_test_rd_data` | Writes a reproducible 10-beat pattern and reads the same range with the same ID; exercises read-data checking, response handling, back-pressure, and a reset toggle during the scenario. |
| `mh_axi_test_single_beat` | Directed one-beat full-word write and one-beat read using ID 3; the operations use separate addresses. |
| `mh_axi_test_wrap` | Runs 30 iterations with randomized WRAP write and read addresses. |

## Running with Questa

From the repository root, paste this complete command block into the Questa Tcl
console to set the parameters, select a test and seed, and run the simulation:

```tcl
set ADDR_WIDTH 32
set DATA_WIDTH 32
set ID_WIDTH 4
set MEM_DEPTH 1024
set TEST_NAME mh_axi_test_rd_data
set SIM_SEED 12345
do sim/run_questa.do
```

The script compiles the DUT and interfaces, then the UVM testbench, creates the
work library, runs the selected test with functional coverage, and writes a
coverage database and text report under `sim/`. If `TEST_NAME` is omitted, the
script uses `mh_axi_test_aw_err`; if `SIM_SEED` is omitted, it uses
`672603122`. The parameter values above are the project's default configuration.

Optional Tcl variables `ADDR_WIDTH`, `DATA_WIDTH`, `ID_WIDTH`, and `MEM_DEPTH`
can be set before the script to override the defaults. The script uses
`QUESTA_HOME` and `UVM_HOME` environment variables when present. Its fallback
installation paths are for Questa 2021.1 and UVM 1.2 on Windows; update those
settings if your local installation differs.

The script saves `coverage.ucdb` for the AR-error test,
`coverage_aw_err.ucdb` for the AW-error test, and `coverage_rd_data.ucdb` for
other selected tests, with corresponding text reports. These generated results
are written to the `sim/` directory and may be replaced by later runs.

## Repository layout

```text
RTL/       AXI memory-slave DUT
testbench/ UVM packages, channel interfaces and agents, sequences, model,
           scoreboard, coverage, tests, and simulation top
sim/       Questa run script and generated coverage databases/reports
documents/ Project support material
```

## Configuration note

The RTL and top-level interfaces are parameterized, but some existing sequence
constraints and directed tests use 4-byte address increments and assumptions
that match the default 32-bit data bus. Review those constraints and patterns
before using a different `DATA_WIDTH` or memory geometry.
