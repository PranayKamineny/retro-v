`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/01/2026 06:59:18 PM
// Design Name: 
// Module Name: raster_if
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


interface raster_if(input logic clk);
    
    logic rst;
    
    logic [63:0] command;
    logic fifo_empty;
    logic fifo_rd_en;
    
    logic wr_en;
    logic [8:0] wr_x;
    logic [7:0] wr_y;
    logic [7:0] wr_color;
    
endinterface
