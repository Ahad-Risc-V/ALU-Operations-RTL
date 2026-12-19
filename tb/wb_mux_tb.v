`timescale 1ns / 1ps
module wb_mux_tb;

    reg  [63:0] alu_result;
    reg  [63:0] mem_data;
    reg  [63:0] pc_plus4;
    reg  [1:0]  wb_sel;
    wire [63:0] wb_data;

    integer errors;
    integer i;

    wb_mux dut (
        .alu_result (alu_result),
        .mem_data   (mem_data),
        .pc_plus4   (pc_plus4),
        .wb_sel     (wb_sel),
        .wb_data    (wb_data)
    );

    function [63:0] expected_out;
        input [1:0]  sel;
        input [63:0] alu;
        input [63:0] mem;
        input [63:0] pc4;
        begin
            case (sel)
                2'b00:   expected_out = alu;
                2'b01:   expected_out = mem;
                2'b10:   expected_out = pc4;
                default: expected_out = 64'd0;
            endcase
        end
    endfunction
    task check;
        input [1:0] sel;
        reg [63:0] exp;
        begin
            wb_sel = sel;
            #5;
            exp = expected_out(sel, alu_result, mem_data, pc_plus4);
            if (wb_data !== exp) begin
                errors = errors + 1;
                $display("FAIL t=%0t sel=%b alu=%h mem=%h pc4=%h -> got %h, expected %h",
                          $time, sel, alu_result, mem_data, pc_plus4, wb_data, exp);
            end else begin
                $display("PASS t=%0t sel=%b -> wb_data=%h", $time, sel, wb_data);
            end
        end
    endtask

    initial begin
        errors = 0;

        alu_result = 64'hAAAA_AAAA_AAAA_AAAA;
        mem_data   = 64'hBBBB_BBBB_BBBB_BBBB;
        pc_plus4   = 64'h0000_0000_0000_0004;
        check(2'b00);   // ALU
        check(2'b01);   // Memory
        check(2'b10);   // PC+4
        check(2'b11);   // Unused -> 0

        alu_result = 64'h0000_0000_0000_0000;
        mem_data   = 64'hFFFF_FFFF_FFFF_FFFF;
        pc_plus4   = 64'h8000_0000_0000_0000;
        check(2'b00);
        check(2'b01);
        check(2'b10);
        check(2'b11);

        alu_result = 64'h7FFF_FFFF_FFFF_FFFF;
        mem_data   = 64'h0000_0000_8000_0000;
        pc_plus4   = 64'hFFFF_FFFF_FFFF_FFFC;
        check(2'b00);
        check(2'b01);
        check(2'b10);
        check(2'b11);

        for (i = 0; i < 100; i = i + 1) begin
            alu_result = {$urandom, $urandom};
            mem_data   = {$urandom, $urandom};
            pc_plus4   = {$urandom, $urandom};
            check($urandom % 4);
        end

        $display("--------------------------------------------");
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TEST FAILED: %0d error(s)", errors);
        $display("--------------------------------------------");
        $finish;
    end

    initial begin
        $dumpfile("wb_mux_tb.vcd");
        $dumpvars(0, wb_mux_tb);
    end

endmodule
