
package risc_types_pkg;

typedef enum logic [3:0] {
    ALU_ADD,
    ALU_SUB,
    ALU_AND,
    ALU_OR,
    ALU_XOR,
    ALU_SLT,
    ALU_SLTU,
    ALU_SLL,
    ALU_SRL,
    ALU_SRA
} alu_ops;

typedef enum logic [2:0] {
        IMM_I,
        IMM_S,
        IMM_B,
        IMM_U,
        IMM_J,
        IMM_NONE
    } imm_types;
    
typedef struct packed {
    logic       RegWrite;
    logic       MemRead;
    logic       MemWrite;
    logic       MemToReg;
    logic [1:0] ALUSrcA; // ADDED: 00 = rs1, 01 = PC, 10 = Zero
    logic       ALUSrcB;  // (Implicitly ALUSrcB)
    logic       Branch;
    logic       Jump;
    logic [1:0] ALUOp;
} control_sigs; 

typedef enum logic [6:0] {
    OP      = 7'b0110011,
    OPIMM   = 7'b0010011,
    LOAD    = 7'b0000011,
    STORE   = 7'b0100011,
    BRANCH  = 7'b1100011,
    JAL     = 7'b1101111,
    JALR    = 7'b1100111,
    LUI     = 7'b0110111,
    AUIPC   = 7'b0010111
} opcode_types;

endpackage