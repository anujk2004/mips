`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:33:46
// Design Name: 
// Module Name: fwd_mux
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
//  fwd_mux.v
//  3-way forwarding multiplexer used by ex_stage (x2: A and B).
//
//  sel encoding:
//    2'b00 : use register file value  (no forwarding)
//    2'b01 : forward from EX/MEM ALU result
//    2'b10 : forward from MEM/WB write-back value
// ============================================================

module fwd_mux (
    input  wire [1:0]  sel,
    input  wire [31:0] from_reg,
    input  wire [31:0] from_exmem,
    input  wire [31:0] from_wb,
    output wire [31:0] out
);
    assign out = (sel == 2'b01) ? from_exmem :
                 (sel == 2'b10) ? from_wb    : from_reg;
endmodule
