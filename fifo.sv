`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/15/2026 07:13:59 PM
// Design Name: 
// Module Name: fifo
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


module fifo #(
    parameter WIDTH,
    parameter DEPTH
) (

    input logic clk,
    input logic rst,
    input logic rd_en,
    input logic wr_en,
    input logic [WIDTH-1:0] data_in,
    
    output logic empty,
    output logic full,
    output logic [WIDTH-1:0] data_out
    );
    
    logic [WIDTH-1:0] mem [DEPTH];
    
    localparam int PTR_WIDTH = $clog2(DEPTH);
    logic [PTR_WIDTH-1:0] rd_ptr, wr_ptr;
            
    assign empty = (rd_ptr == wr_ptr);
    assign full = (wr_ptr + 1'b1 == rd_ptr);
    
    initial assert((DEPTH & (DEPTH-1)) == 0);
    
    always_ff @(posedge clk) begin
    
        if (rst) begin
            rd_ptr <= '0;
            wr_ptr <= '0;
            data_out <= '0;
        end else begin
        
            // only read from FIFO if it's not empty
            if (rd_en && !empty) begin
                data_out <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
            end
            
            // only write to FIFO if it's not full, OR there's a simultaneous read
            if (wr_en && (!full || rd_en)) begin
                mem[wr_ptr] <= data_in;
                wr_ptr <= wr_ptr + 1'b1;
            end
            
        end
    
    end
    
endmodule
