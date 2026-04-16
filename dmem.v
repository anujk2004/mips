`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2026 17:08:06
// Design Name: 
// Module Name: dmem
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
//  dmem.v  -  Data Memory
//  1024 x 8-bit bytes, big-endian 32-bit access
//
//  Write : synchronous, posedge clk, 4 bytes big-endian
//  Read  : combinational (async)
//
//  DMEM[10..13] initialised to 32'd25 (0x00000019)
// ============================================================

module dmem (
    input  wire        clk,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    input  wire        we,      // write enable
    input  wire        re,      // read  enable (used for clarity)
    output wire [31:0] rdata
);

    reg [7:0] mem [0:1023];

    integer i;
    initial begin
        for (i = 0; i < 1024; i = i+1)
            mem[i] = 8'h00;

        // DMEM[10] = 32'd25 in big-endian
        mem[10] = 8'h00;
        mem[11] = 8'h00;
        mem[12] = 8'h00;
        mem[13] = 8'h19;   // 25 decimal
    end

    // Synchronous big-endian write
    always @(posedge clk) begin
        if (we) begin
            mem[addr]   <= wdata[31:24];
            mem[addr+1] <= wdata[23:16];
            mem[addr+2] <= wdata[15:8];
            mem[addr+3] <= wdata[7:0];
        end
    end

    // Combinational big-endian read
    assign rdata = {mem[addr], mem[addr+1], mem[addr+2], mem[addr+3]};

endmodule
