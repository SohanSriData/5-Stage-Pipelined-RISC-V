`timescale 1ns / 1ps





module register_file(
    input logic Clk, Reset,
    input logic [4:0] rs1,
    input logic [4:0] rs2,
    input logic [4:0] rd,
    input logic [31:0] WriteData,
    input logic RegWrite,
    
    output logic [31:0] ReadData1,
    output logic [31:0] ReadData2
    );
    
    reg [31:0] registers [31:0];
    
    integer i;
    always_ff@(posedge Clk or negedge Reset) begin
        if(!Reset) begin
            for(i=0; i<32; i++) 
                registers[i] <= 32'd0;
        end
        
        else if(RegWrite && (rd != 5'd0)) begin
            registers[rd] <= WriteData;
        end
        
    end
    
    // Checks if we are writing to the same register we are reading (and it isn't x0)
    assign ReadData1 = (rs1 == 5'd0) ? 32'd0 : 
                       ((RegWrite && (rd == rs1)) ? WriteData : registers[rs1]);
    
    assign ReadData2 = (rs2 == 5'd0) ? 32'd0 : 
                       ((RegWrite && (rd == rs2)) ? WriteData : registers[rs2]);
        
    
endmodule
