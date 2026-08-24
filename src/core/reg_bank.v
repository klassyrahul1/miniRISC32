`timescale 1ns / 1ps

// Register Bank Module for a Simple RISC32-like Processor
// - 16 General-Purpose Registers (R0 to R15)
// - R0 is hardwired to zero

module register_bank(
    input clk,
    input we,                  // Write Enable
    input [4:0] r_addr1,       // Read Address 1
    input [4:0] r_addr2,       // Read Address 2
    input [4:0] w_addr,        // Write Address
    input [31:0] w_data,       // Write Data
    output [31:0] r_data1,     // Read Data 1
    output [31:0] r_data2,    // Read Data 2
    input [4:0] r_addr_out,  // Address to monitor (will be hardwired to 2)
    output [31:0] r_data_out // The data from that register
    );

    // declare the storage array for 16 general-purpose registers and a stack pointer
    reg [31:0] reg_file [31:0];

    // implement two asynchronous read ports
    assign r_data1 = (r_addr1 == 5'b0) ? 32'b0 : reg_file[r_addr1]; // if r_addr1 is 0, return 0, since R0 is hardwired to zero
    assign r_data2 = (r_addr2 == 5'b0) ? 32'b0 : reg_file[r_addr2];
    assign r_data_out = (r_addr_out == 5'b0) ? 32'b0 : reg_file[r_addr_out];

    // implement one synchronous write port
    //      Writes occur on the positive edge of the clock if 'we' is high.
    //      Writes to R0 (address 0) are ignored to keep it as a zero register.
    always @(posedge clk) begin
        if (we && (w_addr != 5'b0)) begin
            reg_file[w_addr] <= w_data;
        end
    end

    // Pre-load registers with non-trivial initial values (for FPGA TESTING purposes)
    initial begin
        reg_file[0]  <= 32'h00000000;
        reg_file[1]  <= 32'hAAAAAAAA; // Alternating 1s and 0s
        reg_file[2]  <= 32'h55555555; // Alternating 0s and 1s
        reg_file[3]  <= 32'h0000FFFF; // Upper half 0s, lower half 1s
        reg_file[4]  <= 32'hFFFF0000; // Upper half 1s, lower half 0s
        reg_file[5]  <= 32'd100;      // Decimal 100
        reg_file[6]  <= 32'd100;      // Decimal 100
        reg_file[7]  <= 32'd100;      // Decimal 100
        reg_file[8]  <= 32'hFFFFFFFF; // -1 in two's complement
        reg_file[9]  <= 32'd25;       // Decimal 25
        reg_file[10] <= 32'd10;       // Decimal 10
        reg_file[11] <= 32'h00000001; // Decimal 1
        reg_file[12] <= 32'h80000000; // Most negative number
        reg_file[13] <= 32'h7FFFFFFF; // Most positive number
        reg_file[14] <= 32'd25;       // Decimal 25
        reg_file[15] <= 32'd25;       // Decimal 25
        reg_file[16] <= 32'h000003FC; // Initialized SP to the last word of a 1KB memory
    end

endmodule
