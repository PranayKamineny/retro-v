`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/19/2026 07:27:41 PM
// Design Name: 
// Module Name: frame_buffer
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


module frame_buffer(

    // graphics engine interface
    input logic clk_wr,
    input logic rst,
    input logic wr_enable,
    input logic [8:0] wr_x,
    input logic [7:0] wr_y,
    input logic [7:0] wr_color,
    
    
    // VGA controller interface
    input logic clk_rd,
    input logic [8:0] rd_x,
    input logic [7:0] rd_y,
    output logic [7:0] rd_color
    );
    
    logic [7:0] fb [76800];
    
    logic [16:0] rd_addr;
    logic [16:0] wr_addr;
    
    // initialize framebuffer to all zero
    initial for (int i = 0; i < 76800; i++) fb[i] = 8'h00;
    
    // compute read and write addresses
    // addr = (320 * y) + x, using shifts to avoid inferring hardware multiplier    
    //assign rd_addr = (rd_y << 8) + (rd_y << 6) + rd_x;
    assign rd_addr = (17'(rd_y) << 8) + (17'(rd_y) << 6) + 17'(rd_x);
    //assign wr_addr = (wr_y << 8) + (wr_y << 6) + wr_x;
    assign wr_addr = (17'(wr_y) << 8) + (17'(wr_y) << 6) + 17'(wr_x);
    
    // VGA controller read path
    always_ff @(posedge clk_rd) begin
        rd_color <= fb[rd_addr];
    end
    
    // graphics engine write path
    always_ff @(posedge clk_wr) begin
        if (wr_enable) fb[wr_addr] <= wr_color;
    end
    
endmodule
