`timescale 1ns / 1ps

module sync_circuit_tb_v;
    parameter delay = 10;

    reg clk;
    reg reset;
    reg play_in;
    reg beat_in;
    reg new_note_in;
    reg note_done_in;

    wire play_out;
    wire beat_out;
    wire new_note_out;
    wire note_done_out;

    sync_circuit uut (
        .clk          (clk),
        .reset        (reset),
        .play_in      (play_in),
        .beat_in      (beat_in),
        .new_note_in  (new_note_in),
        .note_done_in (note_done_in),
        .play_out     (play_out),
        .beat_out     (beat_out),
        .new_note_out (new_note_out),
        .note_done_out(note_done_out)
    );

    initial begin
        clk          = 0;
        reset        = 1;
        play_in      = 0;
        beat_in      = 0;
        new_note_in  = 0;
        note_done_in = 0;

        #(delay*1.5+1) reset = 0;

        // Test 1: play_in rising → single-cycle play_out pulse
        #(delay*5) play_in = 1;
        #(delay*3) play_in = 0;
        #(delay*5);

        // Test 2: multi-cycle play_in → still single-cycle pulse
        #(delay*2) play_in = 1;
        #(delay*8) play_in = 0;
        #(delay*5);

        // Test 3: beat_in pulses
        repeat (5) begin
            #(delay*4) beat_in = 1;
            #(delay*1) beat_in = 0;
        end
        #(delay*5);

        // Test 4: new_note_in and note_done_in handshake
        repeat (4) begin
            #(delay*3) new_note_in = 1;
            #(delay*1) new_note_in = 0;
            #(delay*8) note_done_in = 1;
            #(delay*1) note_done_in = 0;
        end
        #(delay*5);

        // Test 5: signals that are only 1 cycle wide (should pass through)
        #(delay*3) play_in = 1;
        #(delay*1) play_in = 0;
        #(delay*3) beat_in = 1;
        #(delay*1) beat_in = 0;
        #(delay*5);

        // Test 6: overlapping signals
        #(delay*2) play_in = 1;
        #(delay*2) beat_in = 1;
        #(delay*2) play_in = 0;
        #(delay*2) beat_in = 0;
        new_note_in = 1;
        #(delay*1) new_note_in = 0;
        note_done_in = 1;
        #(delay*1) note_done_in = 0;
        #(delay*5);

        #(delay*5) $stop;
    end

    always #(delay/2) clk = ~clk;
endmodule
