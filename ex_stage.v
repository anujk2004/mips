`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2026 15:37:08
// Design Name: 
// Module Name: ex_stage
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
//  ex_stage.v  -  Stage 4 : Execute
//
//  Instantiates:
//    - fwd_mux_a  : forwarding mux for ALU input A
//    - fwd_mux_b  : forwarding mux for ALU input B (pre-ALUSrc)
//    - alusrc_mux : selects immediate vs register for input B
//    - alu        : performs OR / AND / ADD
//
//  Latches ALU result and pass-through data into EX/MEM.
// ============================================================

module ex_stage (
    input  wire        clk,
    input  wire        reset,

    // RR/EX inputs
    input  wire [31:0] rrex_pc,
    input  wire [31:0] rrex_rd1,
    input  wire [31:0] rrex_rd2,
    input  wire [31:0] rrex_imm,
    input  wire [4:0]  rrex_rs,
    input  wire [4:0]  rrex_rt,
    input  wire [4:0]  rrex_wr,
    input  wire        rrex_regwrite,
    input  wire        rrex_memread,
    input  wire        rrex_memwrite,
    input  wire        rrex_memtoreg,
    input  wire        rrex_alusrc,
    input  wire [1:0]  rrex_aluop,
    input  wire        rrex_jump,
    input  wire        rrex_valid,

    // Forwarding control (from forward_unit)
    input  wire [1:0]  fwd_a,
    input  wire [1:0]  fwd_b,

    // Forwarded values from downstream stages
    input  wire [31:0] fwd_exmem_aluresult,  // EX/MEM ALU result (for forwarding)
    input  wire [31:0] wb_data,              // MEM/WB write-back value

    // EX/MEM pipeline register outputs
    output reg  [31:0] exmem_pc,
    output reg  [31:0] exmem_aluresult,
    output reg  [31:0] exmem_rd2,        // store data (sw)
    output reg  [4:0]  exmem_wr,
    output reg         exmem_regwrite,
    output reg         exmem_memread,
    output reg         exmem_memwrite,
    output reg         exmem_memtoreg,
    output reg         exmem_jump,
    output reg         exmem_valid
);

    // Internal wires for ALU inputs
    wire [31:0] alu_in_a;
    wire [31:0] alu_in_b_fwd;   // after forwarding, before ALUSrc mux
    wire [31:0] alu_in_b;       // after ALUSrc mux
    wire [31:0] alu_result;

// ---- Sub-module: Forwarding Mux A ----
    fwd_mux u_fwdA (
        .sel           (fwd_a),
        .from_reg      (rrex_rd1),
        .from_exmem    (fwd_exmem_aluresult),
        .from_wb       (wb_data),
        .out           (alu_in_a)
    );

// ---- Sub-module: Forwarding Mux B ----
    fwd_mux u_fwdB (
        .sel           (fwd_b),
        .from_reg      (rrex_rd2),
        .from_exmem    (fwd_exmem_aluresult),
        .from_wb       (wb_data),
        .out           (alu_in_b_fwd)
    );

// ---- Sub-module: ALUSrc Mux ----
    alusrc_mux u_alusrc (
        .sel     (rrex_alusrc),
        .reg_val (alu_in_b_fwd),
        .imm_val (rrex_imm),
        .out     (alu_in_b)
    );

// ---- Sub-module: ALU ----
    alu u_alu (
        .op     (rrex_aluop),
        .a      (alu_in_a),
        .b      (alu_in_b),
        .result (alu_result)
    );

// ---- EX/MEM Pipeline Register ----
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            exmem_pc        <= 0;
            exmem_aluresult <= 0;
            exmem_rd2       <= 0;
            exmem_wr        <= 0;
            exmem_regwrite  <= 0;
            exmem_memread   <= 0;
            exmem_memwrite  <= 0;
            exmem_memtoreg  <= 0;
            exmem_jump      <= 0;
            exmem_valid     <= 0;
        end else begin
            exmem_pc        <= rrex_pc;
            exmem_aluresult <= alu_result;
            exmem_rd2       <= alu_in_b_fwd;  // forwarded store data
            exmem_wr        <= rrex_wr;
            exmem_regwrite  <= rrex_regwrite;
            exmem_memread   <= rrex_memread;
            exmem_memwrite  <= rrex_memwrite;
            exmem_memtoreg  <= rrex_memtoreg;
            exmem_jump      <= rrex_jump;
            exmem_valid     <= rrex_valid;
        end
    end

endmodule


