`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/24/2026 07:03:34 PM
// Design Name: 
// Module Name: irom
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

module irom(
    input logic [31:0] addr,
    output logic [31:0] rdata
    );
    
    logic [31:0] rom [`MEM_SIZE];
    
    // load instructions to memory
    initial begin
    
        // initialize with nops
        for (int i = 0; i < `MEM_SIZE; i++) rom[i] = 32'h00000013;
        
        // load actual program below
        
        // fibonacci calculator
        /*
        rom[0] = 32'h00a00513;
        rom[1] = 32'h00000413;
        rom[2] = 32'h00042023;
        rom[3] = 32'h00440413;
        rom[4] = 32'h00100313;
        rom[5] = 32'h00642023;
        rom[6] = 32'h00440413;
        rom[7] = 32'h00000293;
        rom[8] = 32'h00200393;
        rom[9] = 32'h00628e33;
        rom[10] = 32'h01c42023;
        rom[11] = 32'h00440413;
        rom[12] = 32'h00030293;
        rom[13] = 32'h000e0313;
        rom[14] = 32'h00138393;
        rom[15] = 32'hfea3c4e3;
        rom[16] = 32'hffffffff;
        */
        
        // load-store test
        /*
        rom[0] = 32'h112230b7; // lui x1, 0x11223
        rom[1] = 32'h34408093; // addi x1, x1, 0x344
        rom[2] = 32'h88776137; // lui x2, 0x88776
        rom[3] = 32'h65510113; // addi x2, x2, 0x655
        rom[4] = 32'h00102023; // sw x1, 0(x0)
        rom[5] = 32'h00202223; // sw x2, 4(x0)
        rom[6] = 32'h00002183; // lw x3, 0(x0)
        rom[7] = 32'h00302423; // sw x3, 8(x0)
        rom[8] = 32'h00000183;
        rom[9] = 32'h00302623;
        rom[10] = 32'h00100183;
        rom[11] = 32'h00302823;
        rom[12] = 32'h00200183;
        rom[13] = 32'h00302a23;
        rom[14] = 32'h00300183;
        rom[15] = 32'h00302c23;
        rom[16] = 32'h00201183;
        rom[17] = 32'h00302e23;
        rom[18] = 32'h00001183;
        rom[19] = 32'h02302023;
        rom[20] = 32'hffffffff;
        */
        
        // basic framebuffer test
        // draw red pixel in top left
        /*
        rom[0] = 32'h40000f37; // lui x30, 4000_0000
        rom[1] = 32'h0e000093; // addi x1, x0, e0
        rom[2] = 32'h001f2023; // sw x1, 0(x30)
        */
        
        // full screen one color
        /*
        rom[0] = 32'h40000f37; // lui x30, 4000_0000
        rom[1] = 32'h01f00093; // addi x1, x0, 1f
        rom[2] = 32'h00012137; // lui x2, 0001_2000
        rom[3] = 32'h60010113; // addi x2, x2, 600
        rom[4] = 32'h60010113; // addi x2, x2, 600 (adds to 12c00, need 2 steps to prevent sign ext problem)
        rom[5] = 32'h00018193; // addi x3, x0, 0
        rom[6] = 32'h001f2023; // sw x1, 0(x30)
        rom[7] = 32'h004f0f13; // addi x30, x30, 4
        rom[8] = 32'h00118193; // addi x3, x3, 1
        rom[9] = 32'hfe21cae3; // blt x3, x2, -12
        rom[10] = 32'hffffffff; // halt
        */
        
        // send GPU command back to back test
        /*
        rom[0] = 32'h40000f37; // lui x30, 4000_0000
        rom[1] = 32'h00a00093; // addi x1, x0, 10
        rom[2] = 32'h15500113; // addi x2, x0, 341
        rom[3] = 32'h0aa00193; // addi x3, x0, 170
        rom[4] = 32'h00100213; // addi x4, x0, 1
        rom[5] = 32'h001f2023; // sw x1, 0(x30)
        rom[6] = 32'h002f2223; // sw x2, 4(x30)
        rom[7] = 32'h003f2423; // sw x3, 8(x30)
        rom[8] = 32'h002f2623; // sw x2, 12(x30)
        rom[9] = 32'h003f2823; // sw x3, 16(x30)
        rom[10] = 32'h002f2a23; // sw x2, 20(x30)
        rom[11] = 32'h003f2c23; // sw x3, 24(x30)
        rom[12] = 32'h003f2e23; // sw x3, 28(x30)
        rom[13] = 32'h024f2023; // sw x4, 32(x30)
        
        rom[14] = 32'h00a00093; // addi x1, x0, 10
        rom[15] = 32'h00000113; // addi x2, x0, 0
        rom[16] = 32'h00000193; // addi x3, x0, 0
        rom[17] = 32'h00100213; // addi x4, x0, 1
        rom[18] = 32'h001f2023; // sw x1, 0(x30)
        rom[19] = 32'h002f2223; // sw x2, 4(x30)
        rom[20] = 32'h003f2423; // sw x3, 8(x30)
        rom[21] = 32'h024f2023; // sw x4, 32(x30)
        rom[22] = 32'hffffffff; // halt
        */
        
        // GPU write pixel test
        /*
        // xAA color at (85, 170)
        rom[0] = 32'h40000f37; // lui x30, 4000_0000
        rom[1] = 32'h00100093; // addi x1, x0, 1
        rom[2] = 32'h05500113; // addi x2, x0, 85
        rom[3] = 32'h0aa00193; // addi x3, x0, 170
        rom[4] = 32'h00100213; // addi x4, x0, 1
        
        rom[5] = 32'h001f2023; // sw x1, 0(x30)
        rom[6] = 32'h002f2223; // sw x2, 4(x30)
        rom[7] = 32'h003f2423; // sw x3, 8(x30)
        rom[8] = 32'h002f2623; // sw x2, 12(x30)
        rom[9] = 32'h003f2823; // sw x3, 16(x30)
        rom[10] = 32'h002f2a23; // sw x2, 20(x30)
        rom[11] = 32'h003f2c23; // sw x3, 24(x30)
        rom[12] = 32'h003f2e23; // sw x3, 28(x30)
        rom[13] = 32'h024f2023; // sw x4, 32(x30)
        
        // x1C color at (96,28)
        rom[14] = 32'h00100093; // addi x1, x0, 1
        rom[15] = 32'h06000113; // addi x2, x0, 96
        rom[16] = 32'h01c00193; // addi x3, x0, 28 (green color x1c)
        rom[17] = 32'h00100213; // addi x4, x0, 1
        
        rom[18] = 32'h001f2023; // sw x1, 0(x30)
        rom[19] = 32'h002f2223; // sw x2, 4(x30)
        rom[20] = 32'h003f2423; // sw x3, 8(x30)
        rom[21] = 32'h003f2e23; // sw x3, 28(x30)
        rom[22] = 32'h024f2023; // sw x4, 32(x30)
        rom[23] = 32'hffffffff; // halt
        */
        // GPU draw line test
        /*
        rom[0] = 32'h40000f37; // lui x30, 4000_0000
        rom[1] = 32'h00200093; // addi x1, x0, 2, opcode
        rom[2] = 32'h05500113; // addi x2, x0, 85, x0
        rom[3] = 32'h0aa00193; // addi x3, x0, 170, y0
        rom[4] = 32'h00100213; // addi x4, x0, 1, start bit
        rom[5] = 32'h0d400293; // addi x5, x0, 212, x1
        rom[6] = 32'h00a00313; // addi x6, x0, 10, y1
        rom[7] = 32'h0aa00393; // addi x7, x0, aa, color
        
        // xAA color line from (85,170) to (212, 10)
        rom[8] = 32'h001f2023; // sw x1, 0(x30)
        rom[9] = 32'h002f2223; // sw x2, 4(x30)
        rom[10] = 32'h003f2423; // sw x3, 8(x30)
        rom[11] = 32'h005f2623; // sw x5, 12(x30)
        rom[12] = 32'h006f2823; // sw x6, 16(x30)
        rom[13] = 32'h002f2a23; // sw x2, 20(x30)
        rom[14] = 32'h003f2c23; // sw x3, 24(x30)
        rom[15] = 32'h007f2e23; // sw x7, 28(x30)
        rom[16] = 32'h024f2023; // sw x4, 32(x30)
        
        rom[17] = 32'h06000113; // addi x2, x0, 96
        rom[18] = 32'h01c00193; // addi x3, x0, 28, y0
        rom[19] = 32'h01200393;// addi x7, x0, 18, color
        
        // x12 color line from (96,28) to (212,10)
        rom[20] = 32'h002f2223; // sw x2, 4(x30)
        rom[21] = 32'h003f2423; // sw x3, 8(x30)
        rom[22] = 32'h007f2e23; // sw x7, 28(x30)
        rom[23] = 32'h024f2023; // sw x4, 32(x30) 
              
        rom[24] = 32'hffffffff; // halt
        */
        
        // GPU draw rectangle test
        /*
        rom[0] = 32'h40000f37; // lui x30, 4000_0000
        rom[1] = 32'h00400093; // addi x1, x0, 4, opcode
        rom[2] = 32'h05500113; // addi x2, x0, 85, x0
        rom[3] = 32'h0aa00193; // addi x3, x0, 170, y0
        rom[4] = 32'h00100213; // addi x4, x0, 1, start bit
        rom[5] = 32'h0d400293; // addi x5, x0, 212, x1
        rom[6] = 32'h00a00313; // addi x6, x0, 10, y1
        rom[7] = 32'h0aa00393; // addi x7, x0, aa, color
        
        // xAA color line from (85,170) to (212, 10)
        rom[8] = 32'h001f2023; // sw x1, 0(x30)
        rom[9] = 32'h002f2223; // sw x2, 4(x30)
        rom[10] = 32'h003f2423; // sw x3, 8(x30)
        rom[11] = 32'h005f2623; // sw x5, 12(x30)
        rom[12] = 32'h006f2823; // sw x6, 16(x30)
        rom[13] = 32'h002f2a23; // sw x2, 20(x30)
        rom[14] = 32'h003f2c23; // sw x3, 24(x30)
        rom[15] = 32'h007f2e23; // sw x7, 28(x30)
        rom[16] = 32'h024f2023; // sw x4, 32(x30)
        
        rom[17] = 32'h06000113; // addi x2, x0, 96
        rom[18] = 32'h01c00193; // addi x3, x0, 28, y0
        rom[19] = 32'h01200393;// addi x7, x0, 18, color
        
        // x12 color line from (96,28) to (212,10)
        rom[20] = 32'h002f2223; // sw x2, 4(x30)
        rom[21] = 32'h003f2423; // sw x3, 8(x30)
        rom[22] = 32'h007f2e23; // sw x7, 28(x30)
        rom[23] = 32'h024f2023; // sw x4, 32(x30) 
              
        rom[24] = 32'hffffffff; // halt
        */
        
        /*
        // GPU function test
        
        // set function arguments through mapped registers
        
        // first rectangle
        rom[0] = 32'h34c00f93; // addi x31, x0, 844, function end address
        rom[1] = 32'h00400a13; // addi x20, x0, 4
        rom[2] = 32'h01900a93; // addi x21, x0, 25
        rom[3] = 32'h06400b13; // addi x22, x0, 100
        rom[4] = 32'h05000b93; // addi x23, x0, 80
        rom[5] = 32'h0f000c13; // addi x24, x0, 240
        rom[6] = 32'h01c00d93; // addi x27, x0, 28
        rom[7] = 32'h00100e13; // addi x28, x0, 1
        rom[8] = 32'hfd4f8ee7; // jalr x29, x31, -44, call function
        
        // second rectangle
        rom[9] = 32'h0d200a93; // addi x21, x0, 210
        rom[10] = 32'h09600b13; // addi x22, x0, 150
        rom[11] = 32'h04b00b93; // addi x23, x0, 75
        rom[12] = 32'h01a00c13; // addi x24, x0, 26
        rom[13] = 32'h0a100d93; // addi x27, x0, a1
        rom[14] = 32'hfd4f8ee7; // jalr x29, x31, -44, call function
        
        // third rectangle
        rom[15] = 32'h0e100a93; // addi x21, x0, 225
        rom[16] = 32'h0f000b13; // addi x22, x0, 240
        rom[17] = 32'h12c00b93; // addi x23, x0, 300
        rom[18] = 32'h01a00c13; // addi x24, x0, 26
        rom[19] = 32'h00300d93; // addi x27, x0, 3
        rom[20] = 32'hfd4f8ee7; // jalr x29, x31, -44, call function
        
        // graphics command function definition
        rom[200] = 32'h40000f37; // lui x30, 4000_0000
        rom[201] = 32'h014f2023; // sw x20, 0(x30)
        rom[202] = 32'h015f2223; // sw x21, 4(x30)
        rom[203] = 32'h016f2423; // sw x22, 8(x30)
        rom[204] = 32'h017f2623; // sw x23, 12(x30)
        rom[205] = 32'h018f2823; // sw x24, 16(x30)
        rom[206] = 32'h019f2a23; // sw x25, 20(x30)
        rom[207] = 32'h01af2c23; // sw x26, 24(x30)
        rom[208] = 32'h01bf2e23; // sw x27, 28(x30)
        rom[209] = 32'h03cf2023; // sw x28, 32(x30)
        rom[210] = 32'h000e8fe7; // jalr x31, x29, 0
        */
        
        // Atari Breakout Stage 1 - Static Scene
        
        // draw paddle
        rom[0] = 32'h34c00f93; // addi x31, x0, 844, set function end address
        rom[1] = 32'h00400a13; // addi x20, x0, 4
        rom[2] = 32'h08700a93; // addi x21, x0, 135
        rom[3] = 32'h0e600b13; // addi x22, x0, 230
        rom[4] = 32'h0b900b93; // addi x23, x0, 185
        rom[5] = 32'h0f000c13; // addi x24, x0, 240
        rom[6] = 32'h0ff00d93; // addi x27, x0, ff
        rom[7] = 32'h00100e13; // addi x28, x0, 1
        rom[8] = 32'hfd4f8ee7; // jalr x29, x31, -44, call function
        
        // draw ball
        rom[9] = 32'h06400a93; // addi x21, x0, 100
        rom[10] = 32'h0aa00b13; // addi x22, x0, 170
        rom[11] = 32'h06e00b93; // addi x23, x0, 110
        rom[12] = 32'h0b400c13; // addi x24, x0, 180
        rom[13] = 32'h0ff00d93; // addi x27, x0, ff
        rom[14] = 32'hfd4f8ee7; // jalr x29, x31, -44, call function

        // draw blocks
        rom[15] = 32'h00400a93; // addi x21, x0, 4
        rom[16] = 32'h06400b13; // addi x22, x0, 100
        rom[17] = 32'h02200b93; // addi x23, x0, 34
        rom[18] = 32'h07800c13; // addi x24, x0, 120
        rom[19] = 32'h00300d93; // addi x27, x0, 3
        rom[20] = 32'hfd4f8ee7; // jalr x29, x31, -44, call function
        
        rom[21] = 32'h02600a93; // addi x21, x0, 38
        rom[22] = 32'h06400b13; // addi x22, x0, 100
        rom[23] = 32'h04400b93; // addi x23, x0, 68
        rom[24] = 32'h07800c13; // addi x24, x0, 120
        rom[25] = 32'h0e300d93; // addi x27, x0, e3
        rom[26] = 32'hfd4f8ee7; // jalr x29, x31, -44, call function
        
        rom[27] = 32'h04800a93; // addi x21, x0, 72
        rom[28] = 32'h06400b13; // addi x22, x0, 100
        rom[29] = 32'h06600b93; // addi x23, x0, 102
        rom[30] = 32'h07800c13; // addi x24, x0, 120
        rom[31] = 32'h0e000d93; // addi x27, x0, e0
        rom[32] = 32'hfd4f8ee7; // jalr x29, x31, -44, call function
        
        // skip function definition
        rom[199] = 32'h02000863; // beq x0, x0, 48
        
        // graphics command function definition
        rom[200] = 32'h40000f37; // lui x30, 4000_0000
        rom[201] = 32'h014f2023; // sw x20, 0(x30)
        rom[202] = 32'h015f2223; // sw x21, 4(x30)
        rom[203] = 32'h016f2423; // sw x22, 8(x30)
        rom[204] = 32'h017f2623; // sw x23, 12(x30)
        rom[205] = 32'h018f2823; // sw x24, 16(x30)
        rom[206] = 32'h019f2a23; // sw x25, 20(x30)
        rom[207] = 32'h01af2c23; // sw x26, 24(x30)
        rom[208] = 32'h01bf2e23; // sw x27, 28(x30)
        rom[209] = 32'h03cf2023; // sw x28, 32(x30)
        rom[210] = 32'h000e8fe7; // jalr x31, x29, 0
        
    end
    
    // with 32 bit words, ignore last 2 bits of addr, since it += 4
    assign rdata = (addr[31:2] < `MEM_SIZE) ? rom[addr[31:2]] : 32'h00000013;
    
endmodule