`timescale 1ns / 1ps
//                     Author: Md Ahad Ali                  

module alu_datapath (
    input  wire [63:0] rs1_data,
    input  wire [63:0] rs2_data,
    input  wire [63:0] pc,
    input  wire [63:0] imm,
    input  wire [1:0]  a_sel,
    input  wire [1:0]  b_sel,
    input  wire [3:0]  alu_ctrl,
    input  wire        word_op,

    output wire [63:0] result,
    output wire        zero,
    output wire        eq,
    output wire        lt,
    output wire        ltu
);

    wire [63:0] alu_a;
    wire [63:0] alu_b;

    mux_a u_mux_a (
        .rs1_data (rs1_data),
        .pc       (pc),
        .a_sel    (a_sel),
        .alu_a    (alu_a)
    );

    mux_b u_mux_b (
        .rs2_data (rs2_data),
        .imm      (imm),
        .b_sel    (b_sel),
        .alu_b    (alu_b)
    );

    alu64 u_alu (
        .a        (alu_a),
        .b        (alu_b),
        .alu_ctrl (alu_ctrl),
        .word_op  (word_op),
        .result   (result),
        .zero     (zero),
        .eq       (eq),
        .lt       (lt),
        .ltu      (ltu)
    );

endmodule
