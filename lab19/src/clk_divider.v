module clk_divider #(
    parameter N = 1000
) (
    input  clk,
    input  reset,
    output reg clk_out
);
    reg [$clog2(N)-1:0] cnt;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            cnt     <= 0;
            clk_out <= 0;
        end else begin
            if (cnt == N - 1) begin
                cnt     <= 0;
                clk_out <= ~clk_out;
            end else begin
                cnt <= cnt + 1'b1;
            end
        end
    end
endmodule
