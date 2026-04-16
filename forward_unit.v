`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:50:14
// Design Name: 
// Module Name: forward_unit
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
//  forward_unit.v
//  Determines forwarding mux selects for the EX stage.
//
//  Checks whether the register written by EX/MEM or MEM/WB
//  matches RS or RT of the instruction currently in EX.
//  EX/MEM forwarding takes priority over MEM/WB.
//
//  fwd_a / fwd_b encoding:
//    2'b00 : use register file value (no forwarding needed)
//    2'b01 : forward from EX/MEM ALU result
//    2'b10 : forward from MEM/WB write-back value
// ============================================================

module forward_unit (
    // Current instruction in EX stage
    input  wire [4:0]  rrex_rs,
    input  wire [4:0]  rrex_rt,

    // EX/MEM stage write info
    input  wire [4:0]  exmem_wr,
    input  wire        exmem_regwrite,

    // MEM/WB stage write info
    input  wire [4:0]  memwb_wr,
    input  wire        memwb_regwrite,

    // Forwarding mux selects
    output reg  [1:0]  fwd_a,
    output reg  [1:0]  fwd_b
);

    always @(*) begin
        // RS
        if (exmem_regwrite && (exmem_wr != 5'd0) && (exmem_wr == rrex_rs))
            fwd_a = 2'b01;   // EX/MEM → EX
        else if (memwb_regwrite && (memwb_wr != 5'd0) && (memwb_wr == rrex_rs))
            fwd_a = 2'b10;   // MEM/WB → EX
        else
            fwd_a = 2'b00;   // register file

        //RT
        if (exmem_regwrite && (exmem_wr != 5'd0) && (exmem_wr == rrex_rt))
            fwd_b = 2'b01;
        else if (memwb_regwrite && (memwb_wr != 5'd0) && (memwb_wr == rrex_rt))
            fwd_b = 2'b10;
        else
            fwd_b = 2'b00;
    end

endmodule
