`timescale 1ns / 1ps
//                    Author: Md Ahad Ali

module alu64 (
    input  wire [63:0] a,
    input  wire [63:0] b,
    input  wire [3:0]  alu_ctrl,
    input  wire        word_op,

    output reg  [63:0] result,
    output wire        zero,
    output wire        eq,
    output wire        lt,
    output wire        ltu    );

    localparam [3:0] ALU_ADD  = 4'b0000,
                     ALU_SUB  = 4'b0001,
                     ALU_SLL  = 4'b0010,
                     ALU_SLT  = 4'b0011,
                     ALU_SLTU = 4'b0100,
                     ALU_XOR  = 4'b0101,
                     ALU_SRL  = 4'b0110,
                     ALU_SRA  = 4'b0111,
                     ALU_OR   = 4'b1000,
                     ALU_AND  = 4'b1001;

    wire signed [63:0] a_s   = a;
    wire signed [31:0] a32_s = a[31:0];

    wire [5:0] shamt64 = b[5:0];
    wire [4:0] shamt32 = b[4:0];

    // 64-bit results
    wire [63:0] add64 = a + b;
    wire [63:0] sub64 = a - b;
    wire [63:0] sll64 = a << shamt64;
    wire [63:0] srl64 = a >> shamt64;
    wire [63:0] sra64 = a_s >>> shamt64;

    // 32-bit (W) results
    wire [31:0] add32 = a[31:0] + b[31:0];
    wire [31:0] sub32 = a[31:0] - b[31:0];
    wire [31:0] sll32 = a[31:0] << shamt32;
    wire [31:0] srl32 = a[31:0] >> shamt32;
    wire [31:0] sra32 = a32_s >>> shamt32;

    // Flags
    assign eq   = (a == b);
    assign lt   = (a_s < $signed(b));
    assign ltu  = (a < b);
    assign zero = (result == 64'b0);

    always @(*) begin
        case (alu_ctrl)
            ALU_ADD  : result = word_op ? {{32{add32[31]}}, add32} : add64;
            ALU_SUB  : result = word_op ? {{32{sub32[31]}}, sub32} : sub64;
            ALU_SLL  : result = word_op ? {{32{sll32[31]}}, sll32} : sll64;
            ALU_SRL  : result = word_op ? {{32{srl32[31]}}, srl32} : srl64;
            ALU_SRA  : result = word_op ? {{32{sra32[31]}}, sra32} : sra64;
            ALU_SLT  : result = {63'b0, lt};
            ALU_SLTU : result = {63'b0, ltu};
            ALU_XOR  : result = a ^ b;
            ALU_OR   : result = a | b;
            ALU_AND  : result = a & b;
            default  : result = 64'b0;
        endcase
    end

endmodule