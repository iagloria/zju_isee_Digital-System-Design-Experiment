module sync_circuit(
    input  clk,
    input  reset,
    input  play_in,
    input  beat_in,
    input  new_note_in,
    input  note_done_in,
    output play_out,
    output beat_out,
    output new_note_out,
    output note_done_out
);
    // 3-stage pipeline per signal: sync1 → sync2 → sync3
    // output = sync2 && ~sync3  (1-cycle rising-edge pulse)
    reg play_s1, play_s2, play_s3;
    reg beat_s1, beat_s2, beat_s3;
    reg nn_s1,   nn_s2,   nn_s3;
    reg nd_s1,   nd_s2,   nd_s3;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            play_s1 <= 0; play_s2 <= 0; play_s3 <= 0;
            beat_s1 <= 0; beat_s2 <= 0; beat_s3 <= 0;
            nn_s1   <= 0; nn_s2   <= 0; nn_s3   <= 0;
            nd_s1   <= 0; nd_s2   <= 0; nd_s3   <= 0;
        end else begin
            play_s1 <= play_in;   play_s2 <= play_s1;   play_s3 <= play_s2;
            beat_s1 <= beat_in;   beat_s2 <= beat_s1;   beat_s3 <= beat_s2;
            nn_s1   <= new_note_in; nn_s2 <= nn_s1;     nn_s3   <= nn_s2;
            nd_s1   <= note_done_in; nd_s2 <= nd_s1;    nd_s3   <= nd_s2;
        end
    end

    assign play_out      = play_s2 && ~play_s3;
    assign beat_out      = beat_s2 && ~beat_s3;
    assign new_note_out  = nn_s2   && ~nn_s3;
    assign note_done_out = nd_s2   && ~nd_s3;
endmodule
