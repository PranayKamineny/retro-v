`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/28/2026 06:20:45 PM
// Design Name: 
// Module Name: cpu_fb_axi_tb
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


module cpu_fb_axi_tb(
    input logic clk, // 100MHz board clock
    input logic btnC, // center button for reset
    
    // VGA device interface
    output logic hsync,
    output logic vsync,
    output logic [3:0] vga_r,
    output logic [3:0] vga_g,
    output logic [3:0] vga_b
    );
    
    logic clk_25MHz, rst_25MHz;
    logic [1:0] clk_div = 2'b00;
    logic rst, rst_n_25MHz;
    
    logic [8:0] vc_x;
    logic [7:0] vc_y;
    logic [7:0] fb_color;
    
    // convert 100MHz clk to clk_25MHz
    always_ff @(posedge clk or posedge rst) begin
        if (rst) clk_div <= 0;
        else clk_div <= clk_div + 1;
    end
    assign clk_25MHz = clk_div[1];
    
    assign rst = btnC;
    always @(posedge clk_25MHz) rst_25MHz <= rst;
    assign rst_n_25MHz = ~rst_25MHz;
    
    logic [31:0] imem_addr, imem_rdata;
    logic [31:0] dmem_addr, dmem_wdata;
    
    logic [2:0] dmem_funct3;
    logic dmem_wenable;
    logic [31:0] dmem_rdata;
    
    logic [31:0] proc_addr_out, proc_wdata_out;
    logic [2:0] proc_funct3_out;
    logic proc_wenable_out;
    
    logic [31:0] fb_axi_addr, fb_axi_wdata;
    logic [2:0] fb_axi_funct3;
    logic fb_axi_wenable;
    
    // AXI-Lite signals
    logic [31:0] axi_awaddr;
    logic axi_awvalid;
    logic axi_awready;

    logic [31:0] axi_wdata;
    logic [3:0] axi_wstrb;
    logic axi_wvalid;
    logic axi_wready;

    logic axi_bvalid;
    logic axi_bready;
    
    logic axi_free;
    
    initial begin
        // initialize signals to prevent Xs
        
        proc_addr_out = 32'h0000_0000;
        proc_wdata_out = 32'h0000_0000;
        proc_funct3_out = 3'b000;
        proc_wenable_out = 1'b0;
        
        axi_awaddr = 32'h0000_0000;
        axi_awvalid = 1'b0;
        axi_awready = 1'b0;
    
        axi_wdata = 32'h0000_0000;
        axi_wstrb = 4'b0000;
        axi_wvalid = 1'b0;
        axi_wready = 1'b0;
    
        axi_bvalid = 1'b0;
        axi_bready = 1'b0;
                
    end
    
    
    proc p1 (
        .clk(clk_25MHz),
        .rst(rst_25MHz),
        
        // instruction memory interface
        .imem_addr(imem_addr),
        .imem_rdata(imem_rdata),
        
        // data memory interface
        .dmem_addr(proc_addr_out),
        .dmem_wdata(proc_wdata_out),
        .dmem_funct3(proc_funct3_out),
        .dmem_wenable(proc_wenable_out),
        .dmem_rdata(dmem_rdata),
        .axi_free(axi_free)
    );
    
    // address routing switch
    // route addresses less than 0x4000_0000 to data memory
    // route addresses higher than or equal to 0x4000_0000 to AXI framebuffer
    
    always_comb begin
        if (proc_addr_out < 32'h4000_0000) begin
            dmem_addr = proc_addr_out;
            dmem_wdata = proc_wdata_out;
            dmem_funct3 = proc_funct3_out;
            dmem_wenable = proc_wenable_out;
            
            fb_axi_addr = 32'h4000_0000;
            fb_axi_wdata = 32'h0000_0000;
            fb_axi_funct3 = 3'b000;
            fb_axi_wenable = 1'b0;
        end else begin
            fb_axi_addr = proc_addr_out;
            fb_axi_wdata = proc_wdata_out;
            fb_axi_funct3 = proc_funct3_out;
            fb_axi_wenable = proc_wenable_out;
            
            dmem_addr = 32'h0000_0000;
            dmem_wdata = 32'h0000_0000;
            dmem_funct3 = 3'b000;
            dmem_wenable = 1'b0;
        end
    end
    
    axi_master_wrapper amw1 (
        .clk(clk_25MHz),
        .rst(rst_25MHz),
        
        // CPU address routing switch interface
        .addr(fb_axi_addr),
        .wdata(fb_axi_wdata),
        .funct3(fb_axi_funct3),
        .wenable(fb_axi_wenable),
        .axi_free(axi_free),
        
        // AXI-Lite master interface
        
        // write address channel
        .m_axi_awaddr(axi_awaddr),
        .m_axi_awvalid(axi_awvalid),
        .m_axi_awready(axi_awready),

        // write data channel
        .m_axi_wdata(axi_wdata),
        .m_axi_wstrb(axi_wstrb),
        .m_axi_wvalid(axi_wvalid),
        .m_axi_wready(axi_wready),
    
        // write response channel
        .m_axi_bvalid(axi_bvalid),
        .m_axi_bready(axi_bready)
    );
        
    
    irom instr_mem (
        .addr(imem_addr),
        .rdata(imem_rdata)
    );
    
    data_memory data_mem (
        .clk(clk_25MHz),
        .rst(rst_25MHz),
        .addr(dmem_addr),
        .wdata(dmem_wdata),
        .funct3(dmem_funct3),
        .wenable(dmem_wenable),
        .rdata(dmem_rdata)
    );    
    
    frame_buffer_axi fba1 (
        // AXI-Lite interface
        .ACLK(clk_25MHz),
        .ARESETN(rst_n_25MHz),
        
        .AWADDR(axi_awaddr),
        .AWVALID(axi_awvalid),
        .AWREADY(axi_awready),
        
        .WDATA(axi_wdata),
        .WSTRB(axi_wstrb),
        .WVALID(axi_wvalid),
        .WREADY(axi_wready),
        
        .BVALID(axi_bvalid),
        .BREADY(axi_bready),
        
        // VGA controller interface
        .clk_rd(clk_25MHz),
        .rd_x(vc_x),
        .rd_y(vc_y),
        .rd_color(fb_color)
    );
    
    vga_controller vc1 (
        .clk(clk_25MHz),
        .rst(rst_25MHz),
        
        // framebuffer interface
        .rd_color(fb_color),
        .rd_x(vc_x),
        .rd_y(vc_y),
        
        // VGA device interface
        .hsync(hsync),
        .vsync(vsync),
        .vga_r(vga_r),
        .vga_g(vga_g),
        .vga_b(vga_b)
    );
    
    
endmodule
