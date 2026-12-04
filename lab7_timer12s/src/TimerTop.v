`timescale 1ns / 1ps

module TimerTop #(
    parameter sim = 1'b0  
)(
    input clk,     // 系统时钟 100MHz
    input reset,   // 复位按钮
    input start,   // 启动按钮
    output LED1,   // 定时指示灯 
    output LED0    // 报警指示灯 
);

    wire pulse10Hz; // 分频器I输出脉冲 
    wire pulse1Hz;  // 分频器II输出脉冲 
    wire TimerEn;   // 定时器使能信号 
    wire TimerOut;  // 定时结束脉冲
    wire clr;       // 闪烁电路清零信号

    // LED1 状态直接由 TimerEn 决定
    assign LED1 = TimerEn;

    // 1. 分频器 I
    counter_n #(
        .n(sim ? 2 : 10**7),          
        .counter_bits(sim ? 1 : 24)  
    ) DivI (
        .clk(clk),
        .r(1'b0),          // 始终不复位
        .en(1'b1),         // 始终使能
        .co(pulse10Hz)     // 输出 10Hz 脉冲
    );


    // 2. 分频器 II
    counter_n #(
        .n(10),            // 将 10Hz 分频 10 倍得到 1Hz
        .counter_bits(4)
    ) DivII (
        .clk(clk),
        .r(1'b0),          // 始终不复位
        .en(pulse10Hz),    // 以 10Hz 脉冲作为使能信号
        .co(pulse1Hz)      // 输出 1Hz 定时基准脉冲
    );


    // 3. 定时计数器
    timer #(
        .n(12),            // 定时 12 次
        .counter_bits(4)
    ) TimerInst (
        .clk(clk),
        .r(reset || start),         // 复位或重新启动时清零计数器
        .en(pulse1Hz && TimerEn),   // 有1Hz脉冲且处于计时状态时才计数
        .done(TimerOut)             // 计满输出结束脉冲
    );

    // 4. RS触发器 ff1
    rsff ff1 (
        .clk(clk),
        .s(start),                  // 按下 start 开始计时
        .r(reset || TimerOut),      // 按下 reset 或 计时结束 时停止
        .q(TimerEn)                 // 输出计时使能状态
    );

    // 5. RS触发器 ff2
    rsff ff2 (
        .clk(clk),
        .s(reset || start),         // reset或start时，clr置1，熄灭LED0
        .r(TimerOut),               // 计时结束时，clr清零，释放LED0让其可以闪烁
        .q(clr)
    );

    // 6. D触发器 ff3
    dffre #(
        .n(1)
    ) ff3 (
        .clk(clk),
        .r(clr),           // clr为1时，LED0熄灭
        .en(pulse10Hz),    // 每秒触发10次
        .d(~LED0),         // 将自己的反相状态反馈回输入，实现闪烁
        .q(LED0)           // 输出到 LED0
    );

endmodule