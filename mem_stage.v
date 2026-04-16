`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2026 15:50:41
// Design Name: 
// Module Name: mem_stage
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
//  mem_stage.v  -  Stage 5 : Memory Access
//
//  Drives the DMEM interface for loads and stores.
//  Latches results into MEM/WB pipeline register.
// ============================================================

module mem_stage (
    input  wire        clk,
    input  wire        reset,

    // EX/MEM inputs
    input  wire [31:0] exmem_pc,
    input  wire [31:0] exmem_aluresult,   // memory address
    input  wire [31:0] exmem_rd2,         // store data
    input  wire [4:0]  exmem_wr,
    input  wire        exmem_regwrite,
    input  wire        exmem_memread,
    input  wire        exmem_memwrite,
    input  wire        exmem_memtoreg,
    input  wire        exmem_valid,

    // DMEM interface (wired to dmem module in top)
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire        dmem_we,
    output wire        dmem_re,
    input  wire [31:0] dmem_rdata,

    // MEM/WB pipeline register outputs
    output reg  [31:0] memwb_aluresult,
    output reg  [31:0] memwb_memdata,
    output reg  [4:0]  memwb_wr,
    output reg         memwb_regwrite,
    output reg         memwb_memtoreg,
    output reg         memwb_valid
);

    // Drive DMEM interface
    assign dmem_addr  = exmem_aluresult;
    assign dmem_wdata = exmem_rd2;
    assign dmem_we    = exmem_memwrite;
    assign dmem_re    = exmem_memread;

    // MEM/WB Pipeline Register
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            memwb_aluresult <= 0;
            memwb_memdata   <= 0;
            memwb_wr        <= 0;
            memwb_regwrite  <= 0;
            memwb_memtoreg  <= 0;
            memwb_valid     <= 0;
        end else begin
            memwb_aluresult <= exmem_aluresult;
            memwb_memdata   <= dmem_rdata;
            memwb_wr        <= exmem_wr;
            memwb_regwrite  <= exmem_regwrite;
            memwb_memtoreg  <= exmem_memtoreg;
            memwb_valid     <= exmem_valid;
        end
    end

endmodule
