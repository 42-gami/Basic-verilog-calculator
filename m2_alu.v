module m2_alu(
    input  CLK,
    input  RST,

    input  I_STB,
    input  [15:0] I_DAT,
    input  I_EOF,

    output reg I_ACK,

    output reg O_STB,
    output reg [15:0] O_DAT,

    input  O_ACK
);

    reg [15:0] stack [0:63];
    reg [6:0]  sp;

    integer i;

    always @(posedge CLK or posedge RST)
    begin
        if (RST)
        begin
            I_ACK <= 1'b1;
            O_STB <= 1'b0;
            O_DAT <= 16'd0;
            sp    <= 7'd0;

            for (i = 0; i < 64; i = i + 1)
                stack[i] <= 16'd0;
        end
        else
        begin
            O_STB <= 1'b0;
            I_ACK <= 1'b1;

            // koniec rownania - wystawiamy output
            if (I_EOF)
            begin
                O_STB <= 1'b1;

                if (sp != 0)
                    O_DAT <= stack[sp-1];
                else
                    O_DAT <= 16'd0;

                sp <= 7'd0;
            end

            else if (I_STB)
            begin
                // cyfry
                if (I_DAT[7:0] >= 8'h30 &&
                    I_DAT[7:0] <= 8'h39)
                begin
                    stack[sp] <= I_DAT[7:0] - 8'h30;
                    sp <= sp + 1'b1;
                end

                // +
                else if (I_DAT[7:0] == 8'h2B)
                begin
                    if (sp >= 2)
                    begin
                        stack[sp-2] <= stack[sp-2] + stack[sp-1];
                        sp <= sp - 1'b1;
                    end
                end

                // *
                else if (I_DAT[7:0] == 8'h2A)
                begin
                    if (sp >= 2)
                    begin
                        stack[sp-2] <= stack[sp-2] * stack[sp-1];
                        sp <= sp - 1'b1;
                    end
                end
            end
        end
    end

endmodule