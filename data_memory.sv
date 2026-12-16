`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/28/2026 07:36:35 PM
// Design Name: 
// Module Name: data_memory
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
`define MEM_SIZE 1024

module data_memory(
    input logic clk,
    input logic rst,
    input logic [31:0] addr,
    input logic [31:0] wdata,
    input logic [2:0] funct3,
    input logic wenable,
    output logic [31:0] rdata
    );
    
    (* ram_style = "block" *)
    logic [31:0] ram [`MEM_SIZE];

    logic [31:0] raw;
    logic [3:0]  we;
    logic [31:0] din;
    logic [2:0]  funct3_r;
    logic [1:0]  byte_off_r;

    // write enable by byte and generate data
    always_comb begin
        we  = 4'b0000;
        din = wdata;
        if (wenable) begin
            unique case (funct3)
                3'b000: begin
                    we  = 4'b0001 << addr[1:0];
                    din = {4{wdata[7:0]}};
                end
                3'b001: begin
                    we  = addr[1] ? 4'b1100 : 4'b0011;
                    din = {2{wdata[15:0]}};
                end
                3'b010: begin
                    we  = 4'b1111;
                    din = wdata;
                end
                default: begin
                    we  = 4'b0000;
                    din = wdata;
                end
            endcase
        end
    end

    // write
    always_ff @(posedge clk) begin
        if (wenable && addr[31:2] < `MEM_SIZE)
            for (int i = 0; i < 4; i++)
                if (we[i]) ram[addr[31:2]][8*i +: 8] <= din[8*i +: 8];
    end

    // read and register
    always_ff @(posedge clk) begin
        if (addr[31:2] < `MEM_SIZE) raw <= ram[addr[31:2]];
        else                        raw <= 32'b0;

        funct3_r   <= funct3;
        byte_off_r <= addr[1:0];
    end

    // load decode
    always_comb begin
        unique case (funct3_r)
            3'b000: begin
                case (byte_off_r)
                    2'b00: rdata = {{24{raw[7]}},  raw[7:0]  };
                    2'b01: rdata = {{24{raw[15]}}, raw[15:8] };
                    2'b10: rdata = {{24{raw[23]}}, raw[23:16]};
                    2'b11: rdata = {{24{raw[31]}}, raw[31:24]};
                endcase
            end
            3'b001: begin
                if (byte_off_r[1]) rdata = {{16{raw[31]}}, raw[31:16]};
                else               rdata = {{16{raw[15]}}, raw[15:0] };
            end
            3'b010: rdata = raw;
            3'b100: begin
                case (byte_off_r)
                    2'b00: rdata = {24'b0, raw[7:0]  };
                    2'b01: rdata = {24'b0, raw[15:8] };
                    2'b10: rdata = {24'b0, raw[23:16]};
                    2'b11: rdata = {24'b0, raw[31:24]};
                endcase
            end
            3'b101: begin
                if (byte_off_r[1]) rdata = {16'b0, raw[31:16]};
                else               rdata = {16'b0, raw[15:0] };
            end
            default: rdata = 32'b0;
        endcase
    end
    
    // initialize RAM to all 0
    initial foreach (ram[i]) ram[i] = '0;    
        
endmodule
