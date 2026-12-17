`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/13/2026 07:30:04 PM
// Design Name: 
// Module Name: cpu_gpu_sim_top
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


module cpu_gpu_sim_top;

    logic clk = 1'b0;
    logic rst = 1'b0;
    int counter = 0;
    
    logic hsync;
    logic vsync;
    logic [3:0] vga_r;
    logic [3:0] vga_g;
    logic [3:0] vga_b;
    
    logic [8:0] vc_x;
    logic [7:0] vc_y;
    logic [7:0] fb_color;
    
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
    logic axi_resetn;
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
    
    // GPU signals
    logic cmd_ready;
    logic [63:0] gpu_command;
    logic fifo_wr_en;
    logic fifo_full;
    
    // framebuffer signals
    logic fb_wr_en;
    logic [8:0] fb_wr_x;
    logic [7:0] fb_wr_y;
    logic [7:0] fb_wr_color;
    
    // VGA controller signals
    logic hsync;
    logic vsync;
    logic [3:0] vga_r;
    logic [3:0] vga_g;
    logic [3:0] vga_b;
    logic [8:0] vc_x;
    logic [7:0] vc_y;
    logic [7:0] fb_color;
    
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
        
        fifo_full = 1'b0;
                
    end
    
    assign axi_resetn = ~rst;
    
    proc p1 (
        .clk(clk),
        .rst(rst),
        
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
        .clk(clk),
        .rst(rst),
        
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
        .m_axi_bready(axi_bready),
        
        .cmd_ready(cmd_ready)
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
    
    /*
    cmd_interface_axi cmd_if (
        // AXI-Lite Interface
        .ACLK(clk),
        .ARESETN(axi_resetn),
        
        // address channel
        .AWADDR(axi_awaddr),
        .AWVALID(axi_awvalid),
        .AWREADY(axi_awready),
        
        // data channel
        .WDATA(axi_wdata),
        .WSTRB(axi_wstrb),
        .WVALID(axi_wvalid),
        .WREADY(axi_wready),
        
        // response channel
        .BVALID(axi_bvalid),
        .BREADY(axi_bready),
        
        // GPU ready channel
        .cmd_ready(cmd_ready),
        
        // command FIFO interface
        .gpu_command(gpu_command),
        .fifo_wr_en(fifo_wr_en),
        .fifo_full(fifo_full)
    
    );
    */
    
    graphics_accelerator gfx_accel (
        // AXI command interface interface
        .ACLK(clk),
        .ARESETN(axi_resetn),
        
        // address channel
        .AWADDR(axi_awaddr),
        .AWVALID(axi_awvalid),
        .AWREADY(axi_awready),
        
        // data channel
        .WDATA(axi_wdata),
        .WSTRB(axi_wstrb),
        .WVALID(axi_wvalid),
        .WREADY(axi_wready),
        
        // response channel
        .BVALID(axi_bvalid),
        .BREADY(axi_bready),
        
        .cmd_ready(cmd_ready),
        
        // framebuffer interface
        .wr_en(fb_wr_en),
        .wr_x(fb_wr_x),
        .wr_y(fb_wr_y),
        .wr_color(fb_wr_color)
    
    );
    
    frame_buffer fb1 (
     // graphics engine interface
    .clk_wr(clk),
    .rst(rst),
    .wr_enable(fb_wr_en),
    .wr_x(fb_wr_x),
    .wr_y(fb_wr_y),
    .wr_color(fb_wr_color),
    
    
    // VGA controller interface
    .clk_rd(clk),
    .rd_x(vc_x),
    .rd_y(vc_y),
    .rd_color(fb_color)

    );
    
    vga_controller vc1 (
        .clk(clk),
        .rst(rst),
        .rd_color(fb_color),
        .rd_x(vc_x),
        .rd_y(vc_y),
        .hsync(hsync),
        .vsync(vsync),
        .vga_r(vga_r),
        .vga_g(vga_g),
        .vga_b(vga_b)
    );
    
    initial begin
        forever #5 clk = ~clk;
    end
    
    always @(posedge clk) begin
    
        if (counter == 0) rst <= 1;
        
        else if (counter == 10) rst <= 0;
        
        else if (counter == 2000) rst <= 1;
        
        else if (counter == 2002) rst <= 0;
        
        else if (counter == 4000) $finish;
        
        counter <= counter + 1;
    
    end

endmodule
