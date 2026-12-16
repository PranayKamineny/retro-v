
# retro-v

## Introduction
This project consists of a simple SoC. It involves a RISC-V CPU core connected to a custom graphics pipeline and is capable of running simple games, like Atari Breakout, on a VGA graphics display. 

<div align="center">
  <img src="https://github.com/user-attachments/assets/8e468f6c-66ab-46a4-bf49-81f9fc4c9eef" width="350" alt="Atari Breakout">
  <img src="https://github.com/user-attachments/assets/be986a2d-4773-46c3-a6cb-a2746a35ae52" width="350" alt="Rectangles">
  <p><em>Atari Breakout and graphics rendering tests running on the Basys 3 FPGA, with output displayed over VGA.</em></p>
</div>

## Design and Architecture
The RISC-V CPU uses a standard 5 stage pipeline and a word-aligned data memory. It follows a modular design in which each stage can be broken down further. It also includes a hazard unit implementation to automatically stall or forward data to automatically handle pipeline hazards without needing to put nops into the instruction memory. 

<div align="center">
  <img src="https://github.com/user-attachments/assets/e976afd0-7056-4ba7-9417-b06be3d326af"  width="1207" height="678" alt="SoC Architecture">
</div>

## Verification
The verification for this project consists of several self checking test benches that are modeled after UVM, along with a regression test suite that involves putting a test program (sequence of instructions) into instruction memory, running it on FPGA hardware, and validating the results on the graphics display.

The components that were tested using UVM-like self checking test benches were the AXI-Lite protocol interface, the FIFO, and the rasterizer finite state machine. These test benches were written using class-based SystemVerilog because they were intended to be reusable by implementing classes like a driver, monitor, scoreboard, and golden reference model. The types of transactions could be modified by overriding the base transaction class, and the test bench functionality would not be compromised. Functional coverage was also collected based on the instruction types that were hit during testing, as well as certain corner cases. 

## Conclusion
This project shows how a RISC-V CPU can communicate with peripherals designs in a decoupled fashion with the use of memory mapped input/output. The processor submits instructions to the graphics pipeline, which then processes these instructions and outputs the result to the VGA display. The processor can keep track of a the state of the graphics display through its own data memory as well, which is how designing game software, like Atari Breakout, is possible. The game state can be stored in the data memory and the VGA display can be re-rendered periodically based on the state. In making this project, I learned a lot about how CPUs can do more than just math that's stored in a data memory, and I had a ton of fun testing the limits of the system.
