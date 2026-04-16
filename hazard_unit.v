`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:48:29
// Design Name: 
// Module Name: hazard_unit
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
//  hazard_unit.v
//  Detects data hazards and generates stall / flush signals.
//
//  STALL (load-use hazard):
//    When the instruction in ID/RR is a load (memread=1) AND
//    its destination register matches the RS or RT of the
//    instruction currently in IF/ID, we must stall for 1 cycle.
//    Action: freeze PC and IF/ID; insert NOP bubble into ID/RR.
//
//  FLUSH (jump):
//    When a jump instruction has been decoded (idrr_jump=1),
//    the instruction that slipped into IF/ID is wrong.
//    Action: flush IF/ID (convert to NOP).
// ============================================================

module hazard_unit (
    // ID/RR stage info
    input  wire        idrr_memread,  // is instruction in ID/RR a load?
    input  wire [4:0]  idrr_wr,       // load destination register

    // IF/ID stage instruction fields (to check for conflict)
    input  wire [4:0]  ifid_rs,
    input  wire [4:0]  ifid_rt,

    // Jump signal from ID/RR
    input  wire        idrr_jump,

    // Outputs
    output wire        stall,
    output wire        flush_ifid
);

    // Load-use stall: destination of load matches source of next instruction
    assign stall = idrr_memread &&
                   ((idrr_wr == ifid_rs) || (idrr_wr == ifid_rt));

    // Jump flush: squash the instruction fetched during jump decode
    assign flush_ifid = idrr_jump;

endmodule
