`timescale 1ns / 1ps
module alu64_tb;

    reg  [63:0] a, b;
    reg  [3:0]  alu_ctrl;
    reg         word_op;
    wire [63:0] result;
    wire        zero, eq, lt, ltu;

    alu64 dut (
        .a(a), .b(b), .alu_ctrl(alu_ctrl), .word_op(word_op),
        .result(result), .zero(zero), .eq(eq), .lt(lt), .ltu(ltu)
    );

    localparam [3:0] ALU_ADD  = 4'd0, ALU_SUB  = 4'd1, ALU_SLL = 4'd2,
                     ALU_SLT  = 4'd3, ALU_SLTU = 4'd4, ALU_XOR = 4'd5,
                     ALU_SRL  = 4'd6, ALU_SRA  = 4'd7, ALU_OR  = 4'd8,
                     ALU_AND  = 4'd9;

    integer errors = 0;
    integer tests  = 0;
    integer i, j, k, n;

    reg [63:0] corner [0:11];

    // Reference model
    function [63:0] ref_model;
        input [63:0] ra;
        input [63:0] rb;
        input [3:0]  rc;
        input        rw;
        reg signed [63:0] ras;
        reg signed [31:0] ra32s;
        reg        [31:0] r32;
        begin
            ras   = ra;
            ra32s = ra[31:0];
            r32   = 32'b0;
            case (rc)
                ALU_ADD : if (rw) begin r32 = ra[31:0] + rb[31:0];  ref_model = {{32{r32[31]}}, r32}; end
                          else ref_model = ra + rb;
                ALU_SUB : if (rw) begin r32 = ra[31:0] - rb[31:0];  ref_model = {{32{r32[31]}}, r32}; end
                          else ref_model = ra - rb;
                ALU_SLL : if (rw) begin r32 = ra[31:0] << rb[4:0];  ref_model = {{32{r32[31]}}, r32}; end
                          else ref_model = ra << rb[5:0];
                ALU_SRL : if (rw) begin r32 = ra[31:0] >> rb[4:0];  ref_model = {{32{r32[31]}}, r32}; end
                          else ref_model = ra >> rb[5:0];
                ALU_SRA : if (rw) begin r32 = ra32s >>> rb[4:0];    ref_model = {{32{r32[31]}}, r32}; end
                          else ref_model = ras >>> rb[5:0];
                ALU_SLT : ref_model = ($signed(ra) < $signed(rb)) ? 64'd1 : 64'd0;
                ALU_SLTU: ref_model = (ra < rb) ? 64'd1 : 64'd0;
                ALU_XOR : ref_model = ra ^ rb;
                ALU_OR  : ref_model = ra | rb;
                ALU_AND : ref_model = ra & rb;
                default : ref_model = 64'b0;
            endcase
        end
    endfunction

    // W-variant exists only for ADD, SUB, SLL, SRL, SRA
    function w_valid;
        input [3:0] c;
        begin
            w_valid = (c == ALU_ADD) || (c == ALU_SUB) || (c == ALU_SLL) ||
                      (c == ALU_SRL) || (c == ALU_SRA);
        end
    endfunction

    // Apply one vector and check result + flags
    task apply_and_check;
        input [63:0] ta;
        input [63:0] tb;
        input [3:0]  tc;
        input        tw;
        reg   [63:0] exp_res;
        begin
            a = ta; b = tb; alu_ctrl = tc; word_op = tw;
            #5;
            exp_res = ref_model(ta, tb, tc, tw);
            tests = tests + 1;

            if (result !== exp_res) begin
                errors = errors + 1;
                $display("[FAIL] ctrl=%0d w=%0b a=%h b=%h | got=%h exp=%h",
                         tc, tw, ta, tb, result, exp_res);
            end
            if (eq !== (ta == tb)) begin
                errors = errors + 1;
                $display("[FAIL] EQ flag  a=%h b=%h got=%b", ta, tb, eq);
            end
            if (lt !== ($signed(ta) < $signed(tb))) begin
                errors = errors + 1;
                $display("[FAIL] LT flag  a=%h b=%h got=%b", ta, tb, lt);
            end
            if (ltu !== (ta < tb)) begin
                errors = errors + 1;
                $display("[FAIL] LTU flag a=%h b=%h got=%b", ta, tb, ltu);
            end
            if (zero !== (exp_res == 64'b0)) begin
                errors = errors + 1;
                $display("[FAIL] ZERO flag ctrl=%0d res=%h got=%b", tc, exp_res, zero);
            end
        end
    endtask

    initial begin
        corner[0]  = 64'h0000000000000000;
        corner[1]  = 64'h0000000000000001;
        corner[2]  = 64'hFFFFFFFFFFFFFFFF;
        corner[3]  = 64'h7FFFFFFFFFFFFFFF;
        corner[4]  = 64'h8000000000000000;
        corner[5]  = 64'h00000000FFFFFFFF;
        corner[6]  = 64'h000000007FFFFFFF;
        corner[7]  = 64'h0000000080000000;
        corner[8]  = 64'hFFFFFFFF80000000;
        corner[9]  = 64'hAAAAAAAAAAAAAAAA;
        corner[10] = 64'h5555555555555555;
        corner[11] = 64'h000000000000003F;

        a = 0; b = 0; alu_ctrl = 0; word_op = 0;
        #10;

        $display("==== Directed tests ====");
        for (k = 0; k <= 9; k = k + 1)
            for (i = 0; i < 12; i = i + 1)
                for (j = 0; j < 12; j = j + 1) begin
                    apply_and_check(corner[i], corner[j], k[3:0], 1'b0);
                    if (w_valid(k[3:0]))
                        apply_and_check(corner[i], corner[j], k[3:0], 1'b1);
                end

        $display("==== Random tests ====");
        for (k = 0; k <= 9; k = k + 1)
            for (n = 0; n < 20000; n = n + 1) begin
                apply_and_check({$random, $random}, {$random, $random}, k[3:0], 1'b0);
                if (w_valid(k[3:0]))
                    apply_and_check({$random, $random}, {$random, $random}, k[3:0], 1'b1);
            end

        $display("=========================================");
        $display(" Total tests : %0d", tests);
        $display(" Errors      : %0d", errors);
        if (errors == 0) $display(" RESULT      : *** ALL TESTS PASSED ***");
        else             $display(" RESULT      : *** TEST FAILED ***");
        $display("=========================================");
        $finish;
    end

endmodule