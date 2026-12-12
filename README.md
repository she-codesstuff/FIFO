# Synchronous FIFO in Verilog

 an 8-bit wide, 16-deep FIFO with a self-checking testbench.

## How it works
A FIFO is a queue: data comes out in the order it went in.

    din --> [ 16 x 8-bit memory ] --> dout
              ^ wr_ptr      ^ rd_ptr

## Design
- Read and write pointers (4 bits) wrap around the 16-entry memory.
- A 5-bit counter drives `full` and `empty`.
- Writes when full and reads when empty are ignored.
- `dout` updates on the clock edge that performs the read.

## What is tested
The testbench keeps its own model of the FIFO and compares `dout`, `full`
and `empty` after every clock edge:
1. Fill, then write while full
2. Drain, then read while empty
3. Read and write in the same cycle
4. 1000 cycles of random traffic

## Output from eda playground
<img width="1177" height="375" alt="image" src="https://github.com/user-attachments/assets/aff972a1-c2d2-473d-9407-b6a5da7b1984" />


## How to run (Icarus Verilog)
    iverilog -o sim fifo.v fifo_tb.v
    vvp sim

## Bug-catching demo (planted bug)
Building with `-DBUG` makes `full` assert at 15 entries instead of 16.
The testbench should report a FAIL when the 15th entry is written.

    iverilog -DBUG -o sim_bug fifo.v fifo_tb.v
    vvp sim_bug
