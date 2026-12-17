`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/24/2026 07:42:49 PM
// Design Name: 
// Module Name: main_decoder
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


module main_decoder(
    input logic [6:0] opcode,
    output logic branch,
    output logic jump,
    output logic mem_write,
    output logic alu_src,
    output logic reg_write,
    output logic reg_wdata_src,
    output logic srcA_zero,
    output logic [1:0] res_src,
    output logic [1:0] alu_op,
    output logic [2:0] imm_src,
    output logic mem_instr
    );
    
    always_comb begin
    
        case (opcode)
            
            // lw
            7'b0000011: begin
                reg_write = 1'b1;
                reg_wdata_src = 1'b0;
                imm_src = 3'b000;
                alu_src = 1'b1;
                mem_write = 1'b0;
                res_src = 2'b01;
                branch = 1'b0;
                alu_op = 2'b00;
                jump = 1'b0;
                srcA_zero = 1'b0;
                mem_instr = 1'b1;
            end
            
            // sw
            7'b0100011: begin
                reg_write = 1'b0;
                reg_wdata_src = 1'b0;
                imm_src = 3'b001;
                alu_src = 1'b1;
                mem_write = 1'b1;
                res_src = 2'b00; // don't care
                branch = 1'b0;
                alu_op = 2'b00;
                jump = 1'b0;
                srcA_zero = 1'b0;
                mem_instr = 1'b1;
            end
            
            // r-type
            7'b0110011: begin
                reg_write = 1'b1;
                reg_wdata_src = 1'b0;
                imm_src = 3'b000;
                alu_src = 1'b0;
                mem_write = 1'b0;
                res_src = 2'b00;
                branch = 1'b0;
                alu_op = 2'b10;
                jump = 1'b0;
                srcA_zero = 1'b0;
                mem_instr = 1'b0;
            end
            
            // beq
            7'b1100011: begin
                reg_write = 1'b0;
                reg_wdata_src = 1'b0;
                imm_src = 3'b010;
                alu_src = 1'b0;
                mem_write = 1'b0;
                res_src = 2'b00; // don't care
                branch = 1'b1;
                alu_op = 2'b01;
                jump = 1'b0;
                srcA_zero = 1'b0;
                mem_instr = 1'b0;
            end
            
            // i-type
            7'b0010011: begin
                reg_write = 1'b1;
                reg_wdata_src = 1'b0;
                imm_src = 3'b000;
                alu_src = 1'b1;
                mem_write = 1'b0;
                res_src = 2'b00; // don't care
                branch = 1'b0;
                alu_op = 2'b10;
                jump = 1'b0;
                srcA_zero = 1'b0;
                mem_instr = 1'b0;
            end
            
            // jal
            7'b1101111: begin
                reg_write = 1'b1;
                reg_wdata_src = 1'b0;
                imm_src = 3'b011;
                alu_src = 1'b0; // don't care
                mem_write = 1'b0;
                res_src = 2'b10;
                branch = 1'b0;
                alu_op = 2'b00; // don't care
                jump = 1'b1;
                srcA_zero = 1'b0;
                mem_instr = 1'b0;
            end
            
            // jalr
            7'b1100111: begin
                reg_write = 1'b1;
                reg_wdata_src = 1'b0;
                imm_src = 3'b000;
                alu_src = 1'b1;
                mem_write = 1'b0;
                res_src = 2'b10;
                branch = 1'b0;
                alu_op = 2'b00;
                jump = 1'b1;
                srcA_zero = 1'b0;
                mem_instr = 1'b0;
            end
            
            // auipc
            7'b0010111: begin
                reg_write = 1'b1;
                reg_wdata_src = 1'b1;
                imm_src = 3'b100;
                alu_src = 1'b1;
                mem_write = 1'b0;
                res_src = 2'b11;
                branch = 1'b0;
                alu_op = 2'b00;
                jump = 1'b0;
                srcA_zero = 1'b0;
                mem_instr = 1'b0;
            end
            
            // lui
            7'b0110111: begin
                reg_write = 1'b1;
                reg_wdata_src = 1'b0;
                imm_src = 3'b100;
                alu_src = 1'b1;
                mem_write = 1'b0;
                res_src = 2'b00;
                branch = 1'b0;
                alu_op = 2'b00;
                jump = 1'b0;
                srcA_zero = 1'b1;
                mem_instr = 1'b0;
            end
            
            // halt
            7'b1111111: begin
                reg_write = 1'b0;
                reg_wdata_src = 1'b0;
                imm_src = 3'b000;
                alu_src = 1'b0;
                mem_write = 1'b0;
                res_src = 2'b00;
                branch = 1'b0;
                alu_op = 2'b00;
                jump = 1'b0;
                srcA_zero = 1'b0;
                mem_instr = 1'b0;
            end
        
        endcase
    
    end
    
endmodule
