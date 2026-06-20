module m1_onp(
    input  CLK,
    input  RST,
    input  I_STB,
    input  [15:0] I_DAT,
    output reg I_ACK,
    output reg O_STB,
    output reg [15:0] O_DAT,
    output reg O_EOF
);

    reg [7:0] stack [0:63];
    reg [6:0] sp;

    reg [1:0] state;        // 0 = odczyt, 1 = zwalnianie kolejki przed operatorem, 2 = zwalnianie kolejki do konca
    reg [7:0] pending_op;

    function [1:0] prec;
        input [7:0] c;
        begin
            if (c == 8'h2A)       prec = 2; // '*'
            else if (c == 8'h2B)  prec = 1; // '+'
            else                  prec = 0;
        end
    endfunction

    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            I_ACK     <= 1'b1;
            O_STB     <= 1'b0;
            O_DAT     <= 16'd0;
            O_EOF     <= 1'b0;
            sp        <= 7'd0;
            state     <= 2'd0;
            pending_op<= 8'd0;
        end else begin
            O_STB <= 1'b0;
            O_EOF <= 1'b0;

            case (state)
                //stan odczytywania
                2'd0: begin
                    I_ACK <= 1'b1;

                    if (I_STB) begin
                        //cyfra
                        if (I_DAT[7:0] >= 8'h30 && I_DAT[7:0] <= 8'h39) begin
                            O_STB <= 1'b1;
                            O_DAT <= {8'd0, I_DAT[7:0]};
                        end
                        // operator
                        else if (I_DAT[7:0] == 8'h2B || I_DAT[7:0] == 8'h2A) begin
                            if (sp != 0 && prec(stack[sp-1]) >= prec(I_DAT[7:0])) begin
                                pending_op <= I_DAT[7:0];
                                state      <= 2'd1;
                                I_ACK      <= 1'b0;
                            end else begin
                                if (sp < 64) begin
                                    stack[sp] <= I_DAT[7:0];
                                    sp <= sp + 1'b1;
                                end
                            end
                        end
                        // = -> flush kolejki
                        else if (I_DAT[7:0] == 8'h3D) begin
                            state <= 2'd2;
                            I_ACK <= 1'b0;
                        end
                    end
                end

                //zwalnianie kolejki dopoki priorytet wiekszy
                2'd1: begin
                    I_ACK <= 1'b0;

                    if (sp != 0 && prec(stack[sp-1]) >= prec(pending_op)) begin
                        O_STB <= 1'b1;
                        O_DAT <= {8'd0, stack[sp-1]};
                        sp <= sp - 1'b1;
                    end else begin
                        if (sp < 64) begin
                            stack[sp] <= pending_op;
                            sp <= sp + 1'b1;
                        end
                        state <= 2'd0;
                        I_ACK <= 1'b1;
                    end
                end

                //zwolnienie kolejki
                2'd2: begin
                    I_ACK <= 1'b0;

                    if (sp != 0) begin
                        O_STB <= 1'b1;
                        O_DAT <= {8'd0, stack[sp-1]};
                        sp <= sp - 1'b1;
                    end else begin
                        O_EOF <= 1'b1;   // koniec inputu
                        state  <= 2'd0;
                        I_ACK  <= 1'b1;
                    end
                end
            endcase
        end
    end

endmodule