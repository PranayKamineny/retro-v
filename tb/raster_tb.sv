`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/27/2026 05:01:22 PM
// Design Name: 
// Module Name: raster_tb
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

import raster_tb_pkg::*;

module raster_tb;

// instead of raster_tb, let's make an AXI-Lite TB
    
    int counter;
    
    logic clk, rst;
    
    raster_if vif(clk);

    rasterizer dut (
        .clk(vif.clk),
        .rst(vif.rst),
        
        .fifo_empty(vif.fifo_empty),
        .command(vif.command),
        .fifo_rd_en(vif.fifo_rd_en),
        
        .wr_en(vif.wr_en),
        .wr_x(vif.wr_x),
        .wr_y(vif.wr_y),
        .wr_color(vif.wr_color)
    );
    
    raster_driver drv;
    raster_monitor mon;
    raster_scoreboard scb;
    raster_ref_model grm; // golden reference model
    
    raster_tx_in cmd;
    
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    initial begin
    
        counter = 0;
        
        scb = new(vif);
        grm = new(scb);
        mon = new(vif, scb);
        drv = new(vif);
                
        repeat (1) begin
            cmd = new();
            cmd.randomize();
            
            /*
            cmd.opcode = 4'b0001;
            cmd.x0 = 9'b010101010;
            cmd.y0 = 8'b10101010;
            cmd.x1 = 9'b000011111;
            cmd.y1 = 8'b01010101;
            cmd.x2 = 9'b000000000;
            cmd.y2 = 8'b00001111;
            cmd.color = 8'b10101010;
            */
            
            cmd.fifo_empty = 1'b0;
            cmd.fifo_rd_en = 1'b1;
            
            // need to somehow sync these up
            drv.send_command(cmd);
            grm.generate_exp(cmd);
        end
        
        // once all are complete
        fork
            mon.run();
            
            #1000000;
        join_any

        // print scoreboard expected and actual queues and compare them
        scb.check();
        
        $finish;
        
    end
    
    always @(posedge clk) begin
        counter <= counter + 1;
    end
    
endmodule
