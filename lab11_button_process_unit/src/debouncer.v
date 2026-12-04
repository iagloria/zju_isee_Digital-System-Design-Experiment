module debouncer #(parameter sim = 0)(
    input clk,
    input rst,
    input in,         // 已经同步好的信号
    output reg out    // 去除抖动后的干净信号
);
    // ----------------------------------------------------
    // 1. 根据 sim 参数决定 1毫秒 需要数多少个时钟周期
    // ----------------------------------------------------
    localparam DIV_MAX = (sim == 1) ? 32 : 100000; 
    localparam TIMER_MAX = 10; // 定时器目标：10毫秒

    // ----------------------------------------------------
    // 2. 1毫秒脉冲发生器 (分频器)
    // ----------------------------------------------------
    reg [16:0] div_cnt; 
    wire pulse1kHz;     // 每隔 1ms 闪一下的脉冲信号

    always @(posedge clk or posedge rst) begin
        if (rst) div_cnt <= 0;
        else if (div_cnt == DIV_MAX - 1) div_cnt <= 0; // 数满了，清零重来
        else div_cnt <= div_cnt + 1;                   // 没数满，继续加1
    end
    assign pulse1kHz = (div_cnt == DIV_MAX - 1); // 数满的瞬间，发出一声“滴”

    // ----------------------------------------------------
    // 3. 10毫秒 定时器 (只有大脑允许时才计时)
    // ----------------------------------------------------
    reg [3:0] timer_cnt;
    reg timer_clr;       // 大脑发出的命令：清零定时器
    wire timer_done;     // 定时器给大脑的回报：报告老板，10ms到了！

    always @(posedge clk or posedge rst) begin
        if (rst) timer_cnt <= 0;
        else if (timer_clr) timer_cnt <= 0; // 老板说清零，立刻归零
        else if (pulse1kHz && !timer_done) 
            timer_cnt <= timer_cnt + 1;     // 每听到分频器“滴”一声，就加1
    end
    assign timer_done = (timer_cnt == TIMER_MAX); // 报告老板的条件：数到 10 了

    // ----------------------------------------------------
    // 4. 大脑控制器 (状态机) -> 完美对应图 5.25
    // ----------------------------------------------------
    reg [1:0] state, next_state;
    localparam LOW = 2'b00, WAIT_HIGH = 2'b01, HIGH = 2'b11, WAIT_LOW = 2'b10;

    // 第一步：记住现在的状态 (时序逻辑)
    always @(posedge clk or posedge rst) begin
        if (rst) state <= LOW;
        else state <= next_state; // 每到一个时钟边沿，就进入计划好的下一步
    end

    // 第二步：看情况决定下一步去哪 (组合逻辑)
    always @(*) begin
        next_state = state; // 默认：待在原地不动
        case (state)
            LOW:       if (in == 1'b1) next_state = WAIT_HIGH; // 发现按键，准备确认
            WAIT_HIGH: if (timer_done) next_state = HIGH;      // 10ms到了，确认是真的按下了
            HIGH:      if (in == 1'b0) next_state = WAIT_LOW;  // 发现松手，准备确认
            WAIT_LOW:  if (timer_done) next_state = LOW;       // 10ms到了，确认是真的松手了
        endcase
    end

    // 第三步：在当前状态下，该指挥底下的干活了 (组合逻辑)
    always @(*) begin
        case (state)
            LOW:       begin timer_clr = 1'b1; out = 1'b0; end // 没按时：让定时器歇着(清零)，输出0
            WAIT_HIGH: begin timer_clr = 1'b0; out = 1'b0; end // 刚按下：让定时器开始读秒(不清零)，输出0
            HIGH:      begin timer_clr = 1'b1; out = 1'b1; end // 按稳了：让定时器歇着(清零)，输出1！
            WAIT_LOW:  begin timer_clr = 1'b0; out = 1'b1; end // 刚松手：让定时器开始读秒(不清零)，依然输出1
            default:   begin timer_clr = 1'b1; out = 1'b0; end 
        endcase
    end
endmodule