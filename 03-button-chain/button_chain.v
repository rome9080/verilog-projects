module sync2 (
    input  clk,
    input  d,
    output q
);
    reg s1, s2;
    always @(posedge clk) begin
        s1 <= d;
        s2 <= s1;
    end
    assign q = s2;
endmodule

module debounce #(parameter DEBOUNCE_CYCLES = 4) (
    input      clk,
    input      rst,
    input      sig_in,
    output reg sig_out
);
    reg [19:0] count;
    reg        prev;
    always @(posedge clk) begin
        if (rst) begin
            count   <= 0;
            prev    <= 0;
            sig_out <= 0;
        end else begin
            prev <= sig_in;
            if (sig_in != prev)
                count <= 0;
            else if (count == DEBOUNCE_CYCLES - 1)
                sig_out <= sig_in;
            else
                count <= count + 1;
        end
    end
endmodule

module edge_detect (
    input  clk,
    input  rst,
    input  sig_in,
    output pulse
);
    reg prev;
    always @(posedge clk) begin
        if (rst) prev <= 0;
        else     prev <= sig_in;
    end
    assign pulse = sig_in & ~prev;
endmodule

module shift8 (
    input            clk,
    input            rst,
    input            en,
    input            din,
    output reg [7:0] q
);
    always @(posedge clk) begin
        if (rst)     q <= 8'b00000000;
        else if (en) q <= {q[6:0], din};
    end
endmodule

module button_chain #(parameter DEBOUNCE_CYCLES = 4) (
    input        clk,
    input        rst,
    input        btn,
    input        din,
    output [7:0] q
);
    wire btn_sync, btn_clean, press;

    sync2 u_sync (.clk(clk), .d(btn), .q(btn_sync));

    debounce #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) u_deb (
        .clk(clk), .rst(rst), .sig_in(btn_sync), .sig_out(btn_clean));

    edge_detect u_edge (
        .clk(clk), .rst(rst), .sig_in(btn_clean), .pulse(press));

    shift8 u_shift (
        .clk(clk), .rst(rst), .en(press), .din(din), .q(q));
endmodule
