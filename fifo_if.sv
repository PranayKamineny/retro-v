
interface fifo_if #(parameter WIDTH = 64, parameter DEPTH = 8) (input logic clk);

    logic rd_en;
    logic wr_en;
    logic [WIDTH-1:0] data_in;
    
    logic empty;
    logic full;
    logic [WIDTH-1:0] data_out;
    
    
    // bus functional model
    
    task send (logic rd_enable, logic wr_enable, logic [WIDTH-1:0] wr_data);
        
        @(negedge clk);
        rd_en <= rd_enable;
        wr_en <= wr_enable;
        data_in <= wr_data;
        
    endtask
    
    task capture (output logic empty_flag, output logic full_flag, output logic [WIDTH-1:0] rd_data);
    
        // use blocking assignments to capture immediately 
        @(posedge clk);
        #1;
        empty_flag = empty;
        full_flag = full;
        rd_data = data_out;
    
    endtask
    


endinterface