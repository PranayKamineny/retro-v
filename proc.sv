`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/26/2026 06:30:34 PM
// Design Name: 
// Module Name: proc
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


module proc(
    input clk,
    input rst,
    
    // instruction memory interface
    output logic [31:0] imem_addr,
    input logic [31:0] imem_rdata,
    
    // data memory interface
    output logic [31:0] dmem_addr,
    output logic [31:0] dmem_wdata,
    output logic [2:0] dmem_funct3,
    output logic dmem_wenable,
    input logic [31:0] dmem_rdata,
    input logic axi_free
    );
    
    // fetch stage signals
    logic [31:0] instrF, pcF, pc_plus4F;
    
    // decode stage signals
    logic reg_writeD, reg_wdata_srcD, mem_writeD, jumpD, branchD, alu_srcD, srcA_zeroD, mem_instrD;
    logic [1:0] res_srcD;
    logic [3:0] alu_controlD;
    logic [4:0] rdestD;
    logic [31:0] instrD, pcD, pc_plus4D, rdata1D, rdata2D, imm_extD, wdataD;
    
    // execute stage signals
    logic alu_srcE, zeroE, negativeE, carryE, jumpE, branchE, branch_resultE, pc_sourceE, reg_writeE, mem_writeE, srcA_zeroE, mem_instrE;
    logic [1:0] res_srcE;
    logic [2:0] funct3E;
    logic [3:0] alu_controlE;
    logic [4:0] rdestE;
    logic [31:0] rdata1E, rdata2E, imm_extE, pcE, pc_plus4E, pc_targetE, pc_imm_sumE, wdataE, alu_resultE, srcA_mux_outE, srcAE, srcBE;
    
    // memory stage signals
    logic mem_writeM, reg_writeM, mem_instrM;
    logic [1:0] res_srcM;
    logic [4:0] rdestM;
    logic [31:0] alu_resultM, wdataM, rdataM, pc_plus4M, pc_targetM;
    logic [2:0] funct3M; // for data memory byte/half read/store addition
    
    // writeback stage signals
    logic reg_writeWB;
    logic [1:0] res_srcWB;
    logic [4:0] rdestWB;
    logic [31:0] alu_resultWB, rdataWB, pc_plus4WB, resultWB, pc_targetWB;
    
    // hazard unit signals
    logic stallF, stallD, stallE, stallM, flushD, flushE;
    logic [1:0] forwardAE, forwardBE;
    logic [4:0] rs1E, rs2E;
    
    // instruction fetch unit
    ifu fetch (
        .clk(clk),
        .rst(rst),
        .pc_source(pc_sourceE),
        .target_addr(pc_targetE),
        .instr(instrF),
        .pc(pcF),
        .pc_plus4(pc_plus4F),
        .stall(stallF),
        
        // instruction memory interface
        .imem_addr(imem_addr),
        .imem_rdata(imem_rdata)
    );
    
    // if instruction is auipc, regfile write data must be target addr
    // doesn't this have to be in the WB stage for resultWB? 
    always_comb begin
        case (reg_wdata_srcD)
            1'b0: wdataD = resultWB;
            1'b1: wdataD = pc_targetE;
            default: wdataD = resultWB;
        endcase   
    end
    
    // instruction decode unit
    idu decode (
        .clk(clk),
        .rst(rst),
        .reg_writeWB(reg_writeWB),
        .reg_wdata_src(reg_wdata_srcD),
        .rdestWB(rdestWB),
        .instr(instrD),
        .wdata(wdataD),
        .reg_writeD(reg_writeD),
        .mem_write(mem_writeD),
        .jump(jumpD),
        .branch(branchD),
        .alu_src(alu_srcD),
        .res_src(res_srcD),
        .alu_control(alu_controlD),
        .rdestD(rdestD),
        .rdata1(rdata1D),
        .rdata2(rdata2D),
        .imm_ext(imm_extD),
        .srcA_zero(srcA_zeroD),
        .mem_instr(mem_instrD)
    );
    
    // muxes for alu sources A & B, selected by hazard unit output
    always_comb begin
        case (forwardAE)
            2'b00: srcA_mux_outE = rdata1E;
            2'b01: srcA_mux_outE = resultWB;
            2'b10: srcA_mux_outE = alu_resultM;
            default: srcA_mux_outE = rdata1E;
        endcase
        case (forwardBE)
            2'b00: srcBE = rdata2E;
            2'b01: srcBE = resultWB;
            2'b10: srcBE = alu_resultM;
            default: srcBE = rdata2E;
        endcase
    end
    
    // if srcA_zero is on, then pass in 32-bit 0 for ALU source A
    always_comb begin
        case (srcA_zeroE)
            1'b0: srcAE = srcA_mux_outE;
            1'b1: srcAE = 32'h00000000;
            default: srcAE = srcA_mux_outE;
        endcase
    end
    
    // execute unit
    exe execute (
        .alu_src(alu_srcE),
        .alu_control(alu_controlE),
        .rdata1(srcAE),
        .rdata2(srcBE),
        .pc(pcE),
        .imm_ext(imm_extE),
        .zero(zeroE),
        .negative(negativeE),
        .carry(carryE),
        .alu_result(alu_resultE),
        .wdata(wdataE),
        .target_addr(pc_imm_sumE)
        //.target_addr(pc_targetE)
    );
    
    // branch/jump logic with support for all branch instructions
    // funct3 is passed to execute stage to determine instruction
    // uses carry bit from alu for unsigned operations
    assign pc_sourceE = branch_resultE | jumpE;
    
    always_comb begin
        case (funct3E)
            3'b000: branch_resultE = zeroE & branchE; // beq
            3'b001: branch_resultE = !zeroE & branchE; // bneq
            3'b100: branch_resultE = negativeE & branchE; // blt
            3'b101: branch_resultE = (zeroE | !negativeE) & branchE; // bge
            3'b110: branch_resultE = !carryE & branchE; // bltu
            3'b111: branch_resultE = (zeroE | carryE) & branchE; // bgeu
            default: branch_resultE = 1'b0;
        endcase
    end
    
    // jalr set pc target = rs1 + SignE(imm), which is alu_resultE
    always_comb begin
    
         case(alu_srcE)
            1'b0: pc_targetE = pc_imm_sumE;
            1'b1: pc_targetE = alu_resultE;
            default: pc_targetE = pc_imm_sumE;
         endcase
    
    end
    
    // load store (memory) unit
    lsu memory (
        .clk(clk),
        .rst(rst),
        .write_enable(mem_writeM),
        .funct3(funct3M),
        .addr(alu_resultM),
        .wdata(wdataM),
        
        // since memory has latency, send rdata directly to WB stage
        //.rdata(rdataM),
        .rdata(rdataWB),
        
        // data memory interface
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_funct3(dmem_funct3),
        .dmem_wenable(dmem_wenable),
        .dmem_rdata(dmem_rdata)
    );
    
    // writeback unit
    wbu writeback (
        .res_src(res_srcWB),
        .alu_result(alu_resultWB),
        .mem_data(rdataWB),
        .pc_plus4(pc_plus4WB),
        .pc_target(pc_targetWB),
        .result(resultWB)
    );
    
    // hazard unit
    hazard_unit hu (
        .rs1D(instrD[19:15]),
        .rs2D(instrD[24:20]),
        .rs1E(rs1E),
        .rs2E(rs2E),
        .rdE(rdestE),
        .pc_srcE(pc_sourceE),
        .result_srcE(res_srcE[0]),
        .rdM(rdestM),
        .reg_writeM(reg_writeM),
        .rdW(rdestWB),
        .reg_writeW(reg_writeWB),
        .axi_free(axi_free),
        .mem_instrM(mem_instrM),
        .stallF(stallF),
        .stallD(stallD),
        .stallE(stallE),
        .stallM(stallM),
        .flushD(flushD),
        .flushE(flushE),
        .forwardAE(forwardAE),
        .forwardBE(forwardBE)
    );
    
    always_ff @(posedge clk) begin
        
        if (rst) begin
            
            // reset everything to 0
            
            // fetch -> decode flop
            instrD <= 32'h00000013;
            pcD <= 32'h00000000;
            pc_plus4D <= 32'h00000000;
            
            // decode -> execute flop
            reg_writeE <= 1'b0;
            res_srcE <= 2'b00;
            mem_writeE <= 1'b0;
            jumpE <= 1'b0;
            branchE <= 1'b0;
            alu_controlE <= 4'b0000;
            alu_srcE <= 1'b0;
            rdata1E <= 32'h00000000;
            rdata2E <= 32'h00000000;
            pcE <= 32'h00000000;
            rdestE <= 5'b00000;
            imm_extE <= 32'h00000000;
            pc_plus4E <= 32'h00000000;
            funct3E <= 3'b000;
            srcA_zeroE <= 1'b0;
            mem_instrE <= 1'b0;
            
            // execute -> memory flop
            reg_writeM <= 1'b0;
            res_srcM <= 2'b00;
            mem_writeM <= 1'b0;
            alu_resultM <= 32'h00000000;
            wdataM <= 32'h00000000;
            rdestM <= 32'h00000000;
            pc_plus4M <= 32'h00000000;
            pc_targetM <= 32'h00000000;
            funct3M <= 3'b000;
            mem_instrM <= 1'b0;
            
            // memory -> writeback flop
            reg_writeWB <= 1'b0;
            res_srcWB <= 2'b00;
            alu_resultWB <= 32'h00000000;
            //rdataWB <= 32'h00000000;
            pc_plus4WB <= 32'h00000000;
            pc_targetWB <= 32'h00000000;
            rdestWB <= 5'b00000;
            
        end
        
        else begin
            
            // fetch -> decode flop
            if (flushD) begin
                
                // set instr to nop if hazard unit flushes
                instrD <= 32'h00000013;
                
            end else if (!stallD) begin
            
                // if no stall, advance stages
                instrD <= instrF;
                pcD <= pcF;
                pc_plus4D <= pc_plus4F;
            
            end
            
            // decode -> execute flop
            if (flushE) begin
                
                // if flush, reset every signal to 0
                reg_writeE <= 1'b0;
                res_srcE <= 2'b0;
                mem_writeE <= 1'b0;
                jumpE <= 1'b0;
                branchE <= 1'b0;
                alu_controlE <= 4'b0000;
                alu_srcE <= 1'b0;
                rdata1E <= 32'h00000000;
                rdata2E <= 32'h00000000;
                pcE <= 32'h00000000;
                rdestE <= 5'b00000;
                imm_extE <= 32'h00000000;
                pc_plus4E <= 32'h00000000;
                funct3E <= 3'b000;
                rs1E <= 5'b00000;
                rs2E <= 5'b00000;
                srcA_zeroE <= 1'b0;
                mem_instrE <= 1'b0;
            
            end else if (!stallE) begin
            
                // if no flush or stall, advance stages
                reg_writeE <= reg_writeD;
                res_srcE <= res_srcD;
                mem_writeE <= mem_writeD;
                jumpE <= jumpD;
                branchE <= branchD;
                alu_controlE <= alu_controlD;
                alu_srcE <= alu_srcD;
                rdata1E <= rdata1D;
                rdata2E <= rdata2D;
                pcE <= pcD;
                rdestE <= rdestD;
                imm_extE <= imm_extD;
                pc_plus4E <= pc_plus4D;
                funct3E <= instrD[14:12];
                rs1E <= instrD[19:15];
                rs2E <= instrD[24:20];
                srcA_zeroE <= srcA_zeroD;
                mem_instrE <= mem_instrD;
            
            end
            
            
            // execute -> memory flop
            if (!stallM) begin
                reg_writeM <= reg_writeE;
                res_srcM <= res_srcE;
                mem_writeM <= mem_writeE;
                alu_resultM <= alu_resultE;
                wdataM <= wdataE;
                rdestM <= rdestE;
                pc_plus4M <= pc_plus4E;
                pc_targetM <= pc_targetE;
                funct3M <= funct3E;
                mem_instrM <= mem_instrE;
            end
            
            // memory -> writeback flop
            reg_writeWB <= reg_writeM;
            res_srcWB <= res_srcM;
            alu_resultWB <= alu_resultM;
            //rdataWB <= rdataM;
            pc_plus4WB <= pc_plus4M;
            pc_targetWB <= pc_targetM;
            rdestWB <= rdestM;
            
        
        end
    
    end
    
endmodule
