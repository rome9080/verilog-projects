`timescale 1ns/1ps

module tb_alu;

    reg  [3:0] a, b;
    reg  [2:0] op;
    wire [3:0] y;
    wire       zero;

    alu #(.WIDTH(4)) dut (
        .a(a),
        .b(b),
        .op(op),
        .y(y),
        .zero(zero)
    );

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, tb_alu);

        a = 4'd6; b = 4'd3;

        op = 3'b000; #10;
        $display("add: %d + %d = %d  zero=%b", a, b, y, zero);

        op = 3'b001; #10;
        $display("sub: %d - %d = %d  zero=%b", a, b, y, zero);

        op = 3'b010; #10;
        $display("and: %b & %b = %b  zero=%b", a, b, y, zero);

        a = 4'd6; b = 4'd6;
        op = 3'b001; #10;
        $display("sub: %d - %d = %d  zero=%b", a, b, y, zero);

        $finish;
    end

endmodule
