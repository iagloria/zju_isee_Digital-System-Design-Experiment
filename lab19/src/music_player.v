module music_player #(
    parameter sim = 0
) (
    input         clk,
    input         reset,
    input         play_pause,
    input         next,
    input         NewFrame,
    output [15:0] sample,
    output        play,
    output [1:0]  song
);
    // Inner connections
    wire         play_int;
    wire [1:0]   song_int;
    wire         reset_play;
    wire         reset_sr;
    wire         song_done;
    wire [5:0]   note;
    wire [5:0]   duration;
    wire         new_note;
    wire         note_done;
    wire         beat;

    // ── NewFrame edge detection (replaces synchronizor) ──
    reg NewFrame_d1;
    wire NewFrame_rise;

    always @(posedge clk or posedge reset) begin
        if (reset)
            NewFrame_d1 <= 1'b0;
        else
            NewFrame_d1 <= NewFrame;
    end
    assign NewFrame_rise = NewFrame && ~NewFrame_d1;

    // ── Beat producer (replaces counter_n) ──
    localparam BEAT_DIV = (sim != 0) ? 64 : 1000;
    localparam CNT_BITS = (sim != 0) ? 6  : 10;
    reg [CNT_BITS-1:0] beat_cnt;

    always @(posedge clk or posedge reset) begin
        if (reset)
            beat_cnt <= 0;
        else if (NewFrame_rise)
            beat_cnt <= (beat_cnt == BEAT_DIV - 1) ? 0 : beat_cnt + 1;
    end
    assign beat = (beat_cnt == BEAT_DIV - 1) && NewFrame_rise;

    assign reset_sr = reset || reset_play;

    // ── MCU ──
    mcu u_mcu (
        .clk        (clk),
        .reset      (reset),
        .play_pause (play_pause),
        .next       (next),
        .song_done  (song_done),
        .play       (play_int),
        .song       (song_int),
        .reset_play (reset_play)
    );

    // ── Song reader ──
    song_reader u_song_reader (
        .clk       (clk),
        .reset     (reset_sr),
        .play      (play_int),
        .song      (song_int),
        .note_done (note_done),
        .song_done (song_done),
        .note      (note),
        .duration  (duration),
        .new_note  (new_note)
    );

    // ── Note player — direct connection (matching reference architecture) ──
    note_player u_note_player (
        .clk              (clk),
        .reset            (reset_sr),
        .play_enable      (play_int),
        .note_to_load     (note),
        .duration_to_load (duration),
        .load_new_note    (new_note),
        .beat             (beat),
        .sampling_pulse   (NewFrame_rise),
        .note_done        (note_done),
        .sample           (sample),
        .sample_ready     ()
    );

    assign play = play_int;
    assign song = song_int;
endmodule
