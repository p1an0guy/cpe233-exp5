`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/12/2026 08:09:41 PM
// Design Name: 
// Module Name: main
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


module pc (
    input reset,
    input PC_WE,
    input [1:0] PC_SEL,
    input CLK,
    output [31:0] ir
);
  wire [31:0] mux_out, pc;
  wire [31:0] pc_plus4, jalr, branch, jal;

  assign jalr = 32'h0000_4444;
  assign branch = 32'h0000_8888;
  assign jal = 32'h0000_CCCC;

  reg_nb #(
      .n(32)
  ) PC (
      .data_in (mux_out),
      .ld      (PC_WE),
      .clk     (CLK),
      .clr     (reset),
      .data_out(pc)
  );

  assign pc_plus4 = pc + 32'd4;
  mux_4t1_nb #(
      .n(32)
  ) mux_4to1 (
      .SEL  (PC_SEL),
      .D0   (pc_plus4),
      .D1   (jalr),
      .D2   (branch),
      .D3   (jal),
      .D_OUT(mux_out)
  );

  Memory OTTER_MEMORY (
      .MEM_CLK  (CLK),
      .MEM_RDEN1(1'b1),
      .MEM_RDEN2(1'b0),
      .MEM_WE2  (1'b0),
      .MEM_ADDR1(pc[15:2]),
      .MEM_ADDR2(32'd0),
      .MEM_DIN2 (32'd0),
      .MEM_SIZE (2'b10),
      .MEM_SIGN (1'b0),
      .IO_IN    (1'b0),
      .IO_WR    (),
      .MEM_DOUT1(ir),
      .MEM_DOUT2()
  );

endmodule
