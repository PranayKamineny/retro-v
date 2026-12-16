`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/22/2026 02:45:30 PM
// Design Name: 
// Module Name: vga_controller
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


module vga_controller(
    input logic clk,
    input logic rst,
    
    // framebuffer interface
    input logic [7:0] rd_color,
    output logic [8:0] rd_x,
    output logic [7:0] rd_y,
    
    // VGA device interface
    output logic hsync,
    output logic vsync,
    output logic [3:0] vga_r,
    output logic [3:0] vga_g,
    output logic [3:0] vga_b
    );
    
    // VGA timing constraints
    localparam H_VISIBLE = 640;
    localparam H_FRONT   = 16;
    localparam H_SYNC    = 96;
    localparam H_BACK    = 48;
    localparam H_TOTAL   = 800;

    localparam V_VISIBLE = 480;
    localparam V_FRONT   = 10;
    localparam V_SYNC    = 2;
    localparam V_BACK    = 33;
    localparam V_TOTAL   = 525;
    
    // counters
    logic [9:0] h_count;
    logic [9:0] v_count;
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            h_count <= 0;
            v_count <= 0;
        end else begin
            if (h_count == H_TOTAL - 1) begin
                h_count <= 0;
                if (v_count == V_TOTAL - 1) v_count <= 0;
                else v_count <= v_count + 1;
            end else h_count <= h_count + 1;
        end
    end
    
    // sync signals (active low)
    assign hsync = ~(h_count >= (H_VISIBLE + H_FRONT) && h_count <  (H_VISIBLE + H_FRONT + H_SYNC));
    assign vsync = ~(v_count >= (V_VISIBLE + V_FRONT) && v_count <  (V_VISIBLE + V_FRONT + V_SYNC));
    
    // visible region
    logic visible_next;
    assign visible_next = (h_count < H_VISIBLE) && (v_count < V_VISIBLE);
    
    // map to framebuffer coords with 2x scaling
    logic [8:0] rd_x_next;
    logic [7:0] rd_y_next;
    assign rd_x_next = h_count >> 1; // divide by 2
    assign rd_y_next = v_count >> 1;
    
    // pipeline
    logic visible;
    
    always_ff @(posedge clk) begin
        rd_x <= rd_x_next;
        rd_y <= rd_y_next;
        visible <= visible_next;
    end
    
    // rgb output
    logic [7:0] rgb;
    
    always_ff @(posedge clk) begin
        if (visible) rgb <= rd_color;
        else rgb <= 8'h00;
    end
    
    // adjust 8-bit framebuffer color for 12 bit VGA color
    assign vga_r = { rgb[7:5], rgb[7] };
    assign vga_g = { rgb[4:2], rgb[4] };
    assign vga_b = { rgb[1:0], rgb[1:0] };
    
endmodule
