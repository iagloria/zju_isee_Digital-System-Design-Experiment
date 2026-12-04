module address_decoder(
    input  [11:0] full_addr,   // raw_addr[21:10]: upper 12 bits of phase
    output [9:0]  rom_addr     // ROM address with 1/4 wave symmetry
);
    // full_addr[10] == raw_addr[20]: distinguishes (0,2) from (1,3) quadrants
    // full_addr[9:0] == raw_addr[19:10]: 10-bit position within a quadrant
    assign rom_addr = (!full_addr[10]) ? full_addr[9:0] :
                      (full_addr[10:0] == 11'd1024) ? 10'd1023 :
                      (~full_addr[9:0] + 1'b1);
endmodule
