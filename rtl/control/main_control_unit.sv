`timescale 1ns / 1ps



import risc_types_pkg::*;

module control_unit(
    input  opcode_types opcode,

    output control_sigs ctrl
);
      
    always_comb begin
        
        ctrl = '0;
        
        case(opcode)
            //R-type
            OP: begin
                ctrl.RegWrite = 1;
                ctrl.ALUSrcB = 0;
                ctrl.ALUOp = 2'b10;
            end
            //I-type
            OPIMM: begin
                ctrl.RegWrite = 1;
                ctrl.ALUSrcB = 1;
                ctrl.ALUOp = 2'b11;
            end
            //Loads
            LOAD: begin
                ctrl.RegWrite = 1;
                ctrl.MemRead =1;
                ctrl.MemToReg =1;
                ctrl.ALUSrcB = 1'b1;
                ctrl.ALUOp = 2'b00; 
            end
            //Stores
            STORE: begin
                ctrl.MemWrite =1;
                ctrl.ALUSrcB = 1;
                ctrl.ALUOp = 2'b00;
            end
            //Branches
            BRANCH: begin
                ctrl.Branch =1;
                ctrl.ALUOp = 2'b01;
            end
            JAL: begin
                ctrl.RegWrite = 1;
                ctrl.Jump =1;
            end
            
            JALR: begin
                ctrl.RegWrite = 1;
                ctrl.Jump = 1;
                ctrl.ALUSrcB = 1;
            end
            
            LUI: begin
                ctrl.RegWrite = 1;
                ctrl.ALUSrcA  = 2'b10; // Select 0
                ctrl.ALUSrcB   = 1;     // Select Immediate
                ctrl.ALUOp    = 2'b00; // Force ADD in ALU_control
            end
            
            AUIPC: begin
                ctrl.RegWrite = 1;
                ctrl.ALUSrcA  = 2'b01; // Select PC_current
                ctrl.ALUSrcB   = 1;     // Select Immediate
                ctrl.ALUOp    = 2'b00; // Force ADD in ALU_control
            end
            
            default: ctrl = '0;
            
        endcase
        
    end
    
    
endmodule
