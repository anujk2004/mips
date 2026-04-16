`timescale 1ns/1ps
// ============================================================
//  processor_top.v
//  TOP-LEVEL MODULE  -  6-Stage Pipelined Processor
//
//  Instantiates:
//    - imem         : Instruction Memory
//    - dmem         : Data Memory
//    - register_file: 32x32 Register File
//    - if_stage     : Instruction Fetch
//    - id_stage     : Instruction Decode
//    - rr_stage     : Register Read
//    - ex_stage     : Execute  (ALU + Forwarding)
//    - mem_stage    : Memory Access
//    - wb_stage     : Write Back
//    - hazard_unit  : Stall + Flush control
//    - forward_unit : EX forwarding mux selects
//
//  Pipeline registers between stages are declared here and
//  wired into the stage modules so every boundary is visible
//  at the top level.
// ============================================================



module processor_top (
    input  wire clk,
    input  wire reset,
    output [31:0] dummy_out
);
reg  [31:0] PC;

    // IMEM port - wire tracks PC so it appears correctly in waveform
    wire [31:0] imem_addr;
    wire [31:0] imem_rdata;
    assign imem_addr = PC;

    // DMEM ports
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire [31:0] dmem_rdata;
    wire        dmem_we;
    wire        dmem_re;

    // Register File ports
    wire [4:0]  rf_rs1, rf_rs2, rf_wd;
    wire [31:0] rf_rd1, rf_rd2, rf_wdata;
    wire        rf_we;


// HAZARD / FORWARDING CONTROL
 wire        stall;          // load-use stall
    wire        flush_ifid;     // flush IF/ID on jump
    wire [1:0]  fwd_a;          // forwarding for ALU input A
    wire [1:0]  fwd_b;          // forwarding for ALU input B

// PIPELINE REGISTER BUSES  (declared here, wired below)

    // ---- IF/ID ----
    wire [31:0] ifid_pc_out,  ifid_ir_out;
    wire        ifid_valid_out;

    // ---- ID/RR ----
    wire [31:0] idrr_pc_out,  idrr_ir_out, idrr_imm_out;
    wire [25:0] idrr_target_out;
    wire [4:0]  idrr_rs_out,  idrr_rt_out, idrr_wr_out;
    wire        idrr_regwrite_out, idrr_memread_out, idrr_memwrite_out;
    wire        idrr_memtoreg_out, idrr_alusrc_out,  idrr_jump_out;
    wire [1:0]  idrr_aluop_out;
    wire        idrr_valid_out;

    // ---- RR/EX ----
    wire [31:0] rrex_pc_out,  rrex_ir_out;
    wire [31:0] rrex_rd1_out, rrex_rd2_out, rrex_imm_out;
    wire [4:0]  rrex_rs_out,  rrex_rt_out,  rrex_wr_out;
    wire        rrex_regwrite_out, rrex_memread_out, rrex_memwrite_out;
    wire        rrex_memtoreg_out, rrex_alusrc_out,  rrex_jump_out;
    wire [1:0]  rrex_aluop_out;
    wire        rrex_valid_out;

    // ---- EX/MEM ----
    wire [31:0] exmem_pc_out, exmem_aluresult_out, exmem_rd2_out;
    wire [4:0]  exmem_wr_out;
    wire        exmem_regwrite_out, exmem_memread_out, exmem_memwrite_out;
    wire        exmem_memtoreg_out, exmem_jump_out, exmem_valid_out;

    // ---- MEM/WB ----
    wire [31:0] memwb_aluresult_out, memwb_memdata_out;
    wire [4:0]  memwb_wr_out;
    wire        memwb_regwrite_out, memwb_memtoreg_out, memwb_valid_out;


// WB DATA (feeds back into forwarding)

    wire [31:0] wb_data;

// JUMP TARGET


    wire [31:0] jump_target = {idrr_pc_out[31:28], idrr_target_out, 2'b00};
    wire        take_jump   = idrr_jump_out;



    always @(posedge clk or posedge reset) begin
        if (reset)
            PC <= 32'd0;
        else if (take_jump)
            PC <= jump_target;
        else if (!stall)
            PC <= PC + 32'd4;
    end



    imem u_imem (
        .addr   (imem_addr),
        .rdata  (imem_rdata)
    );

    dmem u_dmem (
        .clk    (clk),
        .addr   (dmem_addr),
        .wdata  (dmem_wdata),
        .we     (dmem_we),
        .re     (dmem_re),
        .rdata  (dmem_rdata)
    );



    register_file u_rf (
        .clk    (clk),
        .reset  (reset),
        .rs1    (rf_rs1),
        .rs2    (rf_rs2),
        .wd     (rf_wd),
        .wdata  (rf_wdata),
        .we     (rf_we),
        .rd1    (rf_rd1),
        .rd2    (rf_rd2)
    );


    if_stage u_if (
        .clk        (clk),
        .reset      (reset),
        .stall      (stall),
        .flush      (flush_ifid),
        .pc_in      (PC),
        .ir_in      (imem_rdata),
        // IF/ID outputs
        .ifid_pc    (ifid_pc_out),
        .ifid_ir    (ifid_ir_out),
        .ifid_valid (ifid_valid_out)
    );


    id_stage u_id (
        .clk             (clk),
        .reset           (reset),
        .stall           (stall),
        // IF/ID inputs
        .ifid_pc         (ifid_pc_out),
        .ifid_ir         (ifid_ir_out),
        .ifid_valid      (ifid_valid_out),
        // ID/RR outputs
        .idrr_pc         (idrr_pc_out),
        .idrr_ir         (idrr_ir_out),
        .idrr_imm        (idrr_imm_out),
        .idrr_target     (idrr_target_out),
        .idrr_rs         (idrr_rs_out),
        .idrr_rt         (idrr_rt_out),
        .idrr_wr         (idrr_wr_out),
        .idrr_regwrite   (idrr_regwrite_out),
        .idrr_memread    (idrr_memread_out),
        .idrr_memwrite   (idrr_memwrite_out),
        .idrr_memtoreg   (idrr_memtoreg_out),
        .idrr_alusrc     (idrr_alusrc_out),
        .idrr_aluop      (idrr_aluop_out),
        .idrr_jump       (idrr_jump_out),
        .idrr_valid      (idrr_valid_out)
    );


    rr_stage u_rr (
        .clk             (clk),
        .reset           (reset),
        // ID/RR inputs
        .idrr_pc         (idrr_pc_out),
        .idrr_ir         (idrr_ir_out),
        .idrr_imm        (idrr_imm_out),
        .idrr_rs         (idrr_rs_out),
        .idrr_rt         (idrr_rt_out),
        .idrr_wr         (idrr_wr_out),
        .idrr_regwrite   (idrr_regwrite_out),
        .idrr_memread    (idrr_memread_out),
        .idrr_memwrite   (idrr_memwrite_out),
        .idrr_memtoreg   (idrr_memtoreg_out),
        .idrr_alusrc     (idrr_alusrc_out),
        .idrr_aluop      (idrr_aluop_out),
        .idrr_jump       (idrr_jump_out),
        .idrr_valid      (idrr_valid_out),
        // Register file read interface
        .rf_rs1          (rf_rs1),
        .rf_rs2          (rf_rs2),
        .rf_rd1          (rf_rd1),
        .rf_rd2          (rf_rd2),
        // RR/EX outputs
        .rrex_pc         (rrex_pc_out),
        .rrex_ir         (rrex_ir_out),
        .rrex_rd1        (rrex_rd1_out),
        .rrex_rd2        (rrex_rd2_out),
        .rrex_imm        (rrex_imm_out),
        .rrex_rs         (rrex_rs_out),
        .rrex_rt         (rrex_rt_out),
        .rrex_wr         (rrex_wr_out),
        .rrex_regwrite   (rrex_regwrite_out),
        .rrex_memread    (rrex_memread_out),
        .rrex_memwrite   (rrex_memwrite_out),
        .rrex_memtoreg   (rrex_memtoreg_out),
        .rrex_alusrc     (rrex_alusrc_out),
        .rrex_aluop      (rrex_aluop_out),
        .rrex_jump       (rrex_jump_out),
        .rrex_valid      (rrex_valid_out)
    );



    ex_stage u_ex (
        .clk              (clk),
        .reset            (reset),
        // RR/EX inputs
        .rrex_pc          (rrex_pc_out),
        .rrex_rd1         (rrex_rd1_out),
        .rrex_rd2         (rrex_rd2_out),
        .rrex_imm         (rrex_imm_out),
        .rrex_rs          (rrex_rs_out),
        .rrex_rt          (rrex_rt_out),
        .rrex_wr          (rrex_wr_out),
        .rrex_regwrite    (rrex_regwrite_out),
        .rrex_memread     (rrex_memread_out),
        .rrex_memwrite    (rrex_memwrite_out),
        .rrex_memtoreg    (rrex_memtoreg_out),
        .rrex_alusrc      (rrex_alusrc_out),
        .rrex_aluop       (rrex_aluop_out),
        .rrex_jump        (rrex_jump_out),
        .rrex_valid       (rrex_valid_out),
        // Forwarding inputs
        .fwd_a                (fwd_a),
        .fwd_b                (fwd_b),
        .fwd_exmem_aluresult  (exmem_aluresult_out),   // loop-back for forwarding
        .wb_data              (wb_data),
        // EX/MEM outputs
        .exmem_pc             (exmem_pc_out),
        .exmem_aluresult      (exmem_aluresult_out),
        .exmem_rd2        (exmem_rd2_out),
        .exmem_wr         (exmem_wr_out),
        .exmem_regwrite   (exmem_regwrite_out),
        .exmem_memread    (exmem_memread_out),
        .exmem_memwrite   (exmem_memwrite_out),
        .exmem_memtoreg   (exmem_memtoreg_out),
        .exmem_jump       (exmem_jump_out),
        .exmem_valid      (exmem_valid_out)
    );


    mem_stage u_mem (
        .clk              (clk),
        .reset            (reset),
        // EX/MEM inputs
        .exmem_pc         (exmem_pc_out),
        .exmem_aluresult  (exmem_aluresult_out),
        .exmem_rd2        (exmem_rd2_out),
        .exmem_wr         (exmem_wr_out),
        .exmem_regwrite   (exmem_regwrite_out),
        .exmem_memread    (exmem_memread_out),
        .exmem_memwrite   (exmem_memwrite_out),
        .exmem_memtoreg   (exmem_memtoreg_out),
        .exmem_valid      (exmem_valid_out),
        // DMEM interface
        .dmem_addr        (dmem_addr),
        .dmem_wdata       (dmem_wdata),
        .dmem_we          (dmem_we),
        .dmem_re          (dmem_re),
        .dmem_rdata       (dmem_rdata),
        // MEM/WB outputs
        .memwb_aluresult  (memwb_aluresult_out),
        .memwb_memdata    (memwb_memdata_out),
        .memwb_wr         (memwb_wr_out),
        .memwb_regwrite   (memwb_regwrite_out),
        .memwb_memtoreg   (memwb_memtoreg_out),
        .memwb_valid      (memwb_valid_out)
    );

    wb_stage u_wb (
        // MEM/WB inputs
        .memwb_aluresult  (memwb_aluresult_out),
        .memwb_memdata    (memwb_memdata_out),
        .memwb_wr         (memwb_wr_out),
        .memwb_regwrite   (memwb_regwrite_out),
        .memwb_memtoreg   (memwb_memtoreg_out),
        // Register file write interface
        .rf_wd            (rf_wd),
        .rf_wdata         (rf_wdata),
        .rf_we            (rf_we),
        // WB data (for forwarding)
        .wb_data          (wb_data)
    );



    hazard_unit u_hazard (
        .idrr_memread    (idrr_memread_out),
        .idrr_wr         (idrr_wr_out),
        .ifid_rs         (ifid_ir_out[25:21]),
        .ifid_rt         (ifid_ir_out[20:16]),
        .idrr_jump       (idrr_jump_out),
        .stall           (stall),
        .flush_ifid      (flush_ifid)
    );



    forward_unit u_fwd (
        .rrex_rs         (rrex_rs_out),
        .rrex_rt         (rrex_rt_out),
        .exmem_wr        (exmem_wr_out),
        .exmem_regwrite  (exmem_regwrite_out),
        .memwb_wr        (memwb_wr_out),
        .memwb_regwrite  (memwb_regwrite_out),
        .fwd_a           (fwd_a),
        .fwd_b           (fwd_b)
    );
    
    assign dummy_out = wb_data;
endmodule