`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/18/2026 06:28:47 PM
// Design Name: 
// Module Name: top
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


module top;

    logic clk = 1'b0;
    logic rst = 1'b0;
    int counter = 0;
    
    logic [31:0] imem_addr, imem_rdata;
    logic [31:0] dmem_addr, dmem_wdata;
    logic [2:0] dmem_funct3;
    logic dmem_wenable;
    logic [31:0] dmem_rdata;
    logic dmem_ready;
    
    assign dmem_ready = 1'b1;
    
    proc p1 (
        .clk(clk),
        .rst(rst),
        
        // instruction memory interface
        .imem_addr(imem_addr),
        .imem_rdata(imem_rdata),
        
        // data memory interface
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_funct3(dmem_funct3),
        .dmem_wenable(dmem_wenable),
        .dmem_rdata(dmem_rdata),
        .dmem_ready(dmem_ready)
    
    );
    
    irom instr_mem (
        .addr(imem_addr),
        .rdata(imem_rdata)
    );
    
    data_memory data_mem (
        .clk(clk),
        .rst(rst),
        .addr(dmem_addr),
        .wdata(dmem_wdata),
        .funct3(dmem_funct3),
        .wenable(dmem_wenable),
        .rdata(dmem_rdata)
    );

    initial begin
        forever #5 clk = ~clk;
    end
    
    always @(posedge clk) begin
    
        if (counter == 0) rst <= 1;
        
        else if (counter == 10) rst <= 0;
        
        //else if (counter == 12) rst <= 0;
        
        else if (counter == 2000) rst <= 1;
        
        else if (counter == 2002) rst <= 0;
        
        else if (counter == 4000) $finish;
        
        counter = counter + 1;
    
    end

endmodule
