`timescale 1ns / 1ps



import risc_types_pkg::*;

module ID_EX_PipeReg (
    input logic Clk,
    input logic Reset,
    input logic Flush, // NEW: Squashes the instruction if a branch was taken

    // Data Inputs
    input logic [31:0] PC_in,
    input logic [31:0] PC_plus4_in, // NEW: Passed for Jump writebacks
    input logic [31:0] ReadData1_in,
    input logic [31:0] ReadData2_in,
    input logic [31:0] Imm_in,

    input logic [6:0] opcode_in,    // NEW: Required for EX stage branch logic
    input logic [4:0] rd_in,
    input logic [4:0] rs1_in,
    input logic [4:0] rs2_in,
    input logic [2:0] funct3_in,
    input logic [6:0] funct7_in,

    input control_sigs ctrl_in,

    // Data Outputs
    output logic [31:0] PC_out,
    output logic [31:0] PC_plus4_out,
    output logic [31:0] ReadData1_out,
    output logic [31:0] ReadData2_out,
    output logic [31:0] Imm_out,

    output logic [6:0] opcode_out,
    output logic [4:0] rd_out,
    output logic [4:0] rs1_out,
    output logic [4:0] rs2_out,
    output logic [2:0] funct3_out,
    output logic [6:0] funct7_out,

    output control_sigs ctrl_out
);
    always_ff @(posedge Clk) begin
        if (!Reset || Flush) begin
            PC_out        <= '0;
            PC_plus4_out  <= '0;
            ReadData1_out <= '0;
            ReadData2_out <= '0;
            Imm_out       <= '0;
            opcode_out    <= '0;
            rd_out        <= '0;
            funct3_out    <= '0;
            funct7_out    <= '0;
            ctrl_out      <= '0; // Kills writebacks/memory writes
            rs1_out       <= '0;
            rs2_out       <= '0;
        end
        else begin
            PC_out        <= PC_in;
            PC_plus4_out  <= PC_plus4_in;
            ReadData1_out <= ReadData1_in;
            ReadData2_out <= ReadData2_in;
            Imm_out       <= Imm_in;
            opcode_out    <= opcode_in;
            rd_out        <= rd_in;
            funct3_out    <= funct3_in;
            funct7_out    <= funct7_in;
            ctrl_out      <= ctrl_in;
            rs1_out       <= rs1_in;
            rs2_out       <= rs2_in;
        end
    end
endmodule