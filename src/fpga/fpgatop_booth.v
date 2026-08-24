// FPGA Top Module for RISC32 Processor

`timescale 1ns / 1ps

module fpga_top_booth(
    input clk,              // 100MHz system clock (Pin E3)
    input reset,            // BTNC - Reset button (Pin C12)
    output [15:0] led,      // 16 LEDs for output
    input sw                // Switch[0] - Display select (Pin J15)
);

    // Internal signals
    wire reset_debounced;
    wire [31:0] result_reg;
    reg [31:0] result_latched;
    reg processor_enable;
    reg reset_internal;
    
    // Debounce the reset button
    debouncer #(
        .DEBOUNCE_TIME(1000000)  // 10ms debounce at 100MHz
    ) reset_debouncer (
        .clk(clk),
        .button_in(reset),
        .button_out(reset_debounced)
    );
    
    // Edge detection for reset button
    reg reset_debounced_d;
    wire reset_pressed;
    
    always @(posedge clk) begin
        reset_debounced_d <= reset_debounced;
    end
    
    assign reset_pressed = reset_debounced && !reset_debounced_d;  // Rising edge
    
    // Processor enable and reset control FSM
    // States: IDLE (waiting for button press) → RUN (processor executing) → DONE (display result)
    localparam IDLE = 2'b00;
    localparam RUN  = 2'b01;
    localparam DONE = 2'b10;
    
    reg [1:0] main_state;
    wire processor_halted;
    
    // Main control FSM
    always @(posedge clk) begin
        case (main_state)
            IDLE: begin
                if (reset_pressed) begin
                    main_state <= RUN;
                    processor_enable <= 1'b1;
                    reset_internal <= 1'b1;  // Assert reset for one cycle
                end else begin
                    processor_enable <= 1'b0;
                    reset_internal <= 1'b0;
                end
            end
            
            RUN: begin
                reset_internal <= 1'b0;  // Release reset, let processor run
                if (processor_halted) begin
                    main_state <= DONE;
                    result_latched <= result_reg;  // Capture final result
                end
            end
            
            DONE: begin
                processor_enable <= 1'b0;  // Stop processor clock
                if (reset_pressed) begin
                    main_state <= IDLE;  // Allow restart
                end
            end
            
            default: main_state <= IDLE;
        endcase
    end
    
    // Instantiate the RISC32 processor with gated clock
    wire cpu_clk = clk & processor_enable;
    
    risc32_top cpu (
        .clk(cpu_clk),
        .reset(reset_internal),
        .result_reg_out(result_reg),
        .halted(processor_halted)
    );
    
    // Multiplexed LED output - show latched result after completion
    wire [31:0] display_value = (main_state == DONE) ? result_latched : 32'h00000000;
    assign led = sw ? display_value[31:16] : display_value[15:0];
    
endmodule
