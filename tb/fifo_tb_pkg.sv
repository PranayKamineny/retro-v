`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/06/2026 08:50:11 PM
// Design Name: 
// Module Name: fifo_tb_pkg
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


package fifo_tb_pkg;

    // FIFO verification plan
    // randomize input transaction rd_en, wr_en, data_in
    // send to DUT on posedge clk
    // capture output transaction data_out, empty, full on next posedge clk
    // golden reference model should be an array that models correct FIFO behavior
    // scoreboard should check output transaction with golden reference model at every positive clock edge
    // monitor and reference model should both hold handles to the scoreboard to send output transactions
    
    // need to figure out how to connect these components for this testbench

    class fifo_txn_in #(parameter WIDTH = 64);
    
        rand bit rd_en;
        rand bit wr_en;
        rand bit [WIDTH - 1:0] wr_data;
                        
        function new();
        
        endfunction
        
    endclass
    
    class fifo_txn_in_small extends fifo_txn_in;
    
        constraint data_range { wr_data < 24; };
    
    endclass
    
    class fifo_txn_out #(parameter WIDTH = 64);
        
        bit empty_flag;
        bit full_flag;
        bit [WIDTH - 1:0] rd_data;
        
        function new();
        
        endfunction
        
    endclass
    
    
    class fifo_scoreboard;
        
        fifo_txn_out actual_txns [$];
        fifo_txn_out expected_txns [$];
        
        function new();

        endfunction
        
        function void pushActual (fifo_txn_out tx);
        
            actual_txns.push_back(tx);
        
        endfunction
        
        function void pushExpected (fifo_txn_out tx);
        
            expected_txns.push_back(tx);
        
        endfunction
        
        function int check;
        
            if (actual_txns.size() != expected_txns.size()) begin
            
                $display("ERROR: Queue Size Mismatch. Actual Transaction Queue Size: %d, Expected Transaction Queue Size: %d", actual_txns.size(), expected_txns.size());
                return 1;
            
            end else begin
            
                for (int i = 0; i < actual_txns.size(); i++) begin
                
                    if (actual_txns[i].empty_flag != expected_txns[i].empty_flag ||
                        actual_txns[i].full_flag != expected_txns[i].full_flag ||
                        actual_txns[i].rd_data != expected_txns[i].rd_data) begin
                       
                       $display("ERROR: Mismatch at Transaction %d. Actual: empty: %d, full: %d, rd_data: %d, Expected: empty: %d, full: %d, rd_data: %d", 
                       i,
                       actual_txns[i].empty_flag, actual_txns[i].full_flag, actual_txns[i].rd_data,
                       expected_txns[i].empty_flag, expected_txns[i].full_flag, expected_txns[i].rd_data);
                       return 1;
                        
                        
                    end
                
                end
                
                return 0;
            
            end
        
        endfunction
    
    endclass
    
    
    
    class fifo_ref_model #(parameter WIDTH = 64, parameter DEPTH = 8);
    
        fifo_scoreboard scb;
        
        // remember previous data out
        // want to retain data out on no-read cycle 
    
        bit [WIDTH - 1:0] fifo_model [DEPTH];
        localparam int PTR_WIDTH = $clog2(DEPTH);
        bit [PTR_WIDTH - 1:0] rd_ptr;
        bit [PTR_WIDTH - 1:0] wr_ptr;
        bit [WIDTH-1:0] model_data_out;
    
        function new(fifo_scoreboard scb);
            this.scb = scb;
        endfunction
        
        function void generateExpected(fifo_txn_in tx_in);
        
            fifo_txn_out tx_exp = new();

            bit [PTR_WIDTH-1:0] next_wr_ptr;
            bit empty;
            bit full;
    
            next_wr_ptr = wr_ptr + 1'b1;
    
            // Current flags
            empty = (rd_ptr == wr_ptr);
            full = (next_wr_ptr == rd_ptr);
    
            // Read
            if (tx_in.rd_en && !empty) begin
                model_data_out = fifo_model[rd_ptr];
                rd_ptr++;
            end
    
            // Write
            if (tx_in.wr_en && (!full || tx_in.rd_en)) begin
                fifo_model[wr_ptr] = tx_in.wr_data;
                wr_ptr++;
            end
    
            // Expected output
            tx_exp.rd_data = model_data_out;
    
            // Updated flags
            next_wr_ptr = wr_ptr + 1'b1;
    
            tx_exp.empty_flag = (rd_ptr == wr_ptr);
            tx_exp.full_flag = (next_wr_ptr == rd_ptr);
    
            scb.pushExpected(tx_exp);
                    
        endfunction
        
    endclass
    
    class fifo_driver;

        virtual fifo_if vif;
        fifo_ref_model grm;
        
        function new(virtual fifo_if vif, fifo_ref_model grm);
            this.vif = vif;
            this.grm = grm;
        endfunction
        
        task send (fifo_txn_in tx);
            vif.send(tx.rd_en, tx.wr_en, tx.wr_data);
            grm.generateExpected(tx);
            
            // print input transactions
            $display("RD_EN: %d, WR_EN: %d, WR_DATA: %d", tx.rd_en, tx.wr_en, tx.wr_data);
        endtask
        
        task run(int n);
        
            repeat (n) begin
            
                fifo_txn_in tx = new();
                tx.randomize();
                send(tx);
                
                // print input transactions
                $display("RD_EN: %d, WR_EN: %d, WR_DATA: %d", tx.rd_en, tx.wr_en, tx.wr_data);
            
            end
        
        endtask
    
    endclass
    
    class fifo_monitor;
        
        virtual fifo_if vif;
        fifo_scoreboard scb;
        
        function new(virtual fifo_if vif, fifo_scoreboard scb);
            this.vif = vif;
            this.scb = scb;
        endfunction  
        
        task capture(fifo_txn_out tx);
        
            vif.capture(tx.empty_flag, tx.full_flag, tx.rd_data);
            scb.pushActual(tx);
        
        endtask
        
        task run(int n);
            
            repeat (n) begin
            
                fifo_txn_out tx = new();
                capture(tx);
            
            end

        endtask
    
    endclass
    
    class fifo_coverage;
    
        virtual fifo_if vif;
        
        
        covergroup fifo_cg with function sample();
        
            cp_rd_val: coverpoint vif.rd_en {
            bins idle = {0};
            bins read = {1};
            }
        
            cp_wr_val: coverpoint vif.wr_en {
                bins idle  = {0};
                bins write = {1};
            }
        
            cx_rd_wr: cross cp_rd_val, cp_wr_val {
                bins simultaneous = binsof(cp_rd_val.read) && binsof(cp_wr_val.write);
                bins read_only    = binsof(cp_rd_val.read) && binsof(cp_wr_val.idle);
                bins write_only   = binsof(cp_rd_val.idle) && binsof(cp_wr_val.write);
                bins idle_both    = binsof(cp_rd_val.idle) && binsof(cp_wr_val.idle);
            }
    
            cp_renable: coverpoint vif.rd_en {
                bins idle_to_idle = (0 => 0);
                bins idle_to_read = (0 => 1);
                bins back_to_back = (1 => 1);
                bins read_to_idle = (1 => 0);
            }
    
            cp_wenable: coverpoint vif.wr_en {
                bins idle_to_idle = (0 => 0);
                bins idle_to_write = (0 => 1);
                bins back_to_back = (1 => 1);
                bins write_to_idle = (1 => 0);
            }
            
            cp_wr_when_full: coverpoint (vif.wr_en && vif.full) {
                bins hit = {1};
            }

            cp_wr_when_empty: coverpoint (vif.wr_en && vif.empty) {
                bins hit = {1};
            }

            cp_rd_when_full: coverpoint (vif.rd_en && vif.full) {
                bins hit = {1};
            }

            cp_rd_when_empty: coverpoint (vif.rd_en && vif.empty) {
                bins hit = {1};
            }
            
            cp_opcodes: coverpoint vif.data_in[63:60] {
                bins pixel = {4'b0001};
                bins line = {4'b0010};
                bins rect = {4'b0100};
            }
            
            
        endgroup
        
        function new(virtual fifo_if vif);
        
            this.vif = vif;
            fifo_cg = new();
        
        endfunction
        
        task sample;
        
            fifo_cg.sample();
        
        endtask
        
        function void print_coverage;
        
            $display("FIFO Functional Coverage: %0.2f%%", fifo_cg.get_coverage());
        
        endfunction
    
    endclass

endpackage