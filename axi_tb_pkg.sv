`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/08/2026 06:39:54 PM
// Design Name: 
// Module Name: axi_tb_pkg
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


package axi_tb_pkg;

    // AXI-Lite verification plan
    // randomize input transactions addr, wdata, funct3
    // connect axi_master_wrapper to frame_buffer_axi
    // golden reference model should have a memory that's written to
    // after driver is done, monitor should use AXI-Lite read path to read FB and store in axi_txn_out
    // at the end, use scoreboard to compare golden reference model memory with axi_txn_out
    // add on assertion where if VALID is high, it must stay high until READY goes high   

    class axi_txn_in;
    
        rand bit [31:0] addr;
        rand bit [31:0] wdata;
        rand bit [2:0] funct3;
        rand bit wenable;
        
        constraint addr_range { addr < 24; }
        
        function new();
        
        endfunction
        
    endclass
    
    class axi_txn_in_addr_low extends axi_txn_in;
    
        constraint addr_range { addr < 24; }
    
    endclass
    
    class axi_txn_out;
        
        bit [7:0] fb [76800];
        
        function new();
        
        endfunction
        
    endclass
    
    
    class axi_ref_model;
    
        bit [7:0] fb_expected [76800];
    
        function new();
        
        endfunction
        
        function void updateModel(axi_txn_in tx);
        
            // your DATA memory is is word addressed
            // each address corresponds to a 32-bit word
            // in the framebuffer, it's the same addressing system, but it corresponds to 8-bit byte instead
            if (tx.wenable) fb_expected[tx.addr[18:2]] = tx.wdata[7:0];
        
        endfunction
        
        function void getExpected(ref bit [7:0] actual [76800]);
        
            actual = fb_expected;
        
        endfunction
        
    endclass
    
    class axi_driver;

        virtual axi_if vif;
        axi_ref_model grm;
        
        function new(virtual axi_if vif, axi_ref_model grm);
            this.vif = vif;
            this.grm = grm;
        endfunction
        
        task send_command(axi_txn_in tx);
            vif.send_txn(tx.addr, tx.wdata, tx.funct3, tx.wenable);
            grm.updateModel(tx);
        endtask
        
        task run(int n);
        
            repeat (n) begin
            
                axi_txn_in tx = new();
                tx.randomize();
                send_command(tx);
                
                // print input transactions
                //$display("Address: %d, Data: %d, Enable: %d", tx.addr[18:2], tx.wdata[7:0], tx.wenable);
            
            end
        
        endtask
    
    endclass
    
    class axi_monitor;
        
        virtual axi_if vif;
        axi_txn_out tx;        
        
        function new(virtual axi_if vif);
            this.vif = vif;
            tx = new();
        endfunction  
        
        task getActual(ref bit [7:0] buffer [76800]);
        
            vif.get_fb(buffer);
        
        endtask
        
        task run();
            
            // store actual fb result in output transaction
            getActual(tx.fb);

        endtask
    
    endclass
    
    class axi_scoreboard;
    
        virtual axi_if vif;
        axi_monitor mon;
        axi_ref_model grm;
        
        axi_txn_out actual_tx;
        axi_txn_out expected_tx;
        
        bit [7:0] fb_actual [76800];
        bit [7:0] fb_expected [76800];
        
        function new(virtual axi_if vif, axi_monitor mon, axi_ref_model grm);
            this.vif = vif;
            this.mon = mon;
            this.grm = grm;
            
            actual_tx = new();
            expected_tx = new();
        endfunction
        
        function int check;
        
            actual_tx = mon.tx;
            grm.getExpected(expected_tx.fb);
            
            fb_actual = actual_tx.fb;
            fb_expected = expected_tx.fb;
                
            for (int i = 0; i < 76800; i++) begin
                
                if (fb_actual[i] != fb_expected[i]) begin
                
                    // print mismatch
                    $display("Mismatch at index %d! Actual: %d, Expected: %d", i, fb_actual[i], fb_expected[i]);
                    
                    return 1;
                
                end
            
            end
            
            return 0;
        
        endfunction
    
    endclass
    
    class axi_coverage;
    
        virtual axi_if vif;
        
        
        covergroup axi_cg with function sample();
    
            cp_wenable: coverpoint vif.wenable {
                bins idle_to_idle = (0 => 0);
                bins idle_to_write = (0 => 1);
                bins back_to_back = (1 => 1);
                bins write_to_idle = (1 => 0);
            }
            
            cp_opcodes: coverpoint vif.wdata[3:0] {
                bins pixel = {4'b0001};
                bins line = {4'b0010};
                bins rect = {4'b0100};
            }
            
            cp_address: coverpoint vif.addr[27:0] {
                bins low = {[0:32'h0000ffff]};
                bins high = {[32'h00010000: 32'h4fffffff]};
            }
            
        endgroup
        
        function new(virtual axi_if vif);
        
            this.vif = vif;
            axi_cg = new();
        
        endfunction
        
        task sample;
        
            axi_cg.sample();
        
        endtask
        
        function void print_coverage;
        
            $display("AXI Functional Coverage: %0.2f%%", axi_cg.get_coverage());
        
        endfunction
    
    endclass

endpackage
