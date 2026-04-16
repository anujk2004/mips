`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2026 17:02:28
// Design Name: 
// Module Name: register_file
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
//  register_file.v  -  32 x 32-bit Register File
//
//  WRITE : synchronous, POSEDGE clk  (WB stage drives this)
//  READ  : synchronous, NEGEDGE clk  (RR stage reads here)
//
//  R0 is hardwired to 0 - write to R0 is ignored.
// ============================================================

module register_file (
    input  wire        clk,
    input  wire        reset,
    input  wire [4:0]  rs1,     
    input  wire [4:0]  rs2,     
    output reg  [31:0] rd1,     
    output reg  [31:0] rd2,     
    
    input  wire [4:0]  wd,      
    input  wire [31:0] wdata,   
    input  wire        we       
);

    reg [31:0] regs [0:31];

    integer i;
    initial begin
        for (i = 0; i < 32; i = i+1)
            regs[i] = 32'd0;
    end

   
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 32; i = i+1)
                regs[i] <= 32'd0;
        end else begin
            if (we && wd != 5'd0)
                regs[wd] <= wdata;
            regs[0] <= 32'd0;   // R0 always zero
        end
    end

  
    always @(negedge clk or posedge reset) begin
        if (reset) begin
            rd1 <= 32'd0;
            rd2 <= 32'd0;
        end else begin
            rd1 <= (rs1 == 5'd0) ? 32'd0 : regs[rs1];
            rd2 <= (rs2 == 5'd0) ? 32'd0 : regs[rs2];
        end
    end

endmodule
