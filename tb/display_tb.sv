`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/25/2026 06:34:24 PM
// Design Name: 
// Module Name: display_tb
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


module display_tb;

    logic clk_rd, clk_wr;
    logic rst;

    logic [8:0] x, vc_x;
    logic [7:0] y, vc_y;
    logic [7:0] wr_color, fb_color;
    
    
    // VGA device ports
    logic hsync, vsync;
    logic [2:0] vga_r;
    logic [2:0] vga_g;
    logic [1:0] vga_b;
    
    always_ff @(posedge clk_wr) begin
        if (rst) begin
            x <= 0;
            y <= 0;
        end else begin
            // Write enable always on
            if (x == 319) begin
                x <= 0;
                if (y == 239)
                    y <= 0;
                else
                    y <= y + 1;
            end else begin
                x <= x + 1;
            end
        end
    end
    
    always_comb begin
        if (x < 40)       wr_color = 8'b11100000; // red
        else if (x < 80)  wr_color = 8'b00011100; // green
        else if (x < 120) wr_color = 8'b00000011; // blue
        else if (x < 160) wr_color = 8'b11111100; // yellow
        else if (x < 200) wr_color = 8'b11100011; // magenta
        else if (x < 240) wr_color = 8'b00011111; // cyan
        else if (x < 280) wr_color = 8'b11111111; // white
        else              wr_color = 8'b00000000; // black
    end
    
    assign wr_enable = 1;
    assign wr_x = x;
    assign wr_y = y;
    
    frame_buffer fb1 ( 
        .clk_wr(clk_wr), 
        .rst(rst),
        .wr_enable(wr_enable),
        .wr_x(x),
        .wr_y(y),
        .wr_color(wr_color),
        .clk_rd(clk_rd),
        .rd_x(vc_x),
        .rd_y(vc_y),
        .rd_color(fb_color)
    );
    
    vga_controller vc1 (
        .clk(clk_rd),
        .rst(rst),
        .rd_color(fb_color),
        .rd_x(vc_x),
        .rd_y(vc_y),
        .hsync(hsync),
        .vsync(vsync),
        .vga_r(vga_r),
        .vga_g(vga_g),
        .vga_b(vga_b)
    );
    
endmodule
