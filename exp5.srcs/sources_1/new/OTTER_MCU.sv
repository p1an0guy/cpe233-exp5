`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Cal Poly
// Engineer: Jonah Chan
//
// Create Date: 02/02/2026 05:23:08 PM
// Module Name: OTTER_MCU
// Project Name: CPE 233
// Target Devices: Digilent BASYS3
//
//////////////////////////////////////////////////////////////////////////////////


module OTTER_MCU (
    input RST,
    input intr,
    input clk,
    input [31:0] iobus_in,
    output [31:0] iobus_out,
    output [31:0] iobus_addr,
    output iobus_wr
);
  // wires for internal connections
  wire memRDEN1, memRDEN2, memWE2;
  wire [31:0] rs1, rs2;
  wire [31:0] DOUT2;
  wire [31:0] u_type_imm, s_type_imm, i_type_imm, j_type_imm, b_type_imm;
  wire [31:0] PC, PC_plus4, jal, branch, jalr, ir;
  wire [1:0] RF_SEL, PC_SEL;
  wire RF_WE, PC_WE;
  wire [ 3:0] ALU_FUN;
  wire [31:0] ALU_RESULT;
  wire [31:0] ALU_srcA, ALU_srcB;
  wire srcA_SEL;
  wire [1:0] srcB_SEL;
  wire [31:0] w_data;
  wire reset;  // separate reset from CU_FSM going to PC

  // Memory Module
  Memory OTTER_MEMORY (
      .MEM_CLK  (clk),
      .MEM_RDEN1(memRDEN1),
      .MEM_RDEN2(memRDEN2),
      .MEM_WE2  (memWE2),
      .MEM_ADDR1(PC[15:2]),
      .MEM_ADDR2(ALU_RESULT),
      .MEM_DIN2 (rs2),
      .MEM_SIZE (2'b10),
      .MEM_SIGN (1'b0),
      .IO_IN    (iobus_in),
      .IO_WR    (iobus_wr),
      .MEM_DOUT1(ir),
      .MEM_DOUT2(DOUT2)
  );

  // MUX to select w_data input for reg file
  mux_4t1_nb #(
      .n(32)
  ) reg_mux (
      .SEL  (RF_SEL),
      .D0   (PC_plus4),
      .D1   (32'd0),
      .D2   (DOUT2),
      .D3   (ALU_RESULT),
      .D_OUT(w_data)
  );

  // Actual regfile
  RegFile my_regfile (
      .w_data(w_data),
      .clk   (clk),
      .en    (RF_WE),
      .adr1  (ir[19:15]),
      .adr2  (ir[24:20]),
      .w_adr (ir[11:7]),
      .rs1   (rs1),
      .rs2   (rs2)
  );

  assign iobus_out = rs2;

  // PC + Gen Units
  exp4 my_exp4 (
      .clk(clk),
      .rst(reset),
      .PCWrite(PC_WE),
      .pcSource(PC_SEL),
      .rs(rs1),
      .u_type_imm(u_type_imm),
      .s_type_imm(s_type_imm),
      .i_type_imm(i_type_imm),
      .j_type_imm(j_type_imm),
      .b_type_imm(b_type_imm),
      .jal(jal),
      .branch(branch),
      .jalr(jalr),
      .ir(ir),
      .pc_data(PC),
      .pc_plus4(PC_plus4)
  );


  // MUX to select ALU input
  mux_2t1_nb #(
      .n(32)
  ) ALU_SRC_A (
      .SEL  (srcA_SEL),
      .D0   (rs1),
      .D1   (u_type_imm),
      .D_OUT(ALU_srcA)
  );

  // MUX to select other ALU input
  mux_4t1_nb #(
      .n(32)
  ) ALU_SRC_B (
      .SEL(srcB_SEL),
      .D0(rs2),
      .D1(i_type_imm),
      .D2(s_type_imm),
      .D3(PC),
      .D_OUT(ALU_srcB)
  );

  // Actual ALU
  alu ALU (
      .srcA(ALU_srcA),
      .srcB(ALU_srcB),
      .alu_fun(ALU_FUN),
      .result(ALU_RESULT)
  );

  assign iobus_addr = ALU_RESULT;


  // decoder control unit
  CU_DCDR my_cu_dcdr (
      .br_eq   (),
      .br_lt   (),
      .br_ltu  (),
      .opcode  (ir[6:0]),
      .func7   (ir[30]),
      .func3   (ir[14:12]),
      .ALU_FUN (ALU_FUN),
      .PC_SEL  (PC_SEL),
      .srcA_SEL(srcA_SEL),
      .srcB_SEL(srcB_SEL),
      .RF_SEL  (RF_SEL)
  );

  // fsm control unit
  CU_FSM my_fsm (
      .intr    (intr),
      .clk     (clk),
      .RST     (RST),
      .opcode  (ir[6:0]),
      .PC_WE   (PC_WE),
      .RF_WE   (RF_WE),
      .memWE2  (memWE2),
      .memRDEN1(memRDEN1),
      .memRDEN2(memRDEN2),
      .reset   (reset)
  );
endmodule
