`timescale 1ns / 1ps
module mux_a_tb;
    reg  [63:0] rs1_data, pc;
    reg  [1:0]  a_sel;
    wire [63:0] alu_a;
    integer errors = 0;

    mux_a dut (.rs1_data(rs1_data), .pc(pc), .a_sel(a_sel), .alu_a(alu_a));

    task chk;
        input [1:0]  s;
        input [63:0] exp_v;
        begin
            a_sel = s; #5;
            if (alu_a !== exp_v) begin
                errors = errors + 1;
                $display("[FAIL] a_sel=%b alu_a=%h exp=%h", s, alu_a, exp_v);
            end
        end
    endtask

    initial begin
        rs1_data = 64'h1111222233334444;
        pc       = 64'h0000000000001000;
        chk(2'b00, rs1_data);
        chk(2'b01, pc);
        chk(2'b10, 64'h0);
        chk(2'b11, 64'h0);

        rs1_data = 64'hFFFFFFFFFFFFFFFF;
        pc       = 64'h8000000000000000;
        chk(2'b00, rs1_data);
        chk(2'b01, pc);

        $display("Errors : %0d", errors);
        if (errors == 0) $display("*** MUX_A ALL TESTS PASSED ***");
        else             $display("*** MUX_A TEST FAILED ***");
        $finish;
    end
endmodule
