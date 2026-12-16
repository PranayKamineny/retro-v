`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/28/2026 06:29:29 PM
// Design Name: 
// Module Name: frame_buffer_axi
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


module frame_buffer_axi(
    // AXI-Lite interface
    input logic ACLK,
    input logic ARESETN,
    
    input logic [31:0] AWADDR,
    input logic AWVALID,
    output logic AWREADY,
    
    input logic [31:0] WDATA,
    input logic [3:0] WSTRB,
    input logic WVALID,
    output logic WREADY,
    
    output logic BVALID,
    input logic BREADY,
    
    input logic [31:0] ARADDR,
    input logic ARVALID,
    output logic ARREADY,
    
    output logic [31:0] RDATA,
    output logic RVALID,
    input logic RREADY,
    output logic RRESP,
    
    // VGA controller interface
    input logic clk_rd,
    input logic [8:0] rd_x,
    input logic [7:0] rd_y,
    output logic [7:0] rd_color
    );
    
    (* ram_style = "block" *)
    logic [7:0] fb [76800];
    
    logic [16:0] rd_addr;
    
    logic [16:0] wr_addr;
    logic [7:0] wr_data;
    logic wr_en;
    
    // latch AXI data and address separately
    logic aw_seen, w_seen;
    logic [31:0] awaddr_reg, wdata_reg;
    
    // initialize framebuffer to all zero
    initial for (int i = 0; i < 76800; i++) fb[i] = 8'h00;
    
    // compute read address
    // addr = (320 * y) + x, using shifts to avoid inferring hardware multiplier    
    assign rd_addr = (rd_y << 8) + (rd_y << 6) + rd_x;
    
    // VGA read path
    always_ff @(posedge clk_rd) begin
        rd_color <= fb[rd_addr];
    end
    
    // AXI-Lite write path
    always_ff @(posedge ACLK) begin
        if (!ARESETN) begin
            AWREADY <= 1'b0;
            WREADY  <= 1'b0;
            BVALID  <= 1'b0;
            wr_en   <= 1'b0;
            aw_seen <= 1'b0;
            w_seen <= 1'b0;
            awaddr_reg <= 32'h00000000;
            wdata_reg <= 32'h00000000;
        end else begin
        
            // accept address
            if (AWVALID && !aw_seen) begin
                AWREADY <= 1'b1;
                aw_seen <= 1'b1;
                awaddr_reg <= AWADDR;
            end else begin
                AWREADY <= 1'b0;
            end
            
            // accept data
            if (WVALID && !w_seen) begin
                WREADY <= 1'b1;
                w_seen <= 1'b1;
                wdata_reg <= WDATA;
            end else begin
                WREADY <= 1'b0;
            end
            
            
            // perform write when both received
            if (aw_seen && w_seen && !BVALID) begin
                wr_addr <= awaddr_reg[18:2];
                wr_data <= wdata_reg[7:0];
                wr_en <= 1'b1;
                BVALID <= 1'b1;
            end else begin
                wr_en <= 1'b0;
            end
            
            // complete transaction
            if (BVALID && BREADY) begin
                BVALID <= 1'b0;
                aw_seen <= 1'b0;
                w_seen <= 1'b0;
            end
            
        end
    end
    
    always_ff @(posedge ACLK) begin
        if (wr_en) fb[wr_addr] <= wr_data;
    end
    
    // CPU read path (add later maybe)
    /*
    always_ff @(posedge ACLK) begin
        if (!ARESETN) begin
            ARREADY <= 0;
            RVALID  <= 0;
        end else begin
            if (ARVALID && !RVALID) begin
                ARREADY <= 1;
                RVALID  <= 1;
    
                RDATA <= {24'b0, fb[ARADDR[18:2]]};
            end else begin
                ARREADY <= 0;
    
                if (RREADY)
                    RVALID <= 0;
            end
        end
    end
    */
    
    // CPU read path
    assign ARREADY = !RVALID;   // ready whenever no response is pending
    
    wire in_range = (ARADDR[18:2] < 76800);

    always_ff @(posedge ACLK) begin
        if (!ARESETN) begin
            RVALID <= 1'b0;
            RDATA  <= '0;
            RRESP  <= 2'b00;
        end else begin
            if (ARVALID && ARREADY) begin          // AR handshake
                RDATA  <= {24'b0, fb[ARADDR[18:2]]};
                RRESP  <= in_range ? 2'b00 : 2'b10;   // SLVERR on out-of-range, OKAY on in-range
                RVALID <= 1'b1;
            end else if (RVALID && RREADY) begin   // R handshake
                RVALID <= 1'b0;
            end
        end
    end
    
endmodule