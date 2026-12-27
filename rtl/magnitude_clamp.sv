module magnitude_clamp (
    input  logic signed [11:0] gx_i,
    input  logic signed [11:0] gy_i,
    output logic [10:0] magnitude_o,
    output logic [7:0]  magnitude_clamped_o
);
    // Sobel gradients are -1020..+1020, so the exact sum fits in 11 bits.
    // Saturate instead of wrapping for any other 12-bit input pair: the
    // previous lower-11-bit negation mapped gx=-2048 to magnitude 0.
    logic [11:0] abs_gx;
    logic [11:0] abs_gy;
    logic [12:0] magnitude_sum;

    always_comb begin
        abs_gx = gx_i < 0 ? 12'(-gx_i) : 12'(gx_i);
        abs_gy = gy_i < 0 ? 12'(-gy_i) : 12'(gy_i);
        magnitude_sum = {1'b0, abs_gx} + {1'b0, abs_gy};
        magnitude_o = magnitude_sum > 13'd2047 ? 11'd2047
                                               : magnitude_sum[10:0];
        magnitude_clamped_o = magnitude_sum > 13'd255 ? 8'hff
                                                      : magnitude_sum[7:0];
    end
endmodule
