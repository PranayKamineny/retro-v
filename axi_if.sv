`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/08/2026 07:41:14 PM
//veleHey  Design Name: 
// Module Name: axi_if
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


interface axi_if(input logic clk);

    logic rst;
    
    logic [31:0] addr;
    logic [31:0] wdata;
    logic [2:0] funct3;
    logic wenable;
    logic axi_free;
    
    logic ARESETN, ARVALID, ARREADY;
    logic RREADY, RVALID, RRESP;
    logic [31:0] ARADDR, RDATA;
    
    logic [8:0] rd_x;
    logic [7:0] rd_y;
    logic [7:0] rd_color;
    
    // bus functional model
    
    task send_txn (logic [31:0] a, logic [31:0] wd, logic [2:0] f3, logic wr_en);
        
        wait(axi_free);
        @(posedge clk);
        
        @(negedge clk);
        addr <= a;
        wdata <= wd;
        funct3 <= f3;
        wenable <= wr_en;
        
    endtask
    
    task automatic get_fb (ref bit [7:0] fb_actual [76800]);
    
        // simpler check using VGA read path
        for (int y = 0; y < 240; y++) begin
            for (int x = 0; x < 320; x++) begin
        
                @(negedge clk);
                rd_x = x;
                rd_y = y;
        
                // Wait for framebuffer read latency here
                @(posedge clk);
                @(negedge clk);
                fb_actual[320*y + x] = rd_color;
        
            end
        end 
        
        // using AXI-Lite read path
        // for AXI-Lite read path verification
        /*
        
        // idle the bus and wait for reset release
         
        ARVALID <= 1'b0;
        RREADY  <= 1'b0;
        ARADDR  <= '0;
        wait (ARESETN);
        @(posedge clk);
        
        for (int a = 0; a < 76800; a++) begin
        
            // AR (address read) channel
            ARADDR  <= a << 2;      // multiply a by 4, word-aligned, matches ARADDR[18:2] decode
            ARVALID <= 1'b1;
            do @(posedge clk); while (!ARREADY);   // handshake completes on this edge
            ARVALID <= 1'b0;
    
            // R (read data) channel
            RREADY <= 1'b1;
            do @(posedge clk); while (!RVALID);    // handshake completes on this edge
            fb_actual[a] = RDATA[7:0];             // blocking: value sampled at the edge
            RREADY <= 1'b0;
    
            if (RRESP != 2'b00)
                $error("Read error at pixel %0d: RRESP=%b", a, RRESP);

        end
        */
    
    endtask

endinterface
