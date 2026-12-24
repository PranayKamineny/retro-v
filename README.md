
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
  <img src="https://github.com/user-attachments/assets/322a82ba-f476-465c-a9b4-0f720642e723"  width="2162" height="901" alt="SoC Architecture">
</div>

The graphics pipeline is controlled through store instructions. When a store instruction has an address greater than or equal to 0x4000_0000 (which needs to be constructed with load upper immediate), then the command is forwarded to the command interface. Each store instruction will set part of the graphics command, such as the opcode, x/y positions, color, etc. based on the specific address that's written to. Once all store instructions are written, the command is packed and forwarded to the FIFO, which is then dispatched to the rasterizer FSM. These steps are copied below.

1. The CPU issues memory-mapped store instructions.
2. The graphics command interface assembles the individual command fields.
3. Once the command is complete, it is pushed into the FIFO.
4. The rasterizer FSM consumes the command and executes the drawing operation.

The rasterizer FSM essentially takes in the 64-bit graphics command from the FIFO, initializes the starting registers and color during the setup stage, and then executes the drawing operation in a loop during the execute stage. It supports drawing single pixels, lines (Bresenham's algorithm), or rectangles. Since it writes one pixel at a time, it can take many cycles to complete an instruction, which is a drawback to using a single-write-port framebuffer. With a multi-write-port framebuffer, the rasterizer could be re-designed for more parallel execution. 

## Verification
The verification for this project consists of several self checking test benches that are modeled after UVM, along with a regression test suite that involves putting a test program (sequence of instructions) into instruction memory, running it on FPGA hardware, and validating the results on the graphics display.

The components that were tested using UVM-like self-checking testbenches were the AXI-Lite protocol interface, the FIFO, and the rasterizer finite state machine. These test benches were written using class-based SystemVerilog because they were intended to be reusable by implementing classes like a driver, monitor, scoreboard, and golden reference model. The types of transactions could be modified by overriding the base transaction class, and the test bench functionality would not be compromised. Functional coverage was also collected based on the instruction types that were hit during testing, as well as certain corner cases.

<div align="center">
  <img width="1007" height="854" alt="tb_architecture" src="https://github.com/user-attachments/assets/fdbd1e55-b945-479e-b16a-c123813a2981" />
</div>

### AXI-Lite Testing Strategy
AXI-Lite is a simple bus protocol that was used as a one-way write path in this design. It was used to write from the axi_master_wrapper module (just an AXI-Lite wrapper around the CPU) to the cmd_interface_axi module (graphics command interface that served as an AXI-Lite slave). Earlier in the design process, the same AXI-Lite write path was also used to write pixels directly to a modified frame buffer. Since all the use cases for AXI-Lite are writes, only that one-way write path was verified with this self-checking test bench. 

The chosen DUT to verify this AXI-Lite write path was the axi_master_wrapper connected to the modified frame_buffer_axi. To drive transactions, the BFM would emulate the CPU to provide a 32-bit write-data, 32-bit address, 1-bit write enable on clock cycles in which the AXI-Lite FSM is in the IDLE state, meaning it can receive transactions. Essentially, the driver would use the BFM to drive a large number of write transactions into the frame_buffer_axi. This modified frame buffer was chosen as the DUT memory since it already had the established AXI-write path. The driver would also drive these write transactions to a golden reference model, which was an array that had the same dimensions of the frame buffer that would be updated according to the write transactions. Once the driver completed running, the test bench gave it several clock cycles to drain. Once this was complete, the monitor would run and collect the entire frame buffer memory from frame_buffer_axi through a simple read path BFM and send it to the scoreboard, which had its handle passed to the monitor on construction. The scoreboard would compare this array with the golden reference model array and evaluate whether the test passed. 

1. DUT -> AXI CPU wrapper connected to AXI frame buffer
2. Driver emulated CPU using BFM to drive a large number of write transactions to DUT
3. After driver was finished, monitor read DUT memory and sent to scoreboard
4. Scoreboard compared memory read from the monitor with the golden reference model

The main coverage points that were targeted here were all possible write enable transitions (ex. back to back writes, write then no write, etc.), high and low addresses, and all the graphics instruction opcodes. 

I discovered a persistent back-to-back write bug with this test bench, and found that it was because we could not write AXI-Lite while the state machine wasn't ready to take in a write. The emulated CPU BFM wasn't waiting for the AXI master wrapper to return to the IDLE state before submitting another transaction. This was pretty cool, as this test bench for the AXI-Lite interface actually helped to identify a bug in a completely different module: the CPU! This was fixed by stalling the CPU to not send new instructions until the axi_free signal was high, which indicated that the AXI master wrapper was in IDLE mode.

### FIFO Testing Strategy
The DUT for this test bench was simply the synchronous FIFO block itself. It had a parametrizable depth and width, which was set to 64 bits wide by a depth of 8 in the design, so this configuration was kept constant in the test bench. Since the FIFO is full when wr_ptr + 1 == rd_ptr, the true depth of the FIFO is actually 7 entries. This is a deliberate pointer-comparison tradeoff that was accepted for a simpler and sounder design. 

When verifying the AXI-Lite interface, it was possible to just pump transactions into the DUT and evaluate them all later, which allowed the driver and monitor to be completely decoupled. That strategy would not be effective when verifying this synchronous FIFO, because it is simultaneously read from and written to. Therefore, the outputs depend on the state of the FIFO at any given time. The main difference with the FIFO verification strategy was that on each clock cycle, the driver would have to send in a transaction (either read, write, or both at the same time) on the negedge, and the monitor would then have to record the output of that transaction on the following posedge and store it in a queue within the scoreboard. This timing allowed the driving and checking to be done on the same clock cycle. However, this wouldn't be a efficient in emulation environments, where inactive negedge is important and everything ideally must be done on the posedge, so this definitely gives room for optimization in the future. The driver would simultaneously send this transaction to a golden reference model, which would emulate the FIFO with a cycle-accurate array and read/write pointers. The golden reference model would determine the expected output behavior depending on the current state of the FIFO, and send it to another queue within the scoreboard. Once the test finished running, the scoreboard compared these queues, item by item, and evaluated whether every transaction matched up or not. 

1. DUT -> 64-bit wide, 8-entry deep synchronous FIFO
2. Driver sent input transactions on posedge, monitor captured output transactions on falling edge
3. Scoreboard received queue of actual output transactions from monitor and expected output transactions from golden reference model
4. Scoreboard checks queues against each other

Since this is a synchronous FIFO, it has the same clock for both reads and writes, which brings up the problem of simultaneous reads and writes. This was a major coverage point that was emphasized during coverage collection. Other coverage points that were collected in functional coverage included all possible write enable and read enable transitions (back to back writes/reads, read followed by no read, etc.), cross coverage between write enable and read enable (simultaneous writes/reads, write and no read, read and no write, etc.), write/read when full/empty, and all defined graphics opcodes for the input data.

There weren't any DUT issues that were caught with this test bench, likely due to the fact that this is a far simpler design. However, there were some interesting test bench problems that had to be debugged. It was found that the test bench was creating a new expected output transaction every cycle, but only assigning read data when a valid read occurs. Therefore, the golden reference model read data wasn’t retaining value after non-read transactions, which was causing a mismatch with the DUT. This was fixed by adding a model_data_out class variable in the reference model to save the previous read data output, so that it can be retained even after non-read transactions. Another test bench bug was a timing issue in the BFM: the driver and monitor each waited for their own clock edge, so every transaction was held on the inputs for two clock cycles and applied to the DUT twice while the reference model only applied it once. This was fixed by having the monitor sample shortly after the posedge that consumed the transaction, so the next transaction could be driven on the very next negedge.

### Regression Test Suite Summary
The regression test suite consisted of a set of tests that stressed as many processor instructions as possible, and the data memory was verified against the output of a RARS RISC-V simulator. The tests included a fibonacci program, a load/store program, pixel drawing, line drawing, rectangle drawing, and even an Atari breakout game engine. These tests were run in both simulation and on real hardware, and coverage was collected based on the instruction types, specific registers, and pipeline hazards that were exercised. They caught countless bugs and were definitely the most valuable tool with debugging, as they were the only way to test the whole system together. Pretty much every instruction type caused a bug that was caught by using these regression tests and waveforms. 

One example of a bug was when the FIFO read enable in the rasterizer FSM was turned on in the IDLE state, but left on in FETCH state and wasn’t turned off until DECODE state. This resulted in a FIFO double read, which lead to data corruption. To fix this, the FIFO read enable <= 0 line was moved from the DECODE state to the FETCH state to prevent the double read. This was caught through one of the graphics regression tests alongside waveform debugging. **All of the graphics tests can be seen commented in src/irom.sv.**

## Conclusion
This project shows how a RISC-V CPU can communicate with peripheral designs in a decoupled fashion with the use of memory-mapped input/output. The processor submits instructions to the graphics pipeline, which then processes these instructions and outputs the result to the VGA display. The processor can keep track of the state of the graphics display through its own data memory as well, which is how designing game software, like Atari Breakout, is possible. The game state can be stored in the data memory and the VGA display can be re-rendered periodically based on the state. In making this project, I learned a lot about how CPUs can do more than just math that's stored in a data memory, and I had a ton of fun testing the limits of the system. I also learned the importance of sound verification, specifically how to think about different ways to break a system before it actually gets broken in application, and how to consider important coverage metrics. In the future, I would try out a frame buffer in which multiple ports can be written to simultaneously in order to support a more parallel graphics system. I'd also convert my test bench BFMs to operate purely on the posedge, just so my emulation side would approve. :)
