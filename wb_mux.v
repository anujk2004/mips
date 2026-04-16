`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:45:55
// Design Name: 
// Module Name: wb_mux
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
//  wb_mux.v
//  Write-Back multiplexer - selects what value gets written
//  back to the register file.
//
//  sel = 0 : ALU result  (or, andi, address for sw - but sw doesn't write RF)
//  sel = 1 : Memory data (lw)
// ============================================================
 
module wb_mux (
    input  wire        sel,
    input  wire [31:0] alu_result,
    input  wire [31:0] mem_data,
    output wire [31:0] out
);
    assign out = sel ? mem_data : alu_result;
endmodule

