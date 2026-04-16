`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.04.2026 11:44:45
// Design Name: 
// Module Name: wb_stage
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
//  wb_stage.v  -  Stage 6 : Write Back
//
//  Instantiates:
//    - wb_mux : selects between memory data and ALU result
//
//  Drives the register file write port and provides wb_data
//  back to the forwarding network.
// ============================================================

module wb_stage (
    // MEM/WB inputs
    input  wire [31:0] memwb_aluresult,
    input  wire [31:0] memwb_memdata,
    input  wire [4:0]  memwb_wr,
    input  wire        memwb_regwrite,
    input  wire        memwb_memtoreg,

    // Register file write interface
    output wire [4:0]  rf_wd,
    output wire [31:0] rf_wdata,
    output wire        rf_we,

    // WB data (forwarded back to EX stage)
    output wire [31:0] wb_data
);

// ---- Sub-module: WB Mux ----
    wb_mux u_wbmux (
        .sel        (memwb_memtoreg),
        .alu_result (memwb_aluresult),
        .mem_data   (memwb_memdata),
        .out        (wb_data)
    );

    // Drive register file write port
    assign rf_wd    = memwb_wr;
    assign rf_wdata = wb_data;
    assign rf_we    = memwb_regwrite;

endmodule


// wb_mux is defined in its own file: wb_mux.v
