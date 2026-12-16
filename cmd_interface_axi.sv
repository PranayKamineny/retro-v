`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/06/2026 07:10:19 PM
// Design Name: 
// Module Name: cmd_interface_axi
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module cmd_interface_axi(

    // AXI-Lite Interface
    input logic ACLK,
    input logic ARESETN,
    
    // address channel
    input logic [31:0] AWADDR,
    input logic AWVALID,
    output logic AWREADY,
    
    // data channel
    input logic [31:0] WDATA,
    input logic [3:0] WSTRB,
    input logic WVALID,
    output logic WREADY,
    
    // response channel
    output logic BVALID,
    input logic BREADY,
    
    // command FIFO interface
    output logic [63:0] gpu_command,
    output logic fifo_wr_en,
    input logic fifo_full,
    
    output logic cmd_ready
    );
    
    logic [3:0] wr_addr;
    logic [8:0] wr_data;
    logic wr_en;
    
    // latch AXI data and address separately
    logic aw_seen, w_seen;
    logic [31:0] awaddr_reg, wdata_reg;
    
    // memory-mapped command registers
    logic [8:0] cmd_regs [8];
    // 0x00 -> command type [3:0]
    // 0x04 -> x0 [8:0]
    // 0x08 -> y0 [7:0]
    // 0x0c -> x1 [8:0]
    // 0x10-> y1 [7:0]
    // 0x14 -> x2 [8:0]
    // 0x18 -> y2 [7:0]
    // 0x1c -> color [7:0]
    
    logic [63:0] packed_cmd_reg;
    logic ready_to_fire;
    
    // AXI-Lite write path
    always_ff @(posedge ACLK) begin
        if (!ARESETN) begin
            AWREADY <= 1'b0;
            WREADY  <= 1'b0;
            BVALID  <= 1'b0;
            wr_en   <= 1'b0;
            aw_seen <= 1'b0;
            w_seen <= 1'b0;
            awaddr_reg <= 32'h00000000;
            wdata_reg <= 32'h00000000;
        end else begin
        
            // accept address
            if (AWVALID && !aw_seen && cmd_ready) begin
                AWREADY <= 1'b1;
                aw_seen <= 1'b1;
                awaddr_reg <= AWADDR;
            end else begin
                AWREADY <= 1'b0;
            end
            
            // accept data
            if (WVALID && !w_seen && cmd_ready) begin
                WREADY <= 1'b1;
                w_seen <= 1'b1;
                wdata_reg <= WDATA;
            end else begin
                WREADY <= 1'b0;
            end
            
            
            // perform write when both received
            if (aw_seen && w_seen && !BVALID) begin
                //wr_addr <= awaddr_reg[18:2];
                //wr_data <= wdata_reg[7:0];
                wr_addr <= awaddr_reg[5:2];
                wr_data <= wdata_reg[8:0];
                wr_en <= 1'b1;
                BVALID <= 1'b1;
            end else begin
                wr_en <= 1'b0;
            end
            
            // complete transaction
            if (BVALID && BREADY) begin
                BVALID <= 1'b0;
                aw_seen <= 1'b0;
                w_seen <= 1'b0;
            end
            
        end
    end
    
    // NEED TO SOLVE BACKPRESSURE PROBLEM
    
    // FSM for writing to FIFO
    typedef enum logic [1:0] {
        IDLE = 2'b00,  // idle state
        WRITE_CR = 2'b01,  // command registers being written
        PACK = 2'b10,  // packing GPU command
        SEND = 2'b11   // sending GPU command
    } state_t;
    
    state_t state;
    
    // state transitions
    always_ff @(posedge ACLK) begin
    
        if (!ARESETN) begin
            state <= IDLE;
            packed_cmd_reg <= 64'h0000_0000_0000_0000;
            gpu_command <= 64'h0000_0000_0000_0000;
            fifo_wr_en <= 1'b0;
            cmd_regs <= '{default: '0};
        end else begin
        
            case(state)
        
                IDLE: begin
                    
                    fifo_wr_en <= 1'b0;
                
                    if (wr_en) state <= WRITE_CR;
                    else state <= IDLE;
                    
                end
                
                WRITE_CR: begin
                
                    if (wr_addr == 8 && wr_data[0]) begin
                        state <= PACK;
                    end else begin
                        cmd_regs[wr_addr] <= wr_data;
                        state <= IDLE;
                    end
                
                end
                
                PACK: begin
                
                    // pack gpu command
                    packed_cmd_reg[63:60] <= cmd_regs[0][3:0]; // command type
                    packed_cmd_reg[59:51] <= cmd_regs[1][8:0]; // x0
                    packed_cmd_reg[50:43] <= cmd_regs[2][7:0]; // y0
                    packed_cmd_reg[42:34] <= cmd_regs[3][8:0]; // x1
                    packed_cmd_reg[33:26] <= cmd_regs[4][7:0]; // y1
                    packed_cmd_reg[25:17] <= cmd_regs[5][8:0]; // x2
                    packed_cmd_reg[16:9] <= cmd_regs[6][7:0]; // y2
                    packed_cmd_reg[8:1] <= cmd_regs[7][7:0]; // color
                    packed_cmd_reg[0] <= 1'b0; // extra bit
                    
                    state <= SEND;
                
                end
                
                SEND: begin
                
                    if (!fifo_full) begin
                        gpu_command <= packed_cmd_reg;
                        fifo_wr_en <= 1'b1;
                        state <= IDLE;
                    end
                    
                end
            
            endcase
        
        end
    
    end
    
    // register to show if interface is accepting commands
    assign cmd_ready = (state == IDLE) && !fifo_full;
    
endmodule
