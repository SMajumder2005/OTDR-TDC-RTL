//`define BEHAV_DELAY_SIM
`timescale 1ps/1ps

module tdc_tb;
    // Declare simulation variables
    reg clk = 0;
    reg reset = 1;
    reg start_pulse = 0;
    reg photon_pulse = 0;
    wire [31:0] timestamp;
    wire data_valid;
    wire deadtime_active;

    // Instantiate the TDC module under test (DUT)
    tdc dut (
        .clk(clk),
        .reset(reset),
        .start_pulse(start_pulse),
        .photon_pulse(photon_pulse),
        .timestamp(timestamp),
        .data_valid(data_valid),
        .deadtime_active(deadtime_active)
    );

    // Generate a clock: toggles every 5000ps (5ns), so 10ns period (100 MHz)
    always #5000 clk = ~clk; // 10ns period, 100 MHz

    integer i;
    initial begin
        // Step 1: Hold the design in reset for a while
        reset = 1;
        #13000;     // Wait 13ns

        // Step 2: Release reset and wait a bit
        reset = 0;
        #7000;      // Wait 7ns

        // Step 3: Repeat the stimulus for multiple events (e.g., 4 photons)
        for (i = 0; i < 4; i = i + 1) begin
            // Wait for TDC deadtime to finish before next event
            wait(deadtime_active == 0);

            // Step 4: Produce a 'start_pulse' on the next negative edge of clk
            @(negedge clk);      // Synchronize with negative clock edge
            start_pulse = 1;
            #500;                // Pulse width: 0.5ns (500ps)
            start_pulse = 0;

            // Step 5: Wait a bit, then produce a 'photon_pulse'
            #300;                // Wait 0.3ns (300ps)
            photon_pulse = 1;
            #100;                // Pulse width: 0.1ns (100ps)
            photon_pulse = 0;

            // Step 6: Wait for the TDC to assert data_valid, indicating a timestamp is ready
            wait(data_valid == 1);

            // Step 7: Display the timestamp for this event
            $display("Photon %0d Timestamp: %h (coarse=%d, fine=%d)", i+1, timestamp, timestamp[31:8], timestamp[7:0]);

            // Step 8: Wait for data_valid to deassert before starting the next event
            wait(data_valid == 0);

            // Step 9: Optional small delay between events (2ns)
            #2000;
        end

        // Step 10: Finish the simulation after all events
        #200; $finish;
    end
endmodule