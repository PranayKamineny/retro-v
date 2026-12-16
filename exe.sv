`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/25/2026 07:52:38 PM
// Design Name: 
// Module Name: exe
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


module exe(
    input logic alu_src,
    input logic [3:0] alu_control,
    input logic [31:0] rdata1,
    input logic [31:0] rdata2,
    input logic [31:0] pc,
    input logic [31:0] imm_ext,
    output logic zero,
    output logic negative,
    output logic carry,
    output logic [31:0] alu_result,
    output logic [31:0] wdata,
    output logic [31:0] target_addr
    );
    
    logic [31:0] b_src;
    
    assign wdata = rdata2;
    
    always_comb begin
        case (alu_src)
            1'b0: b_src = rdata2;
            1'b1: b_src = imm_ext;
            default: b_src = 32'h00000000;
        endcase
    end
    
    alu alu1 (
        .a(rdata1),
        .b(b_src),
        .alu_control(alu_control),
        .result(alu_result),
        .zero(zero),
        .negative(negative),
        .carry(carry)
    );
    
    adder_32bit adder1 (
        .a(pc),
        .b(imm_ext),
        .c_in(1'b0),
        .sum(target_addr),
        .c_out()
    );
    
endmodule
