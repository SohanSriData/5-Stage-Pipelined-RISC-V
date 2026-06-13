`timescale 1ns / 1ps


module Imm_Gen (
    input  logic [31:0] instr,
    output logic [31:0] imm_out
);

    import risc_types_pkg::*;

    logic [6:0] opcode;

    assign opcode = instr[6:0];

    always_comb begin

        imm_out = 32'b0;

        case (opcode)

            // I-Type
            OPIMM,
            LOAD,
            JALR:
                imm_out = {{20{instr[31]}},
                           instr[31:20]};

            // S-Type
            STORE:
                imm_out = {{20{instr[31]}},
                           instr[31:25],
                           instr[11:7]};

            // B-Type
            BRANCH:
                imm_out = {{19{instr[31]}},
                           instr[31],
                           instr[7],
                           instr[30:25],
                           instr[11:8],
                           1'b0};

            // U-Type
            LUI,
            AUIPC:
                imm_out = {instr[31:12],
                           12'b0};

            // J-Type
            JAL:
                imm_out = {{11{instr[31]}},
                           instr[31],
                           instr[19:12],
                           instr[20],
                           instr[30:21],
                           1'b0};

            default:
                imm_out = 32'b0;

        endcase

    end

endmodule