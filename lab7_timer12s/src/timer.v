`timescale 1ns / 1ps

module timer #(
    parameter n = 12,           // 定时时间
    parameter counter_bits = 4  // 计数器需要的位宽
)(
    input clk,
    input r,    // 清零
    input en,   // 使能信号
    output done // 定时结束
    );

    reg [counter_bits-1:0] q; 

    initial q = 0;

    always @(posedge clk) begin
        if (r) 
            q <= 0;           // 清零
        else if (en) 
            q <= q + 1;       // 计数
    end

    assign done = en && (q == n - 1);

endmodule