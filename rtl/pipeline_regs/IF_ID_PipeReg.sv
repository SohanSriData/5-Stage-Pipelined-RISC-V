`timescale 1ns / 1ps



module IF_ID_PipeReg (
    input  logic Clk,
    input  logic Reset,
    input  logic WriteEnable,
    input  logic Flush,         // NEW: Required to squash mispredicted instructions
    
    input  logic [31:0] PC_in,
    input  logic [31:0] PC_plus4_in, // NEW: Need this for Jump writebacks
    input  logic [31:0] Instr_in,
    
    output logic [31:0] PC_out,
    output logic [31:0] PC_plus4_out, 
    output logic [31:0] Instr_out
);
    always_ff @(posedge Clk) begin
        if (!Reset || Flush) begin
            PC_out       <= 32'b0;
            PC_plus4_out <= 32'b0;
            Instr_out    <= 32'b0; // NOP
        end
        else if (WriteEnable) begin
            PC_out       <= PC_in;
            PC_plus4_out <= PC_plus4_in;
            Instr_out    <= Instr_in;
        end
    end
endmodule