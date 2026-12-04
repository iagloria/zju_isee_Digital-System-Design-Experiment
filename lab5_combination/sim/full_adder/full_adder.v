
// full_adder.v
module full_adder(
    input a,         // ??? a
    input b,         // ??? b
    input ci,        // ????
    output s,        // ???
    output co        // ????
);

    assign s = a ^ b ^ ci;
    assign co = (a & b) | (a & ci) | (b & ci);


endmodule