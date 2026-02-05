`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Jonah Chan
// 
// Create Date: 01/17/2026 06:43:22 PM
// Module Name: alu
// Project Name: CPE 233 Exp 3
// Description: Model of the RISC-V OTTER MCU's ALU component
// 
//////////////////////////////////////////////////////////////////////////////////


module alu (
    input [31:0] srcA,
    input [31:0] srcB,
    input [3:0] alu_fun,
    output reg [31:0] result
);

  always @(*) begin
    case (alu_fun)
      4'b0000: result = srcA + srcB;  // arithmetic addition
      4'b1000: result = srcA - srcB;  // arithmetic subtraction
      4'b0110: result = srcA | srcB;  // bitwise or
      4'b0111: result = srcA & srcB;  // bitwise and
      4'b0100: result = srcA ^ srcB;  // bitwise xor
      4'b0101: result = srcA >> srcB[4:0];  // logical right shift
      4'b0001: result = srcA << srcB[4:0];  // logical left shift
      4'b1101: result = $signed(srcA) >>> srcB[4:0];  // arithmetic right shift
      4'b0010: result = ($signed(srcA) < $signed(srcB)) ? 32'd1 : 32'd0;  // set if less than
      4'b0011: result = (srcA < srcB) ? 32'd1 : 32'd0;  // set if less than - unsigned version
      4'b1001: result = srcA;
      default: result = 32'hDEADBEEF;
    endcase
  end

endmodule
