`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:24:40
// Design Name: 
// Module Name: instruction_decoder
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
//  instruction_decoder.v
//  Splits the 32-bit instruction word into its named fields.
//
//  All outputs are purely combinational (wire assignments).
// ============================================================

module instruction_decoder (
    input  wire [31:0] ir,
    output wire [5:0]  op,
    output wire [4:0]  rs,
    output wire [4:0]  rt,
    output wire [4:0]  rd,
    output wire [15:0] imm16,
    output wire [25:0] target,
    output wire [5:0]  funct
);
    assign op     = ir[31:26];
    assign rs     = ir[25:21];
    assign rt     = ir[20:16];
    assign rd     = ir[15:11];
    assign imm16  = ir[15:0];
    assign target = ir[25:0];
    assign funct  = ir[5:0];
endmodule
