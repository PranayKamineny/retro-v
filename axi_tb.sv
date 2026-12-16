`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2026 08:47:14 PM
// Design Name: 
// Module Name: axi_tb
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

import axi_tb_pkg::*;

module axi_tb;

    logic clk, rst, arstn;
    int counter;
    
    logic [31:0] axi_awaddr;
    logic axi_awvalid, axi_awready;
    
    logic [31:0] axi_wdata;
    logic [3:0] axi_wstrb;
    logic axi_wvalid, axi_wready;
    
    logic axi_bvalid, axi_bready;
    
    axi_if vif(clk);
    
    assign arstn = ~rst;
    
    // connect axi_master_wrapper with frame_buffer_axi here
    
    axi_master_wrapper amw (
        .clk(clk),
        .rst(rst),
        
        // CPU interface
        .addr(vif.addr),
        .wdata(vif.wdata),
        .funct3(vif.funct3),
        .wenable(vif.wenable),
        .axi_free(vif.axi_free), // leaving disconnected, no CPU attached
        
        // AXI-LITE write path (AXI master writes FB)
        .m_axi_awaddr(axi_awaddr),
        .m_axi_awvalid(axi_awvalid),
        .m_axi_awready(axi_awready),
        
        .m_axi_wdata(axi_wdata),
        .m_axi_wstrb(axi_wstrb),
        .m_axi_wvalid(axi_wvalid),
        .m_axi_wready(axi_wready),
        
        .m_axi_bvalid(axi_bvalid),
        .m_axi_bready(axi_bready),
        
        .cmd_ready(1'b1)
        
    
    );
    
    frame_buffer_axi fba (
    
        .ACLK(clk),
        .ARESETN(arstn),
        
        // AXI-Lite write path (AXI master writes FB)
        .AWADDR(axi_awaddr),
        .AWVALID(axi_awvalid),
        .AWREADY(axi_awready),
        
        .WDATA(axi_wdata),
        .WSTRB(axi_wstrb),
        .WVALID(axi_wvalid),
        .WREADY(axi_wready),
        
        .BVALID(axi_bvalid),
        .BREADY(axi_bready),
        
        // AXI-Lite read path (monitor reads FB)
        .ARADDR(vif.ARADDR),
        .ARVALID(vif.ARVALID),
        .ARREADY(vif.ARREADY),
        
        .RDATA(vif.RDATA),
        .RVALID(vif.RVALID),
        .RREADY(vif.RREADY),
        .RRESP(vif.RRESP),
        
        // VGA controller interface
        // leaving VGA ports disconnected
        // VGA can only be tested on physical FPGA
        .clk_rd(vif.clk),
        .rd_x(vif.rd_x),
        .rd_y(vif.rd_y),
        .rd_color(vif.rd_color)
    
    );
    
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    
    
    axi_ref_model grm;
    axi_driver drv;
    axi_monitor mon;
    axi_scoreboard scb;
    axi_coverage acg;
    
    //axi_txn_in tx;
    axi_txn_in_addr_low tx;
    
    int curr_time;
    int result;
    
    
    
    always @(posedge clk) counter <= counter + 1;
        
    initial begin
        
        // initialize and connect the components
        grm = new();
        drv = new(vif, grm);
        mon = new(vif);
        scb = new(vif, mon, grm);
        acg = new(vif);
        
        // reset sequence
        wait (counter == 0) rst = 1'b0;
        wait (counter == 1) rst = 1'b1;
        wait (counter == 2) rst = 1'b0;
        
        // start driving transactions
        // use send_command instead of run for clean coverage collection
        wait (counter == 3);
        //drv.run(500);
        repeat (500) begin
        
            tx = new();
            tx.randomize();
            drv.send_command(tx);
            
            acg.sample();
        
        end
        
        // give time for input transactions to drain
        curr_time = counter;
        wait (counter == curr_time + 10);
        
        // start recording output
        mon.run();
        
        // give time for output transaction to drain
        // start checking test results
        curr_time = counter;
        wait(counter == curr_time + 10);
        result = scb.check();
        
        if (result == 0) $display ("TEST PASSED");
        else $display ("TEST FAILED"); 
        
        // print coverage results
        acg.print_coverage();
        
        $finish;
    
    end
    
endmodule
