module top(
    input wire clk_p,
    input wire clk_n,   
    input wire clk1_p,
    input wire clk1_n
    
);
   //wire m_axis_tready_internal = 1'b1;
   wire [31:0]m_axis_tdata;
   wire m_axis_tvalid;
   //wire m_axis_tready;
   wire m_axis_tready_vio;
   wire[6:0]count;
   //assign m_axis_tready = m_axis_tready_internal;
  design_1 design_1_inst(
        .S_AXIS_S2MM_0_tdata(m_axis_tdata),
        .S_AXIS_S2MM_0_tvalid(m_axis_tvalid),
        .S_AXIS_S2MM_0_tready(m_axis_tready),
        .S_AXIS_S2MM_0_tlast(m_axis_tlast),
        .S_AXIS_S2MM_0_tkeep(4'hf)
       );
       
       
    wire data_valid;
    wire [31:0] timestamp;
    wire reset;

    // Differential clock buffers
    wire clk;
    IBUFDS ibufds_clk (
        .O(clk),
        .I(clk_p),
        .IB(clk_n)
    );

    wire clk1;
    IBUFDS ibufds_clk1 (
        .O(clk1),
        .I(clk1_p),
        .IB(clk1_n)
    );

    // Free-running counter in clk domain
    reg [15:0] clk_counter = 0;
    always @(posedge clk or posedge reset) begin
        if (reset)
            clk_counter <= 0;
        else
            clk_counter <= clk_counter + 1;
    end

    // CDC: synchronize clk_counter to clk1 domain
    reg [15:0] clk_counter_sync1 = 0, clk_counter_sync2 = 0;
    always @(posedge clk1) begin
        clk_counter_sync1 <= clk_counter;
        clk_counter_sync2 <= clk_counter_sync1;
    end

    // LFSR for pseudo-random match value in clk1 domain
    reg [7:0] lfsr = 8'hA5;
    wire lfsr_fb = lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3];
    reg [7:0] match_val = 8'h00;
    reg prev_match = 0;

    // Single-cycle photon pulse generation in clk1 domain
    reg photon_pulse_clk1 = 0;

    always @(posedge clk1 or posedge reset) begin
        if (reset) begin
            lfsr <= 8'hA5;
            match_val <= 8'h00;
            photon_pulse_clk1 <= 0;
            prev_match <= 0;
        end else begin
            lfsr <= {lfsr[6:0], lfsr_fb};

            // Wait for random match condition to generate 1-cycle pulse
            if ((clk_counter_sync2[7:0] == match_val) && !prev_match) begin
                photon_pulse_clk1 <= 1'b1;
                match_val <= lfsr; // Prepare next random value for future pulse
                prev_match <= 1;
            end else begin
                photon_pulse_clk1 <= 1'b0;
                if (clk_counter_sync2[7:0] != match_val)
                    prev_match <= 0;
            end
        end
    end

    // CDC: synchronize single-cycle photon_pulse to clk domain
    reg [1:0] photon_pulse_sync = 2'b00;
    always @(posedge clk) begin
        photon_pulse_sync[0] <= photon_pulse_clk1;
        photon_pulse_sync[1] <= photon_pulse_sync[0];
    end
    // Detect single-cycle event in clk domain
    wire photon_pulse = photon_pulse_sync[0] & ~photon_pulse_sync[1];

    // VIO instance for reset only
 //   vio_0 vio_0_inst (
  //      .clk(clk),
  //      .probe_out0(reset),
 //       .probe_out1(m_axis_tready_vio)
 //   );

    // ILA instance: all signals exported
    ila_0 ila_0_inst (
        .clk(clk),
        .probe0(data_valid),     // probe0: data_valid
        .probe1(timestamp),      // probe1: timestamp
        .probe2(photon_pulse),  // probe2: photon pulse in clk domain
        .probe3(reset)   ,
        .probe4(m_axis_tdata),
        .probe5(m_axis_tvalid),
        .probe6(m_axis_tready_vio),
        .probe7(m_axis_tlast),
        .probe8(count)
                // probe3: reset
    );

    // TDC module instance 
    tdc tdc_inst (
        .clk(clk),
        .reset(reset),
        .photon_pulse(photon_pulse),  // single-cycle event
        .timestamp(timestamp),
        .data_valid(data_valid)
    );


    axi_stream fsm_inst (
        .clk(clk),
        .rst_n(~reset), // active-low
        .timestamp_in(timestamp),
        .data_valid(data_valid),
        .m_axis_tdata(m_axis_tdata),
        .m_axis_tvalid(m_axis_tvalid),
        .m_axis_tready(m_axis_tready),
        .m_axis_tlast(m_axis_tlast)
    );

endmodule






