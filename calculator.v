module calculator(
    input  CLK,
    input  RST,
    input  I_STB,
    input  [15:0] I_DAT,
    output I_ACK,
    output O_STB,
    output [15:0] O_DAT,
    input  O_ACK
);

    wire onp_i_ack;
    wire onp_o_stb;
    wire [15:0] onp_o_dat;
    wire onp_o_eof;

    wire alu_o_stb;
    wire [15:0] alu_o_dat;

    assign I_ACK = onp_i_ack;
    assign O_STB = alu_o_stb;
    assign O_DAT = alu_o_dat;

    m1_onp u_onp (
        .CLK   (CLK),
        .RST   (RST),
        .I_STB (I_STB),
        .I_DAT (I_DAT),
        .I_ACK (onp_i_ack),
        .O_STB (onp_o_stb),
        .O_DAT (onp_o_dat),
        .O_EOF (onp_o_eof)
    );

    m2_alu u_alu (
        .CLK   (CLK),
        .RST   (RST),
        .I_STB (onp_o_stb),
        .I_DAT (onp_o_dat),
        .I_EOF (onp_o_eof),
        .I_ACK ( ),
        .O_STB (alu_o_stb),
        .O_DAT (alu_o_dat),
        .O_ACK (O_ACK)
    );

endmodule