module dds(
    input         clk,
    input         reset,
    input  [21:0] k,
    input         sampling_pulse,
    output        new_sample_ready,
    output [15:0] sample
);
    // Internal wires
    wire [21:0] phase;
    wire [9:0]  rom_addr;
    wire [15:0] raw_data;
    wire        area;
    reg         sr_d1;
    reg         nsr_reg;

    assign area = phase[21];
    assign new_sample_ready = nsr_reg;

    // Phase accumulator: 22-bit, updates on sampling_pulse
    phase_accumulator u_pa (
        .clk            (clk),
        .reset          (reset),
        .sampling_pulse (sampling_pulse),
        .k              (k),
        .phase          (phase)
    );

    // Address decoder: 1/4 wave symmetry
    address_decoder u_ad (
        .full_addr (phase[21:10]),
        .rom_addr  (rom_addr)
    );

    // Sine ROM: 1024 x 16-bit lookup table
    sine_rom u_rom (
        .clk  (clk),
        .addr (rom_addr),
        .dout (raw_data)
    );

    // Data adjuster: pipeline + quadrant negation
    data_adjuster u_da (
        .clk      (clk),
        .reset    (reset),
        .area     (area),
        .raw_data (raw_data),
        .sample   (sample)
    );

    // new_sample_ready: sampling_pulse delayed by 2 cycles
    // Aligns with sample output (1 cycle ROM latency + 1 cycle area pipeline)
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            sr_d1   <= 1'b0;
            nsr_reg <= 1'b0;
        end else begin
            sr_d1   <= sampling_pulse;
            nsr_reg <= sr_d1;
        end
    end
endmodule
