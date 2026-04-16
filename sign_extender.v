`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:25:36
// Design Name: 
// Module Name: sign_extender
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
//  sign_extender.v
//  Sign-extends a 16-bit immediate to 32 bits.
//  Used by id_stage for lw, sw, andi immediates.
// ============================================================

module sign_extender (
    input  wire [15:0] in16,
    output wire [31:0] out32
);
    assign out32 = {{16{in16[15]}}, in16};
endmodule
