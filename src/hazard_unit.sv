`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/26/2026 06:11:42 PM
// Design Name: 
// Module Name: hazard_unit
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

module hazard_unit(
    input logic [19:15] rs1D,
    input logic [24:20] rs2D,
    input logic [19:15] rs1E,
    input logic [24:20] rs2E,
    input logic [11:7] rdE,
    input logic pc_srcE,
    input logic result_srcE,
    input logic [11:7] rdM,
    input logic reg_writeM,
    input logic [11:7] rdW,
    input logic reg_writeW,
    input logic axi_free,
    input logic mem_instrM,
    output logic stallF,
    output logic stallD,
    output logic stallE,
    output logic stallM,
    output logic flushD,
    output logic flushE,
    output logic [1:0] forwardAE,
    output logic [1:0] forwardBE
    );
    
    logic lw_stall, axi_stall;
    
    assign lw_stall = result_srcE & ((rs1D == rdE) | (rs2D == rdE));
    assign axi_stall = mem_instrM & ~axi_free;
    
    assign stallF = lw_stall | axi_stall;
    assign stallD = lw_stall | axi_stall;
    assign stallE = axi_stall;
    assign stallM = axi_stall;
    
    assign flushD = pc_srcE;
    assign flushE = lw_stall | pc_srcE;
    
    always_comb begin
        if (((rs2E == rdM) & reg_writeM) & (rs2E != 0)) forwardBE = 2'b10;
        else if (((rs2E == rdW) & reg_writeW) & (rs2E != 0)) forwardBE = 2'b01;
        else forwardBE = 2'b00;
        
        if (((rs1E == rdM) & reg_writeM) & (rs1E != 0)) forwardAE = 2'b10;
        else if (((rs1E == rdW) & reg_writeW) & (rs1E != 0)) forwardAE = 2'b01;
        else forwardAE = 2'b00;
    end
    
endmodule
