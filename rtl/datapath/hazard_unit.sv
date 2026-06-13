`timescale 1ns / 1ps



module hazard_unit(
    input  logic        MemRead_EX,
    input  logic [4:0]  rd_EX,
    input  logic [4:0]  rs1_ID,
    input  logic [4:0]  rs2_ID,
    output logic        PCWrite,
    output logic        IF_ID_Write,
    output logic        ID_EX_Flush
);

always_comb begin

    PCWrite     = 1'b1;
    IF_ID_Write = 1'b1;
    ID_EX_Flush = 1'b0;

    if ( MemRead_EX &&
         (rd_EX != 0) &&
         ((rd_EX == rs1_ID) || (rd_EX == rs2_ID))
       )
    begin
        PCWrite     = 1'b0;
        IF_ID_Write = 1'b0;
        ID_EX_Flush = 1'b1;
    end

end

endmodule