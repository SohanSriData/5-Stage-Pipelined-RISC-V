`timescale 1ns / 1ps




module forwarding_unit(
    input logic [4:0] rs1_EX,
    input logic [4:0] rs2_EX,

    input logic [4:0] rd_MEM,
    input logic [4:0] rd_WB,

    input logic RegWrite_MEM,
    input logic RegWrite_WB,

    output logic [1:0] ForwardA,
    output logic [1:0] ForwardB
);

always_comb begin

    ForwardA = 2'b00;
    ForwardB = 2'b00;

    //--------------------------------------------------
    // EX hazard
    //--------------------------------------------------

    if(RegWrite_MEM &&
       (rd_MEM != 0) &&
       (rd_MEM == rs1_EX))
        ForwardA = 2'b10;

    if(RegWrite_MEM &&
       (rd_MEM != 0) &&
       (rd_MEM == rs2_EX))
        ForwardB = 2'b10;

    //--------------------------------------------------
    // MEM hazard
    //--------------------------------------------------

    if(RegWrite_WB &&
       (rd_WB != 0) &&
       !(RegWrite_MEM &&
         (rd_MEM != 0) &&
         (rd_MEM == rs1_EX)) &&
       (rd_WB == rs1_EX))
        ForwardA = 2'b01;

    if(RegWrite_WB &&
       (rd_WB != 0) &&
       !(RegWrite_MEM &&
         (rd_MEM != 0) &&
         (rd_MEM == rs2_EX)) &&
       (rd_WB == rs2_EX))
        ForwardB = 2'b01;

end

endmodule
