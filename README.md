# retro-v

## Introduction
This project consists of a simple SoC. It involves a RISC-V CPU core connected to a custom graphics pipeline and is capable of running simple games, like Atari Breakout, on a VGA graphics display. 
<p align="center">
  <img src="https://github.com/user-attachments/assets/7810dc13-bf9b-44e3-a8b6-189d100440a7" width="600">
  <br>
  <em>RISC-V SoC running a game on a VGA graphics display.</em>
</p>

## Design and Architecture
The RISC-V CPU uses a standard 5 stage pipeline and a word-aligned data memory. It follows a modular design in which each stage can be broken down further. It also includes a hazard unit implementation to automatically stall or forward data to automatically handle pipeline hazards without needing to put nops into the instruction memory. 

## Verification
The verification for this project consists of several self checking test benches that are modeled after UVM, along with a regression test suite that involves putting a test program (sequence of instructions) into instruction memory, running it on FPGA hardware, and validating the results on the graphics display.

The components that were tested using UVM-like self checking test benches were the AXI-Lite protocol interface, the FIFO, and the rasterizer finite state machine. These test benches were written using class-based SystemVerilog because they were intended to be reusable by implementing classes like a driver, monitor, scoreboard, and golden reference model. The types of transactions could be modified by overriding the base transaction class, and the test bench functionality would not be compromised. Functional coverage was also collected based on the instruction types that were hit during testing, as well as certain corner cases. 

## Conclusion
This project shows how a RISC-V CPU can communicate with peripherals designs in a decoupled fashion with the use of memory mapped input/output. The processor submits instructions to the graphics pipeline, which then processes these instructions and outputs the result to the VGA display. The processor can keep track of a the state of the graphics display through its own data memory as well, which is how designing game software, like Atari Breakout, is possible. The game state can be stored in the data memory and the VGA display can be re-rendered periodically based on the state. In making this project, I learned a lot about how CPUs can do more than just math that's stored in a data memory, and I had a ton of fun testing the limits of the system.
