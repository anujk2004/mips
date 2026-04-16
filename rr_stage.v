`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.04.2026 22:49:25
// Design Name: 
// Module Name: rr_stage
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


module rr_stage (
    input  wire        clk,
    input  wire        reset,

    // ID/RR inputs
    input  wire [31:0] idrr_pc,
    input  wire [31:0] idrr_ir,
    input  wire [31:0] idrr_imm,
    input  wire [4:0]  idrr_rs,
    input  wire [4:0]  idrr_rt,
    input  wire [4:0]  idrr_wr,
    input  wire        idrr_regwrite,
    input  wire        idrr_memread,
    input  wire        idrr_memwrite,
    input  wire        idrr_memtoreg,
    input  wire        idrr_alusrc,
    input  wire [1:0]  idrr_aluop,
    input  wire        idrr_jump,
    input  wire        idrr_valid,

    // Register file read interface
    output wire [4:0]  rf_rs1,   // address lines to register_file
    output wire [4:0]  rf_rs2,
    input  wire [31:0] rf_rd1,   // data back from register_file (negedge)
    input  wire [31:0] rf_rd2,

    // RR/EX pipeline register outputs
    output reg  [31:0] rrex_pc,
    output reg  [31:0] rrex_ir,
    output reg  [31:0] rrex_rd1,
    output reg  [31:0] rrex_rd2,
    output reg  [31:0] rrex_imm,
    output reg  [4:0]  rrex_rs,
    output reg  [4:0]  rrex_rt,
    output reg  [4:0]  rrex_wr,
    output reg         rrex_regwrite,
    output reg         rrex_memread,
    output reg         rrex_memwrite,
    output reg         rrex_memtoreg,
    output reg         rrex_alusrc,
    output reg  [1:0]  rrex_aluop,
    output reg         rrex_jump,
    output reg         rrex_valid
);

    // Drive register file read address lines directly from ID/RR
    assign rf_rs1 = idrr_rs;
    assign rf_rs2 = idrr_rt;

    // Latch into RR/EX on posedge
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            rrex_pc       <= 0; rrex_ir       <= 0;
            rrex_rd1      <= 0; rrex_rd2      <= 0;
            rrex_imm      <= 0; rrex_rs       <= 0;
            rrex_rt       <= 0; rrex_wr       <= 0;
            rrex_regwrite <= 0; rrex_memread  <= 0;
            rrex_memwrite <= 0; rrex_memtoreg <= 0;
            rrex_alusrc   <= 0; rrex_aluop    <= 0;
            rrex_jump     <= 0; rrex_valid    <= 0;
        end else begin
            rrex_pc       <= idrr_pc;
            rrex_ir       <= idrr_ir;
            rrex_rd1      <= rf_rd1;
            rrex_rd2      <= rf_rd2;
            rrex_imm      <= idrr_imm;
            rrex_rs       <= idrr_rs;
            rrex_rt       <= idrr_rt;
            rrex_wr       <= idrr_wr;
            rrex_regwrite <= idrr_regwrite;
            rrex_memread  <= idrr_memread;
            rrex_memwrite <= idrr_memwrite;
            rrex_memtoreg <= idrr_memtoreg;
            rrex_alusrc   <= idrr_alusrc;
            rrex_aluop    <= idrr_aluop;
            rrex_jump     <= idrr_jump;
            rrex_valid    <= idrr_valid;
        end
    end

endmodule
