`timescale 1ns / 1ps



module PC(
    input logic Clk, Reset,
    input logic PC_write,
    input logic [31:0] PC_in,
    
    output logic [31:0] PC_out
    );
    
    always_ff@(posedge Clk or negedge Reset) begin
        if(!Reset) begin
            PC_out <= 32'd0;
        end
        else if (PC_write) begin 
            PC_out <= PC_in;
        end        
    end
endmodule
