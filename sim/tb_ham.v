`timescale 1ns / 1ps

//==============================================================================
// RISC32 Hamming Weight Sum Testbench
// Calculates sum of Hamming weights for 5 numbers
//==============================================================================

module tb_hamming_sum();

    reg clk;
    reg reset;
    wire [31:0] result_reg_out;
    wire halted;
    
    risc32_top dut (
        .clk(clk),
        .reset(reset),
        .result_reg_out(result_reg_out),
        .halted(halted)
    );
    
    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    integer cycle_count = 0;
    
    always @(posedge clk) begin
        if (!reset) cycle_count = cycle_count + 1;
    end
    
    initial begin
        $display("================================================================================");
        $display("HAMMING WEIGHT SUM TESTBENCH");
        $display("Task: Sum Hamming weights of 5 numbers from memory");
        $display("Test Data:");
        $display("  Mem[24] = 0x0000000F (Hamming=4)");
        $display("  Mem[32] = 0x000000FF (Hamming=8)");
        $display("  Mem[40] = 0x00000FFF (Hamming=12)");
        $display("  Mem[48] = 0x0000FFFF (Hamming=16)");
        $display("  Mem[56] = 0x000FFFFF (Hamming=20)");
        $display("Expected Result: R3 = 60");
        $display("================================================================================\n");
        
        reset = 1;
        #15;
        reset = 0;
        
        $display("Time\t Cycle\t PC\t\t IR\t\t\t State\t R3\t R4\t R5\t R6\t R7\t Halted");
        $display("------------------------------------------------------------------------------------");
        
        repeat(1000) begin
            @(posedge clk);
            #1;
            
            $display("%0t\t %0d\t 0x%h\t 0x%h\t %0d\t %0d\t %0d\t %0d\t %0d\t %0d\t %0b",
                     $time, cycle_count, 
                     dut.pc_out, 
                     dut.ir_out,
                     dut.control_unit.state,
                     dut.datapath_unit.reg_file.reg_file[3],  // R3 - Total
                     dut.datapath_unit.reg_file.reg_file[4],  // R4 - Counter
                     dut.datapath_unit.reg_file.reg_file[5],  // R5 - Address
                     dut.datapath_unit.reg_file.reg_file[6],  // R6 - Data
                     dut.datapath_unit.reg_file.reg_file[7],  // R7 - Hamming
                     halted);
            
            if (halted) begin
                #50;
                $display("\n================================================================================");
                $display("PROCESSOR HALTED AT CYCLE %0d", cycle_count);
                $display("================================================================================");
                
                $display("\nFinal Register Values:");
                $display("  R3 (Total Sum) = %0d (0x%h)", 
                         dut.datapath_unit.reg_file.reg_file[3],
                         dut.datapath_unit.reg_file.reg_file[3]);
                $display("  R4 (Counter)   = %0d", 
                         dut.datapath_unit.reg_file.reg_file[4]);
                $display("  R5 (Address)   = %0d", 
                         dut.datapath_unit.reg_file.reg_file[5]);
                
                $display("\n================================================================================");
                $display("VERIFICATION");
                $display("================================================================================");
                
                if (dut.datapath_unit.reg_file.reg_file[3] == 32'd60) begin
                    $display("✅ R3 = 60 - PASS (Correct Hamming weight sum!)");
                    $display("   4 + 8 + 12 + 16 + 20 = 60");
                end else begin
                    $display("❌ R3 = %0d - FAIL (expected 60)", 
                             dut.datapath_unit.reg_file.reg_file[3]);
                end
                
                if (dut.datapath_unit.reg_file.reg_file[4] == 32'hFFFFFFFF) begin
                    $display("✅ R4 = -1 - PASS (Counter exhausted)");
                end else begin
                    $display("⚠️  R4 = %0d (expected -1)", 
                             dut.datapath_unit.reg_file.reg_file[4]);
                end
                
                if (dut.datapath_unit.reg_file.reg_file[3] == 32'd60) begin
                    $display("\n✅✅✅ ALL TESTS PASSED ✅✅✅");
                end else begin
                    $display("\n❌❌❌ TESTS FAILED ❌❌❌");
                end
                
                $display("================================================================================\n");
                $finish;
            end
        end
        
        $display("\n❌ TEST TIMEOUT");
        $finish;
    end
    
    // Memory load tracking
    initial begin
        $display("\n[MEMORY READ TRACKING]");
        $display("--------------------------------------------------------------------------------");
        repeat(1000) begin
            @(posedge clk);
            if (!reset && dut.mem_read) begin
                #1;
                $display("[%0t ns] MEM READ -> Addr=0x%h", $time, dut.mem_addr);
            end
            if (halted) $finish;
        end
    end

endmodule
