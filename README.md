# Timer IP

A 64-bit APB Timer IP design and verification project in Verilog.

## Features

- **APB Slave Interface**: Supports APB read/write transfers with `tim_pstrb` (byte strobes) and `tim_pslverr` error response.
- **64-bit Counter**: Configurable timer enable (`timer_en`), clock divider (`div_en`, `div_val`), and debug halt control (`dbg_mode`, `halt_req`, `halt_ack`).
- **Interrupt Support**: Generates `tim_int` interrupt output.

## Directory Structure

```text
timer_ip/
├── rtl/          # RTL source files (timer_top, apb_slave, register, counter_control, counter)
├── tb/           # Testbench (test_bench.v)
├── testcases/    # Directed testcases
├── sim/          # Simulation Makefile, scripts (run.csh, report.csh), and file lists
├── spec/         # Design specification documents
└── vplan/        # Verification plan (vplan_timer_ip.xlsx)
```

## Prerequisites

- **ModelSim / QuestaSim** (`vlib`, `vmap`, `vlog`, `vsim`, `vcover`)
- **Verilator** (optional, for `make drc` lint check)
- **csh / tcsh** (optional, for running regression scripts)

## How to Run

All simulation commands are executed from the `sim/` directory:

```bash
cd sim
```

### 1. Run a Single Testcase

Replace `<testcase_name>` with a testcase from `testcases/` (without the `.v` extension), e.g., `reg_init_chk`:

```bash
# Build and run simulation
make all TESTNAME=reg_init_chk

# Build, run, and open waveform
make all_wave TESTNAME=reg_init_chk

# Build and run with code coverage
make all_cov TESTNAME=reg_init_chk
```

### 2. Run Full Regression

Using `run.csh` to run all testcases listed in `sim/pat.list`:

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
