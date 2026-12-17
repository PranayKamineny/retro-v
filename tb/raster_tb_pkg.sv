`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/12/2026 08:16:21 PM
// Design Name: 
// Module Name: raster_tb_pkg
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


package raster_tb_pkg;

    class raster_tx_in;
    
        rand bit [3:0] opcode;
        rand bit [8:0] x0;
        rand bit [7:0] y0;
        rand bit [8:0] x1;
        rand bit [7:0] y1;
        rand bit [8:0] x2;
        rand bit [7:0] y2;
        rand bit [7:0] color;
        
        constraint ranges {
            opcode == 1 || opcode == 2 || opcode == 4 || opcode == 15;
            x0 < 320 && x1 < 320;
            y0 < 240 && y1 < 240;
        }
        
        bit fifo_empty;
        bit fifo_rd_en;
        
        function new();
        
        endfunction
    
    endclass
    
    class raster_tx_out;
    
        bit [8:0] x;
        bit [7:0] y;
        bit [7:0] color;
        
        function new(bit [8:0] x, bit [7:0] y, bit [7:0] color);
            this.x = x;
            this.y = y;
            this.color = color;
        endfunction
        
    endclass
    
    class raster_driver;

        virtual raster_if vif;
        
        function new(virtual raster_if vif);
            this.vif = vif;
        endfunction
        
        task send_command(raster_tx_in cmd);
            
            @(posedge vif.clk);
            
            vif.command <= { cmd.opcode, cmd.x0, cmd.y0, cmd.x1, cmd.y1, cmd.x2, cmd.y2, cmd.color };
            vif.fifo_empty <= cmd.fifo_empty;
            vif.fifo_rd_en <= cmd.fifo_rd_en;
        
        endtask
    
    endclass
    
    class raster_scoreboard;

        virtual raster_if vif;
    
        raster_tx_out expected[$];
        raster_tx_out actual[$];
        
        int cycles_since_cmd;
        
        function new (virtual raster_if vif);
            this.vif = vif;
        endfunction
        
        function void add_expected(raster_tx_out pixel);
            expected.push_back(pixel);
        endfunction
        
        function void add_actual(raster_tx_out pixel);
            actual.push_back(pixel);
        endfunction
        
        function void check;
        
            if (expected.size() != actual.size()) begin
                $display("Pixel count mismatch!");
                return;
            end
            
            for (int i = 0; i < expected.size(); i++) begin
            
                if (expected[i].x != actual[i].x || expected[i].y != actual[i].y || expected[i].color != actual[i].color) begin
                    $display(
                        "Mismatch at pixel %0d: expected (%0d,%0d,%0h), got (%0d,%0d,%0h)",
                        i,
                        expected[i].x,
                        expected[i].y,
                        expected[i].color,
                        actual[i].x,
                        actual[i].y,
                        actual[i].color
                    );
                    return;
                end
            
            end
            
            $display("TEST PASSED!");
        
        endfunction
    
    endclass
    
    
    class raster_monitor;

        virtual raster_if vif;
        raster_scoreboard scb_h; // handle to scoreboard
        
        function new(virtual raster_if vif, raster_scoreboard scb_h);
            this.vif = vif;
            this.scb_h = scb_h;
        endfunction
        
        
        task run;
        
            raster_tx_out pixel;
        
            forever begin;
            
                pixel = new(9'b0, 8'b0, 8'b0); // default pixel
            
                @(posedge vif.clk);
                
                if (vif.wr_en) begin
                    pixel.x <= vif.wr_x;
                    pixel.y <= vif.wr_y;
                    pixel.color <= vif.wr_color;
                    
                    scb_h.add_actual(pixel);
    
                end
            
            end
        
        endtask
    
    endclass
    
    class raster_ref_model;

        raster_scoreboard scb_h;
    
        function new(raster_scoreboard scb_h);
            this.scb_h = scb_h;
        endfunction
    
        function void generate_exp(raster_tx_in cmd);
        
            raster_tx_out pixel;
            
            int step_x, step_y;
            
            
            case (cmd.opcode)
            
                4'b0001: begin // draw pixel
                    pixel = new(cmd.x0, cmd.y0, cmd.color);
                    scb_h.add_expected(pixel);
                end
                
                4'b0010: begin // draw line (Bresenham's algorithm)
                
                end
                
                4'b0100: begin // draw rectangle
                    if (cmd.x0 <= cmd.x1) step_x = 1;
                    else step_x = -1;
                    
                    if (cmd.y0 <= cmd.y1) step_y = 1;
                    else step_y = -1;
                
                    for (int i = cmd.x0; i != cmd.x1; i += step_x) begin
                        for (int j = cmd.y0; j != cmd.y1; j += step_y) begin
                            pixel = new(i, j, cmd.color);
                            scb_h.add_expected(pixel);
                        end
                    end
                end
                
                4'b1111: begin // clear screen
                    
                    for (int i = 0; i < 320; i++) begin
                        for (int j = 0; j < 240; j++) begin
                            pixel = new(i, j, cmd.color);
                            scb_h.add_expected(pixel);
                        end
                    end
                
                end
            
            endcase
            
        endfunction
    
    endclass
    
endpackage
