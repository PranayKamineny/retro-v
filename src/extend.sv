`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/25/2026 07:18:11 PM
// Design Name: 
// Module Name: extend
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


module extend(
    input logic [2:0] imm_src,
    input logic [31:7] instr31_7,
    output logic [31:0] imm_ext
    );
    
    always_comb begin
        case (imm_src)
            3'b000: imm_ext = { {20{instr31_7[31]}}, instr31_7[31:20] };
            3'b001: imm_ext = { {20{instr31_7[31]}}, instr31_7[31:25], instr31_7[11:7] };
            3'b010: imm_ext = { {20{instr31_7[31]}}, instr31_7[7], instr31_7[30:25], instr31_7[11:8], 1'b0 };
            3'b011: imm_ext = { {11{instr31_7[31]}}, instr31_7[31], instr31_7[19:12], instr31_7[20], instr31_7[31:21], 1'b0 };
            3'b100: imm_ext = { instr31_7[31:12], {12{1'b0}} };
            default: imm_ext = 32'h00000000;
        endcase
    end
    
endmodule
