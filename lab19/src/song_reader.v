module song_reader(
    input         clk,
    input         reset,
    input         play,
    input  [1:0]  song,
    input         note_done,
    output reg    song_done,
    output reg [5:0] note,
    output reg [5:0] duration,
    output reg    new_note
);
    parameter IDLE = 0, SETUP = 1, LOAD = 2, WAIT = 3, PAUSED = 4;

    reg [2:0] state;
    reg [5:0] note_cnt;       // 6-bit: 0~32, 32 = song finished
    reg [1:0] song_reg;

    // ROM address = {song_index, local_addr[4:0]} → 32 entries per song
    wire [6:0] rom_addr;
    assign rom_addr = {song_reg, note_cnt[4:0]};

    wire [11:0] rom_data;

    song_rom u_song_rom (
        .clk  (clk),
        .addr (rom_addr),
        .dout (rom_data)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state     <= IDLE;
            note_cnt  <= 6'd0;
            song_reg  <= 2'd0;
            new_note  <= 1'b0;
            song_done <= 1'b0;
            note      <= 6'd0;
            duration  <= 6'd0;
        end else begin
            new_note  <= 1'b0;
            song_done <= 1'b0;
            song_reg  <= song;

            case (state)
                IDLE: begin
                    note_cnt <= 6'd0;
                    state    <= SETUP;    // wait 1 cycle for ROM to settle
                end

                SETUP: begin
                    // rom_data now reflects {song_reg, 0} correctly
                    if (play)
                        state <= LOAD;
                end

                LOAD: begin
                    if (rom_data[5:0] == 6'd0) begin
                        song_done <= 1'b1;
                        state     <= IDLE;
                    end else begin
                        note      <= rom_data[11:6];
                        duration  <= rom_data[5:0];
                        new_note  <= 1'b1;
                        note_cnt  <= note_cnt + 1'b1;
                        state     <= WAIT;
                    end
                end

                WAIT: begin
                    if (note_done) begin
                        if (!play) begin
                            // Paused: don't advance, wait for resume
                            state <= PAUSED;
                        end else if (note_cnt == 6'd32) begin
                            song_done <= 1'b1;
                            state     <= IDLE;
                        end else if (rom_data[5:0] == 6'd0) begin
                            song_done <= 1'b1;
                            state     <= IDLE;
                        end else begin
                            note      <= rom_data[11:6];
                            duration  <= rom_data[5:0];
                            new_note  <= 1'b1;
                            note_cnt  <= note_cnt + 1'b1;
                        end
                    end
                end

                PAUSED: begin
                    // Wait for play to resume, then re-send current note
                    if (play) begin
                        new_note  <= 1'b1;
                        state     <= WAIT;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
