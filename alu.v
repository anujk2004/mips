`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:39:43
// Design Name: 
// Module Name: alu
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
//  alu.v
//  Arithmetic Logic Unit - supports the three operations
//  needed by this ISA.
//
//  op encoding (matches control_unit aluop):
//    2'b10 : ADD  - used by lw/sw for address computation
//    2'b01 : AND  - used by andi
//    2'b00 : OR   - used by R-type or
// ============================================================

module alu (
    input  wire [1:0]  op,
    input  wire [31:0] a,
    input  wire [31:0] b,
    output reg  [31:0] result
);
    always @(*) begin
        case (op)
            2'b10:   result = a + b;
            2'b01:   result = a & b;
            2'b00:   result = a | b;
            default: result = 32'd0;
        endcase
    end
endmodule
