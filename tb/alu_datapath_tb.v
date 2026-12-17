`timescale 1ns / 1ps
module alu_datapath_tb;

    reg  [63:0] rs1_data, rs2_data, pc, imm;
    reg  [1:0]  a_sel, b_sel;
    reg  [3:0]  alu_ctrl;
    reg         word_op;
    wire [63:0] result;
    wire        zero, eq, lt, ltu;

    integer errors = 0;

    alu_datapath dut (
        .rs1_data(rs1_data), .rs2_data(rs2_data), .pc(pc), .imm(imm),
        .a_sel(a_sel), .b_sel(b_sel), .alu_ctrl(alu_ctrl), .word_op(word_op),
        .result(result), .zero(zero), .eq(eq), .lt(lt), .ltu(ltu)
    );

    task chk;
        input [8*8:1] name;
        input [1:0]   as;
        input [1:0]   bs;
        input [3:0]   c;
        input         w;
        input [63:0]  exp_v;
        begin
            a_sel = as; b_sel = bs; alu_ctrl = c; word_op = w;
            #5;
            if (result !== exp_v) begin
                errors = errors + 1;
                $display("[FAIL] %0s : result=%h exp=%h", name, result, exp_v);
            end else
                $display("[ OK ] %0s : result=%h", name, result);
        end
    endtask

    initial begin
        rs1_data = 0; rs2_data = 0; pc = 0; imm = 0;
        a_sel = 0; b_sel = 0; alu_ctrl = 0; word_op = 0;
        #10;

        rs1_data = 64'd5; rs2_data = 64'd5;
        chk("ADD", 2'b00, 2'b00, 4'd0, 1'b0, 64'd10);

        rs1_data = 64'd9; rs2_data = 64'd4;
        chk("SUB", 2'b00, 2'b00, 4'd1, 1'b0, 64'd5);

        rs1_data = 64'd100; imm = 64'd23;
        chk("ADDI", 2'b00, 2'b01, 4'd0, 1'b0, 64'd123);

        rs1_data = 64'd12; rs2_data = 64'd10;
        chk("AND", 2'b00, 2'b00, 4'd9, 1'b0, 64'd8);

        pc = 64'h1000; imm = 64'h2000;
        chk("AUIPC", 2'b01, 2'b01, 4'd0, 1'b0, 64'h3000);

        imm = 64'h12345000;
        chk("LUI", 2'b10, 2'b01, 4'd0, 1'b0, 64'h12345000);

        pc = 64'h1000;
        chk("JAL", 2'b01, 2'b10, 4'd0, 1'b0, 64'h1004);

        rs1_data = 64'h7FFFFFFF; rs2_data = 64'd1;
        chk("ADDW", 2'b00, 2'b00, 4'd0, 1'b1, 64'hFFFFFFFF80000000);

        rs1_data = 64'd5; rs2_data = 64'd5;
        chk("SUB0", 2'b00, 2'b00, 4'd1, 1'b0, 64'd0);
        if (zero !== 1'b1 || eq !== 1'b1) begin
            errors = errors + 1;
            $display("[FAIL] zero/eq flag: zero=%b eq=%b", zero, eq);
        end

        $display("=========================================");
        $display(" Errors : %0d", errors);
        if (errors == 0) $display(" *** ALU DATAPATH ALL TESTS PASSED ***");
        else             $display(" *** ALU DATAPATH TEST FAILED ***");
        $display("=========================================");
        $finish;
    end

endmodule
