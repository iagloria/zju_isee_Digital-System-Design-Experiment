`timescale 1ns / 1ps

module rsff(
    input clk,  // 时钟信号
    input r,    // 复位
    input s,    // 置位
    output reg q // 输出
    );

    initial q = 1'b0;

    always @(posedge clk) begin
        if (r) 
            q <= 1'b0;     
        else if (s) 
            q <= 1'b1;     
    end

endmodule