
# retro-v

## Introduction
This project consists of a simple SoC. It involves a RISC-V CPU core connected to a custom graphics pipeline and is capable of running simple games, like Atari Breakout, on a VGA graphics display. The CPU is able to offload graphics instructions to dedicated hardware, which is the motivation for this architecture. 

<div align="center">
  <img src="https://github.com/user-attachments/assets/8e468f6c-66ab-46a4-bf49-81f9fc4c9eef" width="350" alt="Atari Breakout">
  <img src="https://github.com/user-attachments/assets/be986a2d-4773-46c3-a6cb-a2746a35ae52" width="350" alt="Rectangles">
  <p><em>Atari Breakout and graphics rendering tests running on the Basys 3 FPGA, with output displayed over VGA.</em></p>
</div>

## Design and Architecture
The RISC-V CPU uses a standard 5 stage pipeline and a word-aligned data memory. It follows a modular design in which each stage can be broken down further. It also includes a hazard detection and forwarding unit implementation that automatically handles data hazards by inserting pipeline stalls when necessary and forwarding data between pipeline stages when possible. 

<div align="center">
  <img src="https://github.com/user-attachments/assets/e976afd0-7056-4ba7-9417-b06be3d326af"  width="1207" height="678" alt="SoC Architecture">
</div>

The graphics pipeline is controlled through store instructions. When a store instruction has an address greater than 0x4000_0000 (which needs to be constructed with load upper immediate), then the command is forwarded to the command interface. Each store instruction will set part of the graphics command, such as the opcode, x/y positions, color, etc. based on the specific address that's written to. Once all store instructions are written, the command is packed and forwarded to the FIFO, which is then dispatched to the rasterizer FSM. These steps are copied below.

1. The CPU issues memory-mapped store instructions.
2. The graphics command interface assembles the individual command fields.
3. Once the command is complete, it is pushed into the FIFO.
4. The rasterizer FSM consumes the command and executes the drawing operation.

The rasterizer FSM essentially takes in the 64-bit graphics command from the FIFO, initializes the starting registers and color during the setup stage, and then executes the drawing operation in a loop during the execute stage. It supports drawing single pixels, lines (Bresenham's algorithm), or rectangles. Since it writes one pixel at a time, it can take many cycles to complete an instruction, which is a drawback to using a single-write-port framebuffer. With a multi-write-port framebuffer, the rasterizer could be re-designed for more parallel execution. 

## Verification
The verification for this project consists of several self checking test benches that are modeled after UVM, along with a regression test suite that involves putting a test program (sequence of instructions) into instruction memory, running it on FPGA hardware, and validating the results on the graphics display.

The components that were tested using UVM-like self-checking testbenches were the AXI-Lite protocol interface, the FIFO, and the rasterizer finite state machine. These test benches were written using class-based SystemVerilog because they were intended to be reusable by implementing classes like a driver, monitor, scoreboard, and golden reference model. The types of transactions could be modified by overriding the base transaction class, and the test bench functionality would not be compromised. Functional coverage was also collected based on the instruction types that were hit during testing, as well as certain corner cases. 

The regression test suite consisted of a set of tests that stressed as many processor instructions as possible, and the data memory was verified against the output of a RARS RISC-V simulator. The tests included a fibonacci program, a load/store program, pixel drawing, line drawing, rectangle drawing, and even an Atari breakout game engine. These tests were run in both simulation and on real hardware, and coverage was collected based on the instruction types, specific registers, and pipeline hazards that were exercised. 

## Conclusion
This project shows how a RISC-V CPU can communicate with peripheral designs in a decoupled fashion with the use of memory-mapped input/output. The processor submits instructions to the graphics pipeline, which then processes these instructions and outputs the result to the VGA display. The processor can keep track of the state of the graphics display through its own data memory as well, which is how designing game software, like Atari Breakout, is possible. The game state can be stored in the data memory and the VGA display can be re-rendered periodically based on the state. In making this project, I learned a lot about how CPUs can do more than just math that's stored in a data memory, and I had a ton of fun testing the limits of the system. In the future, I would try out a frame buffer in which multiple ports can be written to simultaneously in order to support a more parallel graphics system. 
