`timescale 1ns / 1ps




module data_memory(
    input logic Clk,
    input logic [31:0] Address,
    input logic [31:0] WriteData,
    input logic [3:0]  WriteMask,
    output logic [31:0] ReadData
);

    logic [31:0] memory [0:1023]; 
    logic [29:0] word_addr;

    initial begin
        $readmemh("dmem.mem", memory);
    end

    assign word_addr = Address[31:2];

    assign ReadData = memory[word_addr];

    always_ff @(posedge Clk) begin
        if (WriteMask[0]) memory[word_addr][7:0]   <= WriteData[7:0];
        if (WriteMask[1]) memory[word_addr][15:8]  <= WriteData[15:8];
        if (WriteMask[2]) memory[word_addr][23:16] <= WriteData[23:16];
        if (WriteMask[3]) memory[word_addr][31:24] <= WriteData[31:24];
    end

endmodule