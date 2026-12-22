# Smart Vending Machine (Verilog, Spartan-3 FPGA)

A vending machine controller with four items, coin input, stock tracking, change return and refunds. Built as a Digital Logic Design project in the BS Electronics and Computing program, COMSATS University Islamabad.

**Target:** Spartan-3 (XC3S200), 50 MHz clock, Xilinx ISE

## Features

- Four items (A to D) with 5 units of stock each
- Accepts coins of 5, 10 and 25, with credit limited to 99
- Change return after a sale, full refund on cancel
- Low-credit and out-of-stock indicators
- Debounced push buttons and a multiplexed 4-digit seven-segment display

## Controls

| Signal | Function |
|---|---|
| SW[1:0] | Select item: 00=A (15), 01=B (20), 10=C (25), 11=D (30) |
| SW[3:2] | Select coin: 00=none, 01=5, 10=10, 11=25 |
| BTN0 | Insert coin |
| BTN1 | Buy |
| BTN2 | Cancel and refund |
| BTN3 | Reset |
| LD[7:5] | Current FSM state |
| LD2 / LD1 / LD0 | No stock / low credit / dispensing |

## State diagram

```mermaid
stateDiagram-v2
    [*] --> S0
    S0: S0 Idle
    S1: S1 Add coin
    S2: S2 Select
    S3: S3 Check
    S4: S4 Dispense
    S5: S5 Return
    S0 --> S1: valid coin
    S1 --> S2: next clock
    S2 --> S1: another coin
    S2 --> S3: buy
    S2 --> S5: cancel
    S3 --> S4: credit and stock OK
    S3 --> S2: check fails
    S4 --> S5: after 3 s
    S5 --> S0: after 2 s
```
## Design overview

### Top module
![Top module connections](Slide12.PNG)

### Datapath
![Datapath connections](Slide3.PNG)

### Control path
![Control path and SMD implementation](Slide11.PNG)

### State diagram
![Control FSM state diagram](Slide16.PNG)
## Repository structure

```
src/           Verilog design files (top level: Top_Module.v)
sim/           Testbenches
constraints/   Vending_Machine.ucf
```

## How to run

1. Create a new project in Xilinx ISE for the XC3S200, matching your board's package and speed grade.
2. Add all files from `src/` and `constraints/Vending_Machine.ucf`.
3. Set `Top_Module` as the top module.
4. Synthesize, implement, generate the bitstream and program the board.

## Demo: buy item C

1. Press BTN3 to reset.
2. Set SW=1010 and press BTN0 (credit 10).
3. Set SW=1110 and press BTN0 (credit 35).
4. Press BTN1. LD0 lights for 3 s, then the display shows 10 as change.

## Verification

Simulated in Verilator with shortened timing parameters.

| Testbench | Result |
|---|---|
| tb_Control_FSM | Pass |
| tb_Debouncer | 13 checks passed |
| tb_Top_Module | 66 checks passed |

ISE synthesis and physical board testing are still pending for this version .

## Author

Muhammad Musa
