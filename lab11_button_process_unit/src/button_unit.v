module button_unit #(parameter sim = 0)( 
    input clk,
    input reset,
    input ButtonIn,
    output ButtonOut
);
    // 定义内部的连接线
    wire sync_sig;   // 连接: 同步器 -> 防颤电路
    wire stable_sig; // 连接: 防颤电路 -> 脉宽变换

    // 1. 装配同步器
    synchronizer u_sync (
        .clk(clk),
        .rst(reset),
        .async_in(ButtonIn), // 接入外部脏信号
        .sync_out(sync_sig)  // 吐出同步信号
    );

    // 2. 装配防颤电路 (把外界给的 sim 参数传递给它)
    debouncer #(.sim(sim)) u_debounce (
        .clk(clk),
        .rst(reset),
        .in(sync_sig),      // 吃入同步信号
        .out(stable_sig)    // 吐出干净的长信号
    );

    // 3. 装配脉宽变换
    edge_detector u_edge (
        .clk(clk),
        .rst(reset),
        .in(stable_sig),    // 吃入干净的长信号
        .out(ButtonOut)     // 吐出一瞬间的极短脉冲
    );
endmodule