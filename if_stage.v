`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.04.2026 21:56:56
// Design Name: 
// Module Name: if_stage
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


module if_stage(
    input  wire        clk,
    input  wire        reset,
    input  wire        stall,      
    input  wire        flush,       
 
    input  wire [31:0] pc_in,
    input  wire [31:0] ir_in,
 
  
    output reg  [31:0] ifid_pc,
    output reg  [31:0] ifid_ir,
    output reg         ifid_valid
    );
    
    
    always @(posedge clk or posedge reset) begin
        if (reset || flush) begin
            ifid_pc    <= 32'd0;
            ifid_ir    <= 32'd0;   // NOP
            ifid_valid <= 1'b0;
        end else if (!stall) begin
            ifid_pc    <= pc_in;
            ifid_ir    <= ir_in;
            ifid_valid <= 1'b1;
        end
       
    end
endmodule
