`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2026 17:04:46
// Design Name: 
// Module Name: imem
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

// ============================================================
//  imem.v  -  Instruction Memory
//  256 x 32-bit (byte-addressed, word-aligned reads)
//  Read-only, combinational output
//
//  Pre-loaded with test program:
//    lw  R1, 10(R2)
//    sw  R1,  5(R3)
//    or  R2, R5, R3
//    or  R1, R6, R7
//    andi R1, R3, 10
// ============================================================

module imem (
    input  wire [31:0] addr,
    output wire [31:0] rdata
);

    reg [7:0] mem [0:1023];

    integer i;
    initial begin
        for (i = 0; i < 1024; i = i+1)
            mem[i] = 8'h00;

        // lw R1, 10(R2)
        // op=100011 rs=00010 rt=00001 imm=0x000A
        // 1000_1100_0100_0001_0000_0000_0000_1010
        mem[0]  = 8'h8C;
        mem[1]  = 8'h41;
        mem[2]  = 8'h00;
        mem[3]  = 8'h0A;

        // sw R1, 5(R3)
        // op=101011 rs=00011 rt=00001 imm=0x0005
        // 1010_1100_0110_0001_0000_0000_0000_0101
        mem[4]  = 8'hAC;
        mem[5]  = 8'h61;
        mem[6]  = 8'h00;
        mem[7]  = 8'h05;

        // or R2, R5, R3
        // op=000000 rs=00101 rt=00011 rd=00010 shamt=00000 funct=100101
        // 0000_0000_1010_0011_0001_0000_0010_0101
        mem[8]  = 8'h00;
        mem[9]  = 8'hA3;
        mem[10] = 8'h10;
        mem[11] = 8'h25;

        // or R1, R6, R7
        // op=000000 rs=00110 rt=00111 rd=00001 shamt=00000 funct=100101
        // 0000_0000_1100_0111_0000_1000_0010_0101
        mem[12] = 8'h00;
        mem[13] = 8'hC7;
        mem[14] = 8'h08;
        mem[15] = 8'h25;

        // andi R1, R3, 10
        // op=001100 rs=00011 rt=00001 imm=0x000A
        // 0011_0000_0110_0001_0000_0000_0000_1010
        mem[16] = 8'h30;
        mem[17] = 8'h61;
        mem[18] = 8'h00;
        mem[19] = 8'h0A;
    end

   
    assign rdata = {mem[addr], mem[addr+1], mem[addr+2], mem[addr+3]};

endmodule
