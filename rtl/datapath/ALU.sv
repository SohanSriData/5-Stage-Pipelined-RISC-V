`timescale 1ns / 1ps






import risc_types_pkg::*;

module ALU(
    input alu_ops control,
    input logic [31:0] a,
    input logic [31:0] b,
    output logic [31:0] Result,
    output logic Zero,
    output logic Less,
    output logic LessU
    );
    
    always_comb begin
        
        Result = 32'd0;
        
        case(control)
            ALU_ADD : Result = a + b;
            ALU_SUB : Result = a - b;
            ALU_AND : Result = a & b;
            ALU_OR : Result = a | b;
            ALU_XOR : Result = a ^ b;
            ALU_SLT : Result = ($signed(a) < $signed(b));
            ALU_SLTU: Result = (a < b);
            ALU_SLL : Result = a << b[4:0];
            ALU_SRL : Result = a >> b[4:0];
            ALU_SRA : Result = $signed(a) >>> b[4:0];
            default : Result = '0;
            endcase
    
    end
    assign Zero = (Result == 32'd0);
    assign Less = ($signed(a) < $signed(b));
    assign LessU = (a<b);
    
    
endmodule
