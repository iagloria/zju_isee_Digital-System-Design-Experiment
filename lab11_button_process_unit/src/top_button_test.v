module top_button_test (
    input clk,           // 必须要有系统时钟 (100MHz)
    input reset,         // 复位信号
    input btn_F15,       // 你要按的那个键 (接 F15)
    output reg led_T14   // 你要观察的灯 (接 T14)
);

    // 内部连线，接收核心模块吐出来的 10ns 短脉冲
    wire button_pulse; 

    // 1. 调用你完美无缺的核心模块 (强制 sim=0 上板模式)
    button_unit #( .sim(0) ) u_button_core ( 
        .clk(clk),
        .reset(reset),
        .ButtonIn(btn_F15),       // 把 F15 的按键动作喂进去
        .ButtonOut(button_pulse)  // 吐出干净的单周期脉冲
    );

    // 2. 附加测试电路 (状态翻转逻辑)
    // 【绝密警告】：千万不能写 always @(posedge button_pulse)！那是违规的！
    // 必须用系统时钟 clk 来同步触发，把脉冲当做“使能信号(条件)”来用。
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            led_T14 <= 1'b0;      // 按下复位时，强制灭灯
        end 
        else if (button_pulse == 1'b1) begin 
            led_T14 <= ~led_T14;  // 只有收到脉冲的那个时钟周期，灯才翻转一次
        end
    end

endmodule