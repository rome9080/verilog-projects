`timescale 1ns/1ps

module tb_alu_full;

    reg  [3:0] a, b;
    reg  [2:0] op;
    wire [3:0] y;
    wire       zero;

    reg  [3:0] expected;
    integer i, j, k;
    integer errors;

    alu #(.WIDTH(4)) dut (
        .a(a),
        .b(b),
        .op(op),
        .y(y),
        .zero(zero)
    );

    initial begin
        errors = 0;

        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                for (k = 0; k < 8; k = k + 1) begin
                    a = i;
                    b = j;
                    op = k;
                    #10;

                    case (op)
                        3'b000: expected = a + b;
                        3'b001: expected = a - b;
                        3'b010: expected = a & b;
                        3'b011: expected = a | b;
                        3'b100: expected = a ^ b;
                        3'b101: expected = ~a;
                        3'b110: expected = a << 1;
                        3'b111: expected = a >> 1;
                    endcase

                    if (y !== expected || zero !== (expected == 4'b0000)) begin
                        errors = errors + 1;
                        $display("FAIL: a=%d b=%d op=%b y=%d expected=%d", a, b, op, y, expected);
                    end
                end
            end
        end

        if (errors == 0)
            $display("PASS: all 2048 cases correct");
        else
            $display("FAILED: %d errors", errors);

        $finish;
    end

endmodule
