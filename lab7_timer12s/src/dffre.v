`timescale 1ns / 1ps

module dffre #(
    parameter n = 1 // 寄存器位宽参数
)(
    input clk,
    input r,        // 清零信号
    input en,       // 使能信号
    input [n-1:0] d,  // 数据输入
    output reg [n-1:0] q // 数据输出
    );

    initial q = 0;

    always @(posedge clk) begin
        if (r) 
            q <= 0;         // 清零
        else if (en) 
            q <= d;       
    end

endmodule