`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/25/2026 07:59:39 PM
// Design Name: 
// Module Name: lsu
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


module lsu(
    input logic clk,
    input logic rst,
    input logic write_enable,
    input logic [14:12] funct3,
    input logic [31:0] addr,
    input logic [31:0] wdata,
    output logic [31:0] rdata,
    
    // data memory interface
    output logic [31:0] dmem_addr,
    output logic [31:0] dmem_wdata,
    output logic [2:0] dmem_funct3,
    output logic dmem_wenable,
    input logic [31:0] dmem_rdata
    );
    
    assign dmem_addr = addr;
    assign dmem_wdata = wdata;
    assign dmem_funct3 = funct3;
    assign dmem_wenable = write_enable;
    assign rdata = dmem_rdata;
    
endmodule
