`timescale 1ns / 1ps

module tb_booth1_multiplier();
    reg clk;
    reg reset;
    wire [31:0] result_reg_out;
    wire halted;
    
    // Instantiate top-level module
    risc32_top dut (
        .clk(clk),
        .reset(reset),
        .result_reg_out(result_reg_out),
        .halted(halted)
    );
    
    // Clock generation - 10ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    integer cycle_count = 0;
    integer expected_result;
    integer M_value, Q_value;
    
    always @(posedge clk) begin
        if (!reset) cycle_count = cycle_count + 1;
    end
    
    initial begin
        $display("================================================================================");
        $display("16-BIT BOOTH MULTIPLIER TESTBENCH");
        $display("Expected: R2 contains 32-bit signed product (M x Q)");
        $display("================================================================================\n");
        
        reset = 1;
        #15;
        reset = 0;
        
        // Wait a bit for memory to initialize and read M, Q values
        repeat(10) @(posedge clk);
        #1;
        
        $display("Time\t Cyc\t PC\t\t IR\t\t\t State\t M(R1)\t Q(R2)\t A(R3)\t Q-1(R4)\t Cnt(R5)\t Halt");
        $display("------------------------------------------------------------------------------------------------------------");
        
        repeat(3000) begin
            @(posedge clk);
            #1;
            
            // Display every 10th cycle or when halted to reduce output
            if (cycle_count % 10 == 0 || cycle_count < 50 || halted) begin
                $display("%0t\t %0d\t 0x%h\t 0x%h\t %0d\t %0d\t %0d\t %0d\t\t %0d\t\t %0d\t\t %0b",
                    $time,
                    cycle_count,
                    dut.pc_out,
                    dut.ir_out,
                    dut.control_unit.state,
                    $signed(dut.datapath_unit.reg_file.reg_file[1]),  // M (R1)
                    $signed(dut.datapath_unit.reg_file.reg_file[2]),  // Q/Result (R2)
                    $signed(dut.datapath_unit.reg_file.reg_file[3]),  // A (R3)
                    dut.datapath_unit.reg_file.reg_file[4],           // Q_minus_1 (R4)
                    dut.datapath_unit.reg_file.reg_file[5],           // Counter (R5)
                    halted);
            end
            
            if (halted) begin
                #50;
                $display("\n================================================================================");
                $display("PROCESSOR HALTED AT CYCLE %0d", cycle_count);
                $display("================================================================================");
                
                $display("\nFinal Register Values:");
                $display("  R1 (M)           = %0d (0x%h)",
                    $signed(dut.datapath_unit.reg_file.reg_file[1]),
                    dut.datapath_unit.reg_file.reg_file[1]);
                $display("  R2 (Result)      = %0d (0x%h)",
                    $signed(dut.datapath_unit.reg_file.reg_file[2]),
                    dut.datapath_unit.reg_file.reg_file[2]);
                $display("  R3 (A)           = %0d (0x%h)",
                    $signed(dut.datapath_unit.reg_file.reg_file[3]),
                    dut.datapath_unit.reg_file.reg_file[3]);
                $display("  R4 (Q_minus_1)   = %0d",
                    dut.datapath_unit.reg_file.reg_file[4]);
                $display("  R5 (Counter)     = %0d",
                    $signed(dut.datapath_unit.reg_file.reg_file[5]));
                
                $display("\n================================================================================");
                $display("VERIFICATION");
                $display("================================================================================");
                
                // Check if result is correct
                if ($signed(dut.datapath_unit.reg_file.reg_file[2]) == expected_result) begin
                    $display("✅ R2 = %0d - PASS (Correct product!)",
                        $signed(dut.datapath_unit.reg_file.reg_file[2]));
                end else begin
                    $display("❌ R2 = %0d - FAIL (expected %0d)",
                        $signed(dut.datapath_unit.reg_file.reg_file[2]),
                        expected_result);
                    $display("   Difference: %0d",
                        $signed(dut.datapath_unit.reg_file.reg_file[2]) - expected_result);
                end
                
                // Check if counter exhausted
                if ($signed(dut.datapath_unit.reg_file.reg_file[5]) == -1) begin
                    $display("✅ Counter exhausted (R5 = -1) - PASS");
                end else begin
                    $display("⚠️  Counter = %0d (expected -1)",
                        $signed(dut.datapath_unit.reg_file.reg_file[5]));
                end
                
                // Overall result
                if ($signed(dut.datapath_unit.reg_file.reg_file[2]) == expected_result) begin
                    $display("\n✅✅✅ ALL TESTS PASSED ✅✅✅");
                end else begin
                    $display("\n❌❌❌ TESTS FAILED ❌❌❌");
                end
                
                $display("================================================================================\n");
                $finish;
            end
        end
        
        $display("\n❌ TEST TIMEOUT - Did not halt within 3000 cycles");
        $display("Last known state:");
        $display("  PC = 0x%h", dut.pc_out);
        $display("  R2 = %0d", $signed(dut.datapath_unit.reg_file.reg_file[2]));
        $display("  R5 = %0d", $signed(dut.datapath_unit.reg_file.reg_file[5]));
        $finish;
    end
    
    // Track branch/jump events
    initial begin
        $display("\n[CONTROL FLOW EVENTS]");
        $display("--------------------------------------------------------------------------------");
        repeat(3000) begin
            @(posedge clk);
            if (!reset && dut.pc_write_en) begin
                #1;
                if (dut.pc_src != 2'b00) begin  // Non-sequential PC update
                    $display("[%0t] Cycle %0d: Branch/Jump -> PC = 0x%h (pc_src=%0d)",
                        $time, cycle_count, dut.pc_out, dut.pc_src);
                end
            end
            if (halted) $finish;
        end
    end
    
    // Track important operations
    integer last_A = 0;
    initial begin
        $display("\n[BOOTH OPERATIONS]");
        $display("--------------------------------------------------------------------------------");
        
        repeat(3000) begin
            @(posedge clk);
            if (!reset && dut.control_unit.state == 8) begin  // Writeback state
                #1;
                if (dut.datapath_unit.reg_file.reg_file[3] != last_A) begin
                    $display("[%0t] Cycle %0d: A changed: %0d -> %0d",
                        $time, cycle_count, last_A,
                        $signed(dut.datapath_unit.reg_file.reg_file[3]));
                    last_A = $signed(dut.datapath_unit.reg_file.reg_file[3]);
                end
            end
            if (halted) $finish;
        end
    end

endmodule