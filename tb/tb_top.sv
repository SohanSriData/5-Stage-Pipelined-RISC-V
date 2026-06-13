`timescale 1ns / 1ps

module tb_top;

    logic clk;
    logic reset;
    integer cycle;

    top dut(
        .clk(clk),
        .reset(reset)
    );

    //--------------------------------------------
    // Clock Generation
    //--------------------------------------------
    initial begin
        clk = 0;
        cycle = 0;
        forever #5 clk = ~clk;
    end

    // Cycle counter (Active when reset is HIGH/1)
    always @(posedge clk) begin
        if (!reset) cycle <= 0;
        else cycle <= cycle + 1;
    end

    //--------------------------------------------
    // Automated Halt Condition (Deadlock / End)
    //--------------------------------------------
    logic [31:0] last_pc;
    integer pc_stall_count;

    always @(posedge clk) begin
        if (!reset) begin  // When held in reset (0)
            last_pc <= 32'hFFFFFFFF;
            pc_stall_count <= 0;
        end else begin     // Normal operation (1)
            if (dut.PC_current_IF == last_pc) begin
                pc_stall_count <= pc_stall_count + 1;
            end else begin
                pc_stall_count <= 0;
            end
            last_pc <= dut.PC_current_IF;

            if (pc_stall_count > 5) begin
                $display("\n=======================================================");
                $display(" TERMINATION: PC stalled at %h for 5 consecutive cycles.", last_pc);
                $display("=======================================================\n");
                $display("----- FINAL REGISTER VALUES -----");
                $display("x1: %0d | x2: %0d | x3: %0d | x4: %0d", dut.dbg_x1, dut.dbg_x2, dut.dbg_x3, dut.dbg_x4);
                $display("x5: %0d | x6: %0d | x7: %0d | x8: %0d", dut.dbg_x5, dut.dbg_x6, dut.dbg_x7, dut.dbg_x8);
                $display("---------------------------------\n");
                $finish;
            end
            
            if (cycle > 5000) begin
                $display("ERROR: Simulation timed out.");
                $finish;
            end
        end
    end

    //--------------------------------------------
    // Pipeline State Logger 
    //--------------------------------------------
    always @(negedge clk) begin
        // Only print logs when NOT in reset
        if (reset) begin 
            $display("--------------------------------------------------------------------------------------------------");
            $display("Cycle: %4d | PC: %h", cycle, dut.PC_current_IF);
            $display("  [IF]  Instr: %h", dut.Instruction_IF);
            $display("  [ID]  Instr: %h | rs1: %0d | rs2: %0d | rd: %0d", dut.Instruction_ID, dut.rs1_ID, dut.rs2_ID, dut.rd_ID);
            $display("  [EX]  ALU_A: %8h | ALU_B: %8h | ALURes: %8h | rd_EX: %0d", dut.ALU_A_EX, dut.ALU_B_EX, dut.ALUResult_EX, dut.rd_EX);
            $display("  [MEM] MemWe: %b        | Addr:  %8h | WData:  %8h | RData: %8h", dut.control_MEM.MemWrite, dut.ALUResult_MEM, dut.StoreData_MEM, dut.MemReadDataFormatted_MEM);
            $display("  [WB]  RegWe: %b        | rd_WB: %0d        | WData:  %8h", dut.control_WB.RegWrite, dut.rd_WB, dut.WriteBackData_WB);
            $display("  [Reg] x1:%0d  x2:%0d  x3:%0d  x4:%0d  x5:%0d  x6:%0d  x7:%0d", dut.dbg_x1, dut.dbg_x2, dut.dbg_x3, dut.dbg_x4, dut.dbg_x5, dut.dbg_x6, dut.dbg_x7);
        end
    end

    //--------------------------------------------
    // Initialization (Active-Low Reset Sequence)
    //--------------------------------------------
    initial begin
        reset = 1'b1;
        repeat(2) @(posedge clk);
        reset = 1'b0;
        #1 reset = 1'b1;
    end

endmodule