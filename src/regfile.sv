`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/24/2026 07:36:49 PM
// Design Name: 
// Module Name: regfile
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


module regfile(
    input logic clk,
    input logic rst,
    input logic write_enable,
    input logic [4:0] a1,
    input logic [4:0] a2,
    input logic [4:0] a3,
    input logic [31:0] wdata,
    output logic [31:0] rdata1,
    output logic [31:0] rdata2
    );
    
    logic [31:0] regs [32] = '{default: 32'h00000000};
    
    assign rdata1 = regs[a1];
    assign rdata2 = regs[a2];
    
    always_ff @(negedge clk) begin
        if (rst) regs <= '{default: 32'h00000000};
        else if (write_enable) regs[a3] <= wdata;
    end
    
endmodule
