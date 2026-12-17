`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/25/2026 07:12:52 PM
// Design Name: 
// Module Name: controller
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


module controller(
    input logic funct7_5,
    input logic [6:0] opcode,
    input logic [2:0] funct3,
    output logic branch,
    output logic jump,
    output logic mem_write,
    output logic alu_src,
    output logic reg_write,
    output logic reg_wdata_src,
    output logic srcA_zero,
    output logic mem_instr,
    output logic [1:0] res_src,
    output logic [2:0] imm_src,
    output logic [3:0] alu_control
    );
    
    logic [1:0] alu_op;
    
    main_decoder main_dec (
        .opcode(opcode),
        .branch(branch),
        .jump(jump),
        .res_src(res_src),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .imm_src(imm_src),
        .reg_write(reg_write),
        .reg_wdata_src(reg_wdata_src),
        .alu_op(alu_op),
        .srcA_zero(srcA_zero),
        .mem_instr(mem_instr)
    );
    
    alu_decoder alu_dec (
        .op_5(opcode[5]),
        .funct3(funct3),
        .funct7_5(funct7_5),
        .alu_op(alu_op),
        .alu_control(alu_control)
    );
    
endmodule
