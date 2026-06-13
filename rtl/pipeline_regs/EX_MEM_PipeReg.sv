`timescale 1ns / 1ps



import risc_types_pkg::*;

module EX_MEM_PipeReg (
    input logic Clk,
    input logic Reset,

    // Data Inputs
    input logic [31:0] ALUResult_in,
    input logic [31:0] StoreData_in,
    input logic [31:0] PC_plus4_in,
    input logic [4:0] rd_in,
    input control_sigs ctrl_in,
    input logic [2:0] funct3_in,

    // Data Outputs
    output logic [31:0] ALUResult_out,
    output logic [31:0] StoreData_out,
    output logic [31:0] PC_plus4_out,
    output logic [4:0] rd_out,
    output control_sigs ctrl_out,
    output logic [2:0] funct3_out
);
    always_ff @(posedge Clk) begin
        if (!Reset) begin
            ALUResult_out <= '0;
            StoreData_out <= '0;
            PC_plus4_out  <= '0;
            rd_out        <= '0;
            ctrl_out      <= '0;
            funct3_out    <= '0;
        end
        else begin
            ALUResult_out <= ALUResult_in;
            StoreData_out <= StoreData_in;
            PC_plus4_out  <= PC_plus4_in;
            rd_out        <= rd_in;
            ctrl_out      <= ctrl_in;
            funct3_out    <= funct3_in;
        end
    end
endmodule