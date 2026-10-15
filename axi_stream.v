module axi_stream(
    input wire clk,
    input wire rst_n,
    input wire [31:0] timestamp_in,
    input wire data_valid,
    // AXI Stream outputs
    output reg [31:0] m_axis_tdata,
    output reg m_axis_tvalid,
    input  wire m_axis_tready,
    output reg m_axis_tlast,
    output reg [6:0] count
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count         <= 0;
            m_axis_tvalid <= 0;
            m_axis_tlast  <= 0;
            m_axis_tdata  <= 0;
        end else begin
            // Default assignments
            m_axis_tvalid <= 0;
            m_axis_tlast  <= 0;
            // Handshake logic
            if (data_valid) begin
                if (m_axis_tready) begin
                    m_axis_tvalid <= 1;
                    m_axis_tdata  <= timestamp_in;
                    if (count == 127) begin
                        m_axis_tlast <= 1;
                        count <= 0; // Reset count after 128th transfer
                    end else begin
                        m_axis_tlast <= 0;
                        count <= count + 1;
                    end
                end
            end
        end
    end

endmodule