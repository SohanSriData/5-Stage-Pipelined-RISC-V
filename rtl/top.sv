`timescale 1ns / 1ps

module top(
    input  logic clk,
    input  logic reset   
);
    import risc_types_pkg::*;
     
    // Stage 1: Instruction Fetch (IF)
    logic        PC_write;
    logic [31:0] PC_current_IF;
    logic [31:0] PC_next_IF;
    logic [31:0] PC_plus4_IF;
    logic [31:0] Instruction_IF;

    
    assign PC_write = PCWrite_Hazard;

    PC PC_inst(
        .Clk(clk),
        .Reset(reset),
        .PC_write(PC_write),
        .PC_in(PC_next_IF),
        .PC_out(PC_current_IF)
    );

    PC_adder PC_adder_inst(
        .PC_in(PC_current_IF),
        .PC_out(PC_plus4_IF)    
    );

    instruction_mem IMEM_inst(
        .address(PC_current_IF),
        .instruction(Instruction_IF)
    );

    // IF/ID Pipeline Register
    logic [31:0] PC_current_ID;
    logic [31:0] PC_plus4_ID;
    logic [31:0] Instruction_ID;
    logic        Flush_Pipeline; 
    
    IF_ID_PipeReg if_id_reg(
        .Clk(clk),
        .Reset(reset), 
        .WriteEnable(IF_ID_Write_Hazard),     
        .Flush(Flush_Pipeline),  
        .PC_in(PC_current_IF),
        .PC_plus4_in(PC_plus4_IF),
        .Instr_in(Instruction_IF),
        
        .PC_out(PC_current_ID),
        .PC_plus4_out(PC_plus4_ID),
        .Instr_out(Instruction_ID)
    );

    // Stage 2: Instruction Decode (ID)

    logic [6:0]  opcode_raw_ID;
    opcode_types opcode_ID;
    logic [4:0]  rd_ID;
    logic [4:0]  rs1_ID;
    logic [4:0]  rs2_ID;
    logic [2:0]  funct3_ID;
    logic [6:0]  funct7_ID;
    logic [31:0] imm_ext_ID;
    
    control_sigs control_ID;
    logic [31:0] ReadData1_ID;
    logic [31:0] ReadData2_ID;

    instruction_parser parse(
        .instruction(Instruction_ID),
        .funct7(funct7_ID),
        .rs2(rs2_ID),
        .rs1(rs1_ID),
        .funct3(funct3_ID),
        .rd(rd_ID),
        .opcode(opcode_raw_ID) 
    );
    
    assign opcode_ID = opcode_types'(opcode_raw_ID); 
                             
    control_unit cu(
        .opcode(opcode_ID),
        .ctrl(control_ID)
    );

    Imm_Gen immgen(
        .instr(Instruction_ID),
        .imm_out(imm_ext_ID)
    );

    register_file registers(
        .Clk(clk),
        .Reset(reset),
        .rs1(rs1_ID),
        .rs2(rs2_ID),
        .rd(rd_WB),                      
        .WriteData(WriteBackData_WB),    
        .RegWrite(control_WB.RegWrite),  
        
        .ReadData1(ReadData1_ID),
        .ReadData2(ReadData2_ID)
    );

    logic [31:0] dbg_x1, dbg_x2, dbg_x3, dbg_x4, dbg_x5, dbg_x6, dbg_x7, dbg_x8;
    assign dbg_x1 = registers.registers[1];
    assign dbg_x2 = registers.registers[2];
    assign dbg_x3 = registers.registers[3];
    assign dbg_x5 = registers.registers[5];
    assign dbg_x4 = registers.registers[4];
    assign dbg_x6 = registers.registers[6];
    assign dbg_x7 = registers.registers[7];
    assign dbg_x8 = registers.registers[8];

    // ID/EX Pipeline Register
    logic [31:0] PC_current_EX;
    logic [31:0] PC_plus4_EX;
    logic [31:0] ReadData1_EX;
    logic [31:0] ReadData2_EX;
    logic [31:0] imm_ext_EX;
    logic [6:0]  opcode_EX;
    logic [4:0]  rd_EX;
    logic [4:0] rs1_EX;
    logic [4:0] rs2_EX;
    logic [2:0]  funct3_EX;
    logic [6:0]  funct7_EX;
    control_sigs control_EX;

    ID_EX_PipeReg id_ex_reg(
        .Clk(clk),
        .Reset(reset),
        .Flush(Flush_Pipeline || ID_EX_Flush_Hazard), 
        .PC_in(PC_current_ID),
        .PC_plus4_in(PC_plus4_ID),
        .ReadData1_in(ReadData1_ID),
        .ReadData2_in(ReadData2_ID),
        .Imm_in(imm_ext_ID),
        .opcode_in(opcode_raw_ID),
        .rd_in(rd_ID),
        .rs1_in(rs1_ID),
        .rs2_in(rs2_ID),
        .funct3_in(funct3_ID),
        .funct7_in(funct7_ID),
        .ctrl_in(control_ID),
        
        .PC_out(PC_current_EX),
        .PC_plus4_out(PC_plus4_EX),
        .ReadData1_out(ReadData1_EX),
        .ReadData2_out(ReadData2_EX),
        .Imm_out(imm_ext_EX),
        .opcode_out(opcode_EX),
        .rd_out(rd_EX),
        .rs1_out(rs1_EX),
        .rs2_out(rs2_EX),
        .funct3_out(funct3_EX),
        .funct7_out(funct7_EX),
        .ctrl_out(control_EX)
    );

    // Stage 3: Execute (EX)

    logic [31:0] ALU_A_EX;
    logic [31:0] ALU_B_EX;
    logic [31:0] ALUResult_EX;
    logic        Zero_EX;
    logic [31:0] BranchTarget_EX;
    logic        BranchTaken_EX;
    logic [31:0] JALRTargetRaw_EX;
    logic [31:0] JALRTarget_EX;
    logic [1:0]  PCSrc_EX;
    alu_ops      ALUCtrl_EX;
    logic [1:0] ForwardA;
    logic [1:0] ForwardB;
    logic [31:0] ForwardedA;
    logic [31:0] ForwardedB;
    
    logic PCWrite_Hazard;   
    logic IF_ID_Write_Hazard;
    logic ID_EX_Flush_Hazard;

    alu_control alu_ctrl(
        .ALUOp(control_EX.ALUOp),
        .funct3(funct3_EX),
        .funct7(funct7_EX),
        .ALUCtrl(ALUCtrl_EX)
    );
    
    forwarding_unit fwd(
    .rs1_EX(rs1_EX),
    .rs2_EX(rs2_EX),

    .rd_MEM(rd_MEM),
    .rd_WB(rd_WB),

    .RegWrite_MEM(control_MEM.RegWrite),
    .RegWrite_WB(control_WB.RegWrite),

    .ForwardA(ForwardA),
    .ForwardB(ForwardB)
);
    
    
    always_comb begin
    case(ForwardA)
        2'b00:
            ForwardedA = ReadData1_EX;
        2'b01:
            ForwardedA = WriteBackData_WB;
        2'b10:
            ForwardedA = ALUResult_MEM;
        default:
            ForwardedA = ReadData1_EX;
    endcase
    end

    always_comb begin
    case(ForwardB)
        2'b00:
            ForwardedB = ReadData2_EX;
        2'b01:
            ForwardedB = WriteBackData_WB;
        2'b10:
            ForwardedB = ALUResult_MEM;
        default:
            ForwardedB = ReadData2_EX;
    endcase
    end
    
    
    always_comb begin
        case(control_EX.ALUSrcA)
            2'b00: ALU_A_EX = ForwardedA;
            2'b01: ALU_A_EX = PC_current_EX;
            2'b10: ALU_A_EX = 32'b0;
            default: ALU_A_EX = ForwardedA;
        endcase
    end
    
    
    hazard_unit hazard(
    .MemRead_EX(control_EX.MemRead),
    .rd_EX(rd_EX),

    .rs1_ID(rs1_ID),
    .rs2_ID(rs2_ID),

    .PCWrite(PCWrite_Hazard),
    .IF_ID_Write(IF_ID_Write_Hazard),
    .ID_EX_Flush(ID_EX_Flush_Hazard)
);

    mux m1(
    .sel(control_EX.ALUSrcB),
    .a(ForwardedB),
    .b(imm_ext_EX),
    .y(ALU_B_EX)
    );

    ALU alu(
        .a(ALU_A_EX), 
        .b(ALU_B_EX),
        .control(ALUCtrl_EX),
        .Result(ALUResult_EX),
        .Zero(Zero_EX)
    );

    adder add_branch(
        .A(PC_current_EX), 
        .B(imm_ext_EX), 
        .out(BranchTarget_EX)
    );
    
    adder jalr_adder(
        .A(ReadData1_EX),
        .B(imm_ext_EX),
        .out(JALRTargetRaw_EX)
    );
    
    assign JALRTarget_EX = {JALRTargetRaw_EX[31:1], 1'b0};                

    branch_unit branch_logic(
        .rs1_data(ForwardedA),
        .rs2_data(ForwardedB),
        .funct3(funct3_EX),
        .take_branch(BranchTaken_EX)
    );
    
    always_comb begin
        PCSrc_EX = 2'b00;
        if(control_EX.Branch && BranchTaken_EX)
            PCSrc_EX = 2'b01;
        if(opcode_types'(opcode_EX) == JAL)
            PCSrc_EX = 2'b10;
        if(opcode_types'(opcode_EX) == JALR)
            PCSrc_EX = 2'b11;
    end             

    assign Flush_Pipeline = (PCSrc_EX != 2'b00);

    mux4_1 pc_mux(
        .sel(PCSrc_EX),
        .a(PC_plus4_IF),     
        .b(BranchTarget_EX), 
        .c(BranchTarget_EX), 
        .d(JALRTarget_EX),   
        .y(PC_next_IF)
    );

    // EX/MEM Pipeline Register

    logic [31:0] ALUResult_MEM;
    logic [31:0] StoreData_MEM;
    logic [31:0] PC_plus4_MEM;
    logic [4:0]  rd_MEM;
    control_sigs control_MEM;
    
    logic [31:0] StoreDataForwarded_EX;

    always_comb begin
        StoreDataForwarded_EX = ReadData2_EX;
    
        if(control_MEM.RegWrite &&
           rd_MEM != 0 &&
           rd_MEM == rs2_EX)
            StoreDataForwarded_EX = ALUResult_MEM;
    
        else if(control_WB.RegWrite &&
                rd_WB != 0 &&
                rd_WB == rs2_EX)
            StoreDataForwarded_EX = WriteBackData_WB;
    end
    
    EX_MEM_PipeReg ex_mem_reg(
        .Clk(clk),
        .Reset(reset),
        .ALUResult_in(ALUResult_EX),
        .StoreData_in(StoreDataForwarded_EX), 
        .PC_plus4_in(PC_plus4_EX),
        .rd_in(rd_EX),
        .ctrl_in(control_EX),
        .funct3_in(funct3_EX),    
        
        .ALUResult_out(ALUResult_MEM),
        .StoreData_out(StoreData_MEM),
        .PC_plus4_out(PC_plus4_MEM),
        .rd_out(rd_MEM),
        .ctrl_out(control_MEM),
        .funct3_out(funct3_MEM)
    );

    // Stage 4: Memory (MEM)
 
    logic [31:0] MemReadDataRaw_MEM;
    logic [31:0] MemReadDataFormatted_MEM;
    logic [3:0]  MemWriteMask_MEM;
    logic [31:0] AlignedStoreData_MEM;
    logic [2:0] funct3_MEM;

    // 1. Generate Write Mask and Align Store Data
    always_comb begin
        MemWriteMask_MEM = 4'b0000;
        AlignedStoreData_MEM = StoreData_MEM;

        if (control_MEM.MemWrite) begin
            case (funct3_MEM[1:0])
                2'b00: begin // SB
                    MemWriteMask_MEM = 4'b0001 << ALUResult_MEM[1:0];
                    AlignedStoreData_MEM = {4{StoreData_MEM[7:0]}}; 
                end
                2'b01: begin // SH
                    MemWriteMask_MEM = 4'b0011 << {ALUResult_MEM[1], 1'b0};
                    AlignedStoreData_MEM = {2{StoreData_MEM[15:0]}};
                end
                2'b10: begin // SW
                    MemWriteMask_MEM = 4'b1111;
                    AlignedStoreData_MEM = StoreData_MEM;
                end
                default: MemWriteMask_MEM = 4'b0000;
            endcase
        end
    end

    data_memory dmem(
        .Clk(clk),
        .Address(ALUResult_MEM),
        .WriteData(AlignedStoreData_MEM),
        .WriteMask(MemWriteMask_MEM),
        .ReadData(MemReadDataRaw_MEM)
    );

    logic [7:0]  extracted_byte;
    logic [15:0] extracted_half;

    assign extracted_byte = MemReadDataRaw_MEM >> (ALUResult_MEM[1:0] * 8);
    assign extracted_half = MemReadDataRaw_MEM >> ({ALUResult_MEM[1], 1'b0} * 8);

    always_comb begin
        case (funct3_MEM)
            3'b000: MemReadDataFormatted_MEM = {{24{extracted_byte[7]}}, extracted_byte};   // LB
            3'b001: MemReadDataFormatted_MEM = {{16{extracted_half[15]}}, extracted_half}; // LH
            3'b010: MemReadDataFormatted_MEM = MemReadDataRaw_MEM;                            // LW
            3'b100: MemReadDataFormatted_MEM = {24'b0, extracted_byte};                    // LBU
            3'b101: MemReadDataFormatted_MEM = {16'b0, extracted_half};                    // LHU
            default: MemReadDataFormatted_MEM = MemReadDataRaw_MEM;
        endcase
    end

    // MEM/WB Pipeline Register

    logic [31:0] ALUResult_WB;
    logic [31:0] MemReadData_WB;
    logic [31:0] PC_plus4_WB;
    logic [4:0]  rd_WB;
    control_sigs control_WB;

    MEM_WB_PipeReg mem_wb_reg(
        .Clk(clk),
        .Reset(reset),
        .ALUResult_in(ALUResult_MEM),
        .MemData_in(MemReadDataFormatted_MEM),
        .PC_plus4_in(PC_plus4_MEM),
        .rd_in(rd_MEM),
        .ctrl_in(control_MEM),
        
        .ALUResult_out(ALUResult_WB),
        .MemData_out(MemReadData_WB),
        .PC_plus4_out(PC_plus4_WB),
        .rd_out(rd_WB),
        .ctrl_out(control_WB)
    );

    // Stage 5: Writeback (WB)

    logic [31:0] WriteBackData_WB;
    logic [1:0]  WriteBackSel_WB;
    
    always_comb begin
        WriteBackSel_WB = 2'b00;
        if(control_WB.MemToReg) WriteBackSel_WB = 2'b01;
        if(control_WB.Jump)     WriteBackSel_WB = 2'b10;
    end

    mux4_1 wb_mux(
        .sel(WriteBackSel_WB),
        .a(ALUResult_WB),     
        .b(MemReadData_WB),   
        .c(PC_plus4_WB),      
        .d(32'd0),            
        .y(WriteBackData_WB)
    );

endmodule