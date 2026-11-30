# Timer IP: 64-bit APB Timer, RTL Design & Verification

A 64-bit count-up timer IP written in Verilog, with an **APB slave** register interface, a programmable clock divider, a compare-match **interrupt**, and a **debug halt** mode. The repository contains the design specification, RTL, verification plan, testbench, 13 directed self-checking testcases, and the scripts used to run regression and collect code coverage.

This is the final project of the *Fundamental of IC Design and Verification* course at ICTC Training Center (2026), implemented at the **Advanced** level.

## Highlights

- **APB slave** (12-bit address, 32-bit data) with **1-cycle wait state** (`tim_pready`), **byte access** (`tim_pstrb`), and **error response** (`tim_pslverr`).
- **64-bit counter** readable/writable through `TDR0`/`TDR1`; cleared when `timer_en` falls.
- **Clock divider**: counts every clock (default), or every 2^`div_val` clocks for `div_val` = 0..8 (÷1 to ÷256).
- **Compare-match interrupt**: `tim_int` = pending & enable, pending set when the counter equals `{TCMP1, TCMP0}`, cleared by write-1-to-clear.
- **Debug halt**: the counter (including its divider phase) freezes while `dbg_mode` and `halt_req` are both high, and resumes cleanly when the request is cleared.
- Reserved address space is **RAZ/WI** (read as zero, write ignored).

## Architecture

```text
                      timer_top
   +-----------------------------------------------------------+
   |                                                           |
   |  APB bus --> apb_slave --wr_en/rd_en/pready--> register   |
   |                                                  |  ^     |
   |                          timer_en/div_en/div_val|  |count |
   |                          halt_req                v  |     |
   |                                           counter_control |
   |                                                  |        |
   |                                             cnt_en|       |
   |                                                  v        |
   |                                               counter     |
   +-----------------------------------------------------------+
   dbg_mode ----> counter_control          tim_int <---- register
```

| Module | Role |
| --- | --- |
| `timer_top` | Top level, connects all modules and exposes the IP ports |
| `apb_slave` | APB phase decoding; generates `wr_en`, `rd_en`, and `tim_pready` (1 wait state) |
| `register` | Register file, `tim_pslverr` generation, read-data mux, interrupt pending/enable logic |
| `counter_control` | Clock divider, `cnt_en` generation, halt request/acknowledge |
| `counter` | 64-bit up counter with load (TDR write) and clear (`timer_en` falling edge) |

## Register Map

| Offset | Name | Description |
| --- | --- | --- |
| 0x00 | `TCR` | Control: `timer_en` [0], `div_en` [1], `div_val` [11:8] |
| 0x04 | `TDR0` | Counter value, lower 32 bits |
| 0x08 | `TDR1` | Counter value, upper 32 bits |
| 0x0C | `TCMP0` | Compare value, lower 32 bits |
| 0x10 | `TCMP1` | Compare value, upper 32 bits |
| 0x14 | `TIER` | Interrupt enable: `int_en` [0] |
| 0x18 | `TISR` | Interrupt status (pending): `int_st` [0], write 1 to clear |
| 0x1C | `THCSR` | Halt control/status: `halt_req` [0], `halt_ack` [1] (read-only) |

**Error response (`tim_pslverr`)** is raised when software writes `TCR`:

- to change `div_en` or `div_val` while `timer_en` is high, or
- with a prohibited `div_val` (greater than 8).

## Verification

Verification follows a plan-driven flow: write the plan, build the testbench, create testcases, run regression, and close coverage.

- **Verification plan**: [`vplan/vplan_timer_ip.xlsx`](vplan/vplan_timer_ip.xlsx)
- **Testbench**: [`tb/test_bench.v`](tb/test_bench.v), providing the APB driver tasks and DUT connection
- **Testcases**: 13 directed testcases in [`testcases/`](testcases), each self-checking (prints `[PASS]`/`[FAIL]` per check and counts errors)

| Testcase | What it verifies |
| --- | --- |
| `reg_init_chk` | Reset values of all registers |
| `reg_rw_chk` | Read/write behavior of each register |
| `reg_reserved_chk` | Reserved addresses read as zero and writes have no side effects |
| `reg_1hot_chk` | Distinct writes to all 8 registers, read back to check address decoding |
| `reg_byte_access` | Byte-strobe (`tim_pstrb`) access on registers |
| `apb_unaligned_chk` | Unaligned and partial-strobe reads/writes |
| `apb_protocol_chk` | Normal and illegal APB phase sequences, `tim_pready` timing |
| `apb_multiple_access` | Back-to-back transfers without releasing `tim_psel` |
| `apb_pslverr_chk` | Error response on illegal `div_en`/`div_val` changes |
| `cnt_ctrl_chk` | Default and divided counting modes (`div_val` 0..8), `timer_en` toggling |
| `cnt_counting_chk` | Counting at the 32-bit boundary and 64-bit overflow, with halt/resume |
| `cnt_halt_chk` | Halt and resume in debug mode |
| `interrupt_chk` | Compare match, enable, pending, and write-1-to-clear behavior |

### Results

- **13/13 testcases pass** in the full regression.
- **100% code coverage after exclusion.**

<!-- Add a screenshot of the coverage report here, for example:
![Coverage report](docs/coverage_report.png)
Also list any RTL bugs found and fixed during verification, for example:
- Bug 1: <short description, root cause, fix>
-->

## Directory Structure

```text
timer_ip/
├── rtl/          # RTL source files (timer_top, apb_slave, register, counter_control, counter)
├── tb/           # Testbench (test_bench.v)
├── testcases/    # Directed testcases
├── sim/          # Simulation Makefile, scripts (run.csh, report.csh), and file lists
├── spec/         # Design specification (Timer_IP_Design_Specification.docx)
└── vplan/        # Verification plan (vplan_timer_ip.xlsx)
```

## Prerequisites

- **ModelSim / QuestaSim** (`vlib`, `vmap`, `vlog`, `vsim`, `vcover`)
- **Verilator** (optional, for the `make drc` lint check)
- **csh / tcsh** (optional, for running regression scripts)

## How to Run

All simulation commands are executed from the `sim/` directory:

```bash
cd sim
```

### 1. Run a Single Testcase

Replace the name with a testcase from `testcases/` (without the `.v` extension), for example `reg_init_chk`:

```bash
# Build and run simulation
make all TESTNAME=reg_init_chk

# Build, run, and open waveform
make all_wave TESTNAME=reg_init_chk

# Build and run with code coverage
make all_cov TESTNAME=reg_init_chk
```

### 2. Run Full Regression

`run.csh` runs every testcase listed in `sim/pat.list`:

```bash
# Run all testcases and generate rep.log
./run.csh

# Run all testcases with coverage and generate coverage reports
./run.csh cov
```

### 3. Other Useful Make Targets

```bash
make drc       # Run RTL lint check with Verilator
make gen_cov   # Merge *.ucdb into IP.ucdb and generate text coverage reports
make gen_html  # Merge *.ucdb into IP.ucdb and generate HTML coverage report
make wave      # Open vsim.wlf waveform viewer
make clean     # Remove compiled and temporary simulation files
make help      # Show all available targets
```

## Author

Vu Ngoc Ba, IC Design student at FPT University.
