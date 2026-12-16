
import fifo_tb_pkg::*;

module fifo_tb;


    logic clk, rst;
    
    int counter;
    
    fifo_if #( .WIDTH(64), .DEPTH(8) ) vif(clk);
    
    fifo #( .WIDTH(64), .DEPTH(8) ) dut (
        .clk(clk),
        .rst(rst),
        .rd_en(vif.rd_en),
        .wr_en(vif.wr_en),
        .data_in(vif.data_in),
        .empty(vif.empty),
        .full(vif.full),
        .data_out(vif.data_out)
    );
    
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    fifo_scoreboard scb;
    fifo_ref_model grm;
    fifo_driver drv;
    fifo_monitor mon;
    fifo_coverage fcg;
    
    //fifo_txn_in tx_in;
    fifo_txn_in_small tx_in;
    fifo_txn_out tx_out;
    
    int result;
    
    always @(posedge clk) counter <= counter + 1;
        
    initial begin
        
        // initialize and connect the components
        scb = new();
        grm = new(scb);
        drv = new(vif, grm);
        mon = new(vif, scb);
        fcg = new(vif);
        
        // reset sequence
        wait (counter == 0) rst = 1'b0;
        wait (counter == 1) rst = 1'b1;
        wait (counter == 2) rst = 1'b0;
        
        // start driving transactions
        // use send_command instead of run for clean coverage collection
        wait (counter == 3);
        
        repeat (500) begin
        
            tx_in = new();
            tx_out = new();
            
            assert(tx_in.randomize());
            
            drv.send(tx_in);
            
            mon.capture(tx_out);
            
            fcg.sample();
        
        end
        
        result = scb.check();
        
        if (result == 0) $display ("TEST PASSED");
        else $display ("TEST FAILED"); 
        
        // print coverage results
        fcg.print_coverage();
        
        $finish;
    
    end
    


endmodule