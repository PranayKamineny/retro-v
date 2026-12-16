`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/25/2026 07:37:34 PM
// Design Name: 
// Module Name: adder_32bit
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


module adder_32bit(
    input logic c_in,
    input logic [31:0] a,
    input logic [31:0] b,
    output logic c_out,
    output logic [31:0] sum
    );
    
    logic [32:0] full_sum;
    assign full_sum = a + b + c_in;
    assign c_out = full_sum[32];
    assign sum = full_sum[31:0];
    
endmodule
