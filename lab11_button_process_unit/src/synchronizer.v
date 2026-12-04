module synchronizer (
    input clk,        // 时钟节拍
    input rst,        // 复位信号
    input async_in,   // 乱入的异步按键信号
    output reg sync_out // 规规矩矩的同步信号
);
    reg q1; // 第一级触发器的内部记忆

    // 只要时钟“滴答”一声（上升沿），就执行下面的更新
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            q1 <= 1'b0;       // 遇到复位，全部清零
            sync_out <= 1'b0;
        end else begin
            q1 <= async_in;   // 第一拍：把外面的信号抓进来存到 q1
            sync_out <= q1;   // 第二拍：把刚才的 q1 传给输出。这样就稳定了！
        end
    end
endmodule