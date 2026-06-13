`timescale 1ns / 1ps
 
 


module instruction_mem(
    input logic [31:0] address,
    output logic [31:0] instruction    
    );
    
    logic [31:0] mem [0:255];
    
    //    funct7 =7, rs2 =5, rs1 = 5, funct3 =3, rd = 5, opcode =7
    
    initial begin

    integer i;

    for(i = 0; i < 256; i = i + 1)
            mem[i] = 32'h00000013;
            
        $readmemh("imem.mem", mem); 
    end
      
    
    assign instruction = mem[address[31:2]];
    
endmodule
