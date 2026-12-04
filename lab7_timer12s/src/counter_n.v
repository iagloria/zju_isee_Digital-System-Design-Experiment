`timescale 1ns / 1ps

module counter_n #(
    parameter n = 2,        
    parameter counter_bits = 1 
)(
    input clk,
    input r,    // 清零信号
    input en,   // 使能信号
    output reg [counter_bits-1:0] q, 
    output co  
    );

    initial q = 0;

    always @(posedge clk) begin
        if (r) begin
            q <= 0;
        end else if (en) begin
            if (q == n - 1)
                q <= 0;       // 计满归零
            else
                q <= q + 1;   // 加1
        end
    end

    assign co = en && (q == n - 1);

endmodule