module data_adjuster(
    input         clk,
    input         reset,
    input         area,          // phase[21]: 0=positive half, 1=negative half
    input  [15:0] raw_data,      // ROM output
    output [15:0] sample
);
    reg area_d1;                 // delayed area to align with ROM pipeline

    always @(posedge clk or posedge reset) begin
        if (reset)
            area_d1 <= 1'b0;
        else
            area_d1 <= area;
    end

    // When area_d1=1 (quadrants 2,3): negate ROM data (two's complement)
    assign sample = area_d1 ? (~raw_data + 1'b1) : raw_data;
endmodule
