`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/26/2026 06:03:19 PM
// Design Name: 
// Module Name: wbu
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


module wbu(
    input logic [1:0] res_src,
    input logic [31:0] alu_result,
    input logic [31:0] mem_data,
    input logic [31:0] pc_plus4,
    input logic [31:0] pc_target,
    output logic [31:0] result
    );
    
    // multiplexer
    always_comb begin
        case (res_src)
            2'b00: result = alu_result;
            2'b01: result = mem_data;
            2'b10: result = pc_plus4;
            2'b11: result = pc_target;
            default: result = 32'h00000000;
        endcase
    end
    
endmodule
