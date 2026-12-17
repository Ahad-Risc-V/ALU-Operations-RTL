`timescale 1ns / 1ps
module mux_b_tb;
    reg  [63:0] rs2_data, imm;
    reg  [1:0]  b_sel;
    wire [63:0] alu_b;
    integer errors = 0;

    mux_b dut (.rs2_data(rs2_data), .imm(imm), .b_sel(b_sel), .alu_b(alu_b));

    task chk;
        input [1:0]  s;
        input [63:0] exp_v;
        begin
            b_sel = s; #5;
            if (alu_b !== exp_v) begin
                errors = errors + 1;
                $display("[FAIL] b_sel=%b alu_b=%h exp=%h", s, alu_b, exp_v);
            end
        end
    endtask

    initial begin
        rs2_data = 64'hAAAABBBBCCCCDDDD;
        imm      = 64'hFFFFFFFFFFFFFFF0;
        chk(2'b00, rs2_data);
        chk(2'b01, imm);
        chk(2'b10, 64'd4);
        chk(2'b11, 64'd0);

        rs2_data = 64'h0000000000000007;
        imm      = 64'h0000000000000123;
        chk(2'b00, rs2_data);
        chk(2'b01, imm);

        $display("Errors : %0d", errors);
        if (errors == 0) $display("*** MUX_B ALL TESTS PASSED ***");
        else             $display("*** MUX_B TEST FAILED ***");
        $finish;
    end
endmodule
