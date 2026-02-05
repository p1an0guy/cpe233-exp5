`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Name: Jonah Chan
// 
// Create Date: 01/25/2026 03:54:45 PM
// Module Name: exp4
// Description: RISC-V MCU branch address and immediate generation modules
// 
//////////////////////////////////////////////////////////////////////////////////


module exp4 (
    input clk,
    input rst,
    input PCWrite,
    input [1:0] pcSource,
    input [31:0] rs,

    output [31:0] u_type_imm,
    output [31:0] s_type_imm,
    output [31:0] i_type_imm,
    output [31:0] j_type_imm,
    output [31:0] b_type_imm,
    output [31:0] jal,
    output [31:0] branch,
    output [31:0] jalr,
    output [31:0] ir,
    output [31:0] pc_data,
    output [31:0] pc_plus4
);

  wire [31:0] mux_out;
  wire [31:0] pc_for_bag;

  // PROGRAM COUNTER SECTION
  reg_nb #(
      .n(32)
  ) PC (
      .data_in (mux_out),
      .ld      (PCWrite),
      .clk     (clk),
      .clr     (rst),
      .data_out(pc_data)
  );

  assign pc_plus4   = pc_data + 32'd4;
  // assign pc_for_bag = pc_data - 32'd4;
  assign pc_for_bag = pc_data;

  // MUX TO SELECT DATA INTO PC
  mux_4t1_nb #(
      .n(32)
  ) mux_4to1 (
      .SEL  (pcSource),
      .D0   (pc_plus4),
      .D1   (jalr),
      .D2   (branch),
      .D3   (jal),
      .D_OUT(mux_out)
  );

  // MEMORY MODULE
  Memory OTTER_MEMORY (
      .MEM_CLK  (clk),
      .MEM_RDEN1(1'b1),
      .MEM_RDEN2(1'b0),
      .MEM_WE2  (1'b0),
      .MEM_ADDR1(pc_data[15:2]),
      .MEM_ADDR2(0),
      .MEM_DIN2 (0),
      .MEM_SIZE (2'b10),
      .MEM_SIGN (1'b0),
      .IO_IN    (0),
      .IO_WR    (),
      .MEM_DOUT1(ir),
      .MEM_DOUT2()
  );

  // IMMEDIATE GENERATION
  assign i_type_imm = {{21{ir[31]}}, {ir[30:25]}, {ir[24:20]}};
  assign s_type_imm = {{21{ir[31]}}, {ir[30:25]}, {ir[11:7]}};
  assign b_type_imm = {{20{ir[31]}}, {ir[7]}, {ir[30:25]}, {ir[11:8]}, 1'b0};
  assign u_type_imm = {{ir[31:12]}, 12'b0};
  assign j_type_imm = {{12{ir[31]}}, {ir[19:12]}, {ir[20]}, {ir[30:21]}, 1'b0};

  // BRANCH ADDRESS GENERATION
  assign jal = pc_for_bag + j_type_imm;
  assign branch = pc_for_bag + b_type_imm;
  assign jalr = (rs + i_type_imm) & 32'hFFFFFFFE;

endmodule
