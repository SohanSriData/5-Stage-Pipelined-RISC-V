`timescale 1ns / 1ps


import risc_types_pkg::*;

module MEM_WB_PipeReg (
    input logic Clk,
    input logic Reset,
    
    input logic [31:0] ALUResult_in,
    input logic [31:0] MemData_in,
    input logic [31:0] PC_plus4_in,
    input logic [4:0] rd_in,
    input control_sigs ctrl_in,
    
    output logic [31:0] ALUResult_out,
    output logic [31:0] MemData_out,
    output logic [31:0] PC_plus4_out,
    output logic [4:0] rd_out,
    output control_sigs ctrl_out
);
    always_ff @(posedge Clk) begin
        if (!Reset) begin
            ALUResult_out <= '0;
            MemData_out   <= '0;
            PC_plus4_out  <= '0;
            rd_out        <= '0;
            ctrl_out      <= '0;
        end
        else begin
            ALUResult_out <= ALUResult_in;
            MemData_out   <= MemData_in;
            PC_plus4_out  <= PC_plus4_in;
            rd_out        <= rd_in;
            ctrl_out      <= ctrl_in;
        end
    end
endmodule