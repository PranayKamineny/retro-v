`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/25/2026 06:37:40 PM
// Design Name: 
// Module Name: alu_decoder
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


module alu_decoder(
    input logic op_5,
    input logic funct7_5,
    input logic [1:0] alu_op,
    input logic [2:0] funct3,
    output logic [3:0] alu_control
    );
    
    always_comb begin
    
        casex ({ alu_op, funct3, op_5, funct7_5 })
        
            { 2'b00, 3'bxxx, 2'bxx }: alu_control = 4'b0000; // add
            { 2'b01, 3'bxxx, 2'bxx }: alu_control = 4'b0001; // sub
            { 2'b10, 3'b000, 2'b00 }: alu_control = 4'b0000; // add
            { 2'b10, 3'b000, 2'b01 }: alu_control = 4'b0000; // add
            { 2'b10, 3'b000, 2'b10 }: alu_control = 4'b0000; // add
            { 2'b10, 3'b000, 2'b11 }: alu_control = 4'b0001; // sub
            { 2'b10, 3'b010, 2'bxx }: alu_control = 4'b0101; // slt
            { 2'b10, 3'b110, 2'bxx }: alu_control = 4'b0011; // or
            { 2'b10, 3'b111, 2'bxx }: alu_control = 4'b0010; // and
            { 2'b10, 3'b100, 2'bxx }: alu_control = 4'b0100; // xor
            { 2'b10, 3'b011, 2'bxx }: alu_control = 4'b0110; // sltu
            { 2'b10, 3'b001, 2'bxx }: alu_control = 4'b0111; // sll
            { 2'b10, 3'b101, 2'bx0 }: alu_control = 4'b1000; // srl
            { 2'b10, 3'b101, 2'bx1 }: alu_control = 4'b1001; // sra
            default: alu_control = 4'b1111; // invalid op
            
        endcase
    
    end
    
endmodule
