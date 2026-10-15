`timescale 1ps/1ps

module tdc(
    input wire clk,
    input wire reset,
  //  input wire start_pulse,
    input wire photon_pulse,
    output reg [31:0] timestamp,
    output reg data_valid
  //  output reg deadtime_active
);
    parameter NUM_TAPS = 64;         // Number of delay taps (multiple of 4 for CARRY4)
    parameter TAP_DELAY = 16;        // For behavioral simulation, in ps

    // Coarse counter and dead time
    reg [23:0] coarse_counter = 0;
//    reg [7:0] deadtime_counter = 0;

    // Delay line
    (* keep = "true" *) wire [NUM_TAPS:0] delay_line;

    // Tap samples and fine time
    reg [NUM_TAPS-1:0] tap_samples;
    reg [7:0] fine_time_latched = 0;
    reg [23:0] coarse_latched = 0;

    // Synchronize photon_pulse with clk domain using a flag
    reg photon_seen = 0;
    reg photon_pulse_d = 0;

    // =========================
    // Delay Line Implementation
    // =========================

    assign delay_line[0] = clk;
    genvar k;
    generate
        for (k = 0; k < NUM_TAPS/4; k = k + 1) begin : carry_chain
            wire [3:0] co;
            CARRY4 carry_inst (
                .CI      (k == 0 ? delay_line[0] : delay_line[k*4]),
                .CYINIT  (1'b0),
                .DI      (4'b1111),
                .S       (4'b1111),
                .CO      (co),
                .O       () // not used
            );
            assign delay_line[k*4+1] = co[0];
            assign delay_line[k*4+2] = co[1];
            assign delay_line[k*4+3] = co[2];
            assign delay_line[k*4+4] = co[3];
        end
    endgenerate


    // ========================
    // Coarse Counter
    // ========================
    always @(posedge clk or posedge reset) begin
        if (reset) coarse_counter <= 0;
        
        else  coarse_counter <= coarse_counter + 1;
    end

    // ==========================
    // Sample taps and latch times on photon_pulse (edge detected in clk domain)
    // ==========================
    reg [7:0] fine_time;
    integer j;

    // Synchronize photon_pulse into clk domain, detect rising edge
    //reg start_pulse_d=0;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            photon_pulse_d <= 0;
            photon_seen <= 0;
            coarse_latched<=0;
            tap_samples<=0;
            fine_time_latched<=0;
            
            //start_pulse_d<=0;
        end else begin
            photon_pulse_d <= photon_pulse;
            //start_pulse_d<=start_pulse;
            if (photon_pulse && ~photon_pulse_d) begin
                tap_samples <= delay_line[NUM_TAPS:1];   
                fine_time = 0;
                for (j = 0; j < NUM_TAPS; j = j + 1) begin
                    if (delay_line[j+1]) fine_time = j[7:0];
                end
                fine_time_latched <= fine_time;
                coarse_latched <= coarse_counter;
                photon_seen <= 1;
               
                // $display("[%t] PHOTON: Taps=%b, fine=%d, coarse=%d", $time, delay_line[NUM_TAPS:1], fine_time, coarse_counter);
            end else begin
                photon_seen <= 0;
            end
        end
    end

    // ========================
    // Timestamp & Data_valid (clk domain)
    // ========================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            timestamp <= 0;
            data_valid <= 0;
        end else if (photon_seen) begin
            timestamp <= {coarse_latched, fine_time_latched};
            data_valid <= 1;
        end else begin
            data_valid <= 0;
        end
    end

    // ========================
    // Dead Time Management (clk domain)
    // ========================
//    always @(posedge clk or posedge reset) begin
  //      if (reset) begin
  //          deadtime_counter <= 0;
    //        deadtime_active <= 0;
  //      end else if (data_valid) begin
      //      deadtime_counter <= 30;  // 500ns dead time at 100 MHz
    //        deadtime_active <= 1;
   //     end else if (deadtime_counter > 0) begin
   //         deadtime_counter <= deadtime_counter - 1;
 //       end else begin
     //       deadtime_active <= 0;
   //     end
  //  end
//vio_0  vio_0_inst(
//clk,
//probe_out0(reset),
//probe_out1(start_pulse)
//);
ila_1 ila_1_inst (
    .clk(clk),              
    .probe0(reset),    
    .probe1(photon_pulse),
 //   .probe2(start_pulse),
    .probe2(timestamp[31:0]),
    .probe3(coarse_counter[23:0]),

    .probe4(fine_time_latched[7:0]),
    .probe5(coarse_latched[23:0]),
    .probe6(fine_time[7:0]),
    .probe7(photon_pulse_d),
    .probe8(photon_seen),
 //   .probe13(deadtime_active),
 //    .probe14(deadtime_counter[7:0]),
    .probe9(data_valid),
    .probe10(tap_samples[63:0])
    );
endmodule
