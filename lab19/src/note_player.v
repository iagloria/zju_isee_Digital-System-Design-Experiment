module note_player(
    input         clk,
    input         reset,
    input         play_enable,
    input  [5:0]  note_to_load,
    input  [5:0]  duration_to_load,
    input         load_new_note,
    input         beat,
    input         sampling_pulse,
    output reg    note_done,
    output [15:0] sample,
    output        sample_ready
);
    parameter IDLE = 0, LOAD_K = 1, PLAY = 2;

    reg [1:0] state;
    reg [5:0] duration_cnt;
    reg [5:0] duration_reg;
    reg [21:0] k;

    wire [19:0] freq_data;
    wire        dds_nsr;
    wire [15:0] dds_sample;

    frequency_rom u_freq_rom (
        .clk  (clk),
        .addr (note_to_load),
        .dout (freq_data)
    );

    dds u_dds (
        .clk              (clk),
        .reset            (reset),
        .k                (k),
        .sampling_pulse   (play_enable ? sampling_pulse : 1'b0),
        .new_sample_ready (dds_nsr),
        .sample           (dds_sample)
    );

    assign sample       = play_enable ? dds_sample : 16'd0;
    assign sample_ready = dds_nsr;

    // Single-process FSM
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state        <= IDLE;
            k            <= 22'd0;
            duration_cnt <= 6'd0;
            duration_reg <= 6'd0;
            note_done    <= 1'b0;
        end else begin
            note_done <= 1'b0;

            case (state)
                IDLE: begin
                    duration_cnt <= 6'd0;
                    if (load_new_note && play_enable)
                        state <= LOAD_K;
                end

                LOAD_K: begin
                    // frequency_rom takes 1 cycle; freq_data now valid
                    k            <= {2'b00, freq_data[19:10], freq_data[9:0]};
                    duration_reg <= duration_to_load;
                    state        <= PLAY;
                end

                PLAY: begin
                    if (!play_enable) begin
                        note_done <= 1'b1;
                        state     <= IDLE;
                    end else if (beat) begin
                        duration_cnt <= duration_cnt + 1'b1;
                        if (duration_cnt + 1'b1 >= duration_reg) begin
                            note_done <= 1'b1;
                            state     <= IDLE;
                        end
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
