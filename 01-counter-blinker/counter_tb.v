`timescale 1ns/1ps

module counter_tb;

    reg clk;
    reg rst;
    wire [7:0] count;

    counter uut (
        .clk(clk),
        .rst(rst),
        .count(count)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("counter.vcd");
        $dumpvars(0, counter_tb);

        rst = 1;
        #22 rst = 0;
        #2700 rst = 1;
        #20 rst = 0;
        #100 $finish;
    end

endmodule
