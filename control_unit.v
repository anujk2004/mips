`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:26:22
// Design Name: 
// Module Name: control_unit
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
//  control_unit.v
//  Generates all pipeline control signals from opcode/funct.
//
//  ALUOp encoding:
//    2'b00 = OR   (R-type)
//    2'b01 = AND  (andi)
//    2'b10 = ADD  (lw / sw address calc)
//
//  Supported opcodes:
//    100011 = lw
//    101011 = sw
//    000000 = R-type (or)
//    001100 = andi
//    000010 = j
//
//  Write register (wr) selection:
//    lw   -> rt   (I-type destination)
//    andi -> rt   (I-type destination)
//    or   -> rd   (R-type destination)
//    sw/j -> 0    (no register write)
// ============================================================

module control_unit (
    input  wire [5:0]  op,
    input  wire [5:0]  funct,
    input  wire [4:0]  rt,        // I-type write register
    input  wire [4:0]  rd,        // R-type write register
    output reg         regwrite,
    output reg         memread,
    output reg         memwrite,
    output reg         memtoreg,
    output reg         alusrc,
    output reg  [1:0]  aluop,
    output reg         jump,
    output reg  [4:0]  wr         // destination register (resolved here)
);

    localparam OP_LW    = 6'b100011;
    localparam OP_SW    = 6'b101011;
    localparam OP_RTYPE = 6'b000000;
    localparam OP_ANDI  = 6'b001100;
    localparam OP_J     = 6'b000010;

    always @(*) begin
        // Safe defaults (NOP behaviour)
        regwrite = 0; memread  = 0; memwrite = 0;
        memtoreg = 0; alusrc   = 0; aluop    = 2'b00;
        jump     = 0; wr       = 5'd0;

        case (op)
            OP_LW: begin
                regwrite = 1;
                memread  = 1;
                memtoreg = 1;
                alusrc   = 1;
                aluop    = 2'b10;   // ADD for address computation
                wr       = rt;      // lw writes to RT
            end
            OP_SW: begin
                memwrite = 1;
                alusrc   = 1;
                aluop    = 2'b10;   // ADD for address computation
                wr       = 5'd0;    // no register write
            end
            OP_RTYPE: begin
                regwrite = 1;
                aluop    = 2'b00;   // OR  (only R-type we support)
                wr       = rd;      // R-type writes to RD
            end
            OP_ANDI: begin
                regwrite = 1;
                alusrc   = 1;
                aluop    = 2'b01;   // AND
                wr       = rt;      // andi writes to RT
            end
            OP_J: begin
                jump = 1;
                wr   = 5'd0;
            end
            default: ; // NOP - all signals remain at defaults
        endcase
    end

endmodule
