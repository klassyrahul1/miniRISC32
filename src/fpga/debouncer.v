// Button Debouncer Module
// Provides a clean, debounced output from a mechanical button
`timescale 1ns / 1ps

module debouncer #(
    parameter DEBOUNCE_TIME = 1000000  // 10ms at 100MHz = 1,000,000 cycles
)(
    input clk,
    input button_in,
    output reg button_out
);

    reg [20:0] counter;
    reg button_sync_0, button_sync_1;
    
    // Synchronize input to clock domain
    always @(posedge clk) begin
        button_sync_0 <= button_in;
        button_sync_1 <= button_sync_0;
    end
    
    // Debouncing logic
    always @(posedge clk) begin
        if (button_sync_1 != button_out && counter < DEBOUNCE_TIME)
            counter <= counter + 1;
        else if (button_sync_1 != button_out) begin
            button_out <= button_sync_1;
            counter <= 0;
        end else
            counter <= 0;
    end
    
endmodule