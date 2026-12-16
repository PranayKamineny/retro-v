`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/16/2026 06:04:41 PM
// Design Name: 
// Module Name: graphics_accelerator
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


module graphics_accelerator(
    // AXI command interface external ports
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
    
    output logic cmd_ready,
    
    // framebuffer interface
    output logic wr_en,
    output logic [8:0] wr_x,
    output logic [7:0] wr_y,
    output logic [7:0] wr_color
    );
    
    logic rst;
    
     // FIFO signals
    logic [63:0] fifo_data_in, fifo_data_out;
    logic fifo_rd_en, fifo_wr_en;
    logic fifo_empty, fifo_full;
    
    assign rst = ~ARESETN;
    
    // AXI-Lite command interface
    cmd_interface_axi cmd_if (
    
        // AXI master wrapper interface
        .ACLK(ACLK),
        .ARESETN(ARESETN),
        
        // address channel
        .AWADDR(AWADDR),
        .AWVALID(AWVALID),
        .AWREADY(AWREADY),
        
        // data channel
        .WDATA(WDATA),
        .WSTRB(WSTRB),
        .WVALID(WVALID),
        .WREADY(WREADY),
        
        // response channel
        .BVALID(BVALID),
        .BREADY(BREADY),
        
        .cmd_ready(cmd_ready),
        
        // FIFO interface
        .gpu_command(fifo_data_in),
        .fifo_wr_en(fifo_wr_en),
        .fifo_full(fifo_full)
    
    );
    
    // command FIFO
    fifo #( .WIDTH(64), .DEPTH(8) ) cmd_fifo (
        .clk(ACLK),
        .rst(rst),
        .rd_en(fifo_rd_en),
        .wr_en(fifo_wr_en),
        .data_in(fifo_data_in),
        .empty(fifo_empty),
        .full(fifo_full),
        .data_out(fifo_data_out)
    );
    
    // rasterizer core
    rasterizer raster_core (
        .clk(ACLK),
        .rst(rst),
        
        // command FIFO interface
        .fifo_empty(fifo_empty),
        .command(fifo_data_out),
        .fifo_rd_en(fifo_rd_en),
        
        // framebuffer interface
        .wr_en(wr_en),
        .wr_x(wr_x),
        .wr_y(wr_y),
        .wr_color(wr_color)
    );
    
endmodule
