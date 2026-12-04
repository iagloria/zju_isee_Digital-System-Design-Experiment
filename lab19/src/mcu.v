module mcu(
    input         clk,
    input         reset,
    input         play_pause,
    input         next,
    input         song_done,
    output reg    play,
    output [1:0]  song,
    output reg    reset_play
);
    // State encoding (matching reference: RESET→PAUSE→PLAY↔PAUSE, NEXT→PLAY)
    parameter RESET_ST = 2'd0, PAUSE_ST = 2'd1, PLAY_ST = 2'd2, NEXT_ST = 2'd3;

    reg [1:0] state, next_state;
    reg [1:0] song_cnt;         // separate song counter (like reference counter_n)
    reg       NextSong;         // pulses in NEXT_ST to increment song_cnt

    // Edge detection
    reg play_pause_d1, next_d1, song_done_d1;
    wire play_pause_pulse, next_pulse, song_done_pulse;

    assign play_pause_pulse = play_pause && ~play_pause_d1;
    assign next_pulse       = next       && ~next_d1;
    assign song_done_pulse  = song_done  && ~song_done_d1;

    // Input synchronization
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            play_pause_d1 <= 0;
            next_d1       <= 0;
            song_done_d1  <= 0;
        end else begin
            play_pause_d1 <= play_pause;
            next_d1       <= next;
            song_done_d1  <= song_done;
        end
    end

    // FSM sequential
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= RESET_ST;
        else
            state <= next_state;
    end

    // FSM combinational next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            RESET_ST:   next_state = PAUSE_ST;
            PAUSE_ST:
                if (play_pause_pulse)       next_state = PLAY_ST;
                else if (next_pulse)        next_state = NEXT_ST;
            PLAY_ST:
                if (play_pause_pulse)       next_state = PAUSE_ST;
                else if (next_pulse)        next_state = NEXT_ST;
                else if (song_done_pulse)   next_state = RESET_ST;
            NEXT_ST:                        next_state = PLAY_ST;
        endcase
    end

    // Song counter — only advances on NextSong (in NEXT_ST)
    always @(posedge clk or posedge reset) begin
        if (reset)
            song_cnt <= 2'd0;
        else if (NextSong)
            song_cnt <= song_cnt + 1'b1;
    end

    // Registered outputs
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            play       <= 1'b0;
            reset_play <= 1'b0;
            NextSong   <= 1'b0;
        end else begin
            play       <= 1'b0;
            reset_play <= 1'b0;
            NextSong   <= 1'b0;

            case (state)
                RESET_ST: begin
                    reset_play <= 1'b1;     // reset song_reader to start fresh
                end
                PAUSE_ST: begin
                    // play=0, reset_play=0 — ready to resume without reset
                end
                PLAY_ST: begin
                    play <= 1'b1;
                end
                NEXT_ST: begin
                    NextSong   <= 1'b1;     // advance song counter
                    reset_play <= 1'b1;     // reset to start new song
                end
            endcase
        end
    end

    assign song = song_cnt;
endmodule
