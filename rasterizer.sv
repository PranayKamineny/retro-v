`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/19/2026 01:18:03 PM
// Design Name: 
// Module Name: rasterizer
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


module rasterizer(
    input logic clk,
    input logic rst,
    
    // command FIFO interface
    input logic fifo_empty,
    input logic [63:0] command,
    output logic fifo_rd_en,
    
    // framebuffer interface
    output logic wr_en,
    output logic [8:0] wr_x,
    output logic [7:0] wr_y,
    output logic [7:0] wr_color
    );
    
    // command decoding registers
    logic [3:0] opcode_reg;
    logic [8:0] x0_reg, x1_reg, x2_reg;
    logic [7:0] y0_reg, y1_reg, y2_reg;
    logic [7:0] color_reg;
    
    // execute state registers
    logic [31:0] count;
    logic signed [9:0] curr_x, curr_y;
    logic [7:0] curr_color;
    
    // Bresenham
    logic signed [9:0] dx, dy;
    logic signed [9:0] dx_next, dy_next;
    logic signed [1:0] sx, sy;
    logic signed [10:0] err, e2;
    logic signed [10:0] err_next;
    logic [8:0] steps;
    
    // execute state status register
    logic done;
    
    // FSM states
    typedef enum logic [2:0] {
        IDLE,
        FETCH,
        DECODE,
        SETUP,
        EXECUTE
    } state_t;
    
    state_t state;
    
    logic busy;
    assign busy = (state != IDLE);
    
    initial state = IDLE;
    
    always_ff @(posedge clk) begin
        
        if (rst) begin
            state <= IDLE;
            
        end
        
        else begin
            
            case (state)
            
            IDLE: begin
                
                fifo_rd_en <= 1'b0;
            
                if (!fifo_empty) begin
                    state <= FETCH;
                    fifo_rd_en <= 1'b1;
                end
            
            end
            
            FETCH: begin
                
                // wait one cycle for FIFO output
                fifo_rd_en <= 1'b0;
                state <= DECODE;
            
            end
            
            DECODE: begin
            
                // adjust y to also be 9 bits, just consideration? 
                opcode_reg <= command[63:60];
                x0_reg <= command[59:51];
                y0_reg <= command[50:43];
                x1_reg <= command[42:34];
                y1_reg <= command[33:26];
                x2_reg <= command[25:17];
                y2_reg <= command[16:9];
                color_reg <= command[8:1];
                
                state <= SETUP;
            
            end
            
            SETUP: begin
            
                count <= 0;
            
                case (opcode_reg)
                    
                    // draw pixel
                    4'b0001: begin
                        curr_x <= {1'b0, x0_reg};
                        curr_y <= {2'b00, y0_reg};
                        curr_color <= color_reg;
                    end
                    
                    // draw line (Bresenham's algorithm)
                    4'b0010: begin
                        
                        // initialize current position
                        curr_x <= $signed({1'b0, x0_reg});
                        curr_y <= $signed({2'b00, y0_reg});
                        curr_color <= color_reg;
                    
                        // absolute differences
                        dx <= dx_next;
                        dy <= dy_next;
                              
                        // precompute number of steps
                        steps <= (dx_next > dy_next) ? dx_next : dy_next;
                    
                        // step directions
                        sx <= (x0_reg < x1_reg) ? 1 : -1;
                        sy <= (y0_reg < y1_reg) ? 1 : -1;
                    
                        // initial error
                        err <= dx_next - dy_next; 
                        
                    end
                    
                    // draw rectangle
                    4'b0100: begin
                    
                        // initialize current position
                        curr_x <= {1'b0, x0_reg};
                        curr_y <= {2'b00, y0_reg};
                        curr_color <= color_reg;
                        
                        // step directions
                        sx <= (x0_reg < x1_reg) ? 1 : -1;
                        sy <= (y0_reg < y1_reg) ? 1 : -1;
                    
                    end
                    
                    // clear screen
                    4'b1111: begin
                        
                        // initialize current position
                        curr_x <= {1'b0, x0_reg};
                        curr_y <= {2'b00, y0_reg};
                        curr_color <= '0;
                    
                    end
                    
                    // nop
                    default: begin
                    
                    end
                    
                endcase 
                
                done <= 1'b0;
                state <= EXECUTE;
            
            end
            
            EXECUTE: begin
            
                wr_en <= 1'b0;
            
                if (done) begin
                    wr_en <= 1'b0;
                    wr_x <= '0;
                    wr_y <= '0;
                    wr_color <= '0;
                    done <= 1'b0;
                    state <= IDLE;
                end
            
                // loop in execute state until done
                else begin
                
                    count <= count + 1;
                
                    case (opcode_reg)
                    
                    // draw pixel
                    4'b0001: begin
                        wr_en <= 1'b1;
                        wr_x <= curr_x[8:0];
                        wr_y <= curr_y[7:0];
                        wr_color <= curr_color;
                        done <= 1'b1;
                    end
                    
                    // draw line (Bresenham's algorithm)
                    4'b0010: begin
                        
                        // write current pixel
                        if (curr_x >= 0 && curr_x < 320 &&
                            curr_y >= 0 && curr_y < 240) begin
                        
                            wr_en <= 'b1;
                            wr_x <= curr_x[8:0]; // truncate back to framebuffer width
                            wr_y <= curr_y[7:0];
                            wr_color <= curr_color;
                        end
                        
                        /*
                        wr_en <= 1'b1;
                        wr_x <= curr_x[8:0]; // truncate back to framebuffer width
                        wr_y <= curr_y[7:0];
                        wr_color <= curr_color;
                        */
                    
                        // check termination
                        if (count[8:0] == steps) begin
                    
                            done <= 1'b1;
                    
                        end else begin

                            // X step
                            if ((err <<< 1) > -dy) curr_x <= curr_x + sx;
                            
                            // Y step  
                            if ((err <<< 1) < dx) curr_y <= curr_y + sy;
                            
                            // update err via combinational block (handles both-conditions-true case)
                            err <= err_next;
                    
                        end
                    
                    end
                    
                    // draw rectangle
                    4'b0100: begin
                    
                        // write current pixel
                        wr_en <= 1'b1;
                        wr_x <= curr_x[8:0];
                        wr_y <= curr_y[7:0];
                        wr_color <= curr_color;
                        
                        // check termination
                        if (curr_x[8:0] == x1_reg && curr_y[7:0] == y1_reg) begin
                        
                            done <= 1'b1;
                            
                        end else begin
                            
                            if (curr_x[8:0] == x1_reg) begin
                                curr_x <= {1'b0, x0_reg};
                                curr_y <= curr_y + sy;
                            end else begin
                                curr_x <= curr_x + sx;
                            end
                        
                        end
                        
                    end
                    
                    // clear screen
                    4'b1111: begin
                    
                        if (curr_x >= 320 && curr_y >= 240) begin
                        
                            done <= 1'b1;
                            
                        end else begin
                        
                            if (curr_x < 320) curr_x <= curr_x + 1;
                            
                            else begin
                                curr_x <= 0;
                                curr_y <= curr_y + 1;
                            end
                            
                        end
                        
                    end
                    
                    // nop
                    default: begin
                    
                    end
                    
                    endcase
                    
                end
            
            end
                        
            endcase
            
        end
    
    end
    
    // combinationally calculate dx_next, dy_next, err for Bresenham
    always_comb begin
        dx_next = (x1_reg > x0_reg) ?
          $signed({1'b0, x1_reg}) - $signed({1'b0, x0_reg}) :
          $signed({1'b0, x0_reg}) - $signed({1'b0, x1_reg});

        dy_next = (y1_reg > y0_reg) ?
                  $signed({1'b0, y1_reg}) - $signed({1'b0, y0_reg}) :
                  $signed({1'b0, y0_reg}) - $signed({1'b0, y1_reg});
                  
        err_next = err;
        if ((err <<< 1) > -dy) err_next = err_next - dy;
        if ((err <<< 1) < dx)  err_next = err_next + dx;
    
    end
    
endmodule
