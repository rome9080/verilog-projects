`timescale 1ns/1ps
module tb_button_chain;
    reg clk = 0, rst = 1, btn = 0, din = 0;
    wire [7:0] q;

    button_chain #(.DEBOUNCE_CYCLES(4)) dut (
        .clk(clk), .rst(rst), .btn(btn), .din(din), .q(q));

    always #5 clk = ~clk;          // 10 ns clock period

    task press;
        input d;
        begin
            din = d;
            btn = 1; #20;
            btn = 0; #10;
            btn = 1; #30;
            btn = 0; #10;
            btn = 1;
            #200;                  // held down steady
            btn = 0; #20;
            btn = 1; #10;
            btn = 0;
            #200;                  // released steady
        end
    endtask

    initial begin
        $dumpfile("button_chain.vcd");
        $dumpvars(0, tb_button_chain);
        #50 rst = 0;
        #50;
        press(1);
        press(0);
        press(1);
        press(1);
        if (q === 8'b00001011) $display("PASS: q = %b", q);
        else $display("FAIL: q = %b, expected 00001011", q);
        $finish;
    end
endmodule
