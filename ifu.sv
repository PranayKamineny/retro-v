`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/24/2026 07:17:40 PM
// Design Name: 
// Module Name: ifu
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


module ifu(
    input logic clk,
    input logic rst,
    input logic pc_source,
    input logic stall,
    input logic [31:0] target_addr,
    output logic [31:0] instr,
    output logic [31:0] pc,
    output logic [31:0] pc_plus4,
    
    // instruction memory interface
    output logic [31:0] imem_addr,
    input logic [31:0] imem_rdata
    );
    
    logic [31:0] pc_reg = 32'h00000000;
    logic [31:0] pc_next;
        
    // pass PC to external instr memory and read corresponding instr
    assign imem_addr = pc_reg;
    assign instr = imem_rdata;
    
    assign pc = pc_reg;
    
    // don't increment pc on halt instruction (instr = 32'hFFFFFFFF)
    // don't increment pc during AXI stall
    assign pc_plus4 = (&instr) ? pc_reg : pc_reg + 4;
    
    always_comb begin
        case (pc_source)
            1'b0: pc_next = pc_plus4;
            1'b1: pc_next = target_addr;
            default: pc_next = pc_plus4;
        endcase
    end
    
    // only update pc if there is no stall or reset
    always_ff @(posedge clk) begin
        if (rst) pc_reg <= 0;
        
        // jump/branch changes PC regardless of stall
        else if (stall == 1'b0 || (stall == 1'b1 && pc_source == 1'b1)) pc_reg <= pc_next;
    end
    
endmodule
