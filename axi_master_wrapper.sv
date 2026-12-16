`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/30/2026 07:31:23 PM
// Design Name: 
// Module Name: axi_master_wrapper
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


module axi_master_wrapper(
    input logic clk,
    input logic rst,
    
    // CPU interface
    input logic [31:0] addr,
    input logic [31:0] wdata,
    input logic [2:0] funct3,
    input logic wenable,
    output logic axi_free,
    
    // AXI-Lite master interface
    output logic [31:0] m_axi_awaddr,
    output logic        m_axi_awvalid,
    input  logic        m_axi_awready,

    output logic [31:0] m_axi_wdata,
    output logic [3:0]  m_axi_wstrb,
    output logic        m_axi_wvalid,
    input  logic        m_axi_wready,

    input  logic        m_axi_bvalid,
    output logic        m_axi_bready,
    
    input logic         cmd_ready
    );
    
    // FSM states
    typedef enum logic [1:0] {
        IDLE,
        ADDR,
        DATA,
        RESP
    } state_t;
    
    state_t state;
    
    // AXI-Lite write
    always_ff @(posedge clk) begin
    
        if (rst) begin
        
            state <= IDLE;    
            m_axi_awvalid <= 1'b0;
            m_axi_wvalid <= 1'b0;
            m_axi_bready <= 1'b0;            
            
        end else begin
        
            case (state)
            
            IDLE: begin
                if (wenable && axi_free) begin
                    m_axi_awaddr <= addr;
                    m_axi_wdata <= wdata;
                    m_axi_awvalid <= 1'b1;
                    m_axi_wvalid <= 1'b1;
                    state <= ADDR;
                end
            end
            
            ADDR: begin
                if (m_axi_awready) m_axi_awvalid <= 1'b0;
                if (m_axi_wready) m_axi_wvalid <= 1'b0;
                if (m_axi_awready && m_axi_wready) begin
                    m_axi_bready <= 1'b1;
                    state <= RESP;
                end
            end
            
            RESP: begin
                if (m_axi_bvalid) begin
                    m_axi_bready <= 1'b0;
                    state <= IDLE;
                end
            end
            
            endcase
        
        end
        
    end
    
    always_comb begin
        case (funct3)
            3'b000: m_axi_wstrb = 4'b0001; // sb
            3'b001: m_axi_wstrb = 4'b0011; // sh
            3'b010: m_axi_wstrb = 4'b1111; // sw
            default: m_axi_wstrb = 4'b0000;
        endcase
    end
    
    // determine if AXI-Lite bus can accept transactions
    assign axi_free = (state == IDLE) && cmd_ready;
    
endmodule
