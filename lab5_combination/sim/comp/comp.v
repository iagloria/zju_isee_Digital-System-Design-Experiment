
// comp.v
module comp #(
    parameter n = 1 // ?? N???????????4?
) (
    input [n-1:0] a,     // ??? N ???
    input [n-1:0] b,     // ??? N ???
    output agb,          // a > b
    output aeb,          // a = b
    output alb           // a < b
);

    assign agb = (a > b);
    assign aeb = (a == b);
    assign alb = (a < b);

endmodule