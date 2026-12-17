`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/25/2026 07:27:55 PM
// Design Name: 
// Module Name: idu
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


module idu(
    input logic clk,
    input logic rst,
    input logic reg_writeWB,
    input logic [4:0] rdestWB,
    input logic [31:0] instr,
    input logic [31:0] wdata,
    output logic reg_writeD,
    output logic reg_wdata_src,
    output logic mem_write,
    output logic jump,
    output logic branch,
    output logic alu_src,
    output logic srcA_zero,
    output logic mem_instr,
    output logic [1:0] res_src,
    output logic [3:0] alu_control,
    output logic [4:0] rdestD,
    output logic [31:0] rdata1,
    output logic [31:0] rdata2,
    output logic [31:0] imm_ext
    );
    
    logic [2:0] imm_src;
    
    controller ctrl_unit (
        .funct7_5(instr[30]),
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .branch(branch),
        .jump(jump),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .reg_write(reg_writeD),
        .reg_wdata_src(reg_wdata_src),
        .res_src(res_src),
        .imm_src(imm_src),
        .alu_control(alu_control),
        .srcA_zero(srcA_zero),
        .mem_instr(mem_instr)
    );
    
    regfile rf (
        .clk(clk),
        .rst(rst),
        .write_enable(reg_writeWB),
        .a1(instr[19:15]),
        .a2(instr[24:20]),
        .a3(rdestWB),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );
    
    extend ext (
        .imm_src(imm_src),
        .instr31_7(instr[31:7]),
        .imm_ext(imm_ext)
    );
    
    assign rdestD = instr[11:7];
    
endmodule
