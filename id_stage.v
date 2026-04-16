`timescale 1ns / 1ps
// ============================================================
//  id_stage.v  -  Stage 2 : Instruction Decode
//
//  Instantiates:
//    - instruction_decoder  : splits IR into fields
//    - control_unit         : generates all control signals
//    - sign_extender        : extends 16-bit immediate to 32-bit
//
//  Latches decoded signals into ID/RR pipeline register.
//  On stall: inserts NOP bubble into ID/RR.
// ============================================================

module id_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire        stall,
    input  wire [31:0] ifid_pc,
    input  wire [31:0] ifid_ir,
    input  wire        ifid_valid,

    output reg  [31:0] idrr_pc,
    output reg  [31:0] idrr_ir,
    output reg  [31:0] idrr_imm,
    output reg  [25:0] idrr_target,
    output reg  [4:0]  idrr_rs,
    output reg  [4:0]  idrr_rt,
    output reg  [4:0]  idrr_wr,        // actual write-register (rd/rt selected by control unit)
    output reg         idrr_regwrite,
    output reg         idrr_memread,
    output reg         idrr_memwrite,
    output reg         idrr_memtoreg,
    output reg         idrr_alusrc,
    output reg  [1:0]  idrr_aluop,
    output reg         idrr_jump,
    output reg         idrr_valid
);


    wire [5:0]  dec_op, dec_funct;
    wire [4:0]  dec_rs, dec_rt, dec_rd;
    wire [15:0] dec_imm16;
    wire [25:0] dec_target;
    wire [31:0] ext_imm;

    wire        ctrl_regwrite;
    wire        ctrl_memread;
    wire        ctrl_memwrite;
    wire        ctrl_memtoreg;
    wire        ctrl_alusrc;
    wire [1:0]  ctrl_aluop;
    wire        ctrl_jump;
    wire [4:0]  ctrl_wr;


    instruction_decoder u_dec (
        .ir      (ifid_ir),
        .op      (dec_op),
        .rs      (dec_rs),
        .rt      (dec_rt),
        .rd      (dec_rd),
        .imm16   (dec_imm16),
        .target  (dec_target),
        .funct   (dec_funct)
    );


    sign_extender u_sext (
        .in16  (dec_imm16),
        .out32 (ext_imm)
    );


    control_unit u_ctrl (
        .op        (dec_op),
        .funct     (dec_funct),
        .rt        (dec_rt),
        .rd        (dec_rd),
        .regwrite  (ctrl_regwrite),
        .memread   (ctrl_memread),
        .memwrite  (ctrl_memwrite),
        .memtoreg  (ctrl_memtoreg),
        .alusrc    (ctrl_alusrc),
        .aluop     (ctrl_aluop),
        .jump      (ctrl_jump),
        .wr        (ctrl_wr)
    );


    always @(posedge clk or posedge reset) begin
        if (reset) begin
            idrr_pc       <= 0; idrr_ir       <= 0;
            idrr_imm      <= 0; idrr_target   <= 0;
            idrr_rs       <= 0; idrr_rt       <= 0;
            idrr_wr       <= 0;
            idrr_regwrite <= 0; idrr_memread  <= 0;
            idrr_memwrite <= 0; idrr_memtoreg <= 0;
            idrr_alusrc   <= 0; idrr_aluop    <= 0;
            idrr_jump     <= 0; idrr_valid    <= 0;
        end else if (stall) begin
            
            idrr_regwrite <= 0; idrr_memread  <= 0;
            idrr_memwrite <= 0; idrr_memtoreg <= 0;
            idrr_alusrc   <= 0; idrr_aluop    <= 0;
            idrr_jump     <= 0; idrr_valid    <= 0;
            idrr_wr       <= 0;
        end else begin
            idrr_pc       <= ifid_pc;
            idrr_ir       <= ifid_ir;
            idrr_imm      <= ext_imm;
            idrr_target   <= dec_target;
            idrr_rs       <= dec_rs;
            idrr_rt       <= dec_rt;
            idrr_wr       <= ctrl_wr;
            idrr_regwrite <= ctrl_regwrite;
            idrr_memread  <= ctrl_memread;
            idrr_memwrite <= ctrl_memwrite;
            idrr_memtoreg <= ctrl_memtoreg;
            idrr_alusrc   <= ctrl_alusrc;
            idrr_aluop    <= ctrl_aluop;
            idrr_jump     <= ctrl_jump;
            idrr_valid    <= ifid_valid;
        end
    end

endmodule

