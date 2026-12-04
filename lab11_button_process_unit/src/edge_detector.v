module edge_detector (
    input clk,
    input rst,
    input in,
    output out
);
    reg d_reg; // 记忆上一刻状态的触发器

    always @(posedge clk or posedge rst) begin
        if (rst) d_reg <= 1'b0;
        else d_reg <= in; // 永远落后输入一个节拍
    end
    
    // 逻辑运算：当前是 1 且 上一刻是 0。只有按下的一瞬间满足这个条件！
    assign out = in & (~d_reg); 
endmodule