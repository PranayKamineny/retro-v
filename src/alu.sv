`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/25/2026 07:40:31 PM
// Design Name: 
// Module Name: alu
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


module alu(
    input logic [31:0] a,
    input logic [31:0] b,
    input logic [3:0] alu_control,
    output logic [31:0] result,
    output logic zero,
    output logic negative,
    output logic carry
    );
    
    logic c_out;
    logic [31:0] add_result, and_result, or_result, b_mux_out;
    
    assign and_result = a & b;
    assign or_result = a | b;
    
    assign zero = !(|result);
    assign negative = result[31];
    assign carry = c_out & !alu_control[1];
    
    // multiplexers
    always_comb begin
    
        case (alu_control[0])
            1'b0: b_mux_out = b;
            1'b1: b_mux_out = ~b;
            default: b_mux_out = 32'h00000000;
        endcase
        
        case (alu_control)
            4'b0000: result = add_result; // add
            4'b0001: result = add_result; // sub
            4'b0010: result = and_result; // and
            4'b0011: result = or_result; // or
            4'b0100: result = a ^ b; // xor
            4'b0101: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // slt
            4'b0110: result = (a < b) ? 32'd1 : 32'd0; // sltu
            4'b0111: result = a << b[4:0]; // sll
            4'b1000: result = a >> b[4:0]; // srl
            4'b1001: result = $signed(a) >>> b[4:0]; // sra
            default: result = 32'h00000000;
        endcase
    
    end
    
    adder_32bit adder (
        .a(a),
        .b(b_mux_out),
        .c_in(alu_control[0]),
        .c_out(c_out),
        .sum(add_result)
    );
    
endmodule
