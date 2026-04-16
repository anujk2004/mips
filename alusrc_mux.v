`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:36:09
// Design Name: 
// Module Name: alusrc_mux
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
//  alusrc_mux.v
//  Selects between a register value and a sign-extended
//  immediate as the second ALU operand.
//
//  sel = 0 : use register value  (R-type: or)
//  sel = 1 : use immediate value (I-type: lw, sw, andi)
// ============================================================

module alusrc_mux (
    input  wire        sel,
    input  wire [31:0] reg_val,
    input  wire [31:0] imm_val,
    output wire [31:0] out
);
    assign out = sel ? imm_val : reg_val;
endmodule
