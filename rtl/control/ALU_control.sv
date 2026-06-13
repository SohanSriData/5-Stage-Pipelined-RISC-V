`timescale 1ns / 1ps


import risc_types_pkg::*;
module alu_control (

    input  logic [1:0] ALUOp,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    output alu_ops ALUCtrl

);


    always_comb begin

        ALUCtrl = ALU_ADD;

        case (ALUOp)
            // Load/Store
            2'b00:
                ALUCtrl = ALU_ADD;
            // Branch
            2'b01:
                ALUCtrl = ALU_SUB;
            // R-Type
            2'b10: begin
                case (funct3)
                    3'b000:
                        ALUCtrl = (funct7 == 7'b0100000)? ALU_SUB:ALU_ADD;
                    3'b111: ALUCtrl = ALU_AND;
                    3'b110: ALUCtrl = ALU_OR;
                    3'b100: ALUCtrl = ALU_XOR;
                    3'b001: ALUCtrl = ALU_SLL;
                    3'b101: ALUCtrl = (funct7 == 7'b0100000)?ALU_SRA:ALU_SRL;
                    3'b010: ALUCtrl = ALU_SLT;
                    3'b011: ALUCtrl = ALU_SLTU;
                endcase
            end
            // I-Type Arithmetic
            2'b11: begin
                case (funct3)

                    3'b000: ALUCtrl = ALU_ADD;   // ADDI
                    3'b111: ALUCtrl = ALU_AND;   // ANDI
                    3'b110: ALUCtrl = ALU_OR;    // ORI
                    3'b100: ALUCtrl = ALU_XOR;   // XORI
                    3'b001: ALUCtrl = ALU_SLL;   // SLLI
                    3'b101: ALUCtrl = (funct7 == 7'b0100000)? ALU_SRA:ALU_SRL;
                    3'b010: ALUCtrl = ALU_SLT;   // SLTI
                    3'b011: ALUCtrl = ALU_SLTU;  // SLTIU
                endcase
            end

            default: ;
        endcase
    end

endmodule