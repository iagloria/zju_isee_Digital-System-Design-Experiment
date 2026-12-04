`timescale 1ns / 1ps

module clk_divider_tb_v;
    parameter delay = 10;
    parameter N     = 10;  // small N for fast simulation

    reg clk;
    reg reset;
    wire clk_out;

    clk_divider #(.N(N)) uut (
        .clk    (clk),
        .reset  (reset),
        .clk_out(clk_out)
    );

    initial begin
        clk   = 0;
        reset = 1;

        #(delay*1.5+1) reset = 0;

        // Run for N*20 cycles to observe multiple output periods
        #(delay * N * 20);

        $stop;
    end

    always #(delay/2) clk = ~clk;
endmodule
