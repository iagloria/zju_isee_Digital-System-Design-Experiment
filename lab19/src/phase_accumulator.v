module phase_accumulator(
    input         clk,
    input         reset,
    input         sampling_pulse,
    input  [21:0] k,
    output [21:0] phase
);
    reg [21:0] phase_reg;

    assign phase = phase_reg;

    always @(posedge clk or posedge reset) begin
        if (reset)
            phase_reg <= 22'd0;
        else if (sampling_pulse)
            phase_reg <= phase_reg + k;
    end
endmodule
